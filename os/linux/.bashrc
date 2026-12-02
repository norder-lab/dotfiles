# 非対話シェルなら何もしない
[[ $- != *i* ]] && return

# 1. miseの有効化（PATHを通すため必ず一番最初に書く）
eval "$(~/.local/bin/mise activate bash)"

# 2. デフォルトエディタをNeovimに固定
export EDITOR="nvim"
export VISUAL="nvim"

# 3. fzfの設定（fd連携 ＋ Ctrl+R / Ctrl+T の有効化）
if command -v fzf >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND="fd --type f --strip-cwd-prefix --hidden --follow --exclude .git"
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    eval "$(fzf --bash)"
fi

# 4. yazi起動ラッパー（終了時に選んでいたフォルダへcdする）
function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}
