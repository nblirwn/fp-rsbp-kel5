Laporan:
https://docs.google.com/document/d/1VS8feiQtNhXRUtn_ChlccYQcD6VeVp9rzWLCd8zxPxw/

## kelas

```
WarisanBudaya
├── WarisanBudayaKebendaan
│   └── CagarBudaya
│       ├── BendaCagarBudaya
│       ├── BangunanCagarBudaya
│       │   ├── Pura
│       │   │   ├── PuraDalem
│       │   │   ├── PuraPuseh
│       │   │   ├── PuraDesa
│       │   │   ├── PuraKahyanganJagat
│       │   │   └── PuraLuhur
│       │   ├── Masjid
│       │   ├── RumahTinggal
│       │   └── Hotel
│       ├── StrukturCagarBudaya
│       ├── SitusCagarBudaya
│       └── KawasanCagarBudaya
└── WarisanBudayaTakbenda
    ├── DomainTradisiLisan
    ├── DomainSeniPertunjukan
    ├── DomainAdatRitus
    ├── DomainPengetahuanAlam
    └── DomainKerajinanTradisional
```

## peringkat dan pejabat, Aturan 1, UU Pasal 45 dan 67

```
CagarBudaya
├── CagarBudayaNasional
│   ├── ditetapkanOleh: Menteri
│   └── izinPemindahanDari: Menteri
├── CagarBudayaProvinsi
│   ├── ditetapkanOleh: Gubernur
│   └── izinPemindahanDari: Gubernur
└── CagarBudayaKabupatenKota
    ├── ditetapkanOleh: Bupati/Wali Kota
    └── izinPemindahanDari: Bupati/Wali Kota
```

## wilayah, orang, dan kelas pendukung

```
Wilayah
└── Provinsi ── Provinsi Bali
    └── KabupatenKota ── 8 kabupaten + Kota Denpasar
        └── Kecamatan ── 50 kecamatan
            └── Desa ── 74 desa dan kelurahan

Orang
├── Pejabat ── Menteri, Gubernur, Bupati/Wali Kota
└── JuruPelihara ── 24 orang

KelompokObjek
├── Catur Angga
│   ├── Pura Luhur Tamba Waras
│   ├── Pura Luhur Pucak Petali
│   ├── Pura Luhur Muncak Sari
│   └── Pura Luhur Besi Kalung
└── DAS Pakerisan
    ├── Candi Tebing Gunung Kawi
    ├── Pura Mengening
    ├── Pura Tirta Empul
    ├── Pura Masceti Sanding
    └── Pura Puseh Sanding

Laporan ── 123 laporan pendokumentasian
```

## contoh Pura Taman Ayun

```
Pura Taman Ayun
├── IS_A: BangunanCagarBudaya
│   └── IS_A: CagarBudaya
│       └── IS_A: WarisanBudayaKebendaan
│           └── IS_A: WarisanBudaya
├── IS_A: Pura
├── IS_A: CagarBudayaNasional
│   ├── ditetapkanOleh: Menteri
│   └── izinPemindahanDari: Menteri
├── BERADA_DI: Desa Mengwi
│   └── BERADA_DI: Kecamatan Mengwi
│       └── BERADA_DI: Kabupaten Badung
│           └── BERADA_DI: Provinsi Bali
├── MEMILIKI_JURU_PELIHARA: I Made Sumarya
├── MEMILIKI_JURU_PELIHARA: I Ketut Sujaya
├── DIDOKUMENTASIKAN_DALAM: Laporan Pendokumentasian Pura Taman Ayun
├── nama: "Pura Taman Ayun"
├── lintang: -8.5418425
├── bujur: 115.1724843
└── idSumber: "4268"
```

```
408 individu
├── 123 objek warisan budaya
│   ├── 49 cagar budaya, yaitu 3 nasional, 3 provinsi, 43 kabupaten/kota
│   └── 74 warisan takbenda dalam lima domain
├── 133 wilayah
├── 24 juru pelihara
├── 123 laporan
├── 3 pejabat
└── 2 kelompok objek
```
