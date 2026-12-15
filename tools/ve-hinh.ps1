<#
  Build thử một hình TikZ nằm trong figures\tikz\<ten>.tex (chỉ chứa tikzpicture, không có figure/caption).
  Dùng:  .\tools\ve-hinh.ps1 <ten>          -> build-fig\<ten>\<ten>.pdf và <ten>-1.png (120 dpi)
  In ra: lỗi biên dịch, Overfull/Underfull (hình rộng quá \linewidth = 15,5 cm sẽ báo Overfull \hbox),
         kích thước hình (pt) đo bằng \settowidth/\settoheight, và đường dẫn PNG để xem.
  Mỗi hình một thư mục riêng nên nhiều agent chạy song song không đụng nhau.
#>
param([Parameter(Mandatory)][string]$Ten)
$ErrorActionPreference = 'Continue'
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
$src = Join-Path $root "figures\tikz\$Ten.tex"
if (-not (Test-Path $src)) { Write-Host "Khong thay $src" -ForegroundColor Red; exit 2 }
$out = Join-Path $root "build-fig\$Ten"
New-Item -ItemType Directory -Force $out | Out-Null
$wrapper = Join-Path $out "$Ten.tex"
$body = @"
\documentclass[fontsize=13pt, oneside, DIV=12]{scrreprt}
\usepackage{reportstyle}
\usepackage{tabularx}
\pagestyle{empty}
\newsavebox{\hinhbox}
\begin{document}
\sbox{\hinhbox}{\input{figures/tikz/$Ten}}
\typeout{KICH-THUOC: rong=\the\wd\hinhbox{} cao=\the\ht\hinhbox{} linewidth=\the\linewidth}
\noindent\usebox{\hinhbox}\par
\end{document}
"@
[IO.File]::WriteAllText($wrapper, $body, (New-Object Text.UTF8Encoding $false))
$env:TEXINPUTS = ".\style\;" + $env:TEXINPUTS
& xelatex -interaction=nonstopmode -halt-on-error -output-directory="$out" "$wrapper" *> $null
$code = $LASTEXITCODE
$log = Join-Path $out "$Ten.log"
if (Test-Path $log) {
  Select-String -Path $log -Pattern '^! |^l\.\d+|Overfull|Underfull|KICH-THUOC|Missing character|Package .* Error' |
    Select-Object -First 25 | ForEach-Object { Write-Host $_.Line }
}
if ($code -ne 0) { Write-Host "BUILD LOI (exit $code), xem $log" -ForegroundColor Red; exit $code }
$pdf = Join-Path $out "$Ten.pdf"
& pdftoppm -png -r 120 -f 1 -l 1 $pdf (Join-Path $out $Ten) *> $null
$png = Get-ChildItem $out -Filter "$Ten-*.png" | Select-Object -First 1
Write-Host "PNG: $($png.FullName)" -ForegroundColor Green
Write-Host "PDF: $pdf"
