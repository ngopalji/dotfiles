#!/usr/bin/env bash
# Set up a Mac from this repo. Safe to re-run.
# Fresh Mac: install Homebrew (https://brew.sh), clone to ~/dotfiles, run this.
set -euo pipefail
cd "$(dirname "$0")"

brew bundle --file=Brewfile

# Cloned directly because the Oh My Zsh installer writes its own ~/.zshrc
[[ -d ~/.oh-my-zsh ]] || git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
p10k=~/.oh-my-zsh/custom/themes/powerlevel10k
[[ -d $p10k ]] || git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k"
[[ -d ~/.tmux/plugins/tpm ]] || git clone --depth=1 https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

# herdr writes sockets/logs/sessions next to config.toml, so ~/.config/herdr must
# stay a real directory. Creating it first stops stow from folding it into a link.
# Same for ~/.claude (sessions, history), ~/.local/bin (other tools install there)
# and ~/.config/rex (Rex keeps its own backups of init.lua there).
mkdir -p ~/.config/herdr ~/.config/rex ~/.claude ~/.local/bin
# The Herdr app keeps state and generated files in every folder of its home, down to each mod
(cd herdr-app && find .config -type d -exec mkdir -p "$HOME/{}" \;)

packages=(*/)
stow -v "${packages[@]%/}"

# Karabiner only notices a newly symlinked config dir after a restart. The service label
# carries a suffix that changes between releases (-rev2, -v3), so look it up.
karabiner=$(launchctl list | grep -oE 'org\.pqrs\.service\.agent\.Karabiner-Console-User-Server[^[:space:]]*' | head -1 || true)
[[ -z $karabiner ]] || launchctl kickstart -k "gui/$(id -u)/$karabiner"

herdr integration install claude
herdr integration install codex
herdr plugin list | grep -q herdr-auto-title || herdr plugin install kryptamine/herdr-auto-title --yes
