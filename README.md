# Profile Camera App

Aplikasi Flutter sederhana untuk memilih atau mengambil foto profil dengan
`image_picker`. Path file disimpan di `SharedPreferences` menggunakan key
`profile_image_path`.

## Menjalankan aplikasi

Pastikan Flutter dan perangkat/emulator Android sudah tersedia, lalu jalankan:

```shell
flutter pub get
flutter run
```

## Package

- `image_picker`: memilih gambar dari galeri atau kamera.
- `shared_preferences`: menyimpan path gambar profil.

## Menguji fitur

Jalankan `flutter test` untuk tes widget. Pada aplikasi, tekan tombol kamera
pada avatar, lalu pilih **Gallery** atau **Camera**. Android tidak memerlukan
permission kamera atau penyimpanan tambahan untuk alur pemilihan gambar ini.

Foto tersimpan selama file pada path yang dipilih masih tersedia. Jika file
sudah tidak ada, aplikasi menampilkan avatar default dan menghapus path yang
tidak berlaku dari preferensi.
