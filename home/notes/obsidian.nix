{
  lib,
  pkgs,
  theme,
  vars,
  ...
}:
let
  css = import ./css.nix { inherit theme; };
  plugins = import ./plugins.nix { inherit lib pkgs; };
  json = pkgs.formats.json { };

  rgb = hex: {
    a = 1;
    rgb = lib.fromHexString (lib.removePrefix "#" hex);
  };

  enabledPlugins = [
    "brain-graph"
    "typewriter-mode"
    "omnisearch"
    "surfing"
    "copilot"
    "dataview"
    "homepage"
  ];

  optionalPlugins = [ "smart-connections" ];

  # attrset keys cannot hold slashes, so "documents/kuliah" becomes "documents-kuliah"
  vaultName = rel: lib.replaceStrings [ "/" " " ] [ "-" "-" ] rel;
  vaultList = lib.escapeShellArgs vars.vaults;

  vaultSettings = {
    app = {
      vimMode = true;
      readableLineLength = true;
      showLineNumber = false;
      useMarkdownLinks = false;
      newLinkFormat = "shortest";
      alwaysUpdateLinks = true;
      newFileLocation = "folder";
      newFileFolderPath = "Inbox";
      attachmentFolderPath = "Attachments";
      promptDelete = false;
      trashOption = "system";
      spellcheck = false;
      foldHeading = true;
      foldIndent = true;
      defaultViewMode = "source";
      livePreview = true;
      showInlineTitle = true;
      propertiesInDocument = "hidden";
      autoPairBrackets = true;
      autoPairMarkdown = true;
      smartIndentList = true;
      strictLineBreaks = false;
      useTab = false;
      tabSize = 2;
    };

    appearance = {
      theme = "obsidian";
      accentColor = theme.ash.mauve;
      baseFontSize = 18;
      interfaceFontFamily = "Inter";
      textFontFamily = "Literata";
      monospaceFontFamily = "JetBrainsMono Nerd Font";
      nativeMenus = false;
    };

    cssSnippets = [
      {
        name = "rice-theme";
        text = css.theme;
      }
      {
        name = "rice-writing";
        text = css.writing;
      }
      {
        name = "rice-graph";
        text = css.graph;
      }
      {
        name = "rice-graph-pulse";
        text = css.pulse;
        enable = false;
      }
    ];

    communityPlugins =
      map (id: { pkg = plugins.packages.${id}; }) enabledPlugins
      ++ map (id: {
        pkg = plugins.packages.${id};
        enable = false;
      }) optionalPlugins;

    corePlugins = [
      "file-explorer"
      "global-search"
      "switcher"
      "command-palette"
      "backlink"
      "outgoing-link"
      "tag-pane"
      "page-preview"
      "outline"
      "properties"
      "bookmarks"
      "canvas"
      "note-composer"
      "word-count"
      "editor-status"
      "file-recovery"
      "random-note"
      "slash-command"
      "footnotes"
      {
        name = "templates";
        settings.folder = "Templates";
      }
      {
        name = "daily-notes";
        settings = {
          folder = "Daily";
          format = "YYYY-MM-DD";
          template = "Templates/Daily";
        };
      }
      {
        name = "graph";
        settings = {
          collapse-filter = true;
          search = "";
          showTags = false;
          showAttachments = false;
          hideUnresolved = false;
          showOrphans = true;
          collapse-color-groups = false;
          colorGroups = [
            {
              query = "file:Home";
              color = rgb theme.ash.pink;
            }
            {
              query = "path:Projects";
              color = rgb theme.ash.mauve;
            }
            {
              query = "path:Daily";
              color = rgb theme.ash.yellow;
            }
            {
              query = "tag:#idea";
              color = rgb theme.ash.green;
            }
            {
              query = "tag:#code";
              color = rgb theme.ash.lavender;
            }
            {
              query = "tag:#nix";
              color = rgb theme.ash.teal;
            }
          ];
          collapse-display = false;
          showArrow = false;
          textFadeMultiplier = -1;
          nodeSizeMultiplier = 1.4;
          lineSizeMultiplier = 0.6;
          collapse-forces = false;
          centerStrength = 0.35;
          repelStrength = 14;
          linkStrength = 0.8;
          linkDistance = 180;
          scale = 0.8;
          close = false;
        };
      }
    ];
  };

  seedData = lib.concatStrings (
    lib.mapAttrsToList (rel: data: ''
      f="$vault/.obsidian/${rel}"
      if [ -d "$(dirname "$f")" ] && [ ! -e "$f" ]; then
        run install -m 644 ${json.generate (baseNameOf rel) data} "$f"
      fi
    '') plugins.seeds
  );
in
{
  programs.obsidian = {
    enable = true;

    vaults = lib.listToAttrs (
      map (
        rel:
        lib.nameValuePair (vaultName rel) {
          target = rel;
          settings = vaultSettings;
        }
      ) vars.vaults
    );
  };

  # only empty vaults get seeded, a vault that already has notes is never touched
  home.activation.seedVault = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for rel in ${vaultList}; do
      vault="$HOME/$rel"
      if [ ! -e "$vault/.rice-seeded" ]; then
        if [ -z "$(find "$vault" -name '*.md' -print -quit 2>/dev/null)" ]; then
          run mkdir -p "$vault"
          run cp -rn --no-preserve=mode ${./seed}/. "$vault"/
          run mkdir -p "$vault/Inbox" "$vault/Attachments" "$vault/Daily"
        fi
        run touch "$vault/.rice-seeded"
      fi
    done
  '';

  home.activation.seedVaultExtra = lib.hm.dag.entryAfter [ "seedVault" ] ''
    for rel in ${vaultList}; do
      vault="$HOME/$rel"
      if [ ! -e "$vault/.rice-seeded-v2" ]; then
        run mkdir -p "$vault"
        run cp -r --update=none --no-preserve=mode ${./seed-v2}/. "$vault"/ || true
        run touch "$vault/.rice-seeded-v2"
      fi
    done
  '';

  home.activation.seedObsidianData = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    for rel in ${vaultList}; do
      vault="$HOME/$rel"
      ${seedData}
    done
  '';
}
