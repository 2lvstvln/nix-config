{ theme, ... }:
let
  inherit (theme) ui ash;
in
{
  gtk.gtk4.extraCss = ''
    :root {
      --accent-bg-color: ${ui.accent};
      --accent-fg-color: ${ui.base};
      --accent-color: ${ui.accent};
      --window-bg-color: ${ui.base};
      --window-fg-color: ${ui.text};
      --view-bg-color: ${ash.mantle};
      --view-fg-color: ${ui.text};
      --headerbar-bg-color: ${ash.mantle};
      --headerbar-fg-color: ${ui.text};
      --headerbar-backdrop-color: ${ash.mantle};
      --sidebar-bg-color: ${ui.base};
      --sidebar-fg-color: ${ui.text};
      --sidebar-backdrop-color: ${ui.base};
      --popover-bg-color: ${ash.surface0};
      --popover-fg-color: ${ui.text};
      --dialog-bg-color: ${ash.surface0};
      --card-bg-color: ${ash.surface0};
    }

    .navigation-sidebar > row { border-radius: 10px; margin: 2px 4px; }
    .navigation-sidebar > row:selected { background: alpha(${ui.accent}, 0.18); color: ${ui.bright}; }

    .nautilus-pathbar { background: ${ash.surface0}; border-radius: 10px; }
    .nautilus-grid-view .nautilus-view-cell { border-radius: 12px; }
    .nautilus-grid-view gridview > child:selected { background: alpha(${ui.accent}, 0.20); border-radius: 12px; }
    .nautilus-list-view columnview > listview > row { border-radius: 8px; }
    .floating-bar { background: ${ash.surface0}; border: 1px solid ${ash.surface2}; border-radius: 10px; margin: 8px; }
  '';

  dconf.settings = {
    "org/gnome/nautilus/preferences" = {
      default-folder-viewer = "icon-view";
      show-create-link = true;
      show-delete-permanently = true;
      show-image-thumbnails = "local-only";
    };
    "org/gnome/nautilus/list-view".use-tree-view = true;
    "org/gtk/gtk4/settings/file-chooser".sort-directories-first = true;
  };
}
