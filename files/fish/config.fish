test -x "$HOME/.local/bin/oku"; and "$HOME/.local/bin/oku" hook fish | source

# The guard is exported, so this runs once per login tree.
if not set -q __session_vars_set
    set -gx __session_vars_set 1
    set -q XDG_CONFIG_HOME; or set -gx XDG_CONFIG_HOME $HOME/.config
    set -q XDG_DATA_HOME; or set -gx XDG_DATA_HOME $HOME/.local/share
    set -q XDG_CACHE_HOME; or set -gx XDG_CACHE_HOME $HOME/.cache
    set -q XDG_STATE_HOME; or set -gx XDG_STATE_HOME $HOME/.local/state
    set -gx XDG_BIN_HOME $HOME/.local/bin
    set -gx SHELL $XDG_DATA_HOME/oku/profiles/global/current/bin/fish
    set -gx LANG en_US.UTF-8
    set -gx LC_ALL en_US.UTF-8
    set -gx TERM xterm-256color
    set -gx RIPGREP_CONFIG_PATH $XDG_CONFIG_HOME/ripgrep/ripgreprc
end

# An empty FZF_CTRL_R_COMMAND turns the history widget off, atuin owns ctrl-r.
set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --exclude .git'
set -gx FZF_DEFAULT_OPTS "--style full --layout reverse $theme_fzf_colors"
set -gx FZF_CTRL_R_COMMAND ''

# fish does not autoload a function for an event.
source $__fish_config_dir/functions/__autols_hook.fish

__load-em
__autols_hook

status is-interactive; and begin
    alias c clear
    type -q bat; and alias cat bat
    alias gg lazygit

    if type -q eza
        alias eza 'eza --icons auto --git'
        alias la 'eza -a'
        alias ll 'eza -l'
        alias lla 'eza -la'
        alias ls eza
        alias lt 'eza --tree'
    end
    set -q REX_BLOCK; and alias s rex-sesh
    alias vim fude
    alias x exit

    if type -q ghostty
        set -gx TERMINAL ghostty
        alias ssh 'ghostty +ssh --'
    end

    set fish_greeting # Disable greeting

    # atuin keeps the history.
    set -x fish_history ""

    if test -n "$GHOSTTY_RESOURCES_DIR"
        source "$GHOSTTY_RESOURCES_DIR/shell-integration/fish/vendor_conf.d/ghostty-shell-integration.fish"
    end

    command -q fzf; and fzf --fish | source
    command -q zoxide; and zoxide init fish | source

    if test "$TERM" != dumb; and command -q starship
        starship init fish | source
        enable_transience
    end

    command -q atuin; and atuin init fish --disable-up-arrow | source
end
