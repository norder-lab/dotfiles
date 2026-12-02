$ErrorActionPreference = "Stop"
$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ConfigDir = Join-Path $HOME ".config"
$LocalBin = Join-Path $HOME ".local\bin"
$Timestamp = Get-Date -Format "yyyyMMddHHmmss"

# 1. Neovim・Yazi・mise の参照先を ~/.config に統一
[Environment]::SetEnvironmentVariable("XDG_CONFIG_HOME", $ConfigDir, "User")
[Environment]::SetEnvironmentVariable("YAZI_CONFIG_HOME", (Join-Path $ConfigDir "yazi"), "User")
$env:XDG_CONFIG_HOME = $ConfigDir
$env:YAZI_CONFIG_HOME = Join-Path $ConfigDir "yazi"

# 2. config/ 配下を ~/.config/ へ実体コピー（既存があれば退避）
New-Item -ItemType Directory -Force -Path $ConfigDir | Out-Null
Get-ChildItem -Path (Join-Path $RepoDir "config") -Directory | ForEach-Object {
    $dst = Join-Path $ConfigDir $_.Name
    if (Test-Path $dst) {
        Move-Item -Path $dst -Destination "$dst.bak.$Timestamp"
    }
    Copy-Item -Path $_.FullName -Destination $dst -Recurse
}

# 3. PowerShellプロファイルと y.bat を実体コピー
$ProfileSrc = Join-Path $RepoDir "os\windows\profile.ps1"
if (Test-Path $ProfileSrc) {
    $ProfileDir = Split-Path -Parent $PROFILE
    New-Item -ItemType Directory -Force -Path $ProfileDir | Out-Null
    if (Test-Path $PROFILE) {
        Move-Item -Path $PROFILE -Destination "$PROFILE.bak.$Timestamp"
    }
    Copy-Item -Path $ProfileSrc -Destination $PROFILE
}

$YBatSrc = Join-Path $RepoDir "os\windows\y.bat"
if (Test-Path $YBatSrc) {
    New-Item -ItemType Directory -Force -Path $LocalBin | Out-Null
    Copy-Item -Path $YBatSrc -Destination (Join-Path $LocalBin "y.bat") -Force
    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($UserPath -notlike "*$LocalBin*") {
        [Environment]::SetEnvironmentVariable("Path", "$UserPath;$LocalBin", "User")
    }
}

# 4. Git / mise の導入とツール群の一括復元
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    winget install -e --id Git.Git --accept-package-agreements --accept-source-agreements
}
if (-not (Get-Command mise -ErrorAction SilentlyContinue)) {
    winget install -e --id jdx.mise --accept-package-agreements --accept-source-agreements
}
$env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")

mise install
Write-Host "セットアップ完了！ターミナルを再起動して反映してね"
