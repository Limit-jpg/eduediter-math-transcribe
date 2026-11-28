# Using EduEditer Math Transcribe

[English README and installation](../README.en.md) · [中文 README](../README.md)

## Prepare the worksheet folder

Open a working folder in Codex on a Windows computer with EduEditer installed. Add the source images or PDF and, if you have one, a sample WSD whose numbering, type size, and option spacing you want to reuse. Codex needs access to the local EduEditer window to create the final WSD. For a custom installation, include the path to `Editer.exe` in the prompt.

## Choose what to transcribe

Attach the source or give its path in the working folder. Name the questions, pages, or section you need and choose a new output filename. For scans with printed page numbers, specify whether you are counting PDF pages or using the numbers printed on the paper. Include the next page if it contains the last subpart or diagram.

**Example for a scanned exam**

> Use $eduediter-math-transcribe to transcribe questions 6–10 on PDF pages 3–5 of Exam.pdf. Use Sample.wsd for numbering and option spacing. Keep the original Chinese text and include every figure and answer choice. Save the editable worksheet as Algebra-and-Geometry.wsd in this folder. Tell me which symbols, if any, are hard to read.

**Example for a question with repeated diagrams**

> Use $eduediter-math-transcribe on the attached circle problem. Keep its three subparts together. Below the question, recreate the three copies of the diagram as separate editable figures, stacked in the same order as the photo. Start a fresh page before the question if needed.

For a question with two figures side by side in the source, ask to keep that arrangement and preserve any figure or option labels. A single wide drawing still occupies one row.

## How the worksheet is built

1. **Text and equations.** Codex checks each problem against the source, including subscripts, signs, point names, and the order of options A–D. In EduEditer, it imports the text and equations through **插入 → 标记文本 → LaTeX** (Insert → Markup Text → LaTeX). The **一类试题** question style applies one question number to the stem and its subparts or choices.
2. **Editable drawings.** Each diagram has its own drawing canvas. For a perpendicular from a point to a line, for example, the skill constructs the perpendicular and snaps to the intersection to place its foot. Point labels use italic type and sit clear of the lines they name. If you need a figure to maintain its relationships when a point is dragged, request dynamic geometry and a drag test.
3. **Stack the figures.** Insert each figure inline (**嵌入型**). To start another row in the same question paragraph, place the cursor between the two inline canvases and choose **插入 → 分隔符 → 换行符** (Insert → Separator → Line Break). Keep a row of diagrams together only when the original places them side by side.
4. **Keep the question on one page.** In EduEditer 2.08, place the cursor inside the styled question and open **格式 → 段落** (Format → Paragraph in the classic menu). Under **换行和分页 → 跨页控制**, select **题内不分页** (keep the question together). Check this setting on each long question. In print preview, find the question number, final subpart, and last diagram. If the question spans two pages and fits on a fresh page, place the cursor before the question and choose **插入 → 分隔符 → 换页符** (Insert → Separator → Page Break). This page break also works in versions without the paragraph setting. If the question still overflows, trim unused canvas space and scale the figures proportionally while keeping their labels legible. If a larger sheet or a split at a subpart is necessary, identify the affected question and confirm the layout with the user.

## Check the result

Reopen the saved `.wsd` in EduEditer and compare it with the source page by page. For each illustrated problem, check that the question number, final subpart, and last diagram share a page. Count every diagram, including repeated copies. For a horizontal group, read the labels from left to right and check their order against the original.

Click inside a fraction to edit its numerator or denominator. In a diagram, select a line or point label and confirm that labels, arcs, and arrowheads are visible within the canvas. At handoff, the skill reports the output path and identifies any characters or figure details that still need your review.

## Optional offline OCR

The included script reads a single image using Windows OCR and prints one line per recognized line to the console. Use Windows PowerShell 5.1 and install the Simplified Chinese OCR language feature for Chinese scans. In your worksheet folder, run the following commands, adjusting the skill path if you installed it elsewhere.

```powershell
$skillsDir = Join-Path $env:USERPROFILE '.agents\skills'
$ocrScript = Join-Path $skillsDir 'eduediter-math-transcribe\scripts\Read-QuestionImage.ps1'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $ocrScript -ImagePath '.\question.png'
```

With Poppler installed, the following command renders the third physical page of a scanned PDF as `exam-page-3.png`.

```powershell
pdftoppm -f 3 -l 3 -r 200 -singlefile -png "Exam.pdf" "exam-page-3"
```

Compare OCR results with the scan, particularly angle symbols, minus signs, exponents, and the extent of a radical. If the script reports that the image exceeds Windows OCR's size limit, crop the page into overlapping regions around the questions or read the enlarged image directly.

The repository also includes the full skill instructions and a reference to the Chinese editor menus. [Skill instructions (Chinese)](../SKILL.md) · [Editor tools and shortcuts (Chinese)](../references/editor-tools.md)
