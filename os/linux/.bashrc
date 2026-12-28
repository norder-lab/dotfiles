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

# 5. Nord Theme 準拠の軽量カスタムプロンプト
_build_prompt() {
    local exit_code=$?

    # Nord パレット (TrueColor)
    local c_reset='\[\e[0m\]'
    local c_bold='\[\e[1m\]'
    local c_user='\[\e[38;2;129;161;193m\]'   # Nord9: Glacier Blue
    local c_path='\[\e[38;2;136;192;208m\]'   # Nord8: Ice Cyan
    local c_sub='\[\e[38;2;216;222;233m\]'    # Nord4: Snow Storm
    local c_git='\[\e[38;2;143;188;187m\]'    # Nord7: Frost Teal
    local c_ok='\[\e[38;2;163;190;140m\]'     # Nord14: Aurora Green
    local c_err='\[\e[38;2;191;97;106m\]'     # Nord11: Aurora Red

    # 親ディレクトリを辿って .git を検知（gitコマンド不使用）
    local dir="$PWD" proj_root="" git_dir=""
    while [[ -n "$dir" ]]; do
        if [[ -e "$dir/.git" ]]; then
            proj_root="$dir"
            if [[ -f "$dir/.git" ]]; then
                local gitfile
                read -r gitfile < "$dir/.git"
                git_dir="${gitfile#gitdir: }"
                [[ "$git_dir" != /* ]] && git_dir="$dir/$git_dir"
            else
                git_dir="$dir/.git"
            fi
            break
        fi
        dir="${dir%/*}"
    done

    # パス表示の組み立て（プロジェクト内ならルート基準、外なら通常パス）
    local path_str=""
    if [[ -n "$proj_root" ]]; then
        local proj_name="${proj_root##*/}"
        if [[ "$PWD" == "$proj_root" ]]; then
            path_str="${c_bold}${c_path}${proj_name}${c_reset}"
        else
            path_str="${c_bold}${c_path}${proj_name}${c_reset}${c_sub}/${PWD#"$proj_root"/}${c_reset}"
        fi
    else
        local clean_pwd="$PWD"
        if [[ "$PWD" == "$HOME" ]]; then
            clean_pwd="~"
        elif [[ "$PWD" == "$HOME"/* ]]; then
            clean_pwd="~${PWD#"$HOME"}"
        fi
        path_str="${c_path}${clean_pwd}${c_reset}"
    fi

    # Gitブランチ名の取得（ハッシュは出さない）
    local git_str=""
    if [[ -n "$git_dir" && -r "$git_dir/HEAD" ]]; then
        local head
        read -r head < "$git_dir/HEAD"
        if [[ "$head" == ref:* ]]; then
            git_str=" ${c_git}(${head#ref: refs/heads/})${c_reset}"
        fi
    fi

    # 終了コードに応じた入力記号の色
    local prompt_char="${c_ok}\$${c_reset}"
    [[ $exit_code -ne 0 ]] && prompt_char="${c_err}\$${c_reset}"

    # 2行構成のPS1をセット（PC名は除外）
    PS1="\n${c_user}\u${c_reset} ${path_str}${git_str}\n${prompt_char} "
}

PROMPT_COMMAND="_build_prompt"
