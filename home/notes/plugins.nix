{ lib, pkgs }:
let
  fetchAsset =
    {
      id,
      repo,
      tag,
      file,
      hash,
    }:
    pkgs.fetchurl {
      name = "${id}-${file}";
      url = "https://github.com/${repo}/releases/download/${tag}/${file}";
      inherit hash;
    };

  # passing the plugin id through lets home-manager skip reading manifest.json at eval time
  mkPlugin =
    {
      id,
      repo,
      tag,
      hashes,
    }:
    pkgs.runCommandLocal "obsidian-plugin-${id}-${tag}" { passthru.manifestId = id; } ''
      mkdir -p $out
      ${lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          file: hash: "cp ${fetchAsset { inherit id repo tag file hash; }} $out/${file}"
        ) hashes
      )}
    '';

  catalog = {
    brain-graph = {
      repo = "HernanJr0/brain-graph";
      tag = "1.2.0";
      hashes = {
        "main.js" = "sha256-b6XpjhfoYJFcQZhZgBvDC7wUla4mr3RVbtYHz+jybzo=";
        "manifest.json" = "sha256-oDkQwiFUsEgKEyoyzg+vczROycq8C4uq7YJsGR8UwME=";
        "styles.css" = "sha256-YEnpzHD7y5SgrPcvqollmrhPb+05oJEDm9ArwWU53v0=";
      };
    };

    typewriter-mode = {
      repo = "davisriedel/obsidian-typewriter-mode";
      tag = "1.6.1";
      hashes = {
        "main.js" = "sha256-cJw6L9D8xnbpNMQDu1ify+dSxIOh0wZqwflycLu6ttI=";
        "manifest.json" = "sha256-yxG70hw3HLAd3mLCWKUvmYWertXCmtvMp+5REvtikbs=";
        "styles.css" = "sha256-ndaqGNf2LHshLx4/l4aXyXblLYgP6LMw/w3FMwF3HEU=";
      };
    };

    omnisearch = {
      repo = "scambier/obsidian-omnisearch";
      tag = "1.32.0";
      hashes = {
        "main.js" = "sha256-JzTWTU5IN3P3kh/QcQBzUZVF9yyJ9yyqnpaz6useleo=";
        "manifest.json" = "sha256-Dkj4envOImw5h4J2D1LAuJKqo5bNWnYvSKIAx+d5Ah8=";
        "styles.css" = "sha256-xqVrGhj/hn8S67s6E5BgoklwQoHhtEkAP/SHlpYhouY=";
      };
    };

    surfing = {
      repo = "PKM-er/Obsidian-Surfing";
      tag = "1.0.0";
      hashes = {
        "main.js" = "sha256-4r5/Y8mPn3DbsSPgVwV0YgURLvU7bGfBE8JgiOYyP+g=";
        "manifest.json" = "sha256-ElZM63KUllTodhD47ppFW2Z9f3rYuXgwEh3PbdOLYwY=";
        "styles.css" = "sha256-IYAG4bC79y1CdPW9yWCVCOBMrigwbw01ctag9ILp+CA=";
      };
    };

    copilot = {
      repo = "logancyang/obsidian-copilot";
      tag = "4.1.2";
      hashes = {
        "main.js" = "sha256-0ebTlCmaqkV8IWZ2pJ45R8JfRks04ToQJGtDcbkhKwU=";
        "manifest.json" = "sha256-SBDyl205iYJFHmcqE6xoyrI0J3ewP/hAurWxjklYRUE=";
        "styles.css" = "sha256-Sbpeg6PXFt1lIMgS+GFKUBSbo024Z4yIf2vJeT6z+30=";
      };
    };

    dataview = {
      repo = "blacksmithgu/obsidian-dataview";
      tag = "0.5.70";
      hashes = {
        "main.js" = "sha256-a7HPcBCvrYMOc1dfyg4r+9MnnFYuPZ0k8tL0UWHrfQA=";
        "manifest.json" = "sha256-kjXbRxEtqBuFWRx57LmuJXTl5yIHBW6XZHL5BhYoYYU=";
        "styles.css" = "sha256-MwbdkDLgD5ibpyM6N/0lW8TT9DQM7mYXYulS8/aqHek=";
      };
    };

    homepage = {
      repo = "mirnovov/obsidian-homepage";
      tag = "4.6.0";
      hashes = {
        "main.js" = "sha256-nGxesJFKHVB645Hdue8F7v/NVrcw7WZ5p3VccvyrovY=";
        "manifest.json" = "sha256-UZeDxakT1ONZGxzJiW2EvI1eSiEM8DLZL6vgzq9tcxw=";
        "styles.css" = "sha256-vzRt70bmYmRGxUmD9+bOR3W4SwEVnNBGMB6b5cNAdYk=";
      };
    };

    smart-connections = {
      repo = "brianpetro/obsidian-smart-connections";
      tag = "4.7.2";
      hashes = {
        "main.js" = "sha256-9bHgRelCent//EPNRrp+C5IjrcyFYDfU4Fcdx6nAgIM=";
        "manifest.json" = "sha256-eBUGV1vAJvlJI3ibA3chSQiInkrhMok5HQ6UxYcn+jI=";
        "styles.css" = "sha256-WJL1iRVrKQeGQlE65W7R5RPrmwS2zk/Yn7rN05W/ZYA=";
      };
    };
  };

  # written once, only when the file is missing, so the obsidian ui can still save changes
  seeds = {
    "plugins/brain-graph/data.json" = {
      settingsVersion = 3;
      mode = "3d";
      appearance = "dark";
      groupBy = "links";
      showOrphans = true;
      showCortex = true;
      surface = false;
      dof = true;
      glow = true;
      hubLabels = true;
      hoverPulses = true;
      ambientPulses = true;
      ambientCount = 30;
      idleAnimation = true;
      idleOrbit = true;
      nodeSize = 1;
      palette = "nebula";
      regionColors = [ ];
      colorRules = [ ];
      colorProperty = "color";
    };

    # flat keys on purpose: without a "general" key the plugin migrates them itself
    "plugins/typewriter-mode/data.json" = {
      isTypewriterScrollEnabled = true;
      typewriterOffset = 0.45;
      isHighlightCurrentLineEnabled = true;
      isDimUnfocusedEnabled = true;
      dimmedOpacity = 0.28;
      isRestoreCursorPositionEnabled = true;
      isAnnounceUpdatesEnabled = false;
    };

    "hotkeys.json" = {
      "brain-graph:open" = [
        {
          modifiers = [
            "Mod"
            "Shift"
          ];
          key = "G";
        }
      ];
      "omnisearch:show-modal" = [
        {
          modifiers = [
            "Mod"
            "Shift"
          ];
          key = "O";
        }
      ];
      "app:toggle-left-sidebar" = [
        {
          modifiers = [ "Mod" ];
          key = "\\";
        }
      ];
      "app:toggle-right-sidebar" = [
        {
          modifiers = [
            "Mod"
            "Shift"
          ];
          key = "\\";
        }
      ];
    };
  };
in
{
  inherit seeds;
  packages = lib.mapAttrs (id: spec: mkPlugin (spec // { inherit id; })) catalog;
}
