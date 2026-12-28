local wezterm = require "wezterm"

local config = wezterm.config_builder()

-- 描画形式
config.front_end = "OpenGL"

----------------------------------------------------------
-- Title Setting
----------------------------------------------------------

-- タイトルを非表示
config.window_decorations = "RESIZE"

-- タイトルの文字を変更
-- wezterm.on("format-window-title", function()
--     return "WezTerm"
-- end)

----------------------------------------------------------
-- Theme Setting
----------------------------------------------------------

-- テーマをNordに設定
config.color_scheme = 'nord'
local scheme = wezterm.color.get_builtin_schemes()[config.color_scheme]

----------------------------------------------------------
-- Window Setting
----------------------------------------------------------

-- ウィンドウ枠と余白（パディング）を消してNeovimと一体化
config.window_padding = { left = 0, right = 0, top = 0, bottom = 0, }

-- 起動時にウィンドウを最大化する
wezterm.on('gui-startup', function(cmd)
  local tab, pane, window = wezterm.mux.spawn_window(cmd or {})
  window:gui_window():maximize()
end)

-- 背景の不透明度（0.0 で完全透明、1.0 で不透明）
-- config.window_background_opacity = 0.85

-- Windowsのアクリル（すりガラス）効果を有効化
-- config.win32_system_backdrop = 'Acrylic' -- 'Acrylic', 'Mica', 'Tabbed', 'Disabled' も選べる

----------------------------------------------------------
-- Tab Setting
----------------------------------------------------------

config.show_new_tab_button_in_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false

-- Nordのパレットから色を自動取得してタブバーと余白に適用
if scheme then
  config.window_frame = {
    active_titlebar_bg = scheme.background,
    inactive_titlebar_bg = scheme.background,
  }
  config.colors = {
    tab_bar = {
      background = scheme.background,
      active_tab = {
        bg_color = scheme.ansi[1],
        fg_color = scheme.foreground,
      },
      inactive_tab = {
        bg_color = scheme.background,
        fg_color = scheme.brights[1],
      },
      inactive_tab_hover = {
        bg_color = scheme.ansi[1],
        fg_color = scheme.foreground,
      },
    },
  }
end

-- タブの最大幅を広げて文字切れを防ぐ
config.tab_max_width = 32

-- タブのタイトルを「アイコン + 環境/アプリ名」に整形
wezterm.on("format-tab-title", function(tab)
  local pane = tab.active_pane
  local proc = pane.foreground_process_name:match("([^/\\]+)$") or ""
  local name = proc:gsub("%.exe$", ""):gsub("^wslhost$", "wsl")

  -- WSLドメイン経由で開いている場合も wsl に統一
  if (pane.domain_name or ""):match("^WSL") then
    name = "wsl"
  end

  -- アイコン定義
  local icons = {
    nvim = "",
    vim = "",
    wsl = "",
    yazi = "",
  }
  local icon = icons[name] or ""

  return "  " .. icon .. "  " .. name .. "  "
end)

----------------------------------------------------------
-- Font Setting
----------------------------------------------------------

config.font = wezterm.font_with_fallback({
    'Cica',
    'Symbols Nerd Font', -- アイコン欠けだけを補完するNerd公式フォント
})
config.font_size = 15.2
config.line_height = 1.1

----------------------------------------------------------
-- Shell Setting
----------------------------------------------------------

if wezterm.target_triple:find('windows') then
  config.default_prog = { 'C:\\Program Files\\Git\\bin\\bash.exe', '-l' }
elseif wezterm.target_triple:find('linux') then
  config.default_prog = { 'bash', '-l' }
end

----------------------------------------------------------
-- Other Setting
----------------------------------------------------------

-- keybindを有効化
config.keys = require "keybind"

-- 設定の自動更新確認をoff
config.automatically_reload_config = false
-- 最大行数を指定
config.scrollback_lines = 1500
-- 警告音を無効化
config.audible_bell = "Disabled"
-- スクロールバーを削除
config.enable_scroll_bar = false

return config
