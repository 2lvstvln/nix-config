{ pkgs, ... }:
let
  base = "#0c0c0f";
  surface = "#2a2a31";
  text = "#d4d4da";
  subtext = "#8e8e99";
  accent = "#a8c0d6";
  red = "#c27a7a";

  # 0xd9 is 85% alpha, same as picom's active opacity
  glass = "${base}d9";

  font = "JetBrainsMono Nerd Font 11";
in
{
  services.dunst = {
    enable = true;

    settings = {
      global = {
        monitor = 0;
        follow = "none";

        # origin and offset clear the dwm bar, dunst does not reserve a strut
        origin = "top-right";
        offset = "(16, 40)";
        width = "(300, 420)";
        height = "(0, 240)";
        notification_limit = 5;
        gap_size = 8;

        padding = 14;
        horizontal_padding = 16;
        text_icon_padding = 12;

        frame_width = 2;
        corner_radius = 12;
        separator_color = "frame";

        progress_bar = true;
        progress_bar_height = 8;
        progress_bar_frame_width = 1;
        progress_bar_corner_radius = 4;

        inherit font;
        markup = "full";
        format = "<b>%s</b>\\n%b";
        alignment = "left";
        vertical_alignment = "center";
        ellipsize = "end";
        show_age_threshold = 60;
        stack_duplicates = true;
        hide_duplicate_count = false;

        enable_recursive_icon_lookup = true;
        icon_theme = "breeze-dark, breeze, hicolor";
        icon_position = "left";
        min_icon_size = 32;
        max_icon_size = 48;
        icon_corner_radius = 6;

        sticky_history = true;
        history_length = 50;
        idle_threshold = 120;

        dmenu = "${pkgs.dmenu}/bin/dmenu -p dunst: -fn '${font}' -nb ${base} -nf ${text} -sb ${accent} -sf ${base}";
        browser = "${pkgs.xdg-utils}/bin/xdg-open";

        mouse_left_click = "close_current";
        mouse_middle_click = "do_action, close_current";
        mouse_right_click = "close_all";
      };

      urgency_low = {
        background = glass;
        foreground = subtext;
        frame_color = surface;
        highlight = subtext;
        timeout = 4;
        fullscreen = "delay";
      };

      urgency_normal = {
        background = glass;
        foreground = text;
        frame_color = accent;
        highlight = accent;
        timeout = 8;
        fullscreen = "delay";
      };

      urgency_critical = {
        background = glass;
        foreground = text;
        frame_color = red;
        highlight = red;
        timeout = 0;
        fullscreen = "show";
      };
    };
  };

  # home manager only dbus-activates dunst, start it with the session instead
  systemd.user.services.dunst.Install.WantedBy = [ "graphical-session.target" ];
}
