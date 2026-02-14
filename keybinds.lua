local wezterm = require("wezterm")
local act = wezterm.action

-------------------------------------------------------
-- LEADER: Ctrl+a (Neovimの Space リーダーとの対称)
-- ※ wezterm.lua 側で以下に変更してください:
--   config.leader = { key = "a", mods = "CTRL", timeout_milliseconds = 2000 }
-------------------------------------------------------

-- ステータスバーにアクティブなキーテーブルを表示
wezterm.on("update-right-status", function(window, pane)
	local name = window:active_key_table()
	if name then
		name = "TABLE: " .. name
	end
	window:set_right_status(name or "")
end)

local M = {}

M.keys = {
	-------------------------------------------------------
	-- 分割 (Neovimの sv / sh に対応)
	-- LEADER → s でキーテーブルに入り、v / h で分割
	-------------------------------------------------------
	{
		key = "s",
		mods = "LEADER",
		action = act.ActivateKeyTable({ name = "split_pane", one_shot = true }),
	},

	-------------------------------------------------------
	-- ペイン移動 (Neovimの Ctrl+w hjkl と統一)
	-- wezterm上でも Ctrl+w hjkl で移動
	-------------------------------------------------------
	{ key = "h", mods = "LEADER", action = act.ActivatePaneDirection("Left") },
	{ key = "j", mods = "LEADER", action = act.ActivatePaneDirection("Down") },
	{ key = "k", mods = "LEADER", action = act.ActivatePaneDirection("Up") },
	{ key = "l", mods = "LEADER", action = act.ActivatePaneDirection("Right") },

	-------------------------------------------------------
	-- ペイン操作
	-------------------------------------------------------
	-- ペインを閉じる (Neovimの :q に対応)
	{ key = "x", mods = "LEADER", action = act.CloseCurrentPane({ confirm = true }) },
	-- ペインの最大化トグル (tmux: prefix + z)
	{ key = "z", mods = "LEADER", action = act.TogglePaneZoomState },
	-- ペイン選択
	{ key = "q", mods = "LEADER", action = act.PaneSelect },
	-- ペインリサイズ (LEADER + r でキーテーブルに入る)
	{
		key = "r",
		mods = "LEADER",
		action = act.ActivateKeyTable({ name = "resize_pane", one_shot = false }),
	},

	-------------------------------------------------------
	-- タブ操作
	-------------------------------------------------------
	-- 新規タブ (macOS標準)
	{ key = "t", mods = "SUPER", action = act.SpawnTab("CurrentPaneDomain") },
	-- タブを閉じる (macOS標準)
	{ key = "w", mods = "SUPER", action = act.CloseCurrentTab({ confirm = true }) },
	-- タブ移動 (tmux: prefix + n / p)
	{ key = "n", mods = "LEADER", action = act.ActivateTabRelative(1) },
	{ key = "p", mods = "LEADER", action = act.ActivateTabRelative(-1) },
	-- タブ移動 (Ctrl+Tab / Ctrl+Shift+Tab)
	{ key = "Tab", mods = "CTRL", action = act.ActivateTabRelative(1) },
	{ key = "Tab", mods = "SHIFT|CTRL", action = act.ActivateTabRelative(-1) },
	-- タブ入れ替え
	{ key = "{", mods = "LEADER", action = act.MoveTabRelative(-1) },
	{ key = "}", mods = "LEADER", action = act.MoveTabRelative(1) },
	-- タブ番号指定 (Cmd + 数字)
	{ key = "1", mods = "SUPER", action = act.ActivateTab(0) },
	{ key = "2", mods = "SUPER", action = act.ActivateTab(1) },
	{ key = "3", mods = "SUPER", action = act.ActivateTab(2) },
	{ key = "4", mods = "SUPER", action = act.ActivateTab(3) },
	{ key = "5", mods = "SUPER", action = act.ActivateTab(4) },
	{ key = "6", mods = "SUPER", action = act.ActivateTab(5) },
	{ key = "7", mods = "SUPER", action = act.ActivateTab(6) },
	{ key = "8", mods = "SUPER", action = act.ActivateTab(7) },
	{ key = "9", mods = "SUPER", action = act.ActivateTab(-1) },

	-------------------------------------------------------
	-- ワークスペース (tmux session に相当)
	-------------------------------------------------------
	-- ワークスペース切替 (tmux: prefix + w)
	{
		key = "w",
		mods = "LEADER",
		action = act.ShowLauncherArgs({ flags = "WORKSPACES", title = "Select workspace" }),
	},
	-- ワークスペース新規作成
	{
		key = "W",
		mods = "LEADER|SHIFT",
		action = act.PromptInputLine({
			description = "(wezterm) Create new workspace:",
			action = wezterm.action_callback(function(window, pane, line)
				if line then
					window:perform_action(act.SwitchToWorkspace({ name = line }), pane)
				end
			end),
		}),
	},
	-- ワークスペース名変更 (tmux: prefix + $)
	{
		key = "$",
		mods = "LEADER",
		action = act.PromptInputLine({
			description = "(wezterm) Set workspace title:",
			action = wezterm.action_callback(function(win, pane, line)
				if line then
					wezterm.mux.rename_workspace(wezterm.mux.get_active_workspace(), line)
				end
			end),
		}),
	},

	-------------------------------------------------------
	-- コピー・ペースト
	-------------------------------------------------------
	{ key = "c", mods = "SUPER", action = act.CopyTo("Clipboard") },
	{ key = "v", mods = "SUPER", action = act.PasteFrom("Clipboard") },
	-- コピーモード (tmux: prefix + [)
	{ key = "[", mods = "LEADER", action = act.ActivateCopyMode },

	-------------------------------------------------------
	-- その他
	-------------------------------------------------------
	-- フルスクリーン
	{ key = "Enter", mods = "ALT", action = act.ToggleFullScreen },
	-- コマンドパレット
	{ key = "p", mods = "SUPER", action = act.ActivateCommandPalette },
	{ key = "p", mods = "SHIFT|CTRL", action = act.ActivateCommandPalette },
	-- 設定再読み込み
	{ key = "r", mods = "SHIFT|CTRL", action = act.ReloadConfiguration },
	-- フォントサイズ
	{ key = "+", mods = "SUPER", action = act.IncreaseFontSize },
	{ key = "-", mods = "SUPER", action = act.DecreaseFontSize },
	{ key = "0", mods = "SUPER", action = act.ResetFontSize },
}

-------------------------------------------------------
-- キーテーブル
-------------------------------------------------------
M.key_tables = {
	-- 分割: LEADER + s → v / h (Neovimの sv / sh に対応)
	split_pane = {
		-- sv: 縦分割 (左右に分かれる = Neovimの :vsplit)
		{ key = "v", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
		-- sh: 横分割 (上下に分かれる = Neovimの :split)
		{ key = "h", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
	},

	-- リサイズ: LEADER + r → hjkl (Escで終了)
	resize_pane = {
		{ key = "h", action = act.AdjustPaneSize({ "Left", 1 }) },
		{ key = "j", action = act.AdjustPaneSize({ "Down", 1 }) },
		{ key = "k", action = act.AdjustPaneSize({ "Up", 1 }) },
		{ key = "l", action = act.AdjustPaneSize({ "Right", 1 }) },
		{ key = "Escape", action = "PopKeyTable" },
		{ key = "Enter", action = "PopKeyTable" },
	},

	-- コピーモード (Vimキーバインド準拠)
	copy_mode = {
		-- 移動
		{ key = "h", mods = "NONE", action = act.CopyMode("MoveLeft") },
		{ key = "j", mods = "NONE", action = act.CopyMode("MoveDown") },
		{ key = "k", mods = "NONE", action = act.CopyMode("MoveUp") },
		{ key = "l", mods = "NONE", action = act.CopyMode("MoveRight") },
		-- 行頭・行末
		{ key = "^", mods = "NONE", action = act.CopyMode("MoveToStartOfLineContent") },
		{ key = "$", mods = "NONE", action = act.CopyMode("MoveToEndOfLineContent") },
		{ key = "0", mods = "NONE", action = act.CopyMode("MoveToStartOfLine") },
		-- 単語移動
		{ key = "w", mods = "NONE", action = act.CopyMode("MoveForwardWord") },
		{ key = "b", mods = "NONE", action = act.CopyMode("MoveBackwardWord") },
		{ key = "e", mods = "NONE", action = act.CopyMode("MoveForwardWordEnd") },
		-- ジャンプ
		{ key = "f", mods = "NONE", action = act.CopyMode({ JumpForward = { prev_char = false } }) },
		{ key = "F", mods = "NONE", action = act.CopyMode({ JumpBackward = { prev_char = false } }) },
		{ key = "t", mods = "NONE", action = act.CopyMode({ JumpForward = { prev_char = true } }) },
		{ key = "T", mods = "NONE", action = act.CopyMode({ JumpBackward = { prev_char = true } }) },
		{ key = ";", mods = "NONE", action = act.CopyMode("JumpAgain") },
		-- スクロール
		{ key = "G", mods = "NONE", action = act.CopyMode("MoveToScrollbackBottom") },
		{ key = "g", mods = "NONE", action = act.CopyMode("MoveToScrollbackTop") },
		{ key = "H", mods = "NONE", action = act.CopyMode("MoveToViewportTop") },
		{ key = "M", mods = "NONE", action = act.CopyMode("MoveToViewportMiddle") },
		{ key = "L", mods = "NONE", action = act.CopyMode("MoveToViewportBottom") },
		{ key = "b", mods = "CTRL", action = act.CopyMode("PageUp") },
		{ key = "f", mods = "CTRL", action = act.CopyMode("PageDown") },
		{ key = "u", mods = "CTRL", action = act.CopyMode({ MoveByPage = -0.5 }) },
		{ key = "d", mods = "CTRL", action = act.CopyMode({ MoveByPage = 0.5 }) },
		-- 選択
		{ key = "v", mods = "NONE", action = act.CopyMode({ SetSelectionMode = "Cell" }) },
		{ key = "V", mods = "NONE", action = act.CopyMode({ SetSelectionMode = "Line" }) },
		{ key = "v", mods = "CTRL", action = act.CopyMode({ SetSelectionMode = "Block" }) },
		{ key = "o", mods = "NONE", action = act.CopyMode("MoveToSelectionOtherEnd") },
		{ key = "O", mods = "NONE", action = act.CopyMode("MoveToSelectionOtherEndHoriz") },
		-- コピー
		{ key = "y", mods = "NONE", action = act.CopyTo("Clipboard") },
		{
			key = "Enter",
			mods = "NONE",
			action = act.Multiple({ { CopyTo = "ClipboardAndPrimarySelection" }, { CopyMode = "Close" } }),
		},
		-- 終了
		{ key = "Escape", mods = "NONE", action = act.CopyMode("Close") },
		{ key = "c", mods = "CTRL", action = act.CopyMode("Close") },
		{ key = "q", mods = "NONE", action = act.CopyMode("Close") },
	},
}

return M
