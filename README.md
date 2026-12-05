# Smart Trash Node

Sistem pemantauan kapasitas tempat sampah dan manajemen pengangkutan sampah berbasis IoT (ESP32-C3) yang terintegrasi dengan aplikasi mobile Flutter, Firebase, dan panel admin web.

## Deskripsi
Penumpukan sampah yang tidak terpantau sering menyebabkan tempat sampah meluap sebelum petugas kebersihan menyadarinya, sekaligus membuat rute pengangkutan kurang efisien. Smart Trash Node menghadirkan pemantauan kapasitas sampah secara real-time melalui sensor ultrasonik yang langsung tersinkronisasi ke aplikasi mobile untuk **Warga** dan **Petugas Kebersihan**.

## Fitur Utama
* **Pemantauan Kapasitas Real-Time:** Membaca ketinggian dan persentase isi tempat sampah dari sensor ultrasonik ESP32-C3 secara langsung melalui Firebase Realtime Database.
* **Aplikasi Multi-Role (Warga & Petugas):**
  * **Warga:** Memantau status sensor, melihat daftar petugas yang siap bertugas, melakukan panggilan penjemputan, serta melihat menu Beranda, Peta, dan Riwayat.
  * **Petugas:** Melihat antrean tugas penjemputan masuk, membuka peta navigasi, serta memperbarui status penyelesaian tugas.
* **Push Notification Terkendali (FCM):** Mengirim peringatan ke petugas saat kondisi kritis (penuh) atau saat ada panggilan warga tanpa menimbulkan spam notifikasi.
* **Location Pinning Berbasis Node ID:** Mengikat koordinat lokasi secara tetap pada masing-masing Node ID perangkat lengkap dengan perhitungan jarak dan rute mandiri.
* **Dashboard Admin Web:** Pengelolaan data warga, petugas lapangan, serta sinkronisasi pengiriman notifikasi.
* *[Tambahkan fitur baru dari update kemarin di sini jika ada]*

## Teknologi yang Digunakan
* **Mobile App:** Flutter (Dart)
* **Backend & Cloud:** Firebase Authentication, Firebase Realtime Database, Firebase Cloud Messaging (FCM)
* **Web Admin:** PHP Native (XAMPP / MySQL)
* **Hardware / IoT:** Mikrokontroler ESP32-C3 & Sensor Ultrasonik

## Cara Menjalankan Project

### 1. Aplikasi Mobile (Flutter)
1. Clone repository ini:
   ```bash
   git clone [https://github.com/Abdulhamiddehana/smart-trash-node.git](https://github.com/Abdulhamiddehana/smart-trash-node.git)
   cd smart-trash-node