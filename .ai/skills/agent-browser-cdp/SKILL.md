---
name: agent-browser-cdp
description: Connects to the user's active browser via Chrome DevTools Protocol (CDP on port 9222) to inspect accessibility trees, click and fill elements, capture screenshots, view console errors, and debug web applications.
---

# Agent Browser CDP

Tool untuk mengontrol dan membaca browser pengguna secara langsung melalui Chrome DevTools Protocol (CDP). Digunakan untuk debugging frontend, navigasi web application, testing alur pengguna, dan verifikasi visual.

## Lokasi Script dan Cara Pemanggilan Dinamis

Script bridge `cdp_agent.py` berada di dalam direktori yang sama dengan file `SKILL.md` ini.

Saat memanggil script, selalu tentukan path script secara dinamis berdasarkan lokasi folder skill ini (misalnya `<SKILL_DIR>/cdp_agent.py`):

```bash
# Menggunakan uv run (otomatis menginstal playwright jika belum ada di environment)
uv run <SKILL_DIR>/cdp_agent.py <subcommand> [options]

# Atau jalankan script langsung jika uv ada di PATH
<SKILL_DIR>/cdp_agent.py <subcommand> [options]
```

Catatan: Ganti `<SKILL_DIR>` dengan path absolut atau relatif ke folder skill ini.

---

## Prasyarat Browser

Browser (Google Chrome, Brave, Chromium, atau Edge) harus dijalankan dengan port remote debugging aktif:

```bash
google-chrome --remote-debugging-port=9222
# atau
brave --remote-debugging-port=9222
```

Secara default, script akan tersambung ke `http://localhost:9222`. Untuk mengubah URL target, gunakan opsi `--cdp-url <url>` atau set environment variable `CDP_URL`.

---

## Alur Kerja Rekomendasi untuk Agen

1. **Cek Koneksi dan Tab Aktif:**
   Jalankan `status` untuk melihat daftar tab terbuka dan memastikan browser terhubung.
2. **Ambil Snapshot Halaman:**
   Jalankan `snapshot` untuk membaca Accessibility Tree (AXTree). Tree ini memberikan daftar ringkas elemen UI dan selector yang valid tanpa membuang token untuk tag HTML mentah.
3. **Lakukan Interaksi (Jika Diperlukan):**
   Gunakan selector yang diperoleh dari snapshot untuk `click` atau `type`.
4. **Verifikasi Debugging:**
   Jalankan `console` untuk memeriksa apakah terjadi runtime error atau unhandled exception di browser.
5. **Verifikasi Visual:**
   Jalankan `screenshot` jika ingin memvalidasi tata letak atau perubahan visual komponen.

---

## Daftar Perintah CLI

### 1. `status`
Mengecek koneksi ke CDP dan menampilkan daftar seluruh tab terbuka.
```bash
uv run <SKILL_DIR>/cdp_agent.py status
```

### 2. `snapshot`
Membaca elemen halaman aktif dalam bentuk Accessibility Tree ringkas. Setiap elemen interaktif dilengkapi saran selector Playwright yang siap dipakai.
```bash
# Format teks terstruktur (sangat hemat token)
uv run <SKILL_DIR>/cdp_agent.py snapshot

# Target tab tertentu berdasarkan index atau URL
uv run <SKILL_DIR>/cdp_agent.py --tab-index 1 snapshot
uv run <SKILL_DIR>/cdp_agent.py --tab-url "localhost:3000" snapshot

# Format raw JSON
uv run <SKILL_DIR>/cdp_agent.py snapshot --json
```

### 3. `click`
Melakukan klik pada elemen tertentu menggunakan selector Playwright atau text.
```bash
uv run <SKILL_DIR>/cdp_agent.py click 'role=button[name="Submit"]'
uv run <SKILL_DIR>/cdp_agent.py click 'text=Sign In'
uv run <SKILL_DIR>/cdp_agent.py click '#login-btn'
```

### 4. `type`
Mengisi teks ke input form.
```bash
# Mengisi teks
uv run <SKILL_DIR>/cdp_agent.py type 'role=textbox[name="Email"]' "user@example.com"

# Bersihkan input lama terlebih dahulu dan tekan Enter setelah selesai
uv run <SKILL_DIR>/cdp_agent.py type 'role=textbox[name="Search"]' "keyword" --clear --press-enter
```

### 5. `press`
Menekan tombol keyboard tertentu di halaman.
```bash
uv run <SKILL_DIR>/cdp_agent.py press Enter
uv run <SKILL_DIR>/cdp_agent.py press Escape
```

### 6. `navigate`
Mengarahkan tab aktif ke URL baru atau membuka URL di tab baru.
```bash
uv run <SKILL_DIR>/cdp_agent.py navigate "http://localhost:3000/dashboard"
uv run <SKILL_DIR>/cdp_agent.py navigate "http://localhost:3000" --new-tab
```

### 7. `screenshot`
Mengambil tangkapan layar tab aktif dan menyimpannya ke file PNG lokal.
```bash
# Simpan ke file sementara otomatis
uv run <SKILL_DIR>/cdp_agent.py screenshot

# Tentukan path dan ambil satu halaman penuh
uv run <SKILL_DIR>/cdp_agent.py screenshot --path /tmp/app_preview.png --full-page
```

### 8. `console`
Menangkap log console JavaScript, runtime error, dan unhandled exceptions.
```bash
uv run <SKILL_DIR>/cdp_agent.py console
uv run <SKILL_DIR>/cdp_agent.py console --wait-ms 1000
```

### 9. `network`
Melihat daftar resource jaringan terbaru yang dimuat oleh halaman.
```bash
uv run <SKILL_DIR>/cdp_agent.py network
```

### 10. `eval`
Mengeksekusi kode JavaScript langsung di context halaman dan mengembalikan nilainya.
```bash
uv run <SKILL_DIR>/cdp_agent.py eval "window.location.href"
uv run <SKILL_DIR>/cdp_agent.py eval "document.title"
```

### 11. `reload`
Memuat ulang halaman aktif untuk memicu build baru atau reload data.
```bash
uv run <SKILL_DIR>/cdp_agent.py reload
```
