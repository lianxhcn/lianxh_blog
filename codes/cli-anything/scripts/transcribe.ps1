# 练习三：把录音转成带时间轴的逐字稿
# 在 PowerShell 中运行：pwsh .\transcribe.ps1
# 前置：videocaptioner 与 ffmpeg 已安装；若 ffmpeg 不在 PATH，本脚本会尝试常见的 winget 路径

param(
  [string]$Audio = "",
  [string]$Asr   = "bijian"
)

$root  = Split-Path $PSScriptRoot -Parent
$audioDir = Join-Path $root "audio"
$outDir   = Join-Path $audioDir "out"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

if (-not $Audio) {
  $first = Get-ChildItem $audioDir -Filter *.mp3 | Select-Object -First 1
  if (-not $first) { throw "audio 目录下没有 mp3 文件" }
  $Audio = $first.FullName
}

# ffmpeg 不在 PATH 时，补上 winget 安装位置的临时路径
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
  $ff = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Recurse -Filter ffmpeg.exe -ErrorAction SilentlyContinue |
        Select-Object -First 1
  if ($ff) {
    $env:PATH = "$($ff.DirectoryName);$env:PATH"
    "已临时把 ffmpeg 目录加入 PATH：$($ff.DirectoryName)"
  } else {
    throw "找不到 ffmpeg，请先 winget install Gyan.FFmpeg"
  }
}

$sw = [System.Diagnostics.Stopwatch]::StartNew()
& videocaptioner transcribe $Audio --asr $Asr --language zh --format srt -o (Join-Path $outDir "dialogue.srt")
$sw.Stop()

"用时 {0:N1} 秒，输出：audio\out\dialogue.srt" -f $sw.Elapsed.TotalSeconds
"提示：用上游 videocaptioner 命令；包装层 cli-anything-videocaptioner 1.0.0 缺 core/review.py，装完会报 ImportError"
