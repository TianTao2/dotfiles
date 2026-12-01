-- Pull in the wezterm API
local wezterm = require("wezterm")
-- This will hold the configuration.
local config = wezterm.config_builder()

-- Basic config opts.75
config.font = wezterm.font("Terminess Nerd Font Mono", { weight = "Bold" })
config.font_size = 12
config.color_scheme = "Kanagawa Dragon (Gogh)"
config.window_background_opacity = 0.75

-- Keybind opts
config.disable_default_key_bindings = false
config.enable_csi_u_key_encoding = false
config.enable_kitty_keyboard = true

-- Tab bar opts
config.use_fancy_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.window_frame = {
	-- The settings used in the tab bar
	font = wezterm.font({ family = "Iosevka" }),
	font_size = 9,
}

-- Finally, return the configuration to wezterm:
return config
