# 练习一：用 CLI 包装层把 docx 转成 PDF
# 在 PowerShell 中运行：pwsh .\convert-docx-to-pdf-cli.ps1
# 注意：每份文件单独起一个 LibreOffice 进程，固定开销约 10 秒，份数越多越不划算

param(
  [string]$CliExe = "cli-anything-libreoffice"
)

$root   = Split-Path $PSScriptRoot -Parent
$inDir  = Join-Path $root "sample-docs"
$outDir = Join-Path $root "out-cli"
$work   = Join-Path $outDir ".work"
New-Item -ItemType Directory -Force -Path $outDir, $work | Out-Null

$files = Get-ChildItem $inDir -Filter *.docx | Sort-Object Name
$sw = [System.Diagnostics.Stopwatch]::StartNew()

foreach ($f in $files) {
  $base = [System.IO.Path]::GetFileNameWithoutExtension($f.Name)
  $json = Join-Path $work "$base.lo-cli.json"
  $pdf  = Join-Path $outDir "$base.pdf"

  & $CliExe --json document import $f.FullName -o $json | Out-Null
  & $CliExe --json --project $json export render $pdf -p pdf --overwrite | Out-Null

  $kb = [math]::Round((Get-Item $pdf).Length / 1KB, 1)
  "{0,-10} {1,6} KB" -f "$base.pdf", $kb
}

$sw.Stop()
"共 {0} 份，用时 {1:N1} 秒" -f $files.Count, $sw.Elapsed.TotalSeconds
