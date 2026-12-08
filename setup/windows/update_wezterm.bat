@echo off

tasklist /FI "IMAGENAME eq wezterm-gui.exe" | find /I "wezterm-gui.exe" > NUL
if not ERRORLEVEL 1 (
  echo Close WezTerm before updating.
  goto end
)

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference = 'Stop';" ^
  "$ProgressPreference = 'SilentlyContinue';" ^
  "$url = 'https://github.com/wezterm/wezterm/releases/download/nightly/WezTerm-nightly-setup.exe';" ^
  "$exe = Join-Path $env:TEMP 'WezTerm-nightly-setup.exe';" ^
  "Write-Host ('Downloading ' + $url);" ^
  "Invoke-WebRequest -Uri $url -OutFile $exe;" ^
  "Invoke-WebRequest -Uri ($url + '.sha256') -OutFile ($exe + '.sha256');" ^
  "$expected = ((Get-Content ($exe + '.sha256') -Raw).Trim() -split '\s+')[0];" ^
  "$actual = (Get-FileHash $exe -Algorithm SHA256).Hash;" ^
  "if ($actual -ne $expected) { throw ('Hash mismatch: expected ' + $expected + ', actual ' + $actual) };" ^
  "Write-Host 'Hash OK. Running installer...';" ^
  "Start-Process -FilePath $exe -ArgumentList '/SILENT' -Wait;" ^
  "Remove-Item $exe, ($exe + '.sha256');" ^
  "& 'C:\Program Files\WezTerm\wezterm.exe' --version"

:end
pause
