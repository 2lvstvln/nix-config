# user.name and user.email are left out on purpose, set them with `git config --global`
{ theme, ... }:
{
  programs.git = {
    enable = true;
    lfs.enable = true;

    ignores = [
      ".direnv/"
      "result"
      "result-*"
      ".cache/"
      "*.swp"
    ];

    settings = {
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      fetch.prune = true;
      rebase.autoStash = true;
      rerere.enabled = true;
      diff.algorithm = "histogram";
      merge.conflictStyle = "zdiff3";
      branch.sort = "-committerdate";
      column.ui = "auto";
      help.autocorrect = "prompt";
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      line-numbers = true;
      side-by-side = false;
      syntax-theme = "base16";
      file-style = "bold ${theme.ui.accent}";
      hunk-header-style = "file line-number syntax";
      hunk-header-decoration-style = "${theme.ui.dim} box";
    };
  };

  programs.lazygit = {
    enable = true;
    settings = {
      gui = {
        nerdFontsVersion = "3";
        showRandomTip = false;
        theme = {
          activeBorderColor = [
            theme.ui.accent
            "bold"
          ];
          inactiveBorderColor = [ theme.ui.dim ];
          selectedLineBgColor = [ theme.ui.surface ];
          optionsTextColor = [ theme.ui.mute ];
        };
      };
      git.paging = {
        colorArg = "always";
        pager = "delta --dark --paging=never";
      };
    };
  };
}
