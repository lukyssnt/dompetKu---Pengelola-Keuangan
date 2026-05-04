# 🏦 dompetKu - AI-Powered Personal Finance

**dompetKu** adalah aplikasi pencatat keuangan pribadi modern dengan gaya desain **Neo-Brutalism** yang berani dan unik. Dibangun menggunakan Flutter, aplikasi ini tidak hanya mencatat transaksi secara manual, tetapi juga dilengkapi dengan kecerdasan buatan (**Google Gemini AI**) untuk mengotomatiskan pencatatan melalui **Perintah Suara** dan **Scan Foto Struk**.

---

## ✨ Fitur Unggulan

- 🎙️ **Voice Transaction (AI)** - Cukup bicara "Pengeluaran sepuluh ribu buat jajan", AI akan secara otomatis mengenali nominal, deskripsi, jenis transaksi, dan kategori, lalu mengisinya ke dalam form.
- 📸 **Smart Receipt Scanner (AI)** - Malas mencatat pengeluaran belanja? Foto struk belanjamu, dan AI (Gemini 2.5) akan mengekstrak total harga beserta nama toko/merchant secara otomatis.
- 🎨 **Neo-Brutalism UI** - Desain antarmuka revolusioner dengan warna-warna solid yang kontras (neon green, electric yellow, hot pink, coral), garis batas hitam yang tebal, dan bayangan *drop-shadow* bergaya brutalism yang memanjakan mata.
- 📂 **Manajemen Klasifikasi Dana** - Pisahkan "Dana Pribadi", "Uang Modal", dan "Uang Titipan" agar tidak tercampur dan pencatatan kekayaan bersih lebih akurat.
- 🔐 **Privacy First** - Menggunakan *Shared Preferences* untuk penyimpanan lokal (*Local Storage*). Tidak ada data transaksi yang dikirim ke server pusat. API Key Gemini disimpan secara eksklusif dan aman di dalam perangkatmu.
- 📱 **Cross-Platform** - Mendukung penuh untuk di-*build* ke Android, Web, dan Windows.

---

## 📸 Tampilan Aplikasi

![Preview Aplikasi](docs/preview.png)

*(Penting: Ganti file gambar di atas dengan desain `preview.png` milikmu, letakkan di folder `docs/`)*

---

## 🛠️ Teknologi yang Digunakan

- **Framework:** [Flutter](https://flutter.dev/)
- **Bahasa:** Dart
- **AI Engine:** Google Gemini API (`google_generative_ai`)
- **Speech Processing:** `speech_to_text: ^7.3.0`
- **Penyimpanan Lokal:** `shared_preferences`
- **Desain UI:** Custom Neo-Brutalism Components (`NeoContainer`, `NeoButton`, `NeoToggle`)

---

## 🚀 Cara Menjalankan Secara Lokal

### 1. Persiapan
Pastikan kamu sudah menginstal Flutter SDK dan Android Studio / VS Code. Kloning repositori ini:
```bash
git clone https://github.com/USERNAME_KAMU/dompetKu.git
cd dompetKu
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Setup API Key Google Gemini
- Buka [Google AI Studio](https://aistudio.google.com/app/apikey).
- Buat API Key baru secara gratis.
- Jalankan aplikasi `dompetKu`, masuk ke menu **Pengaturan**, dan *paste* API Key tersebut di kolom yang disediakan.

### 4. Jalankan Aplikasi
Untuk menjalankan di perangkat Android fisik atau Emulator:
```bash
flutter run
```

---

## 📦 Build untuk Produksi (APK)

Gunakan perintah berikut untuk memproduksi file instalasi APK yang paling optimal dan ringan untuk Android modern (seperti Android 14+):
```bash
flutter build apk --split-per-abi
```
File hasil *build* akan berada di folder: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`.

---

## 🤝 Kontribusi

*Pull Request* sangat dipersilakan! Untuk perubahan yang signifikan, harap buka *Issue* terlebih dahulu untuk mendiskusikan bagian yang ingin ditambahkan atau diubah.

---

**Dibuat dengan ❤️ & 🤖 di era AI.**
