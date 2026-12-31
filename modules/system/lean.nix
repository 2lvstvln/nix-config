# each line trades a rarely used feature for less ram or a faster boot, delete it to get it back
{ pkgs, lib, ... }:
let
  # measures 30s after you run it, so the terminal can be closed and does not count
  cek-ram = pkgs.writeShellScriptBin "cek-ram" ''
    sudo ${pkgs.systemd}/bin/systemd-run --collect --on-active=30 --timer-property=AccuracySec=1s ${pkgs.writeShellScript "cek-ram-ukur" ''
      PATH=${
        lib.makeBinPath [
          pkgs.procps
          pkgs.coreutils
          pkgs.gawk
          pkgs.gnugrep
        ]
      }
      {
        free -m
        grep -E '^(AnonPages|Shmem|SUnreclaim|KernelStack|PageTables|Percpu):' /proc/meminfo
        grep -H . /sys/class/drm/card*/device/mem_info_gtt_used
        echo "--- pss (KiB)"
        for p in /proc/[0-9]*; do
          awk -v n="$(cat "$p/comm")" '/^Pss:/ { print $2, n }' "$p/smaps_rollup"
        done | sort -rn | head -15
      } >/tmp/ram.txt 2>/dev/null
    ''} && echo "tutup semua terminal, tunggu 1 menit, lalu: cat /tmp/ram.txt"
  '';
in
{
  environment.systemPackages = [ cek-ram ];

  # only needed for wwan modems and usb modem dongles, phone tethering works without it
  networking.modemmanager.enable = false;

  # text to speech for screen readers
  services.speechd.enable = false;

  # huge pages only for programs that ask, "always" pads the memory of small processes
  boot.kernelParams = [ "transparent_hugepage=madvise" ];

  documentation = {
    doc.enable = false;
    # fish turns this on, it copies and indexes every man page at each boot. only `man -k` needs it
    man.cache.generateAtRuntime = false;
  };
}
