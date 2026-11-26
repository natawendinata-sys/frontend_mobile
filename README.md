# Jelajah Mobile

Aplikasi Flutter untuk reservasi wisata. Dashboard dan menu setelah login
ditentukan oleh `data.user.role` dari API.

## Menjalankan aplikasi

Pastikan backend reservasi wisata berjalan dan dapat dijangkau dari perangkat.
Sesuaikan `baseUrl` di `lib/config/api_config.dart`:

- Perangkat fisik memakai alamat IP komputer backend pada jaringan Wi-Fi yang
  sama, misalnya `http://10.10.10.82:8001`.
- Android Emulator dapat memakai `http://10.0.2.2:8001` jika backend berjalan
  pada komputer yang sama.

Dari PowerShell di folder proyek:

```powershell
flutter pub get
flutter devices
flutter run
```

Admin dapat mengelola kategori, destinasi, jadwal, pengguna, pemesanan, dan
tiket, serta melihat transaksi. Pengunjung dapat menjelajah jadwal, memesan dan
membatalkan tiket, melihat riwayat, serta mengelola profil dan password.

## Validasi dan build

```powershell
flutter analyze
flutter test
flutter build apk --debug
```
