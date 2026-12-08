# RANGKI — Asisten Keuangan Pribadi Berbasis Telegram

RANGKI adalah asisten keuangan pribadi cerdas berbasis Telegram yang dikembangkan menggunakan workflow **n8n**, kecerdasan buatan **Gemini**, dan database **Neon PostgreSQL**. RANGKI dirancang khusus untuk membantu mahasiswa dan pengguna umum mencatat pemasukan, pengeluaran, transfer saldo, serta memantau kondisi keuangan secara natural menggunakan bahasa sehari-hari, pesan suara, maupun foto struk.

---

## 🤖 Coba Demo Langsung ke Bot Telegram

Anda dapat berinteraksi langsung dan mencoba seluruh fitur RANGKI melalui bot Telegram resmi:
👉 **[@rangki_bot](https://t.me/rangki_bot)**

### Langkah Awal Berinteraksi:
1. Buka link **[@rangki_bot](https://t.me/rangki_bot)** di Telegram atau cari `@rangki_bot`.
2. Kirim perintah `/start` atau klik tombol **Mulai**.
3. Ikuti proses *onboarding* singkat untuk membuat sumber saldo pertama Anda (misalnya: Cash, Bank BCA, atau E-Wallet GoPay).
4. Setelah akun siap, menu utama interaktif (*Reply Keyboard*) akan muncul dan RANGKI siap mencatat keuangan Anda!

---

## 🚀 Fitur Utama & Contoh Interaksi Bot

RANGKI mengandalkan AI untuk memahami bahasa sehari-hari. Berikut adalah contoh perintah yang bisa Anda ketik atau kirimkan ke `@rangki_bot`:

### 1. Pencatatan Transaksi Multi-Modal (Teks, Suara, & Foto)
- **Teks Bebas / Bahasa Sehari-hari:**
  - *"Beli nasi goreng di kantin 15 ribu"* (Dicatat sebagai Pengeluaran)
  - *"Dapat uang kiriman bulanan dari orang tua 1 juta"* (Dicatat sebagai Pemasukan)
  - *"Bayar kos 750rb pakai BCA"*
- **Pesan Suara (Voice Note):**
  - Kirim *voice note* suara Anda menyebutkan transaksi, RANGKI akan mentranskripsi dan mencatatnya otomatis.
- **Foto Struk / Nota (OCR):**
  - Kirim foto struk belanjaan Anda, RANGKI akan membaca total nominal dan rincian item belanja secara otomatis.

### 2. Cek Saldo & Transfer Antar-Akun
- **Cek Saldo:** Ketik `"saldo saya"` atau gunakan perintah `/saldo` untuk melihat rincian saldo di setiap dompet/rekening.
- **Transfer Antar-Akun:** 
  - *"Transfer 100 ribu dari BCA ke GoPay"* (Memindahkan saldo internal tanpa mempengaruhi total kekayaan bersih).

### 3. Laporan & Riwayat Keuangan
- **Ringkasan Cepat:** Ketik `"pengeluaran hari ini"`, `"berapa pengeluaran minggu ini?"`
- **Laporan Lengkap:** Gunakan perintah `/laporan` atau tombol **📊 Laporan Keuangan** untuk melihat ringkasan bulanan kategori dan net cashflow.
- **Riwayat Transaksi:** Ketik `"riwayat transaksi"` atau `/riwayat`.

### 4. Ubah & Hapus Transaksi (CRUD dengan Konfirmasi)
- **Ubah Transaksi:** 
  - *"Ubah transaksi nasi goreng kemarin jadi 20 ribu"*
  - *"Ganti kategori transaksi pulsa jadi Internet dan komunikasi"*
- **Hapus Transaksi:**
  - *"Hapus transaksi nasi goreng terakhir"*
- *Catatan:* Sebelum data diubah atau dihapus, RANGKI selalu menampilkan tombol konfirmasi interaktif untuk keamanan data.

### 5. Konsultasi Keuangan Pintar & Edukasi
- Anda juga dapat bertanya seputar finansial kepada RANGKI:
  - *"Kalau beli sepatu 250 ribu bulan ini budgetku masih aman gak?"*
  - *"Beri tips hemat ala anak kos"*

---

## 🛠️ Panduan Workflow n8n (`RANGKI.json`)

Workflow n8n RANGKI dirancang secara modular dan terstruktur dalam file [`RANGKI.json`](./RANGKI.json):

1. **Telegram Trigger (`telegramTrigger`)**: Menangkap pesan masuk berupa teks, foto, voice note, atau *callback query* dari tombol interaktif.
2. **Security & Validation Checks**:
   - Memastikan interaksi hanya terjadi di *private chat* (`if private`).
   - Normalisasi data user (`Normalize Telegram User`) dan resolusi database (`Resolve User`).
   - Validasi kepemilikan akun aktif (*Onboarding Check*).
3. **Intent Classification & Routing (Gemini AI)**: Menganalisis maksud pesan pengguna (CREATE, READ, UPDATE, DELETE, TRANSFER, BALANCE, REPORT, HELP, dll).
4. **Database Operations (PostgreSQL)**: Mengeksekusi query dan view terpusat untuk integritas saldo secara *real-time*.

---

## 📊 Skema Database & Migrasi (Neon PostgreSQL)

File migrasi lengkap beserta relasi *foreign key* dan *seed data* kategori tersedia pada file [`migration.sql`](./migration.sql).

### Daftar Tabel Utama:
- **`users`**: Menyimpan identitas pengguna Telegram dan preferensi waktu/zona.
- **`financial_accounts`**: Menyimpan sumber saldo (`cash`, `bank`, `e_wallet`) beserta saldo awal.
- **`categories`**: Daftar kategori transaksi pemasukan dan pengeluaran.
- **`transactions`**: Tabel utama catatan pemasukan/pengeluaran dengan detail subtotal, pajak, diskon, dan *soft delete*.
- **`account_transfers`**: Catatan perpindahan saldo antar-akun.
- **`pending_transaction_actions`**: Manajemen state untuk konfirmasi tombol interaktif Telegram.
- **`user_sessions`**: Menyimpan tahapan percakapan interaktif (*onboarding* / *wizard*).

### Database Views:
- **`v_account_balances`**: View terpusat untuk menghitung saldo akhir akun secara real-time (`Saldo Awal + Total Income - Total Expense + Transfer In - Transfer Out`).
- **`v_monthly_transaction_summary`**: Ringkasan total pemasukan, pengeluaran, dan *net cashflow* bulanan.

---

## ⚙️ Cara Menjalankan Migrasi Database

1. Buka dashboard **Neon PostgreSQL** Anda dan buat project baru.
2. Jalankan file **`migration.sql`** melalui SQL Editor Neon atau lewat CLI:
   ```bash
   psql "postgresql://user:password@host/rangki?sslmode=require" -f migration.sql
   ```
3. Impor workflow `RANGKI.json` ke dalam instance **n8n** Anda dan hubungkan credentials PostgreSQL serta Telegram Bot.

---

## 🔑 Environment Variables & Credentials n8n

1. **Telegram Bot Token** (dari [@BotFather](https://t.me/BotFather))
2. **Google Gemini API Key** (dari [Google AI Studio](https://aistudio.google.com/))
3. **PostgreSQL Connection** (Neon Database)
