#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position=0)]
    [string]$ImagePath,
    [string]$LanguageTag
)

# Run under Windows PowerShell 5.1. Emit a UTF-8 text line per OCR line.
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
$stream = $null
$bitmap = $null

try {
    if ($PSVersionTable.PSEdition -ne 'Desktop') {
        throw 'Run this script with powershell.exe (Windows PowerShell 5.1).'
    }
    $fullPath = (Get-Item -LiteralPath $ImagePath -ErrorAction Stop).FullName
    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $null = [Windows.Storage.StorageFile, Windows.Storage, ContentType=WindowsRuntime]
    $null = [Windows.Storage.Streams.IRandomAccessStream, Windows.Storage.Streams, ContentType=WindowsRuntime]
    $null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics.Imaging, ContentType=WindowsRuntime]
    $null = [Windows.Graphics.Imaging.SoftwareBitmap, Windows.Graphics.Imaging, ContentType=WindowsRuntime]
    $null = [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType=WindowsRuntime]
    $null = [Windows.Media.Ocr.OcrResult, Windows.Foundation, ContentType=WindowsRuntime]

    $asTask = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.IsGenericMethod -and
        $_.GetParameters().Count -eq 1 -and
        $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
    } | Select-Object -First 1
    function Wait-WinRt($Operation, [Type]$ResultType) {
        $task = $asTask.MakeGenericMethod($ResultType).Invoke($null, @($Operation))
        $task.GetAwaiter().GetResult()
    }

    $available = @([Windows.Media.Ocr.OcrEngine]::AvailableRecognizerLanguages)
    if ($LanguageTag) {
        $language = $available | Where-Object LanguageTag -eq $LanguageTag | Select-Object -First 1
        if (-not $language) {
            throw "OCR language '$LanguageTag' is unavailable. Available: $($available.LanguageTag -join ', ')."
        }
    } else {
        $language = $available | Where-Object LanguageTag -Match '^zh-(Hans|CN|SG)(-|$)' | Select-Object -First 1
        if (-not $language) {
            $language = $available | Where-Object LanguageTag -Match '^zh($|-)' | Select-Object -First 1
        }
    }
    if ($language) {
        $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage($language)
    } else {
        $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
    }
    if (-not $engine) { throw 'No compatible Windows OCR recognizer is available.' }
    Write-Verbose "OCR language: $($engine.RecognizerLanguage.LanguageTag)"

    $file = Wait-WinRt ([Windows.Storage.StorageFile]::GetFileFromPathAsync($fullPath)) ([Windows.Storage.StorageFile])
    $stream = Wait-WinRt ($file.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
    $decoder = Wait-WinRt ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])
    $limit = [Windows.Media.Ocr.OcrEngine]::MaxImageDimension
    if ($decoder.PixelWidth -gt $limit -or $decoder.PixelHeight -gt $limit) {
        throw "Image exceeds Windows OCR's $limit-pixel side limit. Crop into overlapping question regions and retry."
    }
    $bitmap = Wait-WinRt ($decoder.GetSoftwareBitmapAsync([Windows.Graphics.Imaging.BitmapPixelFormat]::Bgra8, [Windows.Graphics.Imaging.BitmapAlphaMode]::Premultiplied)) ([Windows.Graphics.Imaging.SoftwareBitmap])
    $result = Wait-WinRt ($engine.RecognizeAsync($bitmap)) ([Windows.Media.Ocr.OcrResult])
    if ($result.Lines.Count -eq 0) { throw 'No text lines recognized.' }
    foreach ($line in $result.Lines) { $line.Text }
} catch {
    [Console]::Error.WriteLine("OCR: $($_.Exception.Message) Read the image visually to transcribe any missing text and math.")
    exit 1
} finally {
    if ($bitmap) { $bitmap.Dispose() }
    if ($stream) { $stream.Dispose() }
}
