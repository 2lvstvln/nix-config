# qbittorrent rewrites its own conf, so it cannot be a read-only symlink:
# only the theme keys are set and everything else is left alone
{ lib, pkgs, config, theme, ... }:
let
  inherit (theme) ui ash;
  dir = "${config.xdg.configHome}/qBittorrent";

  colors = {
    "Palette.Window" = ui.base;
    "Palette.WindowText" = ui.text;
    "Palette.Base" = ash.mantle;
    "Palette.AlternateBase" = ash.base;
    "Palette.Text" = ui.text;
    "Palette.ToolTipBase" = ash.surface0;
    "Palette.ToolTipText" = ui.text;
    "Palette.BrightText" = ui.bright;
    "Palette.Highlight" = ui.accent;
    "Palette.HighlightedText" = ui.base;
    "Palette.Button" = ash.surface0;
    "Palette.ButtonText" = ui.text;
    "Palette.Link" = ui.accent;
    "Palette.LinkVisited" = ash.lavender;
    "Palette.Light" = ash.surface2;
    "Palette.Midlight" = ash.surface1;
    "Palette.Mid" = ash.surface1;
    "Palette.Dark" = ash.crust;
    "Palette.Shadow" = ash.crust;
    "Palette.WindowTextDisabled" = ui.dim;
    "Palette.TextDisabled" = ui.dim;
    "Palette.ButtonTextDisabled" = ui.dim;

    "TransferList.Downloading" = ui.green;
    "TransferList.ForcedDownloading" = ui.green;
    "TransferList.StalledDownloading" = ash.teal;
    "TransferList.Uploading" = ui.accent;
    "TransferList.ForcedUploading" = ui.accent;
    "TransferList.StalledUploading" = ash.blue;
    "TransferList.QueuedDownloading" = ui.yellow;
    "TransferList.QueuedUploading" = ui.yellow;
    "TransferList.StoppedDownloading" = ui.mute;
    "TransferList.StoppedUploading" = ash.lavender;
    "TransferList.Error" = ui.red;
    "TransferList.MissingFiles" = ui.red;

    "PiecesBar.Border" = ash.surface1;
    "PiecesBar.Piece" = ui.accent;
    "PiecesBar.PartialPiece" = ui.green;
    "PiecesBar.MissingPiece" = ash.surface0;
  };

  style = ''
    QWidget { font-family: "Inter"; }
    QToolTip { background: ${ash.surface0}; color: ${ui.text}; border: 1px solid ${ui.accent}; border-radius: 6px; padding: 4px 8px; }

    QMenuBar, QToolBar, QStatusBar { background: ${ui.base}; border: none; }
    QToolBar { spacing: 4px; padding: 6px; }
    QToolButton { border: none; border-radius: 8px; padding: 6px; }
    QToolButton:hover { background: ${ash.surface1}; }
    QToolButton:pressed, QToolButton:checked { background: ${ash.surface2}; }
    QMenuBar::item { padding: 4px 10px; border-radius: 6px; background: transparent; }
    QMenuBar::item:selected { background: ${ash.surface1}; }
    QMenu { background: ${ash.surface0}; border: 1px solid ${ash.surface2}; padding: 6px; }
    QMenu::item { padding: 6px 24px; border-radius: 6px; }
    QMenu::item:selected { background: ${ui.accent}; color: ${ui.base}; }

    QTreeView, QListView, QListWidget { background: ${ash.mantle}; alternate-background-color: ${ash.base}; border: 1px solid ${ash.surface0}; border-radius: 10px; outline: none; }
    QTreeView::item, QListView::item { padding: 4px 2px; }
    QTreeView::item:selected, QListView::item:selected { background: ${ash.surface1}; color: ${ui.bright}; }
    QHeaderView { background: ${ash.mantle}; }
    QHeaderView::section { background: ${ash.mantle}; color: ${ui.mute}; border: none; border-bottom: 1px solid ${ash.surface1}; padding: 7px 8px; }

    QLineEdit, QSpinBox, QDoubleSpinBox, QComboBox, QTimeEdit { background: ${ash.surface0}; border: 1px solid ${ash.surface1}; border-radius: 8px; padding: 4px 8px; }
    QLineEdit:focus, QSpinBox:focus, QDoubleSpinBox:focus, QComboBox:focus { border-color: ${ui.accent}; }
    QPushButton { background: ${ash.surface0}; border: 1px solid ${ash.surface1}; border-radius: 8px; padding: 6px 16px; }
    QPushButton:hover { border-color: ${ui.accent}; }
    QPushButton:pressed { background: ${ash.surface2}; }

    QTabWidget::pane { border: none; }
    QTabBar::tab { background: transparent; color: ${ui.mute}; border-radius: 8px; padding: 6px 14px; margin: 2px; }
    QTabBar::tab:selected { background: ${ash.surface1}; color: ${ui.bright}; }

    QProgressBar { background: ${ash.surface0}; border: none; border-radius: 6px; text-align: center; }
    QProgressBar::chunk { background: ${ui.accent}; border-radius: 6px; }

    QScrollBar:vertical { background: transparent; width: 10px; margin: 2px; }
    QScrollBar:horizontal { background: transparent; height: 10px; margin: 2px; }
    QScrollBar::handle { background: ${ash.surface2}; border-radius: 3px; min-height: 30px; min-width: 30px; }
    QScrollBar::handle:hover { background: ${ui.accent}; }
    QScrollBar::add-line, QScrollBar::sub-line { width: 0; height: 0; }
    QScrollBar::add-page, QScrollBar::sub-page { background: transparent; }
    QSplitter::handle { background: transparent; }
  '';
in
{
  xdg.configFile = {
    "qBittorrent/themes/ash/config.json".text = builtins.toJSON {
      colors = colors;
      "colors.dark" = colors;
    };
    "qBittorrent/themes/ash/stylesheet.qss".text = style;
  };

  home.activation.qbittorrentTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    set_key() {
      run ${pkgs.crudini}/bin/crudini --ini-options=nospace --set "${dir}/qBittorrent.conf" "$@"
    }
    run mkdir -p "${dir}"
    set_key Preferences 'General\UseCustomUITheme' true
    set_key Preferences 'General\CustomUIThemePath' "${dir}/themes/ash/config.json"
    set_key Appearance Style Fusion
  '';
}
