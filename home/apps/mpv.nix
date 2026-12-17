{ ... }:
{
  # decode on the gpu, so video does not keep the cpu busy
  xdg.configFile."mpv/mpv.conf".text = ''
    hwdec=auto-safe
  '';
}
