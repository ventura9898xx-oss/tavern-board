# Persyaratan — Gnome Tavern Hackathon (Gno.land, via DoraHacks)

Sumber: halaman resmi DoraHacks https://dorahacks.io/hackathon/gnome-tavern/detail
(dicek 7 Des 2026 via cermin/ringkasan publik halaman resmi; fetch langsung ke
DoraHacks gagal dari VM ini, jadi detail di bawah disilangkan dari beberapa
ringkasan yang mengutip halaman yang sama — konsisten satu sama lain).

## Jadwal
- Submission dibuka: 23 Nov 2026 pukul 01:00 UTC
- **Deadline: 18 Des 2026 pukul 01:00 UTC = 18 Des 2026 pukul 08:00 WIB**
- Penyelenggara: GnoLand (BVI) Limited, online, terbuka global (18+,
  kecuali yurisdiksi sanksi).

## Tema
- **Tidak ada tema wajib.** Boleh dApp, realm, developer tool, atau demo kecil.
- Syarat inti: proyek **ter-deploy dan berfungsi di testnet Gno.land**
  (saat ini testnet **Onyx**, chain-id `onyx-1`), ada komponen Gno asli
  (realm/package), kode publik.

## Isi submission (DoraHacks / BUIDL)
1. Deployment live di testnet Gno.land + tautan deployment.
2. Repository kode publik.
3. Komponen Gno yang genuine (realm atau package).
4. README yang menjelaskan proyek dan cara memakainya.
5. **Video demo** yang menunjukkan proyek bekerja.
6. Deskripsi singkat proyek.

## Tidak memenuhi syarat
- Mockup desain, slide, atau konsep saja.
- Kode yang tidak ter-deploy.
- Proyek tanpa komponen Gno asli.
- Entri duplikat / salinan / mass-generated.
- **Nama proyek tidak boleh memakai awalan "Gno"** atau branding yang
  menyerupai resmi (mis. jangan menamai proyek "GnoBoard").

## Kriteria penilaian
- Kualitas teknis: 40%
- Daya tarik pengguna (user appeal): 20%
- Kreativitas: 20%
- Dokumentasi & demo: 20%

Submission tanpa deployment testnet yang bekerja + repo publik + pemakaian
Gno yang nyata = diskualifikasi.

## Hadiah (dibayar dalam GNOT pada harga pasar saat pengiriman;
## penyelenggara boleh mengganti USDC setara bila diwajibkan hukum)
- Juara 1: $2.000 (1 proyek)
- Juara 2: $1.000 (1 proyek)
- Builder Awards: $500 × 14 proyek ($7.000)
- Total hadiah muka: $10.000 tersebar ke 16 proyek (satu proyek hanya bisa
  memenangkan satu hadiah muka).
- Builder Retention Prizes: hingga $30.000 tambahan — pemenang yang terus
  membangun dapat hingga nilai hadiah mukanya lagi di bulan ke-3 dan hingga
  2× di bulan ke-6 (total pool resmi diumumkan $40.000).
- Target realistis entri ini: salah satu dari 14 Builder Awards @ $500.
- Identitas hanya dicek untuk pemenang, sebelum pembayaran (pseudonim boleh).

## Catatan teknis deployment (dari dokumentasi resmi docs.gno.land)
- Toolchain: `gno`, `gnokey`, `gnodev` — installer resmi satu baris; di VM ini
  unduhan biner rilis kena HTTP 403 dari endpoint aset GitHub API, jadi
  toolchain **dibangun dari sumber** (tag v1.8.1, Go 1.25.9) di
  `~/workspace/gno-tools/`.
- Jaringan: Onyx testnet, chain-id `onyx-1`,
  RPC `https://rpc.onyx.testnets.gno.land:443`
  (alias `https://rpc.latest.testnets.gno.land:443`),
  faucet https://faucet.gno.land, explorer https://onyx.testnets.gno.land.
- Namespace realm permissionless di Onyx berada di bawah alamat g1 deployer
  sendiri: `gno.land/r/<g1-address>/<nama-realm>`.
- Deploy: `gnokey maketx addpkg -pkgpath ... -pkgdir . -gas-fee ... -gas-wanted ...`
- Kunci testnet dibuat lokal dengan `gnokey add` — khusus testnet, tidak
  pernah dipakai untuk dana asli.
