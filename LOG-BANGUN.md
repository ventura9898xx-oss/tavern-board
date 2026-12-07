# Log Bangun — Tavern Board (Gnome Tavern Hackathon)

Mulai: Senin 7 Des 2026 (WIB). Deadline submission: 18 Des 2026 08:00 WIB.

## Keputusan konsep
- Konsep utama dipilih: **papan buletin komunitas (guestbook) + poin reputasi**
  ("Tavern Board"). Kecil, unik, murni realm — sesuai saran konsep tugas.
  Alternatif game tebak angka tidak dipakai.
- Nama proyek: **Tavern Board** (tidak memakai awalan "Gno" — sesuai aturan).
- Package/realm: `tavernboard`. Fitur:
  - `Sign(text)` — pasang pesan (maks 280 karakter), penulis +1 poin.
  - `Cheer(id)` — beri "cheer" ke pesan orang lain; penulis pesan +2 poin;
    tidak bisa cheer pesan sendiri / cheer dua kali.
  - `Render` — papan tampil sebagai Markdown (pesan terbaru + leaderboard).
  - Getter: `EntryCount`, `Reputation`, `CheersOf`, `EntryText`.

## Toolchain
- Installer biner resmi Gno gagal: unduhan aset rilis v1.8.1 dari endpoint
  GitHub API mengembalikan **HTTP 403** (dua kali percobaan).
- Jalur cadangan berhasil: **bangun dari sumber**.
  - Go **1.25.9** diunduh dari go.dev → `~/workspace/gno-tools/go/`
    (sesuai `go 1.25.9` di go.mod repo Gno).
  - Repo `gnolang/gno` tag **v1.8.1** di-clone (depth 1) →
    `~/workspace/gno-tools/gno-src/` (sekaligus menjadi GNOROOT).
  - Build `gno` + `gnokey` dari sumber → `~/workspace/gno-tools/bin/`
    (status: lihat bagian Hasil Tes di bawah).

## Hasil tes (gno test)
- Toolchain jadi: `gno` + `gnokey` terbangun dari sumber v1.8.1
  (build ±4,6 menit, BUILD_OK).
- Tes dijalankan di dalam pohon GNOROOT (salinan realm di
  `gno-src/examples/gno.land/r/<addr>/tavernboard`) karena dari direktori
  luar, `gno test` mencoba mengunduh paket tes `gno.land/p/nt/testutils`
  lewat RPC chain dan gagal di VM ini. Di dalam pohon GNOROOT semua paket
  ter-resolve lokal.
- Dua penyesuaian tes selama pengembangan:
  1. Assertion panic untuk panggilan lintas-realm harus memakai
     `uassert.AbortsContains`, bukan `PanicsWithMessage` (panic yang
     menyeberang batas realm menjadi abort).
  2. State realm **bersama** antar fungsi tes dalam satu run — tes ditulis
     sadar-urutan (memakai ID/konten dari nilai kembalian, bukan asumsi
     state kosong).
- **Hasil akhir: 7/7 tes LULUS** (`ok . 2.50s`) dengan module path final,
  dan `gno lint ./...` bersih:
  - TestSignCheerFlow, TestSignEmptyPanics, TestSignTooLongPanics,
    TestCheerOwnPanics, TestCheerMissingPanics, TestCheerTwicePanics,
    TestRender.

## Kunci deployer (testnet saja)
- Nama kunci: `tavern-dev` (keybase lokal di `~/workspace/gnome-tavern/.gnokey/`,
  izin 700/600 — **folder ini TIDAK BOLEH masuk repo publik**).
- Alamat: `g1998q8e0rs0mr6zvpgdtp7e6l69afm9leavm8a8`
- Realm path final: `gno.land/r/g1998q8e0rs0mr6zvpgdtp7e6l69afm9leavm8a8/tavernboard`
  (sudah tercantum di realm/gnomod.toml).

## Masalah egress VM & solusinya (penting untuk run berikutnya)
- gnokey TIDAK menghormati env `HTTP(S)_PROXY`, sedangkan semua egress VM
  wajib lewat proxy HTTP — koneksi RPC langsung gagal dengan
  "tls: first record does not look like a TLS handshake".
- Solusi yang bekerja: **relay JSON-RPC lokal** `/tmp/gno_rpc_relay.py`
  (urllib, menghormati proxy + CA bundle egress) di `127.0.0.1:26657`;
  gnokey diarahkan dengan `-remote http://127.0.0.1:26657`.
  Query saldo terverifikasi tembus ke chain Onyx lewat relay ini.
- File /tmp bersifat sementara: bila VM restart, relay perlu dijalankan
  lagi (deploy.sh memulainya otomatis bila belum jalan, tetapi file
  skripnya sendiri ada di /tmp — salin ulang dari catatan ini bila hilang).
  Alternatif yang dicoba dan gagal: tunnel CONNECT + bind-mount /etc/hosts
  (gnokey tetap me-resolve/memanggil melewati jalur yang terintercept).

## Deploy testnet (Onyx, chain-id onyx-1) — SELESAI, REALM LIVE (7 Des 2026 ±20:10–20:20 WIB)
- Faucet berhasil (drip via browser, dikonfirmasi 20:08 WIB): saldo deployer
  terverifikasi **100.000.000 ugnot** sebelum deploy.
- `deploy.sh` tidak bisa dipakai apa adanya: langkah `gno test` di dalamnya
  gagal dari direktori realm workspace (mencoba mengunduh paket tes via RPC →
  gagal TLS/proxy, persis seperti yang dicatat di bagian Hasil Tes). Tes
  diverifikasi ulang di salinan pohon GNOROOT: **lulus (`ok . 2.12s`)**.
  Langkah deploy kemudian dijalankan manual dengan parameter persis
  deploy.sh (gas-fee 1000000ugnot, remote relay, chain-id onyx-1).
- Percobaan addpkg #1 (gas-wanted 10.000.000): GAGAL di simulasi —
  gas terpakai 14.146.421 > gas-wanted; saran node 14.853.743. Tidak pernah
  ter-broadcast, tanpa biaya (saldo & state dicek ulang: utuh).
- Percobaan addpkg #2 (gas-wanted 20.000.000): respons broadcast hilang
  kena **HTTP 502** dari upstream RPC yang flaky. Query sesaat setelahnya
  MENYESATKAN (qrender sempat menjawab "package not found" dan saldo terbaca
  baru terpotong fee saja), tetapi transaksi SEBENARNYA SUKSES dan ter-commit:
  - **addpkg: height 1689880, tx `UM5cCl4dkCqEdeJBQ1zK5kihxa/mVL0q4KymeGqFzUg=`,
    gas used 6.023.166** (dibuktikan via `vm/qfile` + pindai event
    block_results + hash dari data blok).
  - Pelajaran: setelah broadcast kena 502, JANGAN menyimpulkan gagal dari
    satu query — verifikasi via `vm/qfile`/event dulu sebelum mengulang tx.
- Tanda tangan pertama (mengikuti deploy.sh): **Sign("First round is on me!
  The Tavern Board is open.") SUKSES — height 1690042,
  tx `+DbzFHzKIaT5t0LXnVzy3CisUMM9eKNURd/toUKliXE=`, gas used 2.481.019,
  total biaya 1.160.100 ugnot**.
- Total biaya deploy + sign: 3.330.400 ugnot (addpkg ±2.170.300 termasuk
  storage fee; sign 1.160.100). **Saldo akhir: 96.669.600 ugnot.**
- Verifikasi LIVE (tiga jalur, konsisten):
  1. `vm/qrender`: papan tampil, entri #1 terlihat, leaderboard memuat
     deployer dengan 1 poin.
  2. `vm/qfile`: gnomod.toml, tavernboard.gno, tavernboard_test.gno.
  3. Explorer: https://onyx.testnets.gno.land/r/g1998q8e0rs0mr6zvpgdtp7e6l69afm9leavm8a8/tavernboard
     → HTTP 200, memuat judul "Tavern Board" + teks tanda tangan pertama.
- **Realm LIVE di: gno.land/r/g1998q8e0rs0mr6zvpgdtp7e6l69afm9leavm8a8/tavernboard**
- Langkah berikutnya yang tersisa (untuk submission DoraHacks, deadline
  18 Des 2026 08:00 WIB): repo GitHub publik (TANPA `.gnokey/`), video demo,
  lalu Imam mendaftar DoraHacks & submit BUIDL.

## (Arsip) Deploy testnet — riwayat penghalang faucet
- Status sebelumnya: BELUM ter-deploy. Satu-satunya penghalang: saldo deployer
  masih 0 dan faucet resmi mewajibkan **captcha**.
  - Endpoint JSON-RPC faucet Onyx (`https://faucet.onyx.testnets.gno.land`,
    method `drip`, params `[alamat]`) menjawab "invalid captcha request".
  - Faucet hub https://faucet.gno.land memakai reCAPTCHA/hCaptcha + GitHub
    OAuth; faucet Berty (`faucet.gno.berty.io`) juga mewajibkan captcha.
  - Captcha adalah langkah manusia/browser — tidak bisa diselesaikan dari
    sesi build ini.
- Semua persiapan deploy sudah selesai: `~/workspace/gnome-tavern/deploy.sh`
  menjalankan tes → cek saldo → `maketx addpkg` → panggilan `Sign` pertama
  → query render, dalam satu jalan, begitu saldo masuk.
- Langkah manusia yang tersisa persis:
  1. Buka https://faucet.gno.land → pilih testnet **Onyx** → tempel alamat
     `g1998q8e0rs0mr6zvpgdtp7e6l69afm9leavm8a8` → selesaikan captcha → drip.
  2. Jalankan `~/workspace/gnome-tavern/deploy.sh` (atau minta agent utama
     menjalankannya) → realm live; catat hash tx addpkg di sini.
  3. Buat repo GitHub publik berisi isi `~/workspace/gnome-tavern/`
     (TANPA folder `.gnokey/`) — mis. `ventura9898xx-oss/tavern-board`.
  4. Rekam video demo (< 3–5 menit): buka halaman explorer realm, tunjukkan
     papan ter-render, lakukan Sign + Cheer dari kunci kedua bila ada.
  5. Daftar akun DoraHacks atas nama Imam dan submit BUIDL sebelum
     **18 Des 2026 08:00 WIB** (tautan deployment + repo + video demo).
