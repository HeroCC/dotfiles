# Setup terminal, and turn on colors
export CLICOLOR=1
setopt promptsubst
setopt interactivecomments

zstyle ':completion:*:descriptions' format '[%d]'
(( $+commands[eza] )) && zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'

if [[ -n "$TMUX" && -z "$ITERM_SHELL_INTEGRATION_INSTALLED" ]]; then
  export FZF_TMUX=1
  export FZF_TMUX_OPTS='-p80%,60%'
  zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup # TODO use fzf-tmux so tab and fzf's behavior is the same
  zstyle ':fzf-tab:*' popup-min-size 50 8
fi

export FZF_DEFAULT_OPTS="--color header:italic --ansi"
if (( $+commands[pbcopy] )); then
  export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS --bind 'ctrl-y:execute(printf %s {} | pbcopy)' --header 'Press CTRL-Y to copy command into clipboard'"
elif (( $+commands[wl-copy] )); then
  export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS --bind 'ctrl-y:execute(printf %s {} | wl-copy)' --header 'Press CTRL-Y to copy command into clipboard'"
elif (( $+commands[xclip] )); then
  export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS --bind 'ctrl-y:execute(printf %s {} | xclip -selection clipboard)' --header 'Press CTRL-Y to copy command into clipboard'"
fi

if (( $+commands[nvim] )); then
  export EDITOR='nvim'
else
  export EDITOR='vim'
fi

export PAGER='less'
export LESS='--ignore-case --raw-control-chars'

export PATH="$HOME/bin:$HOME/.dotfiles/bin:$HOME/.local/bin:$PATH"

[[ -f ~/.config/tabtab/__tabtab.zsh ]] && source ~/.config/tabtab/__tabtab.zsh || true

(( $+commands[bazel] )) && compdef _bazel bzl

if (( $+commands[brew] )) && (( $+commands[rustup] )); then
  local rustup_brew_prefix="$(brew --prefix rustup)"
  export PATH="${rustup_brew_prefix}/bin:$PATH" # add rustup tools to path
  fpath+=("${rustup_brew_prefix}/share/zsh/site-functions") # add rustup shell completions
fi
