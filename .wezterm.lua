local wezterm = require 'wezterm'

local config = {
    font_size = 16,
    use_fancy_tab_bar = false,
    -- window_decorations = "RESIZE",
    font = wezterm.font 'Fira Code',
    hide_tab_bar_if_only_one_tab = true,
    show_new_tab_button_in_tab_bar = false,
    window_close_confirmation = "NeverPrompt",
    default_cursor_style = "SteadyUnderline",
    animation_fps = 60,
    max_fps = 60,
    front_end = "WebGpu",
    -- cursor_blink_ease_in = "Constant",
    -- cursor_blink_ease_out = "Constant",
    -- cursor_blink_rate = 700,
    adjust_window_size_when_changing_font_size = false,
    window_padding = {
        top = -15
    },
    colors = {
        background = "rgb(24,24,28)",
        cursor_bg = "#fff"
    },
    webgpu_power_preference = 'HighPerformance',
    window_background_opacity = 0.95,
    macos_window_background_blur = 20,
    -- window_background_image = "/Users/eivmosn/Documents/good.jpg",
    initial_cols = 80,
    initial_rows = 20    
}

return config
