local wezterm = require("wezterm")
local config = wezterm.config_builder()
local mux = wezterm.mux

wezterm.on("gui-startup", function(cmd)
	local tab, pane, window = mux.spawn_window(cmd or {})
	window:gui_window():maximize()
end)

-- config.force_reverse_video_cursor = true
config.font_size = 15
config.font = wezterm.font("FiraCode Nerd Font Mono")
config.automatically_reload_config = true
config.enable_tab_bar = false
config.window_decorations = "RESIZE"
config.adjust_window_size_when_changing_font_size = false
config.harfbuzz_features = { "calt=0" }
config.max_fps = 120
config.enable_kitty_graphics = true
config.window_close_confirmation = "NeverPrompt"
config.macos_window_background_blur = 7
config.window_background_opacity = 1
config.window_background_image = "./Downloads/gptduck.png"
config.audible_bell = "Disabled"

config.window_padding = {
	left = 5,
	right = 5,
	top = 10,
	bottom = 1,
}

config.background = {
	{
		source = {
			Color = "rgba(0, 0, 0, 0.4)",
		},
		-- Make sure the overlay covers the whole area
		width = "100%",
		height = "100%",
		repeat_x = "NoRepeat",
		repeat_y = "NoRepeat",
	},
}

-- Key bindings for zoom and delete word
config.keys = { -- {
	-- 	key = "+",
	-- 	mods = "CMD",
	-- 	action = wezterm.action.IncreaseFontSize,
	--,
	{ key = "Enter", mods = "SHIFT", action = wezterm.action({ SendString = "\x1b\r" }) },
	-- {
	-- 	key = "-",
	-- 	mods = "CMD",
	-- 	action = wezterm.action.DecreaseFontSize,
	-- },
	{
		key = "LeftArrow",
		mods = "OPT",
		action = wezterm.action({ SendString = "\x1bb" }),
	},
	{
		key = "RightArrow",
		mods = "OPT",
		action = wezterm.action({ SendString = "\x1bf" }),
	},
	{
		key = "c",
		mods = "CTRL",
		action = wezterm.action.CopyTo("Clipboard"),
	},
	{
		key = "v",
		mods = "CTRL",
		action = wezterm.action.PasteFrom("Clipboard"),
	},
	{
		key = "c",
		mods = "ALT",
		action = wezterm.action.SendString("\x03"),
	},
}

-- Configs
-- Add Custom Color Scheme
config.color_scheme = "rose-pine"
config.colors = {
	-- background = "#12151B", -- fav
	-- background = "#0D0D0D", -- darker gray
	background = "#000", -- pure black
	-- background = "#1a1a1e", -- fav
	cursor_bg = "#9B96B5",
	cursor_fg = "#1a1a1e",
	cursor_border = "#9B96B5",
}

return config
