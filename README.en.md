# EduEditer Math Transcribe

[中文 README](README.md) · [English user guide](docs/usage.en.md) · [Skill overview](docs/listing.en.md)

Turn photos and scans of Chinese math problems into editable EduEditer worksheets, with native equations and geometry diagrams you can revise.

This Codex skill works with the EduEditer desktop application on Windows. Give it a photo, screenshot, or scanned PDF and specify which problems to transcribe. The resulting `.wsd` keeps the original Chinese wording, question numbers, subparts, and multiple-choice options. You can also provide a sample WSD to match its formatting.

## Install

1. Install EduEditer separately under its own software license. For a first installation, choose the full Windows package (完整版) on the download page. Confirm that you can open and save a `.wsd` file and that your Codex session can access the local EduEditer window. [EduEditer community download page](https://www.eejia.cn/wzjc/4.html)
2. Download and extract this repository, or clone it using the commands below. The `eduediter-math-transcribe` folder in your Codex skills directory should contain `SKILL.md` directly.
3. Open your worksheet folder in Codex, start a chat, and select or mention `$eduediter-math-transcribe`. If a newly installed skill does not appear, restart Codex. [Codex skill locations](https://learn.chatgpt.com/docs/build-skills)

For a new user-level installation, run these commands in PowerShell.

```powershell
$skillsDir = Join-Path $env:USERPROFILE '.agents\skills'
New-Item -ItemType Directory -Force -Path $skillsDir | Out-Null
git clone https://github.com/Limit-jpg/eduediter-math-transcribe.git (Join-Path $skillsDir 'eduediter-math-transcribe')
```

If Codex already loads a Git checkout of the skill, open that folder and run `git pull --ff-only` to update it. This also applies to existing installations under `.codex\skills` or `CODEX_HOME\skills`.

## Try it on one problem

Attach a worksheet image and send this prompt.

> Use $eduediter-math-transcribe to transcribe Example 1 from the attached photo. Keep the original Chinese text and all three subparts. Redraw all three diagrams as editable figures, one per row, in their original order. Keep the whole problem on one page and save it as Circle-Practice.wsd in this folder.

Open the saved worksheet in EduEditer. You can edit a fraction, select a segment inside a diagram, or move a point label. Each question stays with its illustrations when it fits on a page. If a question would run past the bottom margin, the skill starts it on a fresh page. Diagrams run vertically unless the source groups them side by side.

For a full exam, follow the guide to select PDF pages, match a sample WSD, and check the page layout. [English user guide](docs/usage.en.md)
