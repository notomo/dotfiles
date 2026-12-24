# syntax=docker/dockerfile:1

FROM ubuntu:26.04

ARG USERNAME=notomo
ARG PASS=notomo
RUN <<EOF
  sed -i -e "s/http:\/\/archive\.ubuntu\.com/http:\/\/jp\.archive\.ubuntu\.com/g" /etc/apt/sources.list
  apt update
  apt upgrade
  apt install -y sudo
  groupadd -g 1001 $USERNAME
  useradd --create-home --shell /bin/bash -u 1001 -g 1001 -G sudo $USERNAME
  echo $USERNAME:$PASS | chpasswd
  echo "[user]\ndefault=$USERNAME" > /etc/wsl.conf
  DEBIAN_FRONTEND=noninteractive apt install tzdata
  apt install -y locales
  locale-gen en_US.UTF-8
  apt install -y unminimize
  yes | unminimize
  apt install -y man
  apt install -y xvfb libxrandr2
  apt install -y git ca-certificates build-essential
  apt install -y zsh
  apt install -y curl
  apt install -y zip
  apt install -y wget
  apt install -y lsof
  apt install -y nkf
  apt install -y tree
  apt install -y tmpreaper
  apt install -y unzip
  apt install -y bubblewrap socat
  apt install -y sox libsox-fmt-pulse
  apt install -y z3
  wget -q -O /tmp/google-chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
  apt install -y /tmp/google-chrome.deb
  rm /tmp/google-chrome.deb
  chsh -s $(which zsh) $USERNAME
EOF

USER $USERNAME
WORKDIR /home/$USERNAME/
ENV USER=$USERNAME \
    TZ=Asia/Tokyo \
    LANG=en_US.UTF-8 \
    LANGUAGE=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    DOTFILES="/home/$USERNAME/dotfiles" \
    PATH="/home/$USERNAME/.local/bin:$PATH"

COPY --chown=$USERNAME:$USERNAME thetto.nvim /home/$USERNAME/.local/share/nvim/thetto.nvim
COPY --chown=$USERNAME:$USERNAME .mytodo /home/$USERNAME/.local/.mytodo
COPY --chown=$USERNAME:$USERNAME mise/config.toml /home/$USERNAME/.config/mise/config.toml
COPY --chown=$USERNAME:$USERNAME gh /home/$USERNAME/.config/gh
COPY --chown=$USERNAME:$USERNAME .bash_profile /home/$USERNAME/.local/.bash_profile
COPY --chown=$USERNAME:$USERNAME .bashrc /home/$USERNAME/.local/.bashrc
COPY --chown=$USERNAME:$USERNAME workspace.sh /_setup/workspace.sh
COPY --chown=$USERNAME:$USERNAME shell /_setup/shell
COPY --chown=$USERNAME:$USERNAME git /_setup/git

RUN <<EOF
  curl https://mise.run | sh

  bash /_setup/workspace.sh

  rm ~/.bashrc
  bash /_setup/shell/setup.sh

  bash /_setup/git/setup.sh
  git config --global core.sshCommand "ssh.exe"
  git config --global user.name "${USERNAME}"

  curl -fsSL https://claude.ai/install.sh | bash
  # PATH set in advance makes the installer skip appending it to ~/.zshrc
  curl -fsSL https://cli.moonbitlang.com/install/unix.sh | PATH="$HOME/.moon/bin:$PATH" bash
EOF

RUN <<EOF
  eval "$(cat /home/$USERNAME/.local/.bash_profile)"
  # nightly assets are re-uploaded under the same version, and mise lock keeps existing checksums,
  # so drop the neovim entries and lock them again
  perl -0pi -e 's/\[\[tools\."github:neovim\/neovim"\]\].*?(?=\n\[\[tools\.(?!"github:neovim)|\z)//s' "$(readlink -f ~/.config/mise/mise.lock)"
  GITHUB_TOKEN=$(echo $GITHUB_TOKEN) mise lock --global github:neovim/neovim
  GITHUB_TOKEN=$(echo $GITHUB_TOKEN) mise install \
    node \
    go \
    github:universal-ctags/ctags-nightly-build \
    github:neovim/neovim \
    gh \
    github:dalance/procs \
    npm:@aikidosec/safe-chain \
    npm:fixjson \
    aqua:tree-sitter/tree-sitter \
    aqua:LuaLS/lua-language-server \
    npm:typescript-language-server \
    npm:@vtsls/language-server \
    npm:@tailwindcss/language-server \
    github:JohnnyMorganz/StyLua \
    aqua:sharkdp/fd \
    aqua:jqlang/jq \
    aqua:BurntSushi/ripgrep \
    go:golang.org/x/tools/cmd/goimports \
    go:golang.org/x/tools/gopls \
  ;
EOF
