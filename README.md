# RANGKI — Asisten Keuangan Pribadi Berbasis Telegram

RANGKI adalah asisten keuangan pribadi cerdas berbasis Telegram yang dikembangkan menggunakan workflow **n8n**, kecerdasan buatan **Gemini**, dan database **Neon PostgreSQL**. RANGKI dirancang untuk membantu pengguna mencatat pemasukan, pengeluaran, transfer saldo, serta memantau kondisi keuangan secara natural menggunakan bahasa sehari-hari, pesan suara, maupun foto struk.

---

## 🚀 Fitur Utama

1. **Pencatatan Natural & Multi-Modal:** Catat transaksi via teks bebas, suara (Voice-to-Text), atau foto struk (OCR).
2. **Multi-Account & Multi-Wallet:** Kelola berbagai sumber dana (Cash, Bank, E-Wallet) secara terpisah.
3. **Transfer Antar-Akun:** Pencatatan perpindahan dana internal tanpa merusak total saldo keseluruhan.
4. **Laporan & Ringkasan Keuangan:** Pantau arus kas harian, mingguan, bulanan, dan filter kategori.
5. **Manajemen CRUD Transaksi:** Cari, ubah, dan hapus transaksi (soft delete) dengan aman menggunakan konfirmasi interaktif.

---

## 🛠️ Arsitektur & Workflow n8n

Sistem berjalan melalui orkestrasi di **n8n**:
- **Telegram Trigger:** Menerima pesan teks, foto, voice note, atau *callback query* dari tombol interaktif.
- **Input Normalization & User Resolution:** Memastikan identitas user (`user_id` & `telegram_chat_id`) terisolasi dengan aman.
- **AI Intent Classifier (Gemini):** Menganalisis maksud pesan (CREATE, READ, UPDATE, DELETE, TRANSFER, BALANCE, dll).
- **Database Operations (PostgreSQL):** Mengeksekusi query dan view terpusat untuk integritas saldo.

---

## 📊 Skema Database & Migrasi (Neon PostgreSQL)

File migrasi lengkap beserta relasi foreign key dan seed data kategori tersedia pada file [`migration.sql`](./migration.sql).

### Daftar Tabel Utama:
- **`users`**: Menyimpan identitas pengguna Telegram dan preferensi waktu/mata uang.
- **`financial_profiles`**: Pengaturan profil keuangan global per pengguna.
- **`financial_accounts`**: Menyimpan sumber saldo (`cash`, `bank`, `e_wallet`) beserta saldo awal.
- **`categories`**: Daftar kategori transaksi pemasukan dan pengeluaran (lengkap dengan *seed data* icon).
- **`transactions`**: Tabel utama catatan pemasukan/pengeluaran dengan detail subtotal, pajak, diskon, dan soft delete.
- **`transaction_items`**: Detail item/barang dari struk belanja.
- **`account_transfers`**: Catatan perpindahan saldo antar-akun milik pengguna.
- **`account_balance_adjustments`**: Koreksi penyesuaian selisih saldo aktual.
- **`pending_transaction_actions`**: Manajemen state untuk konfirmasi dan pilihan tombol interaktif Telegram.
- **`user_sessions`**: Menyimpan tahapan percakapan interaktif (seperti onboarding).

### Database Views:
- **`v_account_balances`**: View terpusat untuk menghitung saldo akhir akun secara real-time (`Saldo Awal + Total Income - Total Expense + Transfer In - Transfer Out + Adjustments`).
- **`v_monthly_category_expenses`**: Agregasi pengeluaran bulanan per kategori.
- **`v_monthly_transaction_summary`**: Ringkasan total pemasukan, pengeluaran, dan net cashflow bulanan.

---

## ⚙️ Cara Menjalankan Migrasi Database

1. Buka dashboard **Neon PostgreSQL** Anda dan buat project baru (misal: `rangki`).
2. Jalankan isi file **`migration.sql`** melalui SQL Editor di Neon atau lewat CLI PostgreSQL:
   ```bash
   psql "postgresql://user:password@host/rangki?sslmode=require" -f migration.sql
   ```
3. Impor workflow n8n Anda dan hubungkan ke credentials PostgreSQL dan Telegram Bot yang sesuai.

---

## 🔑 Environment Variables & Credentials n8n

Untuk menjalankan workflow n8n RANGKI, pastikan Anda telah menyiapkan dan mengkonfigurasi kredensial / environment berikut pada n8n Credentials Manager:

1. **Telegram Bot Token**
   - Dapatkan token bot melalui [@BotFather](https://t.me/BotFather) di Telegram.
   - Digunakan pada *Telegram Trigger* dan node *Telegram Node* untuk mengirim pesan, menu, dan inline keyboard.

2. **Google Gemini API Key**
   - Dapatkan API Key melalui [Google AI Studio](https://aistudio.google.com/).
   - Digunakan pada node AI / HTTP Request di n8n untuk pemrosesan NLP (Intent Classification, ekstraksi nominal, kategori, tanggal, serta OCR struk / STT suara).

3. **PostgreSQL Connection (Neon Database)**
   - Host, Port (`5432`), Database Name (`rangki`), User, dan Password.
   - Diperlukan untuk seluruh node *Postgres* di n8n dalam membaca, menyimpan, dan memperbarui data transaksi serta saldo.
