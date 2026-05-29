# Flutter Pertemuan 6-9 - Camera Api & Notifikasi Lokal

2311102055 - Wildan Daffa' Hakim Putra Antara

## Fitur

1. **Ambil Foto dari Kamera (Camera API)** — Membuka kamera perangkat secara langsung menggunakan `camera` package. Menampilkan live preview dan tombol shutter custom.
2. **Pilih Foto dari Galeri (image_picker)** — Membuka galeri foto perangkat untuk memilih gambar.
3. **Notifikasi Lokal** — Menampilkan notifikasi setelah foto berhasil diambil/dipilih menggunakan `flutter_local_notifications`.

## Dependencies

- `camera` — Camera API langsung untuk live preview dan pengambilan foto.
- `image_picker` — Untuk memilih foto dari galeri.
- `flutter_local_notifications` — Untuk menampilkan notifikasi lokal.

---

## Penjelasan Widget

### 1. Halaman Utama (`PhotoPage`)

Halaman utama aplikasi yang menampilkan 2 tombol (Buka Kamera & Pilih dari Galeri) serta area preview foto. Menggunakan `Scaffold` dengan `AppBar`, `SingleChildScrollView`, dan `Column` untuk menyusun layout secara vertikal.

![Halaman Utama](out/home.png)

---

### 2. `CameraPreview` — Live Preview Kamera (Camera API)

Halaman kamera custom (`CameraScreen`) yang menggunakan `CameraController` dari `package:camera`. Menampilkan live feed kamera secara real-time dan tombol shutter (`IconButton.filled`) untuk mengambil foto. Foto diambil menggunakan `CameraController.takePicture()` dan hasilnya dikembalikan ke halaman utama via `Navigator.pop`.

![Camera Live Preview](out/cam_live_api.png)

---

### 3. Hasil Foto dari Kamera

Setelah foto diambil dari Camera API, foto ditampilkan di area preview halaman utama menggunakan `Image.file` dengan `BoxFit.cover` agar gambar memenuhi container tanpa distorsi.

![Hasil Foto Kamera](out/result_cam.png)

---

### 4. `ImagePicker` — Pilih Foto dari Galeri

Tombol "Pilih dari Galeri" menggunakan `ImagePicker` dengan `ImageSource.gallery` untuk membuka file picker sistem dan memilih foto dari galeri perangkat.

![File Picker Galeri](out/filepicker_image_show.png)

---

### 5. Hasil Foto dari Galeri

Setelah foto dipilih dari galeri, foto ditampilkan di area preview halaman utama menggunakan widget `Image.file` yang sama seperti hasil kamera.

![Hasil Foto Galeri](out/result_picker.png)

---

### 6. `FlutterLocalNotificationsPlugin` — Notifikasi Lokal

Plugin yang diinisialisasi di `main()` untuk menampilkan notifikasi lokal. Setelah foto berhasil diambil (dari kamera maupun galeri), notifikasi muncul dengan pesan konfirmasi. Dikonfigurasi dengan `AndroidNotificationDetails` (channel, importance, priority) dan `DarwinNotificationDetails` untuk iOS.

![Notifikasi Lokal](out/notif.png)

---

## Cara Menjalankan

```bash
flutter pub get
flutter run
```

## Struktur Kode

```
lib/
└── main.dart          # Seluruh logic aplikasi (MyApp, PhotoPage, CameraScreen, notifikasi)
```
