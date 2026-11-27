# Powerlevel10k instant prompt. Keep near the top; anything that prints or
# prompts for input has to go above this block.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(git)
source "$ZSH/oh-my-zsh.sh"

# Prompt config: run `p10k configure` or edit ~/.p10k.zsh
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# Tools
command -v pyenv >/dev/null && eval "$(pyenv init -)"
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"  # z <dir>; also feeds the sesh picker

# Aliases
alias lz="lazygit"
alias venv="source venv/bin/activate"
alias ghostty-theme="~/.config/ghostty/set-theme.sh"
# Restart Karabiner when keys drop or stick (e.g. after sleep it stops grabbing a keyboard).
# Its service labels carry a suffix that changes between releases (-rev2, -v3), so look them up.
# If keys die right after a Karabiner update, this won't help: approve its new daemon in
# System Settings → General → Login Items & Extensions.
fix-keys() {
  local s
  for s in $(launchctl list | grep -oE 'org\.pqrs\.service\.agent\.Karabiner-(Core-Service|Console-User-Server)[^[:space:]]*'); do
    launchctl kickstart -k "gui/$(id -u)/$s"
  done
}

# API keys and tokens (untracked, never in this repo)
[[ -f ~/.zshrc.secrets ]] && source ~/.zshrc.secrets

# gcloud runs on a uv-managed Python (fast IAP tunnels, no 3.9 crashes)
export CLOUDSDK_PYTHON=$HOME/.gcloud-venv/bin/python
