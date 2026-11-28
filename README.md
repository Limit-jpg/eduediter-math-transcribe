# EduEditer 数学题转写

[English README](README.en.md) · [English user guide](docs/usage.en.md) · [Skill overview](docs/listing.en.md)

Turn photos and scans of Chinese math problems into editable EduEditer worksheets, with native equations and geometry diagrams you can revise.

这是一个供 Codex 使用的技能。提供中文数学题照片、截图或扫描 PDF 后，Codex 可以在 EduEditer 中录入题文、排版公式、重画几何图，最后保存为可继续编辑的 `.wsd` 文档。提供已有 WSD 范例时，还可以沿用其题号、选项和图文版式。

## 安装与环境

1. EduEditer 是单独安装的 Windows 软件，按软件自身的许可使用。初次安装时从下载页选 Windows 完整版，安装后确认能打开和保存 WSD。技能需要 Codex 能操作本机桌面上的 EduEditer 窗口。如果程序安装在自定义位置，可在任务中给出 `Editer.exe` 的路径。[EduEditer 家园下载页](https://www.eejia.cn/wzjc/4.html)
2. 下载并解压本仓库，或克隆到本地。首次安装可将包含 `SKILL.md` 的目录放在 `%USERPROFILE%\.agents\skills\eduediter-math-transcribe\`。打开该文件夹应能直接看到 `SKILL.md`、`scripts` 和 `references`。原先已通过 `.codex\skills` 或 `CODEX_HOME\skills` 安装并能调用的用户，更新原有副本即可。[Codex 技能目录说明](https://learn.chatgpt.com/docs/build-skills)
3. 在 Codex 中打开用于存放题目和成品的工作文件夹，新建对话并调用 `$eduediter-math-transcribe`。成品和过程中生成的裁图、题文、校样都放在该工作文件夹内。

使用 Git 时，可在 PowerShell 中直接安装到个人技能目录。

```powershell
$skillsDir = Join-Path $env:USERPROFILE '.agents\skills'
New-Item -ItemType Directory -Force -Path $skillsDir | Out-Null
git clone https://github.com/Limit-jpg/eduediter-math-transcribe.git (Join-Path $skillsDir 'eduediter-math-transcribe')
```

## 使用示例

附上题图后，可这样发起任务。

> 用 $eduediter-math-transcribe 把这两张图片中的题目转写为 WSD。保留题号和小问，把几何图画成可编辑的嵌入型插图，成品保存为《几何练习.wsd》。

转写扫描 PDF 时，可以指定专题或页码，并附上排版范例。

> 用 $eduediter-math-transcribe 转写这份 PDF 的专题十四，包含例题、练习和备用图。按附带的 WSD 范例排版，把成品和校样放在工作文件夹的“专题十四”子目录。

## 题文与配图

- 将每道题的**题文和公式**整理成完整 LaTeX，通过「插入 → 标记文本 → LaTeX」录入。点名和变量使用数学环境，如 `$A$`、`$x_1$`。小问号 `（1）` 保持中文文本。手动补录时，按 Alt 切换文本和公式环境。
- **例题与练习**统一使用「一类试题」。选中整题，按空格+1 应用。录入选择题时，题干后空一行，选项段以 `\noindent` 起头，各项写成 `A.\ $xy$`，用 `\qquad` 间隔。选项未对齐时，只选选项行再按一次空格+1。
- 绘制**几何图**时，按题意确定点的位置。例如题设要求“过点 P 的平行线交 CE 于 O”，先作平行线，再捕捉它与 CE 的交点。中点、垂足、圆上点与对称点同样用相应工具定位。点名字母在点旁留白处单独标注，统一斜体小四，完成后将整图设为嵌入型。保存并重开 WSD，核对图、题、选项的对应关系。
- **同题同页，一行一图。** 将题干、各小问和全部配图一起排版。当前页余量不足时，在题号前插入换页。若一道例题附有三幅竖排图，在小问下方按原顺序放三行，每行一图。仅当原题明确将多幅图横排时保留并列。重开后逐页核对，确保末图、点名和图注清晰完整。

## 单独使用离线 OCR

随附的 PowerShell 脚本可调用 Windows 自带 OCR，逐行输出图片中文字。运行环境为 Windows PowerShell 5.1，中文题目建议安装简体中文 OCR 语言功能。下面的示例在题目工作文件夹中执行。

```powershell
$skillsDir = Join-Path $env:USERPROFILE '.agents\skills'
$ocrScript = Join-Path $skillsDir 'eduediter-math-transcribe\scripts\Read-QuestionImage.ps1'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $ocrScript -ImagePath '.\题图.png'
```

扫描 PDF 可先用 Poppler 的 `pdftoppm` 渲染指定页。例如 `pdftoppm -f 3 -l 3 -r 200 -singlefile -png "试卷.pdf" "第3页"` 会在当前文件夹生成 `第3页.png`。识别后仍应对照原图核查角号、负号、上下标、根号覆盖范围和选项顺序。

完整流程见[技能说明](SKILL.md)。菜单和构造顺序见[编辑器工具与快捷键](references/editor-tools.md)，几何题拆解示例见[专题十三对照](references/topic-13.md)。
