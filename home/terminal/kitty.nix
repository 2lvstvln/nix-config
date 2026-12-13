{ ... }:
{
  programs.kitty = {
    enable = true;

    font = {
      name = "JetBrainsMono Nerd Font";
      size = 12;
    };

    settings = {
      foreground = "#d4d4da";
      background = "#0c0c0f";
      selection_foreground = "#0c0c0f";
      selection_background = "#a8c0d6";
      cursor = "#dfe6ee";
      cursor_text_color = "#0c0c0f";
      url_color = "#a8c0d6";

      color0 = "#1a1a1f";
      color1 = "#c27a7a";
      color2 = "#8fa88f";
      color3 = "#c4b28a";
      color4 = "#8a9bb4";
      color5 = "#a3a8c9";
      color6 = "#86a8a6";
      color7 = "#a0a0aa";
      color8 = "#5c5c66";
      color9 = "#d08c8c";
      color10 = "#a3bba3";
      color11 = "#d1c29f";
      color12 = "#9fb0c8";
      color13 = "#b8bcd8";
      color14 = "#9bbcba";
      color15 = "#d4d4da";

      active_tab_foreground = "#0c0c0f";
      active_tab_background = "#a8c0d6";
      inactive_tab_foreground = "#8e8e99";
      inactive_tab_background = "#1a1a1f";
      tab_bar_background = "none";

      background_opacity = "0.72";
      dynamic_background_opacity = true;
      window_padding_width = 14;

      cursor_shape = "beam";
      cursor_trail = 3;
      cursor_trail_decay = "0.1 0.4";

      tab_bar_style = "powerline";
      tab_powerline_style = "round";
      tab_bar_edge = "top";
      tab_title_template = "{index}: {title}";
      active_tab_font_style = "bold";

      scrollback_lines = 10000;
      copy_on_select = "clipboard";
      mouse_hide_wait = 2;
      confirm_os_window_close = 0;
      enable_audio_bell = false;
    };

    keybindings = {
      "ctrl+shift+t" = "new_tab_with_cwd";
      "ctrl+shift+enter" = "new_window_with_cwd";
    };
  };
}
