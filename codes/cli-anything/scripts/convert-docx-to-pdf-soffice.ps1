# 练习一：用 LibreOffice 原生命令把 docx 转成 PDF
# 在 PowerShell 中运行：pwsh .\convert-docx-to-pdf-soffice.ps1
# 一个进程处理全部文件，版式原样保留

param(
  [string]$Soffice = "C:\Program Files\LibreOffice\program\soffice.exe"
)

$root   = Split-Path $PSScriptRoot -Parent
$inDir  = Join-Path $root "sample-docs"
$outDir = Join-Path $root "out-direct"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$files = Get-ChildItem $inDir -Filter *.docx | Sort-Object Name
$sw = [System.Diagnostics.Stopwatch]::StartNew()

# 用 Start-Process -Wait 等它真的跑完：soffice.exe 只是启动器，
# 直接调用会提前返回，测出来的耗时是假的
$argList = @("--headless", "--norestore", "--convert-to", "pdf", "--outdir", $outDir) + ($files | ForEach-Object FullName)
Start-Process -FilePath $Soffice -ArgumentList $argList -Wait -NoNewWindow

$sw.Stop()
$files | ForEach-Object {
  $pdf = Join-Path $outDir ([System.IO.Path]::GetFileNameWithoutExtension($_.Name) + ".pdf")
  if (Test-Path $pdf) {
    $kb = [math]::Round((Get-Item $pdf).Length / 1KB, 1)
    "{0,-10} {1,6} KB" -f (Split-Path $pdf -Leaf), $kb
  } else {
    "{0,-10} 缺失" -f (Split-Path $pdf -Leaf)
  }
}
"共 {0} 份，用时 {1:N1} 秒" -f $files.Count, $sw.Elapsed.TotalSeconds
