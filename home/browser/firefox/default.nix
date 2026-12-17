{
  lib,
  vars,
  theme,
  ...
}:
let
  inherit (vars) username;

  dim = "0.55";

  # both extensions are listed, the browser skips whichever file is missing
  wallpaperLayer = lib.concatMapStrings (
    ext: '', url("file://${vars.wallpaper}.${ext}") center / cover no-repeat fixed''
  ) [ "png" "jpg" ];

  startPageCss = ''
    @-moz-document url("about:home"), url("about:newtab"), url("about:blank") {
      body {
        background:
          linear-gradient(rgba(6, 6, 8, ${dim}), rgba(6, 6, 8, ${dim}))${wallpaperLayer} !important;
      }
    }

    @-moz-document url("about:home"), url("about:newtab") {
      .logo-and-wordmark::after {
        content: "${username}";
        color: ${theme.ui.accent};
        font-size: 32px;
        letter-spacing: 4px;
        text-shadow: 2px 2px 0 #060608;
      }
    }
  '';
in
{
  programs.firefox = {
    enable = true;

    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DisableFeedbackCommands = true;
      DisableProfileImport = true;
      DontCheckDefaultBrowser = true;
      NoDefaultBookmarks = true;
      OverrideFirstRunPage = "";
      OverridePostUpdatePage = "";
      NewTabPage = true;

      Homepage = {
        URL = "about:home";
        StartPage = "homepage";
      };

      EnableTrackingProtection = {
        Value = true;
        Cryptomining = true;
        Fingerprinting = true;
        EmailTracking = true;
      };

      FirefoxHome = {
        Search = true;
        SponsoredTopSites = false;
        Highlights = false;
        Pocket = false;
        SponsoredPocket = false;
        Snippets = false;
      };

      UserMessaging = {
        ExtensionRecommendations = false;
        FeatureRecommendations = false;
        MoreFromMozilla = false;
        SkipOnboarding = true;
        UrlbarInterventions = false;
        WhatsNew = false;
      };

      ExtensionSettings."uBlock0@raymondhill.net" = {
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
        installation_mode = "force_installed";
      };
    };

    profiles.default = {
      id = 0;
      isDefault = true;
      name = "default";

      settings = {
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "browser.tabs.allow_transparent_browser" = true;
        "svg.context-properties.content.enabled" = true;
        "layout.css.has-selector.enabled" = true;

        "browser.compactmode.show" = true;
        "browser.uidensity" = 1;
        "browser.tabs.inTitlebar" = 0;
        "browser.toolbars.bookmarks.visibility" = "never";
        "browser.theme.toolbar-theme" = 0;
        "browser.theme.content-theme" = 0;
        "ui.systemUsesDarkTheme" = 1;

        "browser.tabs.tabmanager.enabled" = false;
        "browser.urlbar.suggest.topsites" = false;
        "browser.urlbar.suggest.trending" = false;
        "browser.urlbar.suggest.quicksuggest.sponsored" = false;
        "browser.urlbar.suggest.quicksuggest.nonsponsored" = false;
        "browser.urlbar.trimURLs" = true;
        "browser.urlbar.maxRichResults" = 6;
        "browser.urlbar.suggest.searches" = true;
        "browser.search.suggest.enabled" = true;

        "browser.newtabpage.enabled" = true;
        "browser.newtabpage.activity-stream.showSearch" = true;
        "browser.newtabpage.activity-stream.feeds.topsites" = true;
        "browser.newtabpage.activity-stream.topSitesRows" = 1;
        "browser.newtabpage.activity-stream.showSponsored" = false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
        "browser.newtabpage.activity-stream.feeds.section.topstories" = false;
        "browser.newtabpage.activity-stream.feeds.section.highlights" = false;
        "browser.newtabpage.activity-stream.feeds.weatherfeed" = false;
        "browser.newtabpage.activity-stream.system.showWeather" = false;
        "browser.newtabpage.pinned" = builtins.toJSON [
          {
            url = "https://github.com";
            label = "github";
          }
          {
            url = "https://www.youtube.com";
            label = "youtube";
          }
          {
            url = "https://search.nixos.org/packages";
            label = "nix pkgs";
          }
          {
            url = "https://wiki.nixos.org";
            label = "nixos wiki";
          }
        ];

        "browser.aboutConfig.showWarning" = false;
        "browser.shell.checkDefaultBrowser" = false;
        "browser.tabs.warnOnClose" = false;
        "browser.download.panel.shown" = true;
        "findbar.highlightAll" = true;

        "dom.ipc.processCount" = 4;
        "browser.tabs.unloadOnLowMemory" = true;
        "browser.sessionstore.interval" = 60000;
        "media.ffmpeg.vaapi.enabled" = true;
        "general.smoothScroll" = true;
        "general.smoothScroll.msdPhysics.enabled" = true;
        "apz.overscroll.enabled" = true;

        "privacy.donottrackheader.enabled" = true;
        "datareporting.healthreport.uploadEnabled" = false;
        "extensions.pocket.enabled" = false;
      };

      search = {
        force = true;
        default = "google";
        privateDefault = "ddg";
        order = [
          "ddg"
          "google"
        ];

        engines = {
          "Nix Packages" = {
            urls = [
              {
                template = "https://search.nixos.org/packages";
                params = [
                  {
                    name = "type";
                    value = "packages";
                  }
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            definedAliases = [ "@np" ];
          };
          "NixOS Options" = {
            urls = [
              {
                template = "https://search.nixos.org/options";
                params = [
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            definedAliases = [ "@no" ];
          };
        };
      };

      userChrome = builtins.readFile ./chrome/userChrome.css;
      userContent = builtins.readFile ./chrome/userContent.css + startPageCss;
    };
  };
}
