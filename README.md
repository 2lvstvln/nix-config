# ❄️ nix-config

nixos + home manager
host: `schizophrenic` · user: `xicseism`

---

## struktur

```
nix-config/
├── flake.nix                    ← pintu masuk
├── flake.lock
│
├── hosts/
│   └── schizophrenic/           ← spesifik mesin: hostname, timezone, hardware
│
├── modules/                     ← nixos  (level sistem)
│   ├── core/                    ← boot · nix · performance · users · shell (fish) · paket cli
│   ├── hardware/                ← audio (pipewire + rtkit)
│   ├── vm/                      ← libvirt · virt-manager · qemu/kvm
│   └── desktop/
│       ├── dwm/                 ← window manager (config.h = keybind & warna)
│       ├── picom.nix            ← blur · transparan · rounded corner
│       ├── sddm.nix             ← layar login
│       ├── fonts.nix
│       ├── files.nix            ← dolphin / nautilus / mtp
│       ├── roblox.nix           ← sober (flatpak), dipasang otomatis sekali
│       └── apps.nix             ← dmenu, spotify, obs, discord, …
│
├── home/                        ← home manager  (level user)
│   ├── terminal/kitty.nix
│   ├── notifications/dunst.nix  ← notifikasi: palet ash, glass (blur lewat picom)
│   ├── browser/firefox/         ← pixel glass: policy, prefs, userchrome
│   │   └── chrome/              ·  userChrome.css · userContent.css
│   ├── editor/neovim/           ← plugin via nix, konfigurasi lua di lua/rice (wpm di statusline: rice/wpm.lua)
│   │                              (plugin berat di rice/late.lua, load setelah ui tampil)
│   ├── editor/vscodium.nix      ← vscodium: ekstensi, settings, clangd, formatter
│   └── editor/format.nix        ← style global: .clang-format, .prettierrc, config clangd
│
└── assets/
    ├── avatar.jpg               ← foto profil layar login
    ├── ascii-art-text.png       ← sumber gambar ascii
    └── ascii-art.txt            ← versi teks, dipakai sebagai greeting fish
```

aturan mainnya:

| mau apa                       | edit di mana                                               |
| ----------------------------- | ---------------------------------------------------------- |
| pasang aplikasi gui           | `modules/desktop/apps.nix`                                 |
| pasang tool cli               | `modules/core/packages.nix`                                |
| pasang bahasa / library dev   | `modules/core/dev.nix`                                     |
| ubah keybind / warna dwm      | `modules/desktop/dwm/config.h`                             |
| ubah blur / transparansi      | `modules/desktop/picom.nix`                                |
| ubah tampilan notifikasi      | `home/notifications/dunst.nix`                             |
| ubah greeting / prompt fish   | `modules/core/shell.nix` · `assets/ascii-art.txt`          |
| tampilan firefox              | `home/browser/firefox/chrome/userChrome.css`               |
| setting / policy firefox      | `home/browser/firefox/default.nix`                         |
| settings / ekstensi vscodium  | `home/editor/vscodium.nix`                                 |
| style format kode (c, js, …)  | `home/editor/format.nix`                                   |
| program baru milik user       | buat file di `home/…` lalu daftarkan di `home/default.nix` |
| setting nix (gc, cache, dll.) | `modules/core/nix.nix`                                     |
| matikan satu kategori modul   | comment satu baris di `modules/default.nix`                |

---

## pemakaian

```sh
upd         # git add -A, ringkasan file berubah, lalu nh os switch (tree build + diff paket)
upgrade     # upd --update (nix flake update lalu switch)
mkcd dir    # mkdir -p lalu cd
nix fmt     # rapikan semua file .nix
```

> flake hanya melihat file yang sudah di-track git, jadi `upd` sudah menjalankan `git add -A` sendiri

---

## rebuild (nh)

`upd` memakai `nh`: tree build live lewat nix-output-monitor, lalu diff versi paket (apa saja yang naik, turun, ditambah, dihapus) sebelum switch.
sebelum build, `upd` juga nampilin `git diff --stat` supaya kelihatan file config mana yang diubah
