-- Pull in the wezterm API
local wezterm = require("wezterm")
local config = wezterm.config_builder()
wezterm.log_info("executing /Users/akito/.config/wezterm/wezterm.lua")

-- ##############################################
-- 基本設定
-- ##############################################
-- This will hold the configuration.
config.automatically_reload_config = true
config.enable_kitty_graphics = true
-- config.native_macos_fullscreen_mode = false

config.font_size = 16.0
config.use_ime = true
-- 0.0=完全透明 / 1.0=不透明。背景の見え方をここで調整
config.window_background_opacity = 0.55
-- macOSのみ有効。透過時のぼかし強度（値が大きいほど強い）
config.macos_window_background_blur = 20

-- ##############################################
-- タブ設定
-- ##############################################
config.window_decorations = "RESIZE"
config.show_tabs_in_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
-- タブ背景透過
config.window_frame = {
	inactive_titlebar_bg = "none",
	active_titlebar_bg = "none",
}
-- タブの境界線削除
config.colors = {
	tab_bar = {
		inactive_tab_edge = "none",
	},
}
-- タブバーを背景と同色にする
config.window_background_gradient = {
	colors = { "#000000" },
}
-- ショートカット操作を前提とした非表示設定
config.show_new_tab_button_in_tab_bar = false
config.show_close_tab_button_in_tabs = false

-- タブの形をカスタマイズ
-- タブの左側の装飾
local SOLID_LEFT_ARROW = wezterm.nerdfonts.ple_lower_right_triangle
-- タブの右側の装飾
local SOLID_RIGHT_ARROW = wezterm.nerdfonts.ple_upper_left_triangle

wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
	-- 通常タブの配色（アクティブ時は下で上書き）
	local background = "#5c6d74"
	local foreground = "#FFFFFF"
	local edge_background = "none"
	if tab.is_active then
		background = "#ae8b2d"
		foreground = "#FFFFFF"
	end
	local edge_foreground = background
	-- max_width超過で崩れないよう、タブタイトルを右側で切り詰める
	local title = "   " .. wezterm.truncate_right(tab.active_pane.title, max_width - 1) .. "   "
	return {
		{ Background = { Color = edge_background } },
		{ Foreground = { Color = edge_foreground } },
		{ Text = SOLID_LEFT_ARROW },
		{ Background = { Color = background } },
		{ Foreground = { Color = foreground } },
		{ Text = title },
		{ Background = { Color = edge_background } },
		{ Foreground = { Color = edge_foreground } },
		{ Text = SOLID_RIGHT_ARROW },
	}
end)
-- For example, changing the color scheme:
-- config.color_scheme = "AdventureTime"

-- ##############################################
-- keybinds
-- ##############################################
config.disable_default_key_bindings = true
config.keys = require("keybinds").keys
config.key_tables = require("keybinds").key_tables
config.leader = { key = "a", mods = "CTRL", timeout_milliseconds = 2000 }

-- and finally, return the configuration to wezterm
return config
