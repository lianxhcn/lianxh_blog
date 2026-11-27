# 练习一后半：从零生成一份讲义并导出 PDF
# 在 PowerShell 中运行：pwsh .\build-lecture.ps1
# 四条命令，约定耗时 6 秒

param(
  [string]$CliExe = "cli-anything-libreoffice"
)

$root   = Split-Path $PSScriptRoot -Parent
$outDir = Join-Path $root "lecture"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$proj = Join-Path $outDir "lecture.lo-cli.json"
$pdf  = Join-Path $outDir "lecture.pdf"

$sw = [System.Diagnostics.Stopwatch]::StartNew()

& $CliExe --json document new --type writer -n "讲义" -o $proj | Out-Null
& $CliExe --json --project $proj writer add-heading -t "第 3 讲：线性回归的系数解释" -l 1 | Out-Null
& $CliExe --json --project $proj writer add-paragraph -t "本讲讨论系数的经济学含义与常见误读。" --alignment justify | Out-Null
& $CliExe --json --project $proj export render $pdf -p pdf | Out-Null

$sw.Stop()
$kb = [math]::Round((Get-Item $pdf).Length / 1KB, 1)
"lecture.pdf {0} KB，用时 {1:N1} 秒" -f $kb, $sw.Elapsed.TotalSeconds
"注意：add-table 目前只能建空表，导出后表格不可见，复杂表格请回 Word 或 LaTeX"
