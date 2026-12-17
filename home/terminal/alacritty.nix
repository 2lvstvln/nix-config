{ lib, theme, ... }:
let
  inherit (theme) ui;

  # theme.ansi holds the 8 normal colors first, then the 8 bright ones
  names = [
    "black"
    "red"
    "green"
    "yellow"
    "blue"
    "magenta"
    "cyan"
    "white"
  ];
  palette =
    offset:
    lib.listToAttrs (
      lib.imap0 (i: name: {
        inherit name;
        value = builtins.elemAt theme.ansi (i + offset);
      }) names
    );
in
{
  programs.alacritty = {
    enable = true;

    settings = {
      window = {
        opacity = theme.opacity.terminal;
        padding = {
          x = 14;
          y = 14;
        };
        dynamic_padding = true;
      };

      font = {
        normal.family = "JetBrainsMono Nerd Font";
        size = 7;
      };

      colors = {
        primary = {
          foreground = ui.text;
          background = ui.base;
        };
        cursor = {
          cursor = ui.bright;
          text = ui.base;
        };
        selection = {
          background = ui.accent;
          text = ui.base;
        };
        search = {
          matches = {
            background = ui.surface;
            foreground = ui.bright;
          };
          focused_match = {
            background = ui.accent;
            foreground = ui.base;
          };
        };
        hints = {
          start = {
            background = ui.accent;
            foreground = ui.base;
          };
          end = {
            background = ui.surface;
            foreground = ui.text;
          };
        };
        normal = palette 0;
        bright = palette 8;
      };

      cursor = {
        style = {
          shape = "Beam";
          blinking = "Off";
        };
        unfocused_hollow = true;
      };

      scrolling.history = 10000;
      selection.save_to_clipboard = true;
      mouse.hide_when_typing = true;

      keyboard.bindings = [
        {
          key = "T";
          mods = "Control|Shift";
          action = "CreateNewWindow";
        }
        {
          key = "Return";
          mods = "Control|Shift";
          action = "CreateNewWindow";
        }
      ];
    };
  };
}
