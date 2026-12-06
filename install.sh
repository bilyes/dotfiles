#!/usr/bin/env bash
# Symlinks configs and scripts into place and installs shell, tmux and Neovim plugins.
# Safe to re-run: correct links are skipped, anything else in the way is backed up.
set -Eeuo pipefail
trap 'echo "install.sh: line $LINENO failed: $BASH_COMMAND" >&2' ERR

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Configs and scripts go where the XDG Base Directory spec puts them, so nothing but these links
# depends on where this repo is.
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
# Oh My Zsh's custom folder: $ZSH_CUSTOM if exported, else the one inside $ZSH (which the
# standard .zshrc exports), else the default install location.
ZSH_CUSTOM="${ZSH_CUSTOM:-${ZSH:-$HOME/.oh-my-zsh}/custom}"

die() {
    echo "install.sh: $*" >&2
    exit 1
}

# Moves $1 to $1.bak.<timestamp>.
backup() {
    local bak
    bak="$1.bak.$(date +%Y%m%d%H%M%S)"
    mv "$1" "$bak"
    echo "backed up $1 to $bak"
}

# Points $2 at $1, backing up whatever is in the way.
ensure_link() {
    local src=$1 dst=$2
    if [[ -L $dst && $(readlink "$dst") == "$src" ]]; then
        return 0
    fi
    if [[ -e $dst || -L $dst ]]; then
        backup "$dst"
    fi
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    echo "linked $dst"
}

ensure_clone() {
    local repo=$1 dst=$2
    if [[ ! -d $dst ]]; then
        git clone --depth=1 "$repo" "$dst"
    fi
}

# Detect Omarchy (Linux desktop environment). Its own config owns ~/.config/hypr,
# so the dotfiles hypr directory is not linked wholesale there; only the
# overrides in hypr/omarchy/ are linked into it.
omarchy=false
if [[ "$(uname -s)" == "Linux" && -d /usr/share/omarchy ]]; then
    omarchy=true
fi

# Preflight
for cmd in git zsh nvim tmux fzf fd; do
    command -v "$cmd" > /dev/null || die "missing dependency: $cmd"
done
if [[ "$(uname -s)" == "Linux" ]]; then
    command -v yay > /dev/null || die "missing dependency: yay"
fi
[[ -d $ZSH_CUSTOM ]] || die "oh-my-zsh not found at $ZSH_CUSTOM; install it, or run ZSH_CUSTOM=/path/to/its/custom $0"
case "$(uname -s)" in
    Darwin) os_configs=(aerospace) ;;
    Linux)
        if $omarchy; then
            os_configs=(uwsm)
        else
            os_configs=(hypr noctalia uwsm)
        fi
        ;;
    *) die "unsupported OS: $(uname -s)" ;;
esac

# Configs
for dir in git nvim tmux kitty opencode zsh "${os_configs[@]}"; do
    ensure_link "$DOTFILES/$dir" "$CONFIG_HOME/$dir"
done
# On Omarchy, ~/.config/hypr is owned by Omarchy itself; link only the
# personal overrides stored in dotfiles/hypr/omarchy/ so new files added there
# are picked up automatically on the next run.
if $omarchy && [[ -d "$DOTFILES/hypr/omarchy" ]]; then
    mkdir -p "$CONFIG_HOME/hypr"
    for src in "$DOTFILES/hypr/omarchy"/*; do
        [[ -f "$src" ]] || continue
        ensure_link "$src" "$CONFIG_HOME/hypr/${src##*/}"
    done
fi

# On Omarchy, install hooks into ~/.config/omarchy/hooks/ and generate
# derived theme files so they exist before the next theme switch.
if $omarchy && [[ -d "$DOTFILES/omarchy/hooks" ]]; then
    for src in "$DOTFILES"/omarchy/hooks/*.d/*; do
        [[ -f "$src" ]] || continue
        rel="${src#"$DOTFILES/omarchy/hooks/"}"
        ensure_link "$src" "$CONFIG_HOME/omarchy/hooks/$rel"
    done
    for hook in "$DOTFILES"/omarchy/hooks/theme-set.d/*; do
        [[ -x "$hook" ]] || continue
        "$CONFIG_HOME/omarchy/hooks/theme-set.d/${hook##*/}" || true
    done
fi

# Install the Bibata cursor theme uwsm/env references (Bibata-Modern-Classic).
if [[ "$(uname -s)" == "Linux" ]]; then
    yay -S --needed --noconfirm bibata-cursor-theme-bin || die "failed to install bibata-cursor-theme-bin"
fi

# Scripts go in ~/.local/bin, the spec's place for user executables. Other tools install there
# too, so only a missing file or a link into this repo gets replaced; anything else is skipped.
for script in "$DOTFILES"/scripts/*; do
    dst="$HOME/.local/bin/${script##*/}"
    if [[ -L $dst && $(readlink "$dst") == "$DOTFILES"/* ]] || [[ ! -e $dst && ! -L $dst ]]; then
        ensure_link "$script" "$dst"
    else
        echo "install.sh: skipped $dst, which isn't a link into this repo" >&2
    fi
done
# Without ~/.gitconfig, `git config --global` writes into $CONFIG_HOME/git/config, which is
# this repo's git/config. An empty ~/.gitconfig takes machine-specific settings instead.
if [[ ! -e $HOME/.gitconfig && ! -L $HOME/.gitconfig ]]; then
    touch "$HOME/.gitconfig"
    echo "created $HOME/.gitconfig"
fi

# Zsh plugin and theme
ensure_clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
ensure_clone https://github.com/romkatv/powerlevel10k "$ZSH_CUSTOM/themes/powerlevel10k"
# ~/.zshrc stays a machine-specific file that loads zsh/zshrc rather than a link to it:
# installers and tools such as tec append their setup to ~/.zshrc, which would land in the repo.
if ! grep -qsF zsh/zshrc "$HOME/.zshrc"; then
    note=
    if [[ -e $HOME/.zshrc || -L $HOME/.zshrc ]]; then
        backup "$HOME/.zshrc"
        note="; move any machine-specific lines from the backup into it"
    fi
    {
        echo "# Shared config from the dotfiles repo; machine-specific lines go below it."
        [[ ${ZSH:-$HOME/.oh-my-zsh} == "$HOME/.oh-my-zsh" ]] || echo "export ZSH=\"$ZSH\""
        [[ $ZSH_CUSTOM == "${ZSH:-$HOME/.oh-my-zsh}/custom" ]] || echo "ZSH_CUSTOM=\"$ZSH_CUSTOM\""
        echo 'source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/zshrc"'
    } > "$HOME/.zshrc"
    echo "wrote $HOME/.zshrc$note"
fi

# tmux plugins (no-op unless the active tmux config initializes TPM)
if grep -qs 'plugins/tpm/tpm' "$CONFIG_HOME/tmux/tmux.conf" 2>/dev/null; then
    ensure_clone https://github.com/tmux-plugins/tpm "$CONFIG_HOME/tmux/plugins/tpm"
    # Source into any running (possibly stale) server so TPM's env var is set.
    tmux source-file "$CONFIG_HOME/tmux/tmux.conf" >/dev/null 2>&1 || tmux start-server >/dev/null 2>&1 || true
    "$CONFIG_HOME/tmux/plugins/tpm/bin/install_plugins"
fi
# Neovim installs missing plugins at their lazy-lock.json versions while starting up;
# exit non-zero if a plugin is still missing (failed clone) or its install errored.
nvim --headless "+lua
    for _, p in pairs(require('lazy.core.config').plugins) do
        if not p._.installed or require('lazy.core.plugin').has_errors(p) then
            io.stderr:write('\n' .. p.name .. ' failed to install\n')
            vim.cmd.cquit()
        end
    end" +qa || die "Neovim plugins failed to install; fix the error above and re-run install.sh"

echo "Done."
