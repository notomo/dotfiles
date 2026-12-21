# on wsl
set -exu

host_home=$(wslpath "$(/mnt/c/Windows/System32/cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')")

cd ~/app
rm -f nvim-win64.zip
wget https://github.com/neovim/neovim/releases/download/nightly/nvim-win64.zip
unzip -o nvim-win64.zip
rm -rf ${host_home}/app/nvim-win64
cp -Rf nvim-win64 ${host_home}/app/
