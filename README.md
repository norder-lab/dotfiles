# README  

初回更新日: 2026/08/09(日)  
最終更新日: 2026/12/03(木)  
作成者: norder  


## 1. 概要  

本資料は, `norder-lab/dotfiles` を用いて開発環境を再現するための手順書および設定リファレンスです.  
OS 本体のパッケージマネージャへの依存を最小限に抑え, ツール群を `mise` に集約することで, 複数環境で同一の開発体験を再構築できるようにすることを目的とします.  

### 1.1. 目的  

- Debian 系 Linux (WSL およびデスクトップ環境) と Windows ネイティブ環境の設定を単一リポジトリで一元管理する.  
- シンボリックリンクを使わず実体コピー方式を採用し, 展開後の環境をリポジトリから疎結合に保つ.  
- `install.sh` および `install.ps1` による自動展開を導入し, 手動セットアップの手間と手順ミスを削減する.  

### 1.2. 全体構成  

本環境では, ターミナルエミュレータ上でシェル・ファイラ・エディタを連携させて使用します.  

```mermaid  
flowchart LR  
    W[WezTerm] --> S[Shell: bash / PowerShell]  
    S -->|y| Y[Yazi]  
    S -->|nvim| N[Neovim]  
    Y -->|ファイル選択| N  
    N -->|:q / :qa| Y  
    Y -->|q| S  
```  

- **WezTerm:** ターミナルエミュレータ  
- **Yazi:** ターミナルファイルマネージャ  
- **Neovim:** メインテキストエディタ  
- **mise:** 言語ランタイムおよび CLI ツール群の一括管理  


## 2. 前提条件・対象環境  

### 2.1. 対象環境  

| 環境                  | 対象 OS / シェル                       | セットアップ入口 |  
|:---------------------:|:---------------------------------------|:----------------:|  
| Linux (WSL / Desktop) | Debian 系 Linux / `bash`               | `install.sh`     |  
| Windows ネイティブ    | Windows 11 / `PowerShell` (一部 `cmd`) | `install.ps1`    |  

### 2.2. 導入ツール・言語  

ツール群は管理元を最小限に分離して導入し, 各環境の再現性を高めます.  

#### 2.2.1. `apt` (Linux 最小基盤)  

OS の初期セットアップおよび `mise` の取得・ビルドに必要な最小限のパッケージを導入します.  

| ツール            | 用途・説明                                                                                                       |  
|:-----------------:|:-----------------------------------------------------------------------------------------------------------------|  
| `build-essential` | C/C++ コンパイラ (`gcc` 等) および `make` を含むビルドツール群です. Treesitter パーサー等のビルドにも使用します. |  
| `curl`            | `mise` インストーラや各種スクリプトの取得に使用する通信ツールです.                                               |  
| `ca-certificates` | HTTPS 通信の証明書検証に必要なルート証明書パッケージです.                                                        |  
| `git`             | リポジトリのクローンおよびソースコードのバージョン管理に使用します.                                              |  
| `file`            | ファイル種別 (MIME タイプ) を判定するコマンドです. `yazi` のプレビュー判定でも利用します.                        |  
| `libncurses-dev`  | `erlang` のソースビルド時に端末制御ライブラリとして必要になる開発用ヘッダです.                                   |  
| `libssl-dev`      | `erlang` のビルドおよび SSL/TLS 通信機能を有効にするために必要な開発用ヘッダです.                                |  

#### 2.2.2. `winget` (Windows 最小基盤)  

Windows 環境における最小基盤ツールを導入します.  

| ツール     | 用途・説明                                                                             |  
|:----------:|:---------------------------------------------------------------------------------------|  
| `Git.Git`  | Windows 版の Git 本体です. 同梱される `file.exe` は `yazi` の MIME 判定にも流用します. |  
| `jdx.mise` | 開発ツールおよび言語ランタイムを一括管理するツールマネージャ本体です.                  |  

#### 2.2.3. `mise` (言語ランタイム)  

各プログラミング言語のコンパイラ・インタプリタ・実行基盤をバージョン固定または最新版で管理します.  

| ツール・言語 | 用途・説明                                                                            |  
|:------------:|:--------------------------------------------------------------------------------------|  
| `rust`       | Rust コンパイラ (`rustc`) およびパッケージマネージャ (`cargo`) 一式です.              |  
| `java`       | Eclipse Temurin ベースの Java 21 (LTS) 開発環境 (JDK) です.                           |  
| `python`     | Python 3.12 のインタプリタおよび標準開発環境です.                                     |  
| `gleam`      | 静的型付け関数型言語 Gleam のコンパイラです. フォーマッタおよび LSP も内蔵しています. |  
| `erlang`     | Gleam の実行基盤 (BEAM 仮想マシン) およびコンパイル環境です.                          |  

#### 2.2.4. `mise` (CLI・エディタ)  

エディタ, ファイラ, 検索ツール, リンター等の開発支援 CLI 群を一括導入します.  

| ツール        | 用途・説明                                                                     |  
|:-------------:|:-------------------------------------------------------------------------------|  
| `neovim`      | メインで使用するターミナルベースのテキストエディタです.                        |  
| `yazi`        | Rust 製の高速なターミナルファイルマネージャです.                               |  
| `delta`       | `git diff` 等の差分をシンタックスハイライト付きで見やすく表示するページャです. |  
| `fd`          | `find` の代替となる高速なファイル検索ツールです.                               |  
| `ripgrep`     | `grep` の代替となる高速な全文検索コマンド (`rg`) です.                         |  
| `fzf`         | ファイルやコマンド履歴をインタラクティブに絞り込めるファジーファインダです.    |  
| `tree-sitter` | Neovim の構文解析・ハイライト用パーサーを生成する CLI ツールです.              |  
| `ruff`        | Rust 製の高速な Python リンター兼フォーマッタです.                             |  
| `github-cli`  | githubを操作するcliです.                                                       |  

#### 2.2.5. 個別導入 (GUI・OS 連携)  

ターミナル本体やフォント, OS のクリップボード・IME と連携する周辺コンポーネントです.  

| ツール                   | 用途・説明                                                                          |  
|:------------------------:|:------------------------------------------------------------------------------------|  
| `WezTerm`                | GPU アクセラレーション対応のクロスプラットフォームなターミナルエミュレータです.     |  
| `Cica` / `Nerd Font`     | 日本語表示および各種アイコン表示に対応したプログラミング用フォントです.             |  
| `sway`                   | i3 互換の Wayland タイル型コンポジタ (ウィンドウマネージャ) です.                   |  
| `swaylock`               | Wayland 環境向けの軽量な画面ロックユーティリティです.                               |  
| `swaybg`                 | Wayland 環境のデスクトップ背景に壁紙を表示するツールです.                           |  
| `waybar`                 | Sway などの Wayland 環境で使えるカスタマイズ可能なステータスバーです.               |  
| `grim`                   | Wayland 環境でスクリーンショットを撮影する CLI ツールです.                          |  
| `slurp`                  | Wayland 環境で画面上の領域を選択し, 座標を取得するツールです (`grim` と併用).       |  
| `wl-clipboard`           | Linux デスクトップ環境 (X11 / Wayland) でクリップボード連携を行うツールです.        |  
| `zenhan`                 | Windows 環境の Neovim でモード切替時に IME を自動制御するユーティリティです (任意). |  

> [!NOTE]  
> Windows 環境における `mise` 経由での一部ツールの導入挙動および `install.ps1` 全体の動作は未検証です. 環境によっては個別導入が必要になる可能性があります.

## 3. ディレクトリ構成  

OS 共通の設定ファイルはすべて小文字のディレクトリ名で `config/` 配下に集約し, OS 固有のシェル設定のみ `os/` 配下へ分離します.  

```text  
dotfiles/  
├── README.md          # 本資料  
├── install.sh         # Debian 系 Linux (WSL・デスクトップ) 用セットアップスクリプト  
├── install.ps1        # Windows 用セットアップスクリプト  
├── os/  
│   ├── linux/  
│   │   └── .bashrc    # bash 設定 (mise 有効化, fzf 連携, yazi ラッパー)  
│   └── windows/  
│       └── y.bat      # Command Prompt 用 yazi ラッパー  
└── config/            # 全 OS 共通設定 (すべて小文字に統一)  
    ├── git/  
    │   ├── config     # Git・delta 設定 (個人情報は ~/.config/git/local へ分離)  
    │   └── local      # Git 個人情報
    ├── mise/  
    │   └── config.toml # ツール・言語バージョン定義  
    ├── nvim/  
    │   ├── init.lua  
    │   ├── lazy-lock.lua  
    │   └── lua/  
    │       ├── autocmd.lua  
    │       ├── keymaps.lua  
    │       ├── options.lua  
    │       └── plugins.lua  
    ├── wezterm/  
    │   ├── wezterm.lua  
    │   └── keybind.lua  
    └── yazi/  
        ├── keymap.toml  
        ├── theme.toml  
        └── yazi.toml  
```  


## 4. セットアップ手順  

### 4.1. Debian 系 Linux (WSL・デスクトップ共通)  

#### 4.1.1. 最小ツールの導入 (未導入の場合)  

`curl` や `git` , `build-essential` などの最小基盤パッケージが未導入の初期環境では, 先に以下を実行します.  

```bash  
sudo apt update && sudo apt install -y curl ca-certificates git file build-essential libncurses-dev libssl-dev
```  

#### 4.1.2. Windows PATH の遮断 (WSL 環境のみ)  

**WSL 環境である場合のみ, 以下を実行してください**  

WSL 環境ではデフォルトで Windows 側の PATH が継承され, `mise` 導入時のチェックサム検証などでホスト側バイナリと競合する場合があります. 環境を疎結合に保つため, あらかじめ自動継承を無効化します.  

```bash  
sudo tee -a /etc/wsl.conf << 'EOF'
[interop]
appendWindowsPath = false
EOF
```  

追記後, Windows 側の PowerShell 等から WSL を再起動して設定を反映します.  

```powershell  
wsl --shutdown
```  

再起動後, `echo $PATH` に `/mnt/c/` 配下のパスが含まれていないことを確認してください.  

#### 4.1.3. 一括セットアップの実行  

以下のワンライナーを実行します.  

```bash  
git clone --depth 1 https://github.com/norder-lab/dotfiles.git /tmp/dotfiles && bash /tmp/dotfiles/install.sh && rm -rf /tmp/dotfiles
```  

このコマンドにより, 以下の処理が順に実行されます.  

1. `config/` 配下の各ディレクトリを `~/.config/` へ実体コピーします (既存ディレクトリがある場合はタイムスタンプ付き `.bak` へ退避).  
2. `os/linux/.bashrc` を `~/.bashrc` へ実体コピーします.  
3. `mise` 本体を `~/.local/bin/mise` へ導入し, `mise install` で `config/mise/config.toml` に定義された全ツールをインストールします.  
4. クローンに使用した一時ディレクトリ `/tmp/dotfiles` を削除します.

#### 4.1.4. シェル設定の反映と確認  

以下を実行して `.bashrc` を読み込み, `mise` と各ツールへパスが通っていることを確認します.  

```bash  
source ~/.bashrc  
mise list  
```  

`config/mise/config.toml` に記載したすべてのツールとバージョンが一覧表示されれば成功です.  

### 4.2. デスクトップ環境ありの Linux 向け追加手順  

GUI を備えた Debian 系 Linux へ直接導入する場合は, CLI 環境に加えて以下の OS 連携コンポーネントを導入します. [未検証]  

- **WezTerm 本体とフォント:**
    公式手順に従い `WezTerm` 本体および表示用フォント (`Cica`, `Nerd Font`) を導入します. 設定ファイルは `~/.config/wezterm/` に配置済みのためそのまま反映されます.  
- **wayland:**
    `sudo apt install sway swaylock swaybg waybar swayidle grim slurp wl-clipboard libpam-systemd` より `Sway` と関連ツールを導入します. 設定ファイルは `~/.config/sway/` に配置済みのためそのまま反映されます.

### 4.3. Windows ネイティブ環境  

#### 4.3.1. 最小ツールの導入 (未導入の場合)  

```powershell
winget install Git.Git
```

#### 4.3.2. 一括セットアップの実行

PowerShell から以下のワンライナーを実行します. [未検証]  

```powershell  
git clone --depth 1 https://github.com/norder-lab/dotfiles.git $env:TEMP\dotfiles; & $env:TEMP\dotfiles\install.ps1; Remove-Item $env:TEMP\dotfiles -Recurse -Force
```  

このスクリプトにより, 以下の処理が実行されます.  

1. ユーザー環境変数 `XDG_CONFIG_HOME` を `%USERPROFILE%\.config` に, `YAZI_CONFIG_HOME` を `%USERPROFILE%\.config\yazi` に設定します.  
2. `config/` 配下を `%USERPROFILE%\.config\` へ実体コピーします (既存があれば `.bak` へ退避).  
3. `os/windows/profile.ps1` を PowerShell プロファイル (`$PROFILE`) へ, `os/windows/y.bat` を `%USERPROFILE%\.local\bin\` へコピーして PATH を通します.  
4. `winget` で `jdx.mise` を導入し, `mise install` でツール群を復元します.  

実行後, ターミナルを再起動し, `mise list` でツールが導入されていることを確認します.  

#### 4.3.3. Windows 固有の追加導入 (必要に応じて)  

- **WezTerm 本体:** `winget install wez.wezterm` で導入します.  
- **Yazi の MIME 判定 (`file.exe`):** Yazi がファイル種別を判定できない場合, ユーザー環境変数 `YAZI_FILE_ONE` に `C:\Program Files\Git\usr\bin\file.exe` を設定します.  
- **zenhan (Neovim の IME 切替):** 必要に応じて [iuchim/zenhan](https://github.com/iuchim/zenhan) を導入し, PATH の通ったディレクトリへ配置します.  

### 4.4. Git ユーザー情報の設定  

第三者とのリポジトリ共有時に個人情報が混入しないよう, `config/git/config` には `[user]` を直書きせず外部ファイルを読み込む構成とします.  

`config/git/config` に以下が含まれていることを前提とします.  

```ini  
[include]
    path = ~/.config/git/local
```  

環境構築後, 各端末で `~/.config/git/local` を作成し, 利用者自身の名義を記述します.  

```ini  
[user]  
    name = <ユーザー名>
    email = <メールアドレス>
```  

作成後, 以下で正しく読み込まれていることを確認します.  

```bash  
git config --list --show-origin | grep user
```  

`~/.config/git/local` 由来の `user.name` と `user.email` が表示されれば完了です.  


## 5. 初回起動と動作確認  

### 5.1. ツール群の導入確認  

新しいターミナルを開き, 主要コマンドのバージョン出力を確認します.  

```bash  
nvim --version
yazi --version
git --version
delta --version
rg --version
fd --version
fzf --version
```  

すべてエラーなくバージョンが表示されれば, PATH とバイナリの配置は正常です.  

### 5.2. Neovim の初回起動と確認  

`nvim` を起動すると, プラグインマネージャ (`lazy.nvim`) によるプラグインの初回導入が自動で走ります. 完了後に一度再起動し, Neovim 内で以下を確認します.  

```vim  
:checkhealth
:Lazy
```  

致命的なエラーが出ていないことを確認します.  

### 5.3. Yazi の起動とディレクトリ移動確認  

シェル上で `y` を実行して Yazi を起動し, 任意のディレクトリへ移動したあとに `q` で終了します.  
終了後のシェルのカレントディレクトリが, Yazi で最後に開いていたディレクトリへ移動していれば連携は正常です.  


## 6. 主要キーバインド  

### 6.1. Neovim  

`<leader>` は `<Space>` に割り当てています.  

| キー                | モード | 説明                                           |  
|:-------------------:|:------:|:-----------------------------------------------|  
| `<C- h / j / k /l>` | I      | カーソルを左 / 下 / 上 / 右へ移動              |  
| `<C- h / l>`        | N      | 前 / 次のバッファへ移動                        |  
| `:bd`               | C      | 現在のバッファを削除                           |  
| `<leader>d`         | N      | Yazi ファイラを開く                            |  
| `<leader>c`         | N / V  | コメントを切り替え                             |  
| `<leader>tp`        | N      | プロジェクト内の TODO 等のタグを検索           |  
| `<leader>tl`        | N      | 現在ファイル内の TODO 等のタグを検索           |  
| `<leader>m`         | N      | ファイルの `,` や `.` の変換・行末スペース追加 |  
| `<leader>ff`        | N      | `fzf` ファイル検索                             |  
| `<leader>fg`        | N      | `fzf` 文字列検索                               |  
| `<leader>fb`        | N      | `fzf` バッファ検索                             |  
| `<leader>fh`        | N      | `fzf` ファイル履歴検索                         |  
| `<leader>fc`        | N      | `fzf` コミット履歴検索                         |  
| `<C-/>`             | N / I  | フローティングターミナルの切り替え             |  

### 6.2. WezTerm  

設定変更後は `Ctrl + Shift + R` で再読み込みできます.  

| キー                        | 説明                            |  
|:---------------------------:|:--------------------------------|  
| `Alt + D`                   | 下方向に Pane を追加            |  
| `Alt + R`                   | 右方向に Pane を追加            |  
| `Alt + W`                   | 現在の Pane を閉じる            |  
| `Alt + H` / `J` / `K` / `L` | 左 / 下 / 上 / 右の Pane へ移動 |  

### 6.3. Yazi  

| キー                        | 説明                                       |  
|:---------------------------:|:-------------------------------------------|  
| `:`                         | コマンド入力                               |  
| `.`                         | 隠しファイル表示の切り替え                 |  
| `~`                         | キーバインドヘルプを表示                   |  
| `Space`                     | ファイルを選択                             |  
| `y` / `c`                   | ファイルをヤンク / パスをコピー            |  
| `f`                         | リアルタイムでファイルを絞り込み           |  
| `s` / `S`                   | `fd` でファイル検索 / `rg` で文字列検索    |  
| `z`                         | `fzf` によるリアルタイム検索               |  
| `tt` / `1` ～ `9` / `<C-t>` | 新規タブ作成 / タブ移動 / 現在タブを閉じる |  
| `q`                         | Yazi を終了                                |  


## 7. 解説・運用方針  

### 7.1. 実体コピー方式の設計意図  

シンボリックリンクや Windows のジャンクションを使用しない理由は, 以下の通りです.  

- **疎結合の維持:** 展開後にクローンしたリポジトリを移動・削除しても, `~/.config/` 配下の実体が壊れません.  
- **OS 間の挙動差の排除:** Windows における権限やシンボリックリンク周りの制約を回避し, Linux と同じ単純なファイル配置ロジックで統一できます.  

### 7.2. 設定変更時の管理フロー  

実体コピー方式のため, `~/.config/` 配下を直接編集しただけでは Git リポジトリ側へ反映されません.  
設定を更新した場合は, 以下の手順でリポジトリへ同期します.  

1. 変更した設定ファイルをローカルの `dotfiles/config/` (または `dotfiles/os/`) へコピーする.  
2. 新規ツールや外部依存を増やした場合は, `config/mise/config.toml` および本 README もあわせて更新する.  
3. コミットして GitHub へプッシュする.  

### 7.3. トラブル発生時の確認事項  

- **コマンドが見つからない:** ターミナルを再起動し, `mise activate` がシェル設定の先頭付近で読み込まれているか確認します.  
- **Linux 側で設定フォルダが認識されない:** Windows 環境からリネームした場合, Git の `core.ignorecase` によりリモート側が大文字のまま残っている可能性があります. `git mv Old tmp && git mv tmp old` の2段階で小文字へ修正します.  


## 8. 注意事項  

> [!IMPORTANT]  
> `config/git/config` に個人の `name` や `email` を直接記述しないでください. リポジトリを公開・共有した際に第三者の環境へ個人名義が混入する原因になります.  

> [!WARNING]  
> セットアップスクリプトは既存の設定ディレクトリやプロファイルをタイムスタンプ付きの `.bak` へ自動退避します. 繰り返し実行すると `.bak` ディレクトリが蓄積するため, 動作確認後に不要なバックアップは手動で削除してください.  


## 9. 参考  

- [mise, mise-en-place Documentation(2026/12/02閲覧)](https://mise.jdx.dev/)  
- [Neovim, Home - Neovim(2026/12/02閲覧)](https://neovim.io/)  
- [Yazi, Yazi Documentation(2026/12/02閲覧)](https://yazi-rs.github.io/)  
- [WezTerm, Wez's Terminal Emulator(2026/12/02閲覧)](https://wezterm.org/)  
- [dandavison/delta, GitHub Repository(2026/12/02閲覧)](https://github.com/dandavison/delta)  
