# nix-config

nixos + home manager untuk host `schizophrenic`, user `xicseism`.

## struktur

```
nix-config/
├── flake.nix                       # pintu masuk, variabel user, host, wallpaper ada di sini
├── flake.lock                      # versi input yang dikunci
├── theme.nix                       # satu-satunya sumber warna dan opacity
│
├── hosts/
│   └── schizophrenic/
│       ├── default.nix             # hostname, timezone, stateVersion
│       ├── hardware-configuration.nix  # hasil nixos-generate-config
│       └── tuning.nix              # tuning khusus laptop ini: cpu, gpu, disk
│
├── modules/                        # level sistem (nixos)
│   ├── default.nix                 # daftar modul yang aktif
│   ├── system/
│   │   ├── boot.nix                # grub dan kernel
│   │   ├── nix.nix                 # setting nix, gc, nh
│   │   ├── performance.nix         # ram, zram, sysctl, earlyoom
│   │   ├── users.nix               # user dan grup
│   │   ├── audio.nix               # pipewire
│   │   └── virtualisation.nix      # libvirt dan podman
│   ├── desktop/
│   │   ├── xorg.nix                # x11, keyboard, touchpad
│   │   ├── dwm/                    # window manager
│   │   │   ├── default.nix         # build dwm dan autostart
│   │   │   ├── config.h            # keybind dan layout
│   │   │   └── status.nix          # isi bar kanan: volume, baterai, jam
│   │   ├── picom.nix               # blur dan transparansi
│   │   ├── sddm.nix                # login screen
│   │   ├── fonts.nix               # font
│   │   ├── files.nix               # file manager
│   │   ├── apps.nix                # aplikasi gui
│   │   └── games.nix               # steam, lutris, roblox
│   ├── shell/
│   │   ├── default.nix             # fish: alias, abbr, warna
│   │   └── functions.nix           # fungsi fish: upd, nclean, prompt, greeting
│   └── dev/
│       ├── default.nix             # nix-ld, direnv, java, variabel env
│       ├── languages.nix           # toolchain bahasa pemrograman
│       └── tools.nix               # tool cli dan dev
│
├── home/                           # level user (home manager)
│   ├── default.nix                 # daftar modul home
│   ├── appearance.nix              # gtk, cursor, ikon
│   ├── git.nix                     # git, delta, lazygit
│   ├── terminal/
│   │   └── alacritty.nix
│   ├── desktop/
│   │   └── rofi.nix                # launcher
│   ├── notifications/
│   │   └── dunst.nix
│   ├── apps/
│   │   ├── nautilus.nix            # tema nautilus
│   │   ├── mpv.nix                 # decode video lewat gpu
│   │   └── qbittorrent.nix         # tema qbittorrent
│   ├── browser/
│   │   └── firefox/                # policy, pengaturan, userChrome dan userContent
│   ├── editor/
│   │   ├── neovim/                 # plugin lewat nix, konfigurasi lua di lua/rice
│   │   ├── vscodium.nix
│   │   └── format.nix              # editorconfig, clang-format, prettier, dll
│   └── notes/
│       ├── obsidian.nix            # vault, tema, pengaturan
│       ├── plugins.nix             # plugin obsidian yang dipin per versi
│       ├── css.nix                 # css snippet obsidian
│       ├── seed/                   # isi awal vault
│       └── seed-v2/                # tambahan isi vault
│
└── assets/
    ├── avatar.jpg                  # foto profil di login screen
    ├── ascii-art.txt               # banner greeting fish
    └── ascii-art-text.png
```
