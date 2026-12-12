{
  config,
  lib,
  pkgs,
  ...
}:
let
  banner = ../../assets/ascii-art.txt;
  repo = "~/nix-config";

  c = {
    text = "d4d4da";
    param = "b4b4bd";
    bright = "dfe6ee";
    accent = "a8c0d6";
    green = "8fa88f";
    red = "c27a7a";
    yellow = "c4b28a";
    mute = "8e8e99";
    dim = "5c5c66";
    ghost = "4a4a54";
    surface = "2a2a31";
  };

  fishColors = {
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

    __fish_git_prompt_show_informative_status = "1";
    __fish_git_prompt_hide_untrackedfiles = "1";
    __fish_git_prompt_showupstream = "none";
    __fish_git_prompt_color_branch = c.mute;
    __fish_git_prompt_color_dirtystate = c.yellow;
    __fish_git_prompt_color_stagedstate = c.green;
    __fish_git_prompt_color_invalidstate = c.red;
  };

  setColors = lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "set -g ${k} ${v}") fishColors);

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
in
{
  programs.fish = {
    enable = true;
    useBabelfish = true;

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

      upvol = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";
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
    };

    interactiveShellInit = ''
      ${setColors}

      set -gx EZA_COLORS "di=38;2;168;192;214:ln=38;2;223;230;238:ex=38;2;143;168;143:da=38;2;92;92;102:uu=38;2;142;142;153:un=38;2;142;142;153:gu=38;2;142;142;153:gn=38;2;142;142;153:hd=38;2;142;142;153"
      set -gx FZF_DEFAULT_COMMAND "fd --type f --hidden --follow --exclude .git"
      set -gx FZF_DEFAULT_OPTS "--height=40% --layout=reverse --border=rounded --info=inline --color=${fzfColors}"

      if functions -q fzf_key_bindings
        fzf_key_bindings
      end

      function upd
        set -l prev (readlink /run/current-system)
        sudo nixos-rebuild switch --flake ${repo}#${config.networking.hostName} $argv
        and nvd diff $prev /run/current-system
      end

      function upgrade
        nix flake update --flake ${repo}
        and upd $argv
      end

      function mkcd
        mkdir -p $argv[1]
        and cd $argv[1]
      end

      function __uptime_short
        read -l secs rest </proc/uptime
        set -l t (math "floor($secs)")
        set -l d (math "floor($t / 86400)")
        set -l h (math "floor(($t % 86400) / 3600)")
        set -l m (math "floor(($t % 3600) / 60)")
        if test $d -gt 0
          echo "$d"d "$h"h "$m"m
        else if test $h -gt 0
          echo "$h"h "$m"m
        else
          echo "$m"m
        end
      end

      function fish_greeting
        set -q NVIM; and return

        # wrapping would break the art, so narrow terminals only get the info line
        if set -q COLUMNS; and test "$COLUMNS" -ge 110
          set -l fade ${c.bright} d4dee9 c9d7e4 becfe0 b3c8db ${c.accent} 95a8bc 8291a2 707988 5d626e ${c.ghost}
          set -l n (count $fade)
          set -l i 0
          echo
          for line in (string split \n <${banner})
            set i (math $i + 1)
            set_color $fade[(math "min($i, $n)")]
            echo "  $line"
          end
        end

        read -l kernel </proc/sys/kernel/osrelease
        set_color ${c.dim}
        echo
        echo "  $USER@$hostname   $kernel   "(__uptime_short)
        echo
        set_color normal
      end

      # redraws must not add blank lines, so the gap is printed after each command
      function __blank_line --on-event fish_postexec
        echo
      end

      function fish_prompt
        set -l last_status $status

        set_color -o ${c.accent}
        echo -n (prompt_pwd)

        set_color ${c.mute}
        echo -n (fish_git_prompt " (%s)")

        if set -q IN_NIX_SHELL
          set_color ${c.dim}
          echo -n " " \uf313
        end

        echo
        if test $last_status -eq 0
          set_color -o ${c.green}
        else
          set_color -o ${c.red}
        end
        echo -n "❯ "
        set_color normal
      end

      function fish_right_prompt
        set -l last_status $status

        if test $last_status -ne 0
          set_color ${c.red}
          echo -n "✘ $last_status "
        end

        if set -q CMD_DURATION; and test "$CMD_DURATION" -gt 2000
          set_color ${c.dim}
          set -l secs (math "floor($CMD_DURATION / 1000)")
          if test $secs -ge 60
            echo -n (math "floor($secs / 60)")"m "(math "$secs % 60")"s"
          else
            echo -n (math -s1 "$CMD_DURATION / 1000")"s"
          end
        end

        set_color normal
      end
    '';
  };

  users.defaultUserShell = pkgs.fish;
}
