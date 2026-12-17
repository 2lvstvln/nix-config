{
  c,
  banner,
  repo,
  keep,
}:
{
  upd = ''
    argparse -i u/update c/clean n/dry -- $argv
    or return 1

    git -C ${repo} add -A
    __change_tree ${repo}

    set -l action switch
    set -q _flag_dry; and set action build

    set -l flags
    set -q _flag_update; and set -a flags --update

    nh os $action $flags $argv
    or return $status

    if set -q _flag_clean
      nclean
    end
  '';

  upgrade = ''
    upd --update $argv
  '';

  nclean = ''
    nh clean all ${keep}
  '';

  mkcd = ''
    mkdir -p $argv[1]
    and cd $argv[1]
  '';

  __change_tree = ''
    set -l repo $argv[1]
    set -l git git -c core.quotepath=off -C $repo

    set -l added ($git diff --cached --name-only --no-renames --diff-filter=A)
    set -l removed ($git diff --cached --name-only --no-renames --diff-filter=D)

    set -l paths
    set -l plus 0
    set -l minus 0

    for row in ($git diff --cached --numstat --no-renames)
      set -l f (string split \t -- $row)
      set -l a $f[1]
      set -l d $f[2]
      # binary files report "-" instead of a count
      test "$a" = -; and set a 0
      test "$d" = -; and set d 0

      set -l mark "~"
      contains -- $f[3] $added; and set mark "+"
      contains -- $f[3] $removed; and set mark "-"

      set plus (math $plus + $a)
      set minus (math $minus + $d)
      set -a paths "$f[3]  $mark +$a -$d"
    end

    if test (count $paths) -eq 0
      set_color ${c.dim}
      echo "  no config changes"
      set_color normal
      return
    end

    set_color ${c.mute}
    echo
    echo -n "  changes  "
    set_color ${c.green}
    echo -n "+$plus "
    set_color ${c.red}
    echo -n "-$minus "
    set_color ${c.dim}
    echo "("(count $paths)" files)"

    printf "%s\n" $paths | command tree --fromfile -a -n --noreport . | while read -l line
      # tree prints the root as ".", the glyph prefix is everything before the name
      if test "$line" = "."
        set_color ${c.accent}
        echo "  "(path basename (path resolve $repo))
        continue
      end

      set -l parts (string match -r '^([│├└─ ]*)(.*)$' -- $line)
      set -l tail (string match -r '^(.*?)  ([+~-]) \+(\d+) -(\d+)$' -- $parts[3])

      set_color ${c.ghost}
      echo -n "  $parts[2]"

      if test (count $tail) -eq 0
        set_color ${c.mute}
        echo $parts[3]
        continue
      end

      set_color ${c.text}
      echo -n "$tail[2]  "
      switch $tail[3]
        case "+"
          set_color ${c.green}
        case "-"
          set_color ${c.red}
        case "*"
          set_color ${c.yellow}
      end
      echo -n "$tail[3] "
      set_color ${c.green}
      echo -n "+$tail[4] "
      set_color ${c.red}
      echo "-$tail[5]"
    end

    set_color normal
    echo
  '';

  __uptime_short = ''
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
  '';

  fish_greeting = ''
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
  '';

  fish_prompt = ''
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
  '';

  fish_right_prompt = ''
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
  '';
}
