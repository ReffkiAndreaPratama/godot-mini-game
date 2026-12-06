# Lari Kucing

![Godot](https://img.shields.io/badge/Godot-4.7-478cbf?logo=godotengine&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20Linux%20%7C%20macOS%20%7C%20Web-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

Endless runner kecil di Godot 4 - semua digambar dengan kode, tanpa aset gambar.

Kucing pink berlari di padang pastel: lompati rintangan hijau, bertahan selama mungkin, dan pecahkan skor terbaikmu. Semakin lama bertahan, permainan semakin cepat.

## Fitur

- Menu pembuka + ulang setelah game over
- Skor terbaik tersimpan antar sesi (`user://lari_kucing.cfg`)
- SFX dibuat prosedural (`AudioStreamWAV` dari gelombang sinus) - tanpa file aset
- Kecepatan naik terus, milestone skor 100 diberi bunyi
- Layar bergetar saat menabrak
- Seni prosedural: langit, awan, matahari, tanah, dan kucing semuanya digambar lewat `_draw()`

## Kebutuhan

- Godot 4.7 atau lebih baru (renderer GL Compatibility)

## Jalankan

Buka folder ini dengan Godot 4.7+ (Import -> `project.godot`) lalu tekan F5.

## Kontrol

- **Spasi / klik / sentuh** - lompat
- Saat game over, tekan lagi untuk mengulang
- Skor bertambah otomatis; kecepatan makin lama makin cepat

## Struktur proyek

| File | Fungsi |
| --- | --- |
| `project.godot` | konfigurasi project (GL Compatibility - cocok untuk perangkat lemah) |
| `main.tscn` | scene utama (satu node + script) |
| `game.gd` | seluruh logika: menu, fisika, rintangan, skor, SFX prosedural, gambar |

## Ekspor ke web / HP

1. Godot: **Editor -> Manage Export Templates** (unduh template sesuai versi).
2. **Project -> Export -> Add... -> Web**, lalu *Export Project* ke folder `build/web`.
3. Jalankan server lokal di folder hasil ekspor, mis.:
   `python -m http.server 8080` lalu buka `http://localhost:8080`.

## Catatan

- Script sudah divalidasi dengan `godot --check-only` (sintaks OK).
- Sesuaikan angka `GRAVITY`, `JUMP_VELOCITY`, dan `SPAWN` di `game.gd` untuk rasa yang kamu suka.

## Lisensi

MIT - lihat [LICENSE](LICENSE).
