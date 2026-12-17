{ theme, ... }:
let
  inherit (theme) ui ash;
in
{
  programs.rofi = {
    enable = true;
    theme = "ash";
    settings = {
      font = "Inter 12";
      show-icons = true;
      icon-theme = "Papirus-Dark";
      display-drun = "";
      drun-display-format = "{name}";
      matching = "fuzzy";
      sort = true;
    };
  };

  xdg.configFile."rofi/themes/ash.rasi".text = ''
    * { background-color: transparent; text-color: ${ui.text}; }
    window { width: 36%; background-color: ${ui.base}e6; border: 2px; border-color: ${ui.accent}; border-radius: 16px; }
    mainbox { padding: 14px; spacing: 12px; children: [ inputbar, listview ]; }
    inputbar { background-color: ${ash.surface0}; border-radius: 10px; padding: 10px 14px; children: [ entry ]; }
    entry { placeholder: "cari aplikasi..."; placeholder-color: ${ui.dim}; }
    listview { lines: 7; scrollbar: false; spacing: 4px; fixed-height: false; }
    element { padding: 8px 12px; spacing: 12px; border-radius: 10px; }
    element selected { background-color: ${ash.surface1}; }
    element-icon { size: 24px; }
    element-text { vertical-align: 0.5; text-color: inherit; }
  '';
}
