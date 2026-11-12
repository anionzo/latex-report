<#
  setup-machine.ps1 - chuẩn bị máy Windows để build LaTeX (chạy một lần mỗi máy, không cần admin trừ bước Perl).
    1. Cài MiKTeX (scope user) + Strawberry Perl qua winget nếu chưa có
    2. Bật MiKTeX tự tải package thiếu (không bật hộp thoại, để agent build không bị treo)
    3. Đăng ký mẫu ngắt dòng tiếng Việt (MiKTeX có file hyph-vi.tex nhưng không khai báo ngôn ngữ)
    4. Cài sẵn package hay dùng, dựng lại format xelatex
  Mở terminal MỚI sau khi chạy xong để có PATH.
#>
$ErrorActionPreference = 'Continue'   # lệnh native ghi stderr; kiểm tra bằng $LASTEXITCODE

function Refresh-Path { $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User') }
Refresh-Path

if (-not (Get-Command initexmf -ErrorAction SilentlyContinue)) {
  winget install --id MiKTeX.MiKTeX -e --scope user --silent --accept-package-agreements --accept-source-agreements
}
if (-not (Get-Command perl -ErrorAction SilentlyContinue)) {
  winget install --id StrawberryPerl.StrawberryPerl -e --silent --accept-package-agreements --accept-source-agreements
}
Refresh-Path
if (-not (Get-Command initexmf -ErrorAction SilentlyContinue)) { Write-Host 'Chưa thấy MiKTeX trong PATH, mở terminal mới rồi chạy lại.' -ForegroundColor Red; exit 1 }

initexmf --set-config-value '[MPM]AutoInstall=1' 2>&1 | Out-Null
miktex packages update-package-database 2>&1 | Out-Null
miktex packages check-update 2>&1 | Out-Null

$pkgs = 'latexmk', 'biber', 'biblatex', 'biblatex-ieee', 'csquotes', 'koma-script', 'babel-vietnamese', 'hyph-utf8', 'unicode-math', 'fontspec',
  'stix2-otf', 'sourceserif', 'sourcesans', 'sourcecodepro', 'inter', 'firamath', 'firamath-otf', 'fontawesome5',
  'beamer', 'pgf', 'pgfplots', 'tcolorbox', 'tikzfill', 'pdfcol', 'listings', 'booktabs', 'caption', 'enumitem',
  'paracol', 'needspace', 'microtype', 'xcolor', 'hyperref', 'bookmark', 'zref', 'etoolbox', 'siunitx', 'multirow',
  'minted', 'fvextra', 'emptypage'
foreach ($p in $pkgs) {
  miktex packages install $p 2>&1 | Out-Null
}

# minted gọi latexminted qua shell-escape hạn chế: thêm vào danh sách lệnh được phép (không bật shell-escape toàn phần)
$allowed = (initexmf --show-config-value '[Core]AllowedShellCommands[]' 2>$null | Out-String).Trim()
if ($allowed -notmatch '(^|;)latexminted(;|$)') {
  initexmf --set-config-value "[Core]AllowedShellCommands[]=$allowed;latexminted" 2>&1 | Out-Null
}

$userConfig = (initexmf --report 2>$null | Select-String '^UserConfig:').Line -replace '^UserConfig:\s*', ''
$cfgDir = Join-Path $userConfig 'miktex\config'
New-Item -ItemType Directory -Force $cfgDir | Out-Null
$ini = Join-Path $cfgDir 'languages.ini'
if (-not (Test-Path $ini) -or -not (Select-String -Path $ini -Pattern '^\[vietnamese\]' -Quiet)) {
  Add-Content $ini "[vietnamese]`r`nloader=hyph-vi.tex`r`nlefthyphenmin=1`r`nrighthyphenmin=1`r`n" -Encoding ascii
}
initexmf --update-fndb 2>&1 | Out-Null
initexmf --mklangs 2>&1 | Out-Null
initexmf --dump=xelatex 2>&1 | Out-Null

$ok = (miktex languages list 2>&1 | Select-String '^vietnamese') -and (Get-Command latexmk -ErrorAction SilentlyContinue) -and (Get-Command perl -ErrorAction SilentlyContinue)
if ($ok) { Write-Host 'OK: MiKTeX + Perl + ngắt dòng tiếng Việt sẵn sàng. Build: .\build.ps1' -ForegroundColor Green }
else { Write-Host 'Còn thiếu (xem lại output). Mở terminal mới rồi chạy lại.' -ForegroundColor Red; exit 1 }
