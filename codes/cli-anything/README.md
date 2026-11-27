# CLI-Anything 实测配套材料

《CLI-Anything 上手记：文档转换、文献引注、录音转写》一文的全部样例文件、复现脚本与实测录音。

推文地址：<https://www.lianxh.cn> （发布后补齐具体页面）

## 这套材料包含什么

| 目录 | 内容 | 对应推文哪一节 |
|---|---|---|
| `sample-docs/` | 五份测试用 docx，内容为带标题、缩进、表格的短文档 | 练习一 |
| `out-cli/` | CLI 包装层转换出的五份 PDF，标题样式与表格框线丢失 | 练习一 |
| `out-direct/` | `soffice` 原生命令转换出的五份 PDF，版式完整 | 练习一 |
| `lecture/` | 从零生成讲义的工程文件与成品 PDF | 练习一后半 |
| `zotero/` | 引注前的 `draft.docx` 与引注后的 `draft-cited.docx` | 练习二 |
| `audio/` | 一段五分零三秒的双人对话录音（本人录制，可作为测试素材） | 练习三 |
| `audio/out/` | 该录音的转写结果，`dialogue.srt` 带时间轴，`dialogue.txt` 纯文本 | 练习三 |
| `scripts/` | 三组可复现脚本，与推文中的命令一一对应 | 全文 |

`out-cli/` 与 `out-direct/` 是同一批输入的两条路线，直接对比就能看出差异在哪：前者每份约 31 KB，后者约 52 KB，差别来自标题样式、首行缩进与表格框线。

## 环境

- Windows 11，PowerShell 7（不是 CMD）
- Python 3.12，`pip install cli-anything-hub`
- LibreOffice 26.8.3.1、Zotero 10.0.8、FFmpeg 9.1，均由 winget 安装
- 上述软件与 harness 全部免费，整套实测费用为 0 元

## 怎么复现

所有命令都在 **PowerShell** 窗口里输入。打开方式：`Win + X` 选「终端」，或在文件夹空白处右键选「在终端中打开」。

### 一、两条转换路线

先装两样东西：

```powershell
pip install cli-anything-hub
cli-hub install libreoffice
winget install TheDocumentFoundation.LibreOffice
```

CLI 路线，逐份转换：

```powershell
cd scripts
pwsh .\convert-docx-to-pdf-cli.ps1
```

原生命令路线，一次处理全部：

```powershell
cd scripts
pwsh .\convert-docx-to-pdf-soffice.ps1
```

两者输出分别落在 `out-cli/` 与 `out-direct/`，可与仓库中的成品逐份比对。

### 二、从零生成讲义

```powershell
cd scripts
pwsh .\build-lecture.ps1
```

### 三、DOI 入库与 Word 引注

这一步要求 Zotero 已安装并启动，命令在 PowerShell 中执行：

```powershell
zotero-cli --json app doctor
zotero-cli --json add doi "10.1257/aer.20171330"
zotero-cli --json docx cite ..\zotero\draft.docx --output draft-cited.docx --mode static --style apa
```

`add doi` 返回的条目 key 因机器而异，`docx cite` 之前需把 key 换成本机实际值。

### 四、录音转写

```powershell
cd scripts
pwsh .\transcribe.ps1
```

首次运行会下载 ASR 模型，之后离线可用。输出的 srt 与 txt 落在 `audio/out/`。

## 实测数字

| 步骤 | 耗时 |
|---|---|
| 装 cli-anything-hub | 2.9 秒 |
| 装 libreoffice harness | 16.4 秒 |
| 装 LibreOffice | 150.3 秒 |
| 五份 docx 转 PDF（CLI 路线） | 59.0 秒 |
| 五份 docx 转 PDF（原生命令） | 7.0 秒 |
| 生成一份讲义并导出 PDF | 6.0 秒 |
| 引注替换 | 0.6 秒 |
| 五分零三秒录音转写 | 9.8 秒 |

## 说明

- `audio/` 中的录音为本人录制，仅用于测试转写效果，内容不代表任何机构立场。
- `videocaptioner` 的包装层 `cli-anything-videocaptioner` 1.0.0 存在缺文件问题，转写请直接用上游 `videocaptioner` 命令，详见推文。
- 材料只用于验证命令与产出，不构成对任何软件的推荐。

---

作者：艾米丽 (连享会)，<lianxhcn@163.com>
