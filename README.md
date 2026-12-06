# Lari Kucing (mini game Godot)

Endless runner kecil di Godot 4 - semua digambar dengan kode, tanpa aset gambar.

## Jalankan

Buka folder ini dengan Godot 4.7+ (Import → `project.godot`) lalu tekan F5.

## Kontrol

- **Spasi / klik / sentuh** - lompat
- Saat game over, tekan lagi untuk mengulang
- Skor bertambah otomatis; kecepatan makin lama makin cepat

## Isi

| File | Fungsi |
| --- | --- |
| `project.godot` | konfigurasi project (GL Compatibility - cocok untuk perangkat lemah) |
| `main.tscn` | scene utama (satu node + script) |
| `game.gd` | seluruh logika: menu, fisika, rintangan, skor, SFX prosedural, gambar |

## Fitur

- Menu pembuka + ulang setelah game over
- Skor terbaik tersimpan antar sesi (`user://lari_kucing.cfg`)
- SFX dibuat prosedural (`AudioStreamWAV` dari gelombang sinus) - tanpa file aset
- Kecepatan naik terus, milestone skor 100 diberi bunyi
- Layar bergetar saat menabrak

## Ekspor ke web / HP

1. Godot: **Editor → Manage Export Templates** (unduh template sesuai versi).
2. **Project → Export → Add… → Web**, lalu *Export Project* ke folder `build/web`.
3. Jalankan server lokal di folder hasil ekspor, mis.:
   `python -m http.server 8080` lalu buka `http://localhost:8080`.

## Catatan

- Script sudah divalidasi dengan `godot --check-only` (sintaks OK).
- Belum dimainkan secara visual di sesi pengembangan ini; sesuaikan angka
  `GRAVITY`, `JUMP_VELOCITY`, dan `SPAWN` di `game.gd` untuk rasa yang kamu suka.
