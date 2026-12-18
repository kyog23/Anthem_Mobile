# Aftertix — Aplikasi Pembelian Tiket Konser (Flutter)

Frontend aplikasi mobile pembelian tiket konser **Aftertix** (khusus sisi **User**) menggunakan **Flutter**, **Riverpod**, **go_router**, dan **Dio**, dengan desain dark-neon modern serta arsitektur clean feature-first yang siap disambungkan ke backend **Golang (REST API + JWT)**.

---

## Fitur & Halaman

- **Splash & Auth (Register & Login)**: animasi logo, pengecekan sesi otomatis, validasi form lengkap, indikator kekuatan password, reset password bottom sheet, akun demo 1-tap.
- **Home**: sapaan user, search bar, hero carousel auto-slide, filter genre, section *Sedang Open Ticket*, *Segera Hadir* (dengan live countdown), dan *Rekomendasi*.
- **Explore / Konser Open Ticket**: filter (genre, kota, rentang harga, rentang tanggal), sort (terdekat, termurah, terpopuler), toggle grid/list, badge status (`OPEN`, `SELLING FAST`, `COMING SOON`, `SOLD OUT`), dan indikator sisa kuota.
- **Detail Konser**: SliverAppBar poster parallax, line-up artis, info tanggal & venue, denah venue (*seat map*), daftar kategori tiket, syarat & ketentuan, dan sticky CTA.
- **Beli Tiket**: timer reservasi 10 menit, pilih kategori tiket, stepper jumlah tiket, form pemegang tiket dinamis (Nama & NIK) dengan tombol *Data Saya*, dan kalkulasi harga live.
- **Payment**: input voucher promo (coba `AFTERTIX10` atau `NEON50`), pilihan metode pembayaran terkelompok (Virtual Account, E-Wallet, QRIS, Kartu Kredit/Debit), halaman *Menunggu Pembayaran* (VA / QRIS + countdown + cara bayar), hingga halaman *Pembayaran Berhasil*.
- **Tiket Saya (My Bookings) & E-Ticket**: tab *Aktif*, *Menunggu*, *Selesai*, *Batal*; desain E-Ticket fisik dengan QR Code scan masuk dan swipe PageView untuk multi-tiket.
- **Notifikasi & Profil**: daftar notifikasi dengan badge unread, edit profil, switcher Mode Gelap / Terang, bantuan FAQ, dan logout.

---

## Cara Menjalankan

```bash
flutter pub get
flutter run
```

**Akun Demo (Mode Mock):**
- Email: `demo@aftertix.id`
- Password: `password123`
- Kode Promo: `AFTERTIX10` (diskon 10%, maks Rp 100.000) atau `NEON50` (potongan Rp 50.000)

---

## Koneksi Backend Aftertix

Aplikasi sudah terhubung ke backend produksi Aftertix (`https://aftertix-backend-production.up.railway.app`) dengan `Env.useMock = false` di `lib/core/config/env.dart`.

Untuk override URL backend saat run/build:
```bash
flutter run --dart-define=BASE_URL=https://aftertix-backend-production.up.railway.app
```

---

## Struktur Folder

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/          # env.dart (baseUrl, flag useMock)
│   ├── constants/       # app_colors, app_sizes, app_text_styles, api_endpoints, app_assets
│   ├── theme/           # app_palette, app_theme (dark & light), theme_provider
│   ├── router/          # app_router (go_router + auth guard), route_names
│   ├── network/         # dio_client, auth_interceptor (JWT Bearer), api_exception
│   ├── storage/         # secure_storage (JWT), local_storage (SharedPreferences)
│   ├── utils/           # currency_formatter, date_formatter, validators, snackbar
│   └── widgets/         # komponen reusable global
├── features/
│   ├── splash/
│   ├── auth/
│   ├── main_shell/      # scaffold + floating glassmorphic bottom nav
│   ├── home/
│   ├── concert/         # explore open ticket + concert detail
│   ├── ticket_purchase/ # pilih kategori & data pemegang tiket
│   ├── payment/         # metode bayar, menunggu bayar, sukses
│   ├── booking/         # tiket saya + detail e-ticket (QR)
│   ├── notification/
│   └── profile/
└── mock/
    ├── mock_data.dart
    └── mock_database.dart
```

---

## Kontrak Endpoint Backend Aftertix (Mobile User)

Error response dari server memakai format `{ "error": "..." }`.

| Method | Endpoint | Keterangan |
| --- | --- | --- |
| `POST` | `/api/auth/register` | Registrasi akun pembeli (`role: user`) |
| `POST` | `/api/auth/login` | Login & ambil JWT `access_token` |
| `GET` | `/api/auth/me` | Identitas akun yang sedang login |
| `GET` | `/api/profile/me` | Profil tambahan (avatar, username, bio) |
| `GET` | `/api/events` | Katalog event published (`?q=&category=&city=&sort=&page=&limit=&from=&to=`) |
| `GET` | `/api/events/:slug` | Detail event, artis, jadwal, dan jenis tiket |
| `GET` | `/api/categories` | Daftar kategori publik |
| `GET` | `/api/venues` | Daftar venue & kota |
| `POST` | `/api/orders` | Buat order & tahan kuota 15 menit (1–10 item) |
| `POST` | `/api/orders/:id/pay` | Bayar order dengan simulator (`qris`, `va_bca`, `ewallet`) |
| `GET` | `/api/tickets` | Daftar tiket aktif milik user (dengan `ticket_code` untuk QR) |
