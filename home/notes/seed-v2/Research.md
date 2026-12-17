---
tags: [moc, research]
---
# Research

Pusat riset. Dari pertanyaan, ke sumber, ke catatan sendiri.

## Alur
1. Cari di web tanpa keluar dari Obsidian: blok kata di catatan, klik kanan, lalu search (Surfing).
2. Simpan sumber lewat template `Templates/Source`, satu sumber satu catatan.
3. Tulis ringkasan dan pikiran sendiri, lalu tautkan ke catatan lain dengan `[[ ]]`.
4. Tanya Copilot untuk merangkum atau mencari celah di vault.
5. Lihat Brain Graph untuk menemukan catatan yang belum terhubung.

## Sumber
```dataview
TABLE author, status, created
FROM #source
SORT created DESC
```

## Belum dibaca
```dataview
LIST
FROM #source
WHERE status = "unread"
```

Terkait: [[Home]] · [[Learning]] · [[Ideas]] · [[Writing]]
