{
  lib,
  pkgs,
  vars,
  theme,
  ...
}:
let
  banner = ../../assets/ascii-art.txt;
  inherit (vars) repo;

  # fish and fzf want colors without the leading #
  c = lib.mapAttrs (_: lib.removePrefix "#") theme.ui;

  rgb =
    hex:
    let
      byte = i: toString (lib.fromHexString (builtins.substring i 2 (lib.removePrefix "#" hex)));
    in
    "38;2;${byte 0};${byte 2};${byte 4}";

  ezaColors = lib.concatStringsSep ":" (
    lib.mapAttrsToList (key: color: "${key}=${rgb color}") {
      di = theme.ui.accent;
      ln = theme.ui.bright;
      ex = theme.ui.green;
      da = theme.ui.dim;
      uu = theme.ui.mute;
      un = theme.ui.mute;
      gu = theme.ui.mute;
      gn = theme.ui.mute;
      hd = theme.ui.mute;
    }
  );

  fishVars = {
    fish_color_normal = c.text;
    fish_color_command = c.accent;
    fish_color_keyword = c.accent;
    fish_color_param = c.param;
    fish_color_option = c.param;
    fish_color_quote = c.green;
    fish_color_error = c.red;
    fish_color_comment = c.dim;
    fish_color_operator = c.bright;
    fish_color_redirection = c.mute;
    fish_color_end = c.mute;
    fish_color_escape = c.bright;
    fish_color_cwd = c.accent;
    fish_color_cwd_root = c.red;
    fish_color_valid_path = "--underline";
    fish_color_user = c.green;
    fish_color_host = c.accent;
    fish_color_autosuggestion = c.ghost;
    fish_color_search_match = "--background=${c.surface}";
    fish_color_selection = "--background=${c.surface}";
    fish_color_history_current = "--bold";

    fish_pager_color_prefix = "${c.accent} --bold";
    fish_pager_color_completion = c.text;
    fish_pager_color_description = c.dim;
    fish_pager_color_progress = "${c.mute} --background=${c.surface}";
    fish_pager_color_selected_background = "--background=${c.surface}";

    __fish_git_prompt_showdirtystate = "1";
    __fish_git_prompt_showcolorhints = "1";
    __fish_git_prompt_char_dirtystate = "*";
    __fish_git_prompt_char_stagedstate = "+";
    __fish_git_prompt_char_invalidstate = "!";
    __fish_git_prompt_color_branch = c.mute;
    __fish_git_prompt_color_dirtystate = c.yellow;
    __fish_git_prompt_color_stagedstate = c.green;
    __fish_git_prompt_color_invalidstate = c.red;
  };

  setVars = lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "set -g ${k} ${v}") fishVars);

  fzfColors = lib.concatStringsSep "," [
    "bg+:#${c.surface}"
    "fg:#${c.text}"
    "fg+:#${c.text}"
    "hl:#${c.accent}"
    "hl+:#${c.accent}"
    "prompt:#${c.accent}"
    "pointer:#${c.bright}"
    "marker:#${c.green}"
    "info:#${c.dim}"
    "border:#${c.dim}"
    "spinner:#${c.mute}"
    "header:#${c.mute}"
  ];

  functions = import ./functions.nix {
    inherit c banner repo;
    inherit (vars) keep;
  };

  functionFile = name: body: pkgs.writeText "${name}.fish" "function ${name}\n${body}end\n";

  installFunctions = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      name: body: "cp ${functionFile name body} $out/share/fish/vendor_functions.d/${name}.fish"
    ) functions
  );

  fishFunctions = pkgs.runCommand "fish-functions" { } ''
    mkdir -p $out/share/fish/vendor_functions.d
    ${installFunctions}
  '';
in
{
  programs.fish = {
    enable = true;
    useBabelfish = true;
    generateCompletions = false;

    shellAliases = {
      c = "clear";
      "..." = "cd ../..";
      ".." = "cd ..";
      cdn = "cd ${repo}";
      cdp = "cd ~/Project";

      ls = "eza --icons --group-directories-first";
      ll = "eza -l --icons --git --group-directories-first";
      la = "eza -la --icons --git --group-directories-first";
      lt = "eza --tree --level=2 --icons";

      upvol = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+";
      downvol = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
    };

    shellAbbrs = {
      v = "nvim";
      lg = "lazygit";
      g = "git";
      ga = "git add";
      gb = "git branch";
      gc = "git commit";
      gcm = "git commit -m";
      gco = "git checkout";
      gd = "git diff";
      gds = "git diff --staged";
      gl = "git log --oneline --graph";
      gp = "git push";
      gpl = "git pull";
      gs = "git status -sb";
      gsw = "git switch";
      nb = "nix build";
      nd = "nix develop";
      ud = "upd --dry";
      uc = "upd --clean";
    };

    interactiveShellInit = ''
      ${setVars}

      set -gx EZA_COLORS "${ezaColors}"
      set -gx FZF_DEFAULT_COMMAND "fd --type f --hidden --follow --exclude .git"
      set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
      set -gx FZF_ALT_C_COMMAND "fd --type d --hidden --follow --exclude .git"
      set -gx FZF_DEFAULT_OPTS "--height=40% --layout=reverse --border=rounded --info=inline --color=${fzfColors}"

      # postexec keeps redraws from adding blank lines, the gap only prints after a command
      function __blank_line --on-event fish_postexec
        echo
      end
    '';
  };

  programs.fzf.keybindings = true;

  environment.systemPackages = [ fishFunctions ];

  users.defaultUserShell = pkgs.fish;
}
