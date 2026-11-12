<#
  .\build.ps1          build một lần -> build\main.pdf
  .\build.ps1 -Watch   build lại mỗi khi lưu file (Ctrl+C để dừng)
  .\build.ps1 -Clean   xoá file tạm trong build\
#>
param([switch]$Watch, [switch]$Clean)
$ErrorActionPreference = 'Continue'   # latexmk ghi ra stderr; 'Stop' biến nó thành exception khi output bị chuyển hướng
Set-Location $PSScriptRoot
if (-not (Get-Command latexmk -ErrorAction SilentlyContinue)) {
  throw 'Không thấy latexmk. Cài MiKTeX (winget install MiKTeX.MiKTeX) và Strawberry Perl, rồi mở lại terminal.'
}
if ($Clean) { latexmk -C; exit $LASTEXITCODE }
if ($Watch) { latexmk -pvc; exit $LASTEXITCODE }
latexmk -silent
$code = $LASTEXITCODE
$log = Join-Path $PSScriptRoot 'build\main.log'
if (Test-Path $log) {
  # Lỗi dạng file:dòng:lỗi và cảnh báo đáng sửa (tham chiếu/trích dẫn thiếu, thiếu glyph)
  Select-String -Path $log -Pattern '^\S+\.tex:\d+:|^! |undefined|Missing character|There were' |
    Select-Object -First 20 | ForEach-Object { Write-Host $_.Line -ForegroundColor Yellow }
}
if ($code -ne 0) { Write-Host "Build lỗi (exit $code), xem build\main.log" -ForegroundColor Red; exit $code }
Write-Host "OK: $PSScriptRoot\build\main.pdf" -ForegroundColor Green
