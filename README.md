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
│   ├── core/                    ← boot · nix · users · shell (fish) · paket cli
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
│   ├── editor/neovim/           ← plugin via nix, konfigurasi lua di lua/rice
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
upd         # rebuild + switch, lalu tampilkan diff paket lewat nvd
upgrade     # nix flake update + upd
mkcd dir    # mkdir -p lalu cd
nix fmt     # rapikan semua file .nix
```

> flake hanya melihat file yang sudah di-track git.
> setelah menambah / memindah file: `git add -A` dulu, baru `upd`.

---

## fish

- palet warna, prompt, dan greeting ada di `modules/core/shell.nix`; semua warna dari satu tabel `c`.
- greeting tidak memanggil program luar (kernel dan uptime dibaca dari `/proc`), jadi shell cepat muncul.
- baris kosong antar prompt dicetak setelah tiap perintah selesai, jadi resize / `ctrl+l` tidak menambah baris kosong.
- `ctrl+r` riwayat, `ctrl+t` cari file, `alt+c` pindah folder lewat fzf (warna mengikuti palet ash).
- singkatan baru: `lg` lazygit, `gb` `gco` `gsw` `gpl` `gcm` `gds` untuk git, `nb` nix build, `nd` nix develop.

---

## notifikasi (dunst)

dunst jalan sebagai service user dan ikut start bersama sesi. tes: `notify-send -u normal "halo" "tes dunst"`
(`-u low` / `-u critical` buat urgensi lain). mode fullscreen: notifikasi biasa ditahan sampai keluar fullscreen,
yang critical tetap tampil.

| keybind (dwm)            | aksi                        |
| ------------------------ | --------------------------- |
| `mod + n`                | tutup notifikasi teratas    |
| `mod + shift + n`        | tutup semua                 |
| `mod + ctrl + n`         | munculkan lagi dari riwayat |
| `mod + ctrl + shift + n` | toggle do not disturb       |

---

## python + mediapipe

`mediapipe` tidak ada di nixpkgs, jadi dipasang per project lewat uv.
`nix-ld` di `modules/core/dev.nix` menyediakan library sistem untuk wheel biner.

```sh
uv venv --python 3.12
source .venv/bin/activate
uv pip install mediapipe opencv-python pyautogui
```
