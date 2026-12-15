// ---------------------------------------------------------------------------
// 01 — Constraint keunikan nama. Jalankan pertama kali sebelum memuat data.

CREATE CONSTRAINT nama_kelas_unik    IF NOT EXISTS FOR (n:Class)     REQUIRE n.name IS UNIQUE;
CREATE CONSTRAINT nama_individu_unik IF NOT EXISTS FOR (n:Individual) REQUIRE n.name IS UNIQUE;

// 02 — Kelas (pola :Class/:Individual seperti TM-09), hierarki IS_A, dan aturan yang menempel di kelas.

// ---- akar dan dua cabang warisan budaya
MERGE (warisan:Class {name: "WarisanBudaya"}) ON CREATE SET warisan.label = "warisan budaya";
MERGE (kebendaan:Class {name: "WarisanBudayaKebendaan"}) ON CREATE SET kebendaan.label = "warisan budaya kebendaan"
MERGE (warisan:Class {name: "WarisanBudaya"})
MERGE (kebendaan)-[:IS_A]->(warisan);
MERGE (takbenda:Class {name: "WarisanBudayaTakbenda"}) ON CREATE SET takbenda.label = "warisan budaya takbenda"
MERGE (warisan:Class {name: "WarisanBudaya"})
MERGE (takbenda)-[:IS_A]->(warisan);

// ---- lima domain warisan takbenda
MERGE (takbenda:Class {name: "WarisanBudayaTakbenda"})
WITH takbenda
UNWIND ["DomainTradisiLisan", "DomainSeniPertunjukan", "DomainAdatRitus",
        "DomainPengetahuanAlam", "DomainKerajinanTradisional"] AS nama
MERGE (c:Class {name: nama})
MERGE (c)-[:IS_A]->(takbenda);

// ---- cagar budaya dan lima jenisnya
MERGE (cagar:Class {name: "CagarBudaya"}) ON CREATE SET cagar.label = "cagar budaya"
MERGE (kebendaan:Class {name: "WarisanBudayaKebendaan"})
MERGE (cagar)-[:IS_A]->(kebendaan);
MERGE (cagar:Class {name: "CagarBudaya"})
WITH cagar
UNWIND ["BendaCagarBudaya", "BangunanCagarBudaya", "StrukturCagarBudaya", "SitusCagarBudaya", "KawasanCagarBudaya"] AS nama
MERGE (c:Class {name: nama})
MERGE (c)-[:IS_A]->(cagar);

// ---- subjenis bangunan (subjenis pura tidak saling meniadakan)
MERGE (bangunan:Class {name: "BangunanCagarBudaya"})
WITH bangunan
UNWIND ["Pura", "Masjid", "RumahTinggal", "Hotel"] AS nama
MERGE (c:Class {name: nama})
MERGE (c)-[:IS_A]->(bangunan);
MERGE (pura:Class {name: "Pura"})
WITH pura
UNWIND ["PuraDalem", "PuraPuseh", "PuraDesa", "PuraKahyanganJagat", "PuraLuhur"] AS nama
MERGE (c:Class {name: nama})
MERGE (c)-[:IS_A]->(pura);

// ---- peringkat cagar budaya
MERGE (cagar:Class {name: "CagarBudaya"})
WITH cagar
UNWIND ["CagarBudayaNasional", "CagarBudayaProvinsi", "CagarBudayaKabupatenKota"] AS nama
MERGE (c:Class {name: nama})
MERGE (c)-[:IS_A]->(cagar);

// ---- wilayah, orang, dan kelas pendukung
MERGE (wilayah:Class {name: "Wilayah"})
WITH wilayah
UNWIND ["Provinsi", "KabupatenKota", "Kecamatan", "Desa"] AS nama
MERGE (c:Class {name: nama})
MERGE (c)-[:IS_A]->(wilayah);
MERGE (orang:Class {name: "Orang"})
WITH orang
UNWIND ["Pejabat", "JuruPelihara"] AS nama
MERGE (c:Class {name: nama})
MERGE (c)-[:IS_A]->(orang);
MERGE (:Class {name: "KelompokObjek"});
MERGE (:Class {name: "Laporan"});

// ---- kelas terdefinisi: di knowledge graph tidak ada reasoner, jadi hanya definisinya yang dicatat.
MERGE (c:Class {name: "PenyimpanBendaCagarBudaya"})
  SET c.definisi = "memuat BendaCagarBudaya";
MERGE (c:Class {name: "DapatDiadaptasi"})
  SET c.definisi = "BangunanCagarBudaya atau StrukturCagarBudaya (UU Pasal 83)";
MERGE (c:Class {name: "TidakDapatDiadaptasi"})
  SET c.definisi = "BendaCagarBudaya, SitusCagarBudaya, atau KawasanCagarBudaya (UU Pasal 83)";

// ---- ATURAN 1 (UU Pasal 45 dan 67): pejabat yang menetapkan dan yang memberi izin pemindahan mengikuti peringkat.
MERGE (pejabat:Class {name: "Pejabat"})
MERGE (p:Individual {name: "Menteri"}) ON CREATE SET p.slug = "org-menteri"
MERGE (p)-[:IS_A]->(pejabat);
MERGE (pejabat:Class {name: "Pejabat"})
MERGE (p:Individual {name: "Gubernur"}) ON CREATE SET p.slug = "org-gubernur"
MERGE (p)-[:IS_A]->(pejabat);
MERGE (pejabat:Class {name: "Pejabat"})
MERGE (p:Individual {name: "Bupati/Wali Kota"}) ON CREATE SET p.slug = "org-bupati-wali-kota"
MERGE (p)-[:IS_A]->(pejabat);

MERGE (c:Class {name: "CagarBudayaNasional"})
MERGE (p:Individual {name: "Menteri"})
MERGE (c)-[:DITETAPKAN_OLEH]->(p)
MERGE (c)-[:IZIN_PEMINDAHAN_DARI]->(p);
MERGE (c:Class {name: "CagarBudayaProvinsi"})
MERGE (p:Individual {name: "Gubernur"})
MERGE (c)-[:DITETAPKAN_OLEH]->(p)
MERGE (c)-[:IZIN_PEMINDAHAN_DARI]->(p);
MERGE (c:Class {name: "CagarBudayaKabupatenKota"})
MERGE (p:Individual {name: "Bupati/Wali Kota"})
MERGE (c)-[:DITETAPKAN_OLEH]->(p)
MERGE (c)-[:IZIN_PEMINDAHAN_DARI]->(p);

// ---- ATURAN 2 (UU Pasal 83): default dan pengecualian.
MERGE (c:Class {name: "WarisanBudaya"})         SET c.boleh_adaptasi = "tidak";
MERGE (c:Class {name: "BangunanCagarBudaya"})   SET c.boleh_adaptasi = "ya";
MERGE (c:Class {name: "StrukturCagarBudaya"})   SET c.boleh_adaptasi = "ya";

// Dihasilkan oleh tools/bangun_individu.py dari objek_warisan_budaya_bali_2026-12-05.csv (akses 2026-12-05).

MERGE (o:Individual {name: "Tenun Cepuk Rangrang"})
  ON CREATE SET o.slug = "tenun-cepuk-rangrang", o.alamatLengkap = "Dusun Karang, Desa Pajukutan, Kecamatan Nusa Penida, Kabupaten Klungkung, Provinsi Bali.", o.lintang = toFloat("-8.7593366"), o.bujur = toFloat("115.5977123"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tenun-cepuk-rangrang/", o.idSumber = "5979"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Pajukutan"}) ON CREATE SET v4.slug = "desa-pajukutan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Nusa Penida"}) ON CREATE SET v8.slug = "kec-nusa-penida"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v12.slug = "kab-klungkung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Tenun Cepuk Rangrang"}) ON CREATE SET l.slug = "5979", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tradisi Kebo Dongol"})
  ON CREATE SET o.slug = "tradisi-kebo-dongol", o.alamatLengkap = "Desa Adat Kapal, Kecamatan Mengwi, Kabupaten Badung, Provinsi Bali.", o.lintang = toFloat("-8.5688254"), o.bujur = toFloat("115.1814573"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tradisi-kebo-dongol/", o.idSumber = "5962"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Adat Kapal"}) ON CREATE SET v4.slug = "desa-adat-kapal"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Mengwi"}) ON CREATE SET v8.slug = "kec-mengwi"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Badung"}) ON CREATE SET v12.slug = "kab-badung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Tradisi Kebo Dongol"}) ON CREATE SET l.slug = "5962", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Cingkreman"})
  ON CREATE SET o.slug = "cingkreman", o.alamatLengkap = "Provinsi Bali", o.lintang = toFloat("-8.4095178"), o.bujur = toFloat("115.188916"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/cingkreman/", o.idSumber = "5867"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Provinsi Bali"}) ON CREATE SET v4.slug = "prov-bali"
MERGE (k4:Class {name: "Provinsi"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (l:Individual {name: "Laporan Cingkreman"}) ON CREATE SET l.slug = "5867", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k8:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k8)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tradisi Amuk-Amukan"})
  ON CREATE SET o.slug = "tradisi-amuk-amukan", o.alamatLengkap = "Desa Padangbulia, Kecamatan Sukasada, Kabupaten Buleleng, Provinsi Bali", o.lintang = toFloat("-8.1645854"), o.bujur = toFloat("115.12666"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tradisi-amuk-amukan/", o.idSumber = "5668"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Padangbulia"}) ON CREATE SET v4.slug = "desa-padangbulia"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Sukasada"}) ON CREATE SET v8.slug = "kec-sukasada"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Buleleng"}) ON CREATE SET v12.slug = "kab-buleleng"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Tradisi Amuk-Amukan"}) ON CREATE SET l.slug = "5668", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tari Rejang Ayunan"})
  ON CREATE SET o.slug = "tari-rejang-ayunan", o.alamatLengkap = "Desa Pupuan, Kecamatan Pupuan, Kabupaten Tabanan, Provinsi Bali", o.lintang = toFloat("-8.3280902"), o.bujur = toFloat("115.0297338"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tari-rejang-ayunan/", o.idSumber = "5809"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Pupuan"}) ON CREATE SET v4.slug = "desa-pupuan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Pupuan"}) ON CREATE SET v8.slug = "kec-pupuan"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v12.slug = "kab-tabanan"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Tari Rejang Ayunan"}) ON CREATE SET l.slug = "5809", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tari Baris Panah"})
  ON CREATE SET o.slug = "tari-baris-panah", o.alamatLengkap = "Banjar Dinas Kangkaang, Desa Kertha Mandala, Kecamatan Abang, Kabupaten Karangasem, Provinsi Bali", o.lintang = toFloat("-8.3530585"), o.bujur = toFloat("115.6194027"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tari-baris-panah/", o.idSumber = "5623"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Kertha Mandala"}) ON CREATE SET v4.slug = "desa-kertha-mandala"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Abang"}) ON CREATE SET v8.slug = "kec-abang"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Karangasem"}) ON CREATE SET v12.slug = "kab-karangasem"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Tari Baris Panah"}) ON CREATE SET l.slug = "5623", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Usada Bali"})
  ON CREATE SET o.slug = "usada-bali", o.alamatLengkap = "Provinsi Bali", o.lintang = toFloat("-8.4095178"), o.bujur = toFloat("115.188916"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/usada-bali/", o.idSumber = "5615"
MERGE (k2:Class {name: "DomainPengetahuanAlam"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Provinsi Bali"}) ON CREATE SET v4.slug = "prov-bali"
MERGE (k4:Class {name: "Provinsi"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (l:Individual {name: "Laporan Usada Bali"}) ON CREATE SET l.slug = "5615", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k8:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k8)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tradisi Siat Yeh Banjar Teba"})
  ON CREATE SET o.slug = "tradisi-siat-yeh-banjar-teba", o.alamatLengkap = "Banjar Teba, Desa Adat Jimbaran, Kecamatan Kuta Selatan, Kabupaten Badung, Provinsi Bali", o.lintang = toFloat("-8.7855882"), o.bujur = toFloat("115.1661257"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tradisi-siat-yeh-banjar-teba/", o.idSumber = "5603"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Adat Jimbaran"}) ON CREATE SET v4.slug = "desa-adat-jimbaran"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Kuta Selatan"}) ON CREATE SET v8.slug = "kec-kuta-selatan"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Badung"}) ON CREATE SET v12.slug = "kab-badung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Tradisi Siat Yeh Banjar Teba"}) ON CREATE SET l.slug = "5603", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Gaya Lukisan I Gusti Made Deblog"})
  ON CREATE SET o.slug = "gaya-lukisan-i-gusti-made-deblog", o.alamatLengkap = "Kota Denpasar", o.lintang = toFloat("-8.6559348"), o.bujur = toFloat("115.2168231"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/gaya-lukisan-i-gusti-made-deblog/", o.idSumber = "5481"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kota Denpasar"}) ON CREATE SET v4.slug = "kab-denpasar"
MERGE (k4:Class {name: "KabupatenKota"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Provinsi Bali"}) ON CREATE SET v8.slug = "prov-bali"
MERGE (k8:Class {name: "Provinsi"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (l:Individual {name: "Laporan Gaya Lukisan I Gusti Made Deblog"}) ON CREATE SET l.slug = "5481", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k12:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k12)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Karya Pemijilan Ida Bhatara Sakti Ngerta Gumi"})
  ON CREATE SET o.slug = "karya-pemijilan-ida-bhatara-sakti-ngerta-gumi", o.alamatLengkap = "Desa Adat Selat, Kecamatan Selat, Kabupaten Karangasem, Provinsi Bali.", o.lintang = toFloat("-8.4361355"), o.bujur = toFloat("115.474576"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/karya-pemijilan-ida-bhatara-sakti-ngerta-gumi/", o.idSumber = "5475"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Adat Selat"}) ON CREATE SET v4.slug = "desa-adat-selat"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Selat"}) ON CREATE SET v8.slug = "kec-selat"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Karangasem"}) ON CREATE SET v12.slug = "kab-karangasem"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Karya Pemijilan Ida Bhatara Sakti Ngerta Gumi"}) ON CREATE SET l.slug = "5475", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Mengarak Sokok"})
  ON CREATE SET o.slug = "mengarak-sokok", o.alamatLengkap = "Desa Pegayaman, Kecamatan Sukasada, Kabupaten Buleleng, Provinsi Bali.", o.lintang = toFloat("-8.2353071"), o.bujur = toFloat("115.1592718"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/mengarak-sokok/", o.idSumber = "5446"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Pegayaman"}) ON CREATE SET v4.slug = "desa-pegayaman"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Sukasada"}) ON CREATE SET v8.slug = "kec-sukasada"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Buleleng"}) ON CREATE SET v12.slug = "kab-buleleng"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Mengarak Sokok"}) ON CREATE SET l.slug = "5446", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Arak Bali"})
  ON CREATE SET o.slug = "arak-bali", o.alamatLengkap = "Kabupaten Karangasem, Provinsi Bali", o.lintang = toFloat("-8.3465933"), o.bujur = toFloat("115.5207358"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/arak-bali/", o.idSumber = "4488"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kabupaten Karangasem"}) ON CREATE SET v4.slug = "kab-karangasem"
MERGE (k4:Class {name: "KabupatenKota"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Provinsi Bali"}) ON CREATE SET v8.slug = "prov-bali"
MERGE (k8:Class {name: "Provinsi"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (l:Individual {name: "Laporan Arak Bali"}) ON CREATE SET l.slug = "4488", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k12:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k12)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Barong Swari"})
  ON CREATE SET o.slug = "barong-swari", o.alamatLengkap = "Desa Jumpai, Kecamatan Klungkung, Kabupaten Klungkung, Provinsi Bali", o.lintang = toFloat("-8.5727729"), o.bujur = toFloat("115.4170814"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/barong-swari/", o.idSumber = "5416"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Jumpai"}) ON CREATE SET v4.slug = "desa-jumpai"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Klungkung"}) ON CREATE SET v8.slug = "kec-klungkung"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v12.slug = "kab-klungkung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Barong Swari"}) ON CREATE SET l.slug = "5416", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Ngaben"})
  ON CREATE SET o.slug = "ngaben", o.alamatLengkap = "Provinsi Bali", o.lintang = toFloat("-8.4095178"), o.bujur = toFloat("115.188916"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/ngaben/", o.idSumber = "5401"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Provinsi Bali"}) ON CREATE SET v4.slug = "prov-bali"
MERGE (k4:Class {name: "Provinsi"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (l:Individual {name: "Laporan Ngaben"}) ON CREATE SET l.slug = "5401", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k8:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k8)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Kerajinan Uyah Kusamba"})
  ON CREATE SET o.slug = "kerajinan-uyah-kusamba", o.alamatLengkap = "Desa Kusamba, Kecamatan Dawan, Kabupaten Klungkung, Provinsi Bali.", o.lintang = toFloat("-8.564497"), o.bujur = toFloat("115.4452197"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/kerajinan-uyah-kusamba/", o.idSumber = "5130"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Kusamba"}) ON CREATE SET v4.slug = "desa-kusamba"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Dawan"}) ON CREATE SET v8.slug = "kec-dawan"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v12.slug = "kab-klungkung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Kerajinan Uyah Kusamba"}) ON CREATE SET l.slug = "5130", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Kerajinan Gamelan"})
  ON CREATE SET o.slug = "kerajinan-gamelan", o.alamatLengkap = "Desa Tihingan, Kecamatan Banjarangkan, Kabupaten Klungkung, Provinsi Bali.", o.lintang = toFloat("-8.5395358"), o.bujur = toFloat("115.3874591"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/kerajinan-gamelan/", o.idSumber = "5067"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Tihingan"}) ON CREATE SET v4.slug = "desa-tihingan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Banjarangkan"}) ON CREATE SET v8.slug = "kec-banjarangkan"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v12.slug = "kab-klungkung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Kerajinan Gamelan"}) ON CREATE SET l.slug = "5067", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Kerajinan Genta"})
  ON CREATE SET o.slug = "kerajinan-genta", o.alamatLengkap = "Desa Adat Budaga, Kelurahan Semarapura Kauh, Kecamatan Klungkung, Kabupaten Klungkung, Provinsi Bali.", o.lintang = toFloat("-8.5301953"), o.bujur = toFloat("115.394865"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/kerajinan-genta/", o.idSumber = "5054"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kelurahan Semarapura Kauh"}) ON CREATE SET v4.slug = "kel-semarapura-kauh"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Klungkung"}) ON CREATE SET v8.slug = "kec-klungkung"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v12.slug = "kab-klungkung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Kerajinan Genta"}) ON CREATE SET l.slug = "5054", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tenun Rangrang Nusa Penida"})
  ON CREATE SET o.slug = "tenun-rangrang-nusa-penida", o.alamatLengkap = "Desa Pejukutan, Kecamatan Nusa Penida, Kabupaten Klungkung, Provinsi Bali.", o.lintang = toFloat("-8.7593366"), o.bujur = toFloat("115.5977123"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tenun-rangrang-nusa-penida/", o.idSumber = "5048"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Pejukutan"}) ON CREATE SET v4.slug = "desa-pejukutan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Nusa Penida"}) ON CREATE SET v8.slug = "kec-nusa-penida"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v12.slug = "kab-klungkung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Tenun Rangrang Nusa Penida"}) ON CREATE SET l.slug = "5048", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Kerajinan Perak Celuk"})
  ON CREATE SET o.slug = "kerajinan-perak-celuk", o.alamatLengkap = "Desa Celuk, Kecamatan Sukawati, Kabupaten Gianyar, Provinsi Bali", o.lintang = toFloat("-8.6017521"), o.bujur = toFloat("115.2733865"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/kerajinan-perak-celuk/", o.idSumber = "5024"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Celuk"}) ON CREATE SET v4.slug = "desa-celuk"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Sukawati"}) ON CREATE SET v8.slug = "kec-sukawati"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Gianyar"}) ON CREATE SET v12.slug = "kab-gianyar"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Kerajinan Perak Celuk"}) ON CREATE SET l.slug = "5024", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Sampi Gerumbungan"})
  ON CREATE SET o.slug = "sampi-gerumbungan", o.alamatLengkap = "Kabupaten Buleleng, Provinsi Bali", o.lintang = toFloat("-8.1213758"), o.bujur = toFloat("115.0781804"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/sampi-gerumbungan/", o.idSumber = "5005"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kabupaten Buleleng"}) ON CREATE SET v4.slug = "kab-buleleng"
MERGE (k4:Class {name: "KabupatenKota"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Provinsi Bali"}) ON CREATE SET v8.slug = "prov-bali"
MERGE (k8:Class {name: "Provinsi"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (l:Individual {name: "Laporan Sampi Gerumbungan"}) ON CREATE SET l.slug = "5005", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k12:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k12)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Jaja Laklak"})
  ON CREATE SET o.slug = "jaja-laklak", o.alamatLengkap = "Provinsi Bali", o.lintang = toFloat("-8.4095178"), o.bujur = toFloat("115.188916"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/jaja-laklak/", o.idSumber = "4358"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Provinsi Bali"}) ON CREATE SET v4.slug = "prov-bali"
MERGE (k4:Class {name: "Provinsi"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (l:Individual {name: "Laporan Inventarisasi Jaja Laklak"}) ON CREATE SET l.slug = "4358", l.jenisKegiatanLaporan = "Inventarisasi"
MERGE (k8:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k8)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tari Rejang Gede"})
  ON CREATE SET o.slug = "tari-rejang-gede", o.alamatLengkap = "Banjar Adat Tihingan, Desa Bebandem, Kecamatan Bebandem, Kabupaten Karangasem, Provinsi Bali.", o.lintang = toFloat("-8.43892"), o.bujur = toFloat("115.563301"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tari-rejang-gede/", o.idSumber = "4989"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Bebandem"}) ON CREATE SET v4.slug = "desa-bebandem"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Bebandem"}) ON CREATE SET v8.slug = "kec-bebandem"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Karangasem"}) ON CREATE SET v12.slug = "kab-karangasem"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Tari Rejang Gede"}) ON CREATE SET l.slug = "4989", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Bumbung Kepyak"})
  ON CREATE SET o.slug = "bumbung-kepyak", o.alamatLengkap = "Lingkungan Dewasana, Kelurahan Pendem, Kabupaten Jembrana, Provinsi Bali", o.lintang = toFloat("-8.2922644"), o.bujur = toFloat("114.6400737"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/bumbung-kepyak/", o.idSumber = "4840"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kelurahan Pendem"}) ON CREATE SET v4.slug = "kel-pendem"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Jembrana"}) ON CREATE SET v8.slug = "kec-jembrana"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Jembrana"}) ON CREATE SET v12.slug = "kab-jembrana"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Bumbung Kepyak"}) ON CREATE SET l.slug = "4840", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tenun Cagcag"})
  ON CREATE SET o.slug = "tenun-cagcag", o.alamatLengkap = "Kabupaten Jembrana, Provinsi Bali", o.lintang = toFloat("-8.3233438"), o.bujur = toFloat("114.6667939"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tenun-cagcag/", o.idSumber = "4833"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kabupaten Jembrana"}) ON CREATE SET v4.slug = "kab-jembrana"
MERGE (k4:Class {name: "KabupatenKota"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Provinsi Bali"}) ON CREATE SET v8.slug = "prov-bali"
MERGE (k8:Class {name: "Provinsi"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (l:Individual {name: "Laporan Tenun Cagcag"}) ON CREATE SET l.slug = "4833", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k12:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k12)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Layangan Tradisional Bali"})
  ON CREATE SET o.slug = "layangan-tradisional-bali", o.alamatLengkap = "Provinsi Bali", o.lintang = toFloat("-8.4095178"), o.bujur = toFloat("115.188916"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/layangan-tradisional-bali/", o.idSumber = "4755"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Provinsi Bali"}) ON CREATE SET v4.slug = "prov-bali"
MERGE (k4:Class {name: "Provinsi"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (l:Individual {name: "Laporan Layangan Tradisional Bali"}) ON CREATE SET l.slug = "4755", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k8:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k8)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Hari Suci Nyepi"})
  ON CREATE SET o.slug = "hari-suci-nyepi", o.alamatLengkap = "Provinsi Bali", o.lintang = toFloat("-8.4095178"), o.bujur = toFloat("115.188916"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/hari-suci-nyepi/", o.idSumber = "4748"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Provinsi Bali"}) ON CREATE SET v4.slug = "prov-bali"
MERGE (k4:Class {name: "Provinsi"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (l:Individual {name: "Laporan Hari Suci Nyepi"}) ON CREATE SET l.slug = "4748", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k8:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k8)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Kendang Mebarung"})
  ON CREATE SET o.slug = "kendang-mebarung", o.alamatLengkap = "Kabupaten Jembrana, Provinsi Bali", o.lintang = toFloat("-8.3233438"), o.bujur = toFloat("114.6667939"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/kendang-mebarung/", o.idSumber = "4696"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kabupaten Jembrana"}) ON CREATE SET v4.slug = "kab-jembrana"
MERGE (k4:Class {name: "KabupatenKota"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Provinsi Bali"}) ON CREATE SET v8.slug = "prov-bali"
MERGE (k8:Class {name: "Provinsi"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (l:Individual {name: "Laporan Kendang Mebarung"}) ON CREATE SET l.slug = "4696", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k12:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k12)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Jukut Gonda"})
  ON CREATE SET o.slug = "jukut-gonda", o.alamatLengkap = "Kabupaten Tabanan, Provinsi Bali", o.lintang = toFloat("-8.5375566"), o.bujur = toFloat("115.1246918"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/jukut-gonda/", o.idSumber = "4663"
MERGE (k2:Class {name: "DomainPengetahuanAlam"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v4.slug = "kab-tabanan"
MERGE (k4:Class {name: "KabupatenKota"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Provinsi Bali"}) ON CREATE SET v8.slug = "prov-bali"
MERGE (k8:Class {name: "Provinsi"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (l:Individual {name: "Laporan Jukut Gonda"}) ON CREATE SET l.slug = "4663", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k12:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k12)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Megandu"})
  ON CREATE SET o.slug = "megandu", o.alamatLengkap = "Banjar Ole, Desa Dauh Puri Marga, Kecamatan Marga, Kabupaten Tabanan, Provinsi Bali.", o.lintang = toFloat("-8.4705766"), o.bujur = toFloat("115.1591953"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/megandu/", o.idSumber = "4657"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Dauh Puri Marga"}) ON CREATE SET v4.slug = "desa-dauh-puri-marga"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Marga"}) ON CREATE SET v8.slug = "kec-marga"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v12.slug = "kab-tabanan"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Megandu"}) ON CREATE SET l.slug = "4657", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Nganten Masal Pengotan Bangli"})
  ON CREATE SET o.slug = "nganten-masal-pengotan-bangli", o.alamatLengkap = "Desa Adat Pengotan, Kecamatan Bangli, Kabupaten Bangli, Provinsi Bali.", o.lintang = toFloat("-8.3223227"), o.bujur = toFloat("115.3607966"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/nganten-masal-pengotan-bangli/", o.idSumber = "4648"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Adat Pengotan"}) ON CREATE SET v4.slug = "desa-adat-pengotan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Bangli"}) ON CREATE SET v8.slug = "kec-bangli"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Bangli"}) ON CREATE SET v12.slug = "kab-bangli"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Nganten Masal Pengotan Bangli"}) ON CREATE SET l.slug = "4648", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Mejaran-jaran"})
  ON CREATE SET o.slug = "mejaran-jaran", o.alamatLengkap = "Desa Banyuning, Kecamatan Buleleng, Kabupaten Buleleng, Provinsi Bali", o.lintang = toFloat("-8.1159153"), o.bujur = toFloat("115.1029403"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/mejaran-jaran/", o.idSumber = "4636"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Banyuning"}) ON CREATE SET v4.slug = "desa-banyuning"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Buleleng"}) ON CREATE SET v8.slug = "kec-buleleng"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Buleleng"}) ON CREATE SET v12.slug = "kab-buleleng"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Mejaran-jaran"}) ON CREATE SET l.slug = "4636", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Loloh Cemcem"})
  ON CREATE SET o.slug = "loloh-cemcem", o.alamatLengkap = "Desa Adat Penglipuran, Kecamatan Bangli, Kabupaten Bangli, Provinsi Bali", o.lintang = toFloat("-8.4225039"), o.bujur = toFloat("115.3597531"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/loloh-cemcem/", o.idSumber = "4617"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Adat Penglipuran"}) ON CREATE SET v4.slug = "desa-adat-penglipuran"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Bangli"}) ON CREATE SET v8.slug = "kec-bangli"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Bangli"}) ON CREATE SET v12.slug = "kab-bangli"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Loloh Cemcem"}) ON CREATE SET l.slug = "4617", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Uyah Amed"})
  ON CREATE SET o.slug = "uyah-amed", o.alamatLengkap = "Desa Amed, Kecamatan Abang, Kabupaten Karangasem, Provinsi Bali", o.lintang = toFloat("-8.3354249"), o.bujur = toFloat("115.6576354"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/uyah-amed/", o.idSumber = "4577"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Amed"}) ON CREATE SET v4.slug = "desa-amed"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Abang"}) ON CREATE SET v8.slug = "kec-abang"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Karangasem"}) ON CREATE SET v12.slug = "kab-karangasem"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Uyah Amed"}) ON CREATE SET l.slug = "4577", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Puseh Kangin Carangsari"})
  ON CREATE SET o.slug = "pura-puseh-kangin-carangsari", o.alamatLengkap = "Banjar Senapan, Desa Carangsari, Kecamatan Petang, Kabupaten Carangsari, Bali", o.lintang = toFloat("-8.4468886"), o.bujur = toFloat("115.2220732"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-puseh-kangin-carangsari/", o.idSumber = "4567"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraPuseh"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Carangsari"}) ON CREATE SET v8.slug = "desa-carangsari"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Petang"}) ON CREATE SET v12.slug = "kec-petang"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Badung"}) ON CREATE SET v16.slug = "kab-badung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Wayan Sundra"}) ON CREATE SET j0.slug = "org-i-wayan-sundra"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Pura Puseh Kangin Carangsari"}) ON CREATE SET l.slug = "4567", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Dalem Surya"})
  ON CREATE SET o.slug = "pura-dalem-surya", o.alamatLengkap = "Desa Adat Sembung Sobangan, Desa Sembung, Kec. Mengwi, Kab. Badung, Bali", o.lintang = toFloat("-8.472848"), o.bujur = toFloat("115.1937105"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-dalem-surya/", o.idSumber = "4558"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraDalem"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Sembung"}) ON CREATE SET v8.slug = "desa-sembung"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Mengwi"}) ON CREATE SET v12.slug = "kec-mengwi"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Badung"}) ON CREATE SET v16.slug = "kab-badung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Dalem Surya 2007"}) ON CREATE SET l.slug = "4558", l.jenisKegiatanLaporan = "Inventarisasi", l.tahunLaporan = toInteger("2007")
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Dalem Sarin Bwana"})
  ON CREATE SET o.slug = "pura-dalem-sarin-bwana", o.alamatLengkap = "Kelurahan Jimbaran, Kec. Kuta Selatan, Kab. Badung, Bali", o.lintang = toFloat("-8.7941984"), o.bujur = toFloat("115.154356"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-dalem-sarin-bwana/", o.idSumber = "4553"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraDalem"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Kelurahan Jimbaran"}) ON CREATE SET v8.slug = "kel-jimbaran"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Kuta Selatan"}) ON CREATE SET v12.slug = "kec-kuta-selatan"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Badung"}) ON CREATE SET v16.slug = "kab-badung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Dalem Sarin Bwana"}) ON CREATE SET l.slug = "4553", l.jenisKegiatanLaporan = "Inventarisasi"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Nyepi Segara"})
  ON CREATE SET o.slug = "nyepi-segara", o.alamatLengkap = "Desa Kusamba, Kecamatan Dawan, Kabupaten Klungkung, Provinsi Bali", o.lintang = toFloat("-8.564497"), o.bujur = toFloat("115.4452197"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/nyepi-segara/", o.idSumber = "4533"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Kusamba"}) ON CREATE SET v4.slug = "desa-kusamba"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Dawan"}) ON CREATE SET v8.slug = "kec-dawan"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v12.slug = "kab-klungkung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Nyepi Segara"}) ON CREATE SET l.slug = "4533", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Petirtaan Pura Penataran Agung Bukian"})
  ON CREATE SET o.slug = "petirtaan-pura-penataran-agung-bukian", o.alamatLengkap = "Desa Adat Bukian, Desa Pelaga, Kec. Petang, Kab. Badung, Bali", o.lintang = toFloat("-8.3116819"), o.bujur = toFloat("115.2252623"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/petirtaan-pura-penataran-agung-bukian/", o.idSumber = "4515"
MERGE (k2:Class {name: "StrukturCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k4)
MERGE (v6:Individual {name: "Desa Pelaga"}) ON CREATE SET v6.slug = "desa-pelaga"
MERGE (k6:Class {name: "Desa"})
MERGE (v6)-[:IS_A]->(k6)
MERGE (o)-[:BERADA_DI]->(v6)
MERGE (v10:Individual {name: "Kecamatan Petang"}) ON CREATE SET v10.slug = "kec-petang"
MERGE (k10:Class {name: "Kecamatan"})
MERGE (v10)-[:IS_A]->(k10)
MERGE (v6)-[:BERADA_DI]->(v10)
MERGE (v14:Individual {name: "Kabupaten Badung"}) ON CREATE SET v14.slug = "kab-badung"
MERGE (k14:Class {name: "KabupatenKota"})
MERGE (v14)-[:IS_A]->(k14)
MERGE (v10)-[:BERADA_DI]->(v14)
MERGE (v18:Individual {name: "Provinsi Bali"}) ON CREATE SET v18.slug = "prov-bali"
MERGE (k18:Class {name: "Provinsi"})
MERGE (v18)-[:IS_A]->(k18)
MERGE (v14)-[:BERADA_DI]->(v18)
MERGE (l:Individual {name: "Laporan Pendataan dan perekaman Petirtaan Pura Penataran Agung Bukian"}) ON CREATE SET l.slug = "4515", l.jenisKegiatanLaporan = "Pendataan dan perekaman"
MERGE (k22:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k22)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Desa Lan Puseh Sibanggede"})
  ON CREATE SET o.slug = "pura-desa-lan-puseh-sibanggede", o.alamatLengkap = "Desa Sibang Gede, Kec. Abiansemal, Kab. Badung, Bali", o.lintang = toFloat("-8.5790444"), o.bujur = toFloat("115.2175672"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-desa-lan-puseh-sibanggede/", o.idSumber = "4473"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraDesa"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "PuraPuseh"})
MERGE (o)-[:IS_A]->(k6)
MERGE (k8:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k8)
MERGE (v10:Individual {name: "Desa Sibang Gede"}) ON CREATE SET v10.slug = "desa-sibang-gede"
MERGE (k10:Class {name: "Desa"})
MERGE (v10)-[:IS_A]->(k10)
MERGE (o)-[:BERADA_DI]->(v10)
MERGE (v14:Individual {name: "Kecamatan Abiansemal"}) ON CREATE SET v14.slug = "kec-abiansemal"
MERGE (k14:Class {name: "Kecamatan"})
MERGE (v14)-[:IS_A]->(k14)
MERGE (v10)-[:BERADA_DI]->(v14)
MERGE (v18:Individual {name: "Kabupaten Badung"}) ON CREATE SET v18.slug = "kab-badung"
MERGE (k18:Class {name: "KabupatenKota"})
MERGE (v18)-[:IS_A]->(k18)
MERGE (v14)-[:BERADA_DI]->(v18)
MERGE (v22:Individual {name: "Provinsi Bali"}) ON CREATE SET v22.slug = "prov-bali"
MERGE (k22:Class {name: "Provinsi"})
MERGE (v22)-[:IS_A]->(k22)
MERGE (v18)-[:BERADA_DI]->(v22)
MERGE (l:Individual {name: "Laporan Pendataan dan perekaman Pura Desa Lan Puseh Sibanggede"}) ON CREATE SET l.slug = "4473", l.jenisKegiatanLaporan = "Pendataan dan perekaman"
MERGE (k26:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k26)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Luwur Gunung Kukus Gwa Gong"})
  ON CREATE SET o.slug = "pura-luwur-gunung-kukus-gwa-gong", o.alamatLengkap = "Jalan Goa Gong, Kelurahan Jimbaran, Kecamatan Kuta Selatan, Kabupaten Badung, Bali", o.lintang = toFloat("-8.8061773"), o.bujur = toFloat("115.176391"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-luwur-gunung-kukus-gwa-gong/", o.idSumber = "4464"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraLuhur"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Kelurahan Jimbaran"}) ON CREATE SET v8.slug = "kel-jimbaran"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Kuta Selatan"}) ON CREATE SET v12.slug = "kec-kuta-selatan"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Badung"}) ON CREATE SET v16.slug = "kab-badung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Luwur Gunung Kukus Gwa Gong"}) ON CREATE SET l.slug = "4464", l.jenisKegiatanLaporan = "Inventarisasi"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Kuliner Tradisional Topot Peliatan"})
  ON CREATE SET o.slug = "kuliner-tradisional-topot-peliatan", o.alamatLengkap = "Desa Peliatan, Kecamatan Ubud, Kabupaten Gianyar, Provinsi Bali", o.lintang = toFloat("-8.5237693"), o.bujur = toFloat("115.2683059"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/kuliner-tradisional-topot-peliatan/", o.idSumber = "4456"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Peliatan"}) ON CREATE SET v4.slug = "desa-peliatan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Ubud"}) ON CREATE SET v8.slug = "kec-ubud"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Gianyar"}) ON CREATE SET v12.slug = "kab-gianyar"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Kuliner Tradisional Topot Peliatan"}) ON CREATE SET l.slug = "4456", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Kahyangan Jagat Dalem Solo"})
  ON CREATE SET o.slug = "pura-kahyangan-jagat-dalem-solo", o.alamatLengkap = "Dusun Aseman, Desa Sedang, Kecamatan Abiansemal, Kabupaten Badung, Bali", o.lintang = toFloat("-8.5761154"), o.bujur = toFloat("115.2341252"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-kahyangan-jagat-dalem-solo/", o.idSumber = "4440"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraKahyanganJagat"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Sedang"}) ON CREATE SET v8.slug = "desa-sedang"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Abiansemal"}) ON CREATE SET v12.slug = "kec-abiansemal"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Badung"}) ON CREATE SET v16.slug = "kab-badung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Ketut Suwena"}) ON CREATE SET j0.slug = "org-i-ketut-suwena"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Kahyangan Jagat Dalem Solo 2006"}) ON CREATE SET l.slug = "4440", l.jenisKegiatanLaporan = "Inventarisasi", l.tahunLaporan = toInteger("2006")
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tari Daa Malom"})
  ON CREATE SET o.slug = "tari-daa-malom", o.alamatLengkap = "Desa Adat Ngis, Kecamatan Manggis, Kabupaten Karangasem, Provinsi Bali", o.lintang = toFloat("-8.4729765"), o.bujur = toFloat("115.5473838"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tari-daa-malom/", o.idSumber = "4434"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Adat Ngis"}) ON CREATE SET v4.slug = "desa-adat-ngis"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Manggis"}) ON CREATE SET v8.slug = "kec-manggis"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Karangasem"}) ON CREATE SET v12.slug = "kab-karangasem"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Tari Daa Malom"}) ON CREATE SET l.slug = "4434", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tradisi Melukat"})
  ON CREATE SET o.slug = "tradisi-melukat", o.alamatLengkap = "Provinsi Bali", o.lintang = toFloat("-8.4095178"), o.bujur = toFloat("115.188916"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tradisi-melukat/", o.idSumber = "4420"
MERGE (k2:Class {name: "DomainTradisiLisan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Provinsi Bali"}) ON CREATE SET v4.slug = "prov-bali"
MERGE (k4:Class {name: "Provinsi"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (l:Individual {name: "Laporan Tradisi Melukat"}) ON CREATE SET l.slug = "4420", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k8:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k8)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Kereban Langit"})
  ON CREATE SET o.slug = "pura-kereban-langit", o.alamatLengkap = "Banjar Pekandelan, Kelurahan Sading, Kecamatan Mengwi, Kabupaten Badung, Bali", o.lintang = toFloat("-8.5981073"), o.bujur = toFloat("115.1912694"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-kereban-langit/", o.idSumber = "4378"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Kelurahan Sading"}) ON CREATE SET v8.slug = "kel-sading"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Mengwi"}) ON CREATE SET v12.slug = "kec-mengwi"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Badung"}) ON CREATE SET v16.slug = "kab-badung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Pendokumentasian Pura Kereban Langit"}) ON CREATE SET l.slug = "4378", l.jenisKegiatanLaporan = "Pendokumentasian"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Luhur Giri Kusuma"})
  ON CREATE SET o.slug = "pura-luhur-giri-kusuma", o.alamatLengkap = "Jalan Ciung Wanara No.27, Desa Blahkiuh, Kecamatan Abiansemal, Kabupaten Badung, Bali", o.lintang = toFloat("-8.5128862"), o.bujur = toFloat("115.2099213"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-luhur-giri-kusuma/", o.idSumber = "4370"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraLuhur"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Blahkiuh"}) ON CREATE SET v8.slug = "desa-blahkiuh"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Abiansemal"}) ON CREATE SET v12.slug = "kec-abiansemal"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Badung"}) ON CREATE SET v16.slug = "kab-badung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Pendataan dan perekaman Pura Luhur Giri Kusuma"}) ON CREATE SET l.slug = "4370", l.jenisKegiatanLaporan = "Pendataan dan perekaman"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Mebayang-Bayang"})
  ON CREATE SET o.slug = "mebayang-bayang", o.alamatLengkap = "Desa Adat Sengkiding, Desa Aan, Kecamatan Banjarangkan, Kabupaten Klungkung, Provinsi Bali", o.lintang = toFloat("-8.5051726"), o.bujur = toFloat("115.3784584"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/mebayang-bayang/", o.idSumber = "4352"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Aan"}) ON CREATE SET v4.slug = "desa-aan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Banjarangkan"}) ON CREATE SET v8.slug = "kec-banjarangkan"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v12.slug = "kab-klungkung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Mebayang-Bayang"}) ON CREATE SET l.slug = "4352", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Luhur Uluwatu"})
  ON CREATE SET o.slug = "pura-luhur-uluwatu", o.alamatLengkap = "Desa Pecatu, Kecamatan Kuta Selatan, Kabupaten Badung, Bali", o.lintang = toFloat("-8.8291432"), o.bujur = toFloat("115.0849069"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-luhur-uluwatu/", o.idSumber = "4345"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraLuhur"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Pecatu"}) ON CREATE SET v8.slug = "desa-pecatu"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Kuta Selatan"}) ON CREATE SET v12.slug = "kec-kuta-selatan"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Badung"}) ON CREATE SET v16.slug = "kab-badung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Luhur Uluwatu"}) ON CREATE SET l.slug = "4345", l.jenisKegiatanLaporan = "Inventarisasi"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Purusada Kapal"})
  ON CREATE SET o.slug = "pura-purusada-kapal", o.alamatLengkap = "Jalan Soka No.8, Kelurahan Kapal, Kecamatan Mengwi, Kabupaten Badung, Bali", o.lintang = toFloat("-8.5698507"), o.bujur = toFloat("115.1783913"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-purusada-kapal/", o.idSumber = "4337"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Kelurahan Kapal"}) ON CREATE SET v8.slug = "kel-kapal"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Mengwi"}) ON CREATE SET v12.slug = "kec-mengwi"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Badung"}) ON CREATE SET v16.slug = "kab-badung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Pendataan dan perekaman Pura Purusada Kapal"}) ON CREATE SET l.slug = "4337", l.jenisKegiatanLaporan = "Pendataan dan perekaman"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Baris Sumbu Desa Adat Semanik"})
  ON CREATE SET o.slug = "baris-sumbu-desa-adat-semanik", o.alamatLengkap = "Banjar Semanik, Desa Pelaga, Kecamatan Petang, Kabupaten Badung, Provinsi Bali", o.lintang = toFloat("-8.2916958"), o.bujur = toFloat("115.2185573"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/baris-sumbu-desa-adat-semanik/", o.idSumber = "4318"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Pelaga"}) ON CREATE SET v4.slug = "desa-pelaga"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Petang"}) ON CREATE SET v8.slug = "kec-petang"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Badung"}) ON CREATE SET v12.slug = "kab-badung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Baris Sumbu Desa Adat Semanik"}) ON CREATE SET l.slug = "4318", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Saih"})
  ON CREATE SET o.slug = "pura-saih", o.alamatLengkap = "Jalan Raya Lukluk Denpasar-Gilimanuk, Kelurahan Lukluk, Kecamatan Mengwi, Kabupaten Badung, Bali", o.lintang = toFloat("-8.5881326"), o.bujur = toFloat("115.1872189"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-saih/", o.idSumber = "4291"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Kelurahan Lukluk"}) ON CREATE SET v8.slug = "kel-lukluk"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Mengwi"}) ON CREATE SET v12.slug = "kec-mengwi"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Badung"}) ON CREATE SET v16.slug = "kab-badung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Pendokumentasian Pura Saih"}) ON CREATE SET l.slug = "4291", l.jenisKegiatanLaporan = "Pendokumentasian"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Selonding"})
  ON CREATE SET o.slug = "pura-selonding", o.alamatLengkap = "Banjar Kangin, Desa Pecatu, Kecamatan Kuta Selatan, Kabupaten Badung, Bali", o.lintang = toFloat("-8.8440016"), o.bujur = toFloat("115.1156606"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-selonding/", o.idSumber = "4282"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Pecatu"}) ON CREATE SET v8.slug = "desa-pecatu"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Kuta Selatan"}) ON CREATE SET v12.slug = "kec-kuta-selatan"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Badung"}) ON CREATE SET v16.slug = "kab-badung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Selonding"}) ON CREATE SET l.slug = "4282", l.jenisKegiatanLaporan = "Inventarisasi"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Taman Ayun"})
  ON CREATE SET o.slug = "pura-taman-ayun", o.alamatLengkap = "Jl. Ayodya No.10, Mengwi, Kec. Mengwi, Kabupaten Badung, Bali 80351", o.lintang = toFloat("-8.5418425"), o.bujur = toFloat("115.1724843"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-taman-ayun/", o.idSumber = "4268"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaNasional"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Mengwi"}) ON CREATE SET v8.slug = "desa-mengwi"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Mengwi"}) ON CREATE SET v12.slug = "kec-mengwi"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Badung"}) ON CREATE SET v16.slug = "kab-badung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Made Sumarya"}) ON CREATE SET j0.slug = "org-i-made-sumarya"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (j1:Individual {name: "I Ketut Sujaya"}) ON CREATE SET j1.slug = "org-i-ketut-sujaya"
MERGE (k28:Class {name: "JuruPelihara"})
MERGE (j1)-[:IS_A]->(k28)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j1)
MERGE (l:Individual {name: "Laporan Pendokumentasian Pura Taman Ayun"}) ON CREATE SET l.slug = "4268", l.jenisKegiatanLaporan = "Pendokumentasian"
MERGE (k32:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k32)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Candi Tebing Gunung Kawi"})
  ON CREATE SET o.slug = "candi-tebing-gunung-kawi", o.alamatLengkap = "Dusun Penaka, Desa Tampaksiring, Kecamatan Tampaksiring, Kabupaten Gianyar, Bali", o.lintang = toFloat("-8.4230656"), o.bujur = toFloat("115.3123232"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/candi-tebing-gunung-kawi/", o.idSumber = "4259"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k4)
MERGE (v6:Individual {name: "Desa Tampaksiring"}) ON CREATE SET v6.slug = "desa-tampaksiring"
MERGE (k6:Class {name: "Desa"})
MERGE (v6)-[:IS_A]->(k6)
MERGE (o)-[:BERADA_DI]->(v6)
MERGE (v10:Individual {name: "Kecamatan Tampaksiring"}) ON CREATE SET v10.slug = "kec-tampaksiring"
MERGE (k10:Class {name: "Kecamatan"})
MERGE (v10)-[:IS_A]->(k10)
MERGE (v6)-[:BERADA_DI]->(v10)
MERGE (v14:Individual {name: "Kabupaten Gianyar"}) ON CREATE SET v14.slug = "kab-gianyar"
MERGE (k14:Class {name: "KabupatenKota"})
MERGE (v14)-[:IS_A]->(k14)
MERGE (v10)-[:BERADA_DI]->(v14)
MERGE (v18:Individual {name: "Provinsi Bali"}) ON CREATE SET v18.slug = "prov-bali"
MERGE (k18:Class {name: "Provinsi"})
MERGE (v18)-[:IS_A]->(k18)
MERGE (v14)-[:BERADA_DI]->(v18)
MERGE (j0:Individual {name: "I Wayan Eka Mahendrawan"}) ON CREATE SET j0.slug = "org-i-wayan-eka-mahendrawan"
MERGE (k22:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k22)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (j1:Individual {name: "I Made Sumiarta"}) ON CREATE SET j1.slug = "org-i-made-sumiarta"
MERGE (k26:Class {name: "JuruPelihara"})
MERGE (j1)-[:IS_A]->(k26)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j1)
MERGE (j2:Individual {name: "I Made Widana"}) ON CREATE SET j2.slug = "org-i-made-widana"
MERGE (k30:Class {name: "JuruPelihara"})
MERGE (j2)-[:IS_A]->(k30)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j2)
MERGE (l:Individual {name: "Laporan Pemutakhiran data Candi Tebing Gunung Kawi 2020"}) ON CREATE SET l.slug = "4259", l.jenisKegiatanLaporan = "Pemutakhiran data", l.tahunLaporan = toInteger("2020")
MERGE (k34:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k34)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Kebo Edan"})
  ON CREATE SET o.slug = "pura-kebo-edan", o.alamatLengkap = "Jalan Raya Tampaksiring, Desa Pejeng, Kecamatan Tampaksiring, Kabupaten Gianyar, Bali", o.lintang = toFloat("-8.5177594"), o.bujur = toFloat("115.2926356"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-kebo-edan/", o.idSumber = "4221"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Pejeng"}) ON CREATE SET v8.slug = "desa-pejeng"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Tampaksiring"}) ON CREATE SET v12.slug = "kec-tampaksiring"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Gianyar"}) ON CREATE SET v16.slug = "kab-gianyar"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Wayan Gedet"}) ON CREATE SET j0.slug = "org-i-wayan-gedet"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Pemutakhiran data Pura Kebo Edan 2025"}) ON CREATE SET l.slug = "4221", l.jenisKegiatanLaporan = "Pemutakhiran data", l.tahunLaporan = toInteger("2025")
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Masceti Sanding"})
  ON CREATE SET o.slug = "pura-masceti-sanding", o.alamatLengkap = "Desa Sanding, Kec. Tampaksiring, Kab. Gianyar, Bali", o.lintang = toFloat("-8.4625755"), o.bujur = toFloat("115.3037351"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-masceti-sanding/", o.idSumber = "4206"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Sanding"}) ON CREATE SET v8.slug = "desa-sanding"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Tampaksiring"}) ON CREATE SET v12.slug = "kec-tampaksiring"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Gianyar"}) ON CREATE SET v16.slug = "kab-gianyar"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Masceti Sanding"}) ON CREATE SET l.slug = "4206", l.jenisKegiatanLaporan = "Inventarisasi"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Mengening"})
  ON CREATE SET o.slug = "pura-mengening", o.alamatLengkap = "Banjar Saraseda, Desa Manukaya, Kecamatan Tampaksiring, Kabupaten Gianyar, Bali", o.lintang = toFloat("-8.4200247"), o.bujur = toFloat("115.3120268"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-mengening/", o.idSumber = "4198"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Manukaya"}) ON CREATE SET v8.slug = "desa-manukaya"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Tampaksiring"}) ON CREATE SET v12.slug = "kec-tampaksiring"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Gianyar"}) ON CREATE SET v16.slug = "kab-gianyar"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Wayan Suasta"}) ON CREATE SET j0.slug = "org-i-wayan-suasta"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Mengening"}) ON CREATE SET l.slug = "4198", l.jenisKegiatanLaporan = "Inventarisasi"
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Baris Kekupu Banjar Lebah"})
  ON CREATE SET o.slug = "baris-kekupu-banjar-lebah", o.alamatLengkap = "Banjar Lebah, Desa Sumerta Kaja, Kecamatan Denpasar Timur, Kota Denpasar", o.lintang = toFloat("-8.6549007"), o.bujur = toFloat("115.229568"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/baris-kekupu-banjar-lebah/", o.idSumber = "4190"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Sumerta Kaja"}) ON CREATE SET v4.slug = "desa-sumerta-kaja"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Denpasar Timur"}) ON CREATE SET v8.slug = "kec-denpasar-timur"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kota Denpasar"}) ON CREATE SET v12.slug = "kab-denpasar"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Baris Kekupu Banjar Lebah"}) ON CREATE SET l.slug = "4190", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Aci Sanghyang Grodog"})
  ON CREATE SET o.slug = "aci-sanghyang-grodog", o.alamatLengkap = "Desa Adat Lembongan, Kecamatan Nusa Penida, Kabupaten Klungkung, Provinsi Bali.", o.lintang = toFloat("-8.674944"), o.bujur = toFloat("115.444901"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/aci-sanghyang-grodog/", o.idSumber = "4035"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Adat Lembongan"}) ON CREATE SET v4.slug = "desa-adat-lembongan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Nusa Penida"}) ON CREATE SET v8.slug = "kec-nusa-penida"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v12.slug = "kab-klungkung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Aci Sanghyang Grodog"}) ON CREATE SET l.slug = "4035", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Siat Api Desa Adat Duda"})
  ON CREATE SET o.slug = "siat-api-desa-adat-duda", o.alamatLengkap = "Desa Selat Duda, Kecamatan Selat, Kabupaten Karangasem, Provinsi Bali.", o.lintang = toFloat("-8.446894"), o.bujur = toFloat("115.4881626"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/siat-api-desa-adat-duda/", o.idSumber = "3967"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Selat Duda"}) ON CREATE SET v4.slug = "desa-selat-duda"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Selat"}) ON CREATE SET v8.slug = "kec-selat"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Karangasem"}) ON CREATE SET v12.slug = "kab-karangasem"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Siat Api Desa Adat Duda"}) ON CREATE SET l.slug = "3967", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Bungbung Gebyog"})
  ON CREATE SET o.slug = "bungbung-gebyog", o.alamatLengkap = "Desa Dangin Tukadaya, Kecamatan Jembrana, Kabupaten Jembrana, Provinsi Bali", o.lintang = toFloat("-8.3620638"), o.bujur = toFloat("114.6485551"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/bungbung-gebyog/", o.idSumber = "3878"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Dangin Tukadaya"}) ON CREATE SET v4.slug = "desa-dangin-tukadaya"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Jembrana"}) ON CREATE SET v8.slug = "kec-jembrana"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Jembrana"}) ON CREATE SET v12.slug = "kab-jembrana"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Bungbung Gebyog"}) ON CREATE SET l.slug = "3878", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Puseh Sanding"})
  ON CREATE SET o.slug = "pura-puseh-sanding", o.alamatLengkap = "Desa Sanding, Kecamatan Tampaksiring, Kabupaten Gianyar, Bali.", o.lintang = toFloat("-8.4595445"), o.bujur = toFloat("115.3022826"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-puseh-sanding/", o.idSumber = "3872"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraPuseh"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Sanding"}) ON CREATE SET v8.slug = "desa-sanding"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Tampaksiring"}) ON CREATE SET v12.slug = "kec-tampaksiring"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Gianyar"}) ON CREATE SET v16.slug = "kab-gianyar"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Puseh Sanding"}) ON CREATE SET l.slug = "3872", l.jenisKegiatanLaporan = "Inventarisasi"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Male"})
  ON CREATE SET o.slug = "male", o.alamatLengkap = "Kelurahan Loloan Timur, Kecamatan Jembrana, Kabupaten Jembrana, Provinsi Bali", o.lintang = toFloat("-8.3729349"), o.bujur = toFloat("114.6237437"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/male/", o.idSumber = "3830"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kelurahan Loloan Timur"}) ON CREATE SET v4.slug = "kel-loloan-timur"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Jembrana"}) ON CREATE SET v8.slug = "kec-jembrana"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Jembrana"}) ON CREATE SET v12.slug = "kab-jembrana"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Male"}) ON CREATE SET l.slug = "3830", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Tirta Empul"})
  ON CREATE SET o.slug = "pura-tirta-empul", o.alamatLengkap = "Jl. Tirta, Desa Manukaya, Kecamatan Tampaksiring, Kabupaten Gianyar, Bali", o.lintang = toFloat("-8.4156589"), o.bujur = toFloat("115.3153284"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-tirta-empul/", o.idSumber = "3801"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Manukaya"}) ON CREATE SET v8.slug = "desa-manukaya"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Tampaksiring"}) ON CREATE SET v12.slug = "kec-tampaksiring"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Gianyar"}) ON CREATE SET v16.slug = "kab-gianyar"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "Anak Agung Gede Oka Adnyana"}) ON CREATE SET j0.slug = "org-anak-agung-gede-oka-adnyana"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Pemutakhiran data Pura Tirta Empul 2020"}) ON CREATE SET l.slug = "3801", l.jenisKegiatanLaporan = "Pemutakhiran data", l.tahunLaporan = toInteger("2020")
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Berko"})
  ON CREATE SET o.slug = "berko", o.alamatLengkap = "Lingkungan Pancardawa, Kelurahan Pendem, Kecamatan Jembrana, Kabupaten Jembarana, Provinsi Bali.", o.lintang = toFloat("-8.2922644"), o.bujur = toFloat("114.6400737"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/berko/", o.idSumber = "3788"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kelurahan Pendem"}) ON CREATE SET v4.slug = "kel-pendem"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Jembrana"}) ON CREATE SET v8.slug = "kec-jembrana"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Jembrana"}) ON CREATE SET v12.slug = "kab-jembrana"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Berko"}) ON CREATE SET l.slug = "3788", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Sate Lilit"})
  ON CREATE SET o.slug = "sate-lilit", o.alamatLengkap = "Provinsi Bali", o.lintang = toFloat("-8.4095178"), o.bujur = toFloat("115.188916"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/sate-lilit/", o.idSumber = "3739"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Provinsi Bali"}) ON CREATE SET v4.slug = "prov-bali"
MERGE (k4:Class {name: "Provinsi"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (l:Individual {name: "Laporan Sate Lilit"}) ON CREATE SET l.slug = "3739", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k8:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k8)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Kuburan Prasejarah Manikliyu"})
  ON CREATE SET o.slug = "kuburan-prasejarah-manikliyu", o.alamatLengkap = "Br Adat Manikliyu, Desa Manikliyu, Kec. Kintamani, Kab. Bangli", o.lintang = toFloat("-8.2916803"), o.bujur = toFloat("115.2873072"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/kuburan-prasejarah-manikliyu/", o.idSumber = "3732"
MERGE (k2:Class {name: "SitusCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "CagarBudayaProvinsi"})
MERGE (o)-[:IS_A]->(k4)
MERGE (v6:Individual {name: "Desa Manikliyu"}) ON CREATE SET v6.slug = "desa-manikliyu"
MERGE (k6:Class {name: "Desa"})
MERGE (v6)-[:IS_A]->(k6)
MERGE (o)-[:BERADA_DI]->(v6)
MERGE (v10:Individual {name: "Kecamatan Kintamani"}) ON CREATE SET v10.slug = "kec-kintamani"
MERGE (k10:Class {name: "Kecamatan"})
MERGE (v10)-[:IS_A]->(k10)
MERGE (v6)-[:BERADA_DI]->(v10)
MERGE (v14:Individual {name: "Kabupaten Bangli"}) ON CREATE SET v14.slug = "kab-bangli"
MERGE (k14:Class {name: "KabupatenKota"})
MERGE (v14)-[:IS_A]->(k14)
MERGE (v10)-[:BERADA_DI]->(v14)
MERGE (v18:Individual {name: "Provinsi Bali"}) ON CREATE SET v18.slug = "prov-bali"
MERGE (k18:Class {name: "Provinsi"})
MERGE (v18)-[:IS_A]->(k18)
MERGE (v14)-[:BERADA_DI]->(v18)
MERGE (j0:Individual {name: "I Nengah Anton"}) ON CREATE SET j0.slug = "org-i-nengah-anton"
MERGE (k22:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k22)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Pemutakhiran data Kuburan Prasejarah Manikliyu"}) ON CREATE SET l.slug = "3732", l.jenisKegiatanLaporan = "Pemutakhiran data"
MERGE (k26:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k26)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Lontar Bali"})
  ON CREATE SET o.slug = "lontar-bali", o.alamatLengkap = "Provinsi Bali", o.lintang = toFloat("-8.4095178"), o.bujur = toFloat("115.188916"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/lontar-bali/", o.idSumber = "3687"
MERGE (k2:Class {name: "DomainPengetahuanAlam"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Provinsi Bali"}) ON CREATE SET v4.slug = "prov-bali"
MERGE (k4:Class {name: "Provinsi"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (l:Individual {name: "Laporan Lontar Bali"}) ON CREATE SET l.slug = "3687", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k8:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k8)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Nangluk Merana"})
  ON CREATE SET o.slug = "nangluk-merana", o.alamatLengkap = "Provinsi Bali", o.lintang = toFloat("-8.4095178"), o.bujur = toFloat("115.188916"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/nangluk-merana/", o.idSumber = "3607"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Provinsi Bali"}) ON CREATE SET v4.slug = "prov-bali"
MERGE (k4:Class {name: "Provinsi"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (l:Individual {name: "Laporan Nangluk Merana"}) ON CREATE SET l.slug = "3607", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k8:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k8)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tari Canglongleng"})
  ON CREATE SET o.slug = "tari-canglongleng", o.alamatLengkap = "Dusun Dukuh Penaban, Kecamatan Karangasem, Kabupaten Karangasem, Provinsi Bali", o.lintang = toFloat("-8.4191663"), o.bujur = toFloat("115.6152949"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tari-canglongleng/", o.idSumber = "3579"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kecamatan Karangasem"}) ON CREATE SET v4.slug = "kec-karangasem"
MERGE (k4:Class {name: "Kecamatan"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kabupaten Karangasem"}) ON CREATE SET v8.slug = "kab-karangasem"
MERGE (k8:Class {name: "KabupatenKota"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Provinsi Bali"}) ON CREATE SET v12.slug = "prov-bali"
MERGE (k12:Class {name: "Provinsi"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (l:Individual {name: "Laporan Tari Canglongleng"}) ON CREATE SET l.slug = "3579", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k16:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k16)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Kain Tenun Loloan"})
  ON CREATE SET o.slug = "kain-tenun-loloan", o.alamatLengkap = "Desa Loloan, Kecamatan Negara, Kabupaten Jembrana, Provinsi Bali.", o.lintang = toFloat("-8.3729349"), o.bujur = toFloat("114.6237437"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/kain-tenun-loloan/", o.idSumber = "3509"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Loloan"}) ON CREATE SET v4.slug = "desa-loloan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Negara"}) ON CREATE SET v8.slug = "kec-negara"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Jembrana"}) ON CREATE SET v12.slug = "kab-jembrana"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Kain Tenun Loloan"}) ON CREATE SET l.slug = "3509", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Kehen"})
  ON CREATE SET o.slug = "pura-kehen", o.alamatLengkap = "Jl. Sriwijaya Kelurahan Cempaga, Kecamatan Bangli, Kabupaten Bangli, Bali", o.lintang = toFloat("-8.4418777"), o.bujur = toFloat("115.3598751"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-kehen/", o.idSumber = "3469"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Kelurahan Cempaga"}) ON CREATE SET v8.slug = "kel-cempaga"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Bangli"}) ON CREATE SET v12.slug = "kec-bangli"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Bangli"}) ON CREATE SET v16.slug = "kab-bangli"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Kehen 2010"}) ON CREATE SET l.slug = "3469", l.jenisKegiatanLaporan = "Inventarisasi", l.tahunLaporan = toInteger("2010")
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Payas Dirga"})
  ON CREATE SET o.slug = "payas-dirga", o.alamatLengkap = "Kabupaten Jembrana, Provinsi Bali", o.lintang = toFloat("-8.3233438"), o.bujur = toFloat("114.6667939"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/payas-dirga/", o.idSumber = "3464"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kabupaten Jembrana"}) ON CREATE SET v4.slug = "kab-jembrana"
MERGE (k4:Class {name: "KabupatenKota"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Provinsi Bali"}) ON CREATE SET v8.slug = "prov-bali"
MERGE (k8:Class {name: "Provinsi"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (l:Individual {name: "Laporan Payas Dirga"}) ON CREATE SET l.slug = "3464", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k12:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k12)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Gending Ancag-Ancagan"})
  ON CREATE SET o.slug = "gending-ancag-ancagan", o.alamatLengkap = "Desa Adat Kesiman, Denpasar Timur, Kota Denpasar, Provinsi Bali", o.lintang = toFloat("-8.6597511"), o.bujur = toFloat("115.2570869"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/gending-ancag-ancagan/", o.idSumber = "3457"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Adat Kesiman"}) ON CREATE SET v4.slug = "desa-adat-kesiman"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kota Denpasar"}) ON CREATE SET v8.slug = "kab-denpasar"
MERGE (k8:Class {name: "KabupatenKota"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Provinsi Bali"}) ON CREATE SET v12.slug = "prov-bali"
MERGE (k12:Class {name: "Provinsi"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (l:Individual {name: "Laporan Gending Ancag-Ancagan"}) ON CREATE SET l.slug = "3457", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k16:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k16)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Karya Alilitan"})
  ON CREATE SET o.slug = "karya-alilitan", o.alamatLengkap = "Desa Munduk, Kecamatan Banjar, Kabupaten Buleleng, Provinsi Bali", o.lintang = toFloat("-8.2664396"), o.bujur = toFloat("115.0543384"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/karya-alilitan/", o.idSumber = "3350"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Munduk"}) ON CREATE SET v4.slug = "desa-munduk"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Banjar"}) ON CREATE SET v8.slug = "kec-banjar"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Buleleng"}) ON CREATE SET v12.slug = "kab-buleleng"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Karya Alilitan"}) ON CREATE SET l.slug = "3350", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Baris Gede Telek"})
  ON CREATE SET o.slug = "baris-gede-telek", o.alamatLengkap = "Jalan Hang Tuah, Desa Sanur, Kecamatan Denpasar Selatan, Kota Denpasar, Provinsi Bali", o.lintang = toFloat("-8.6744325"), o.bujur = toFloat("115.2543192"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/baris-gede-telek/", o.idSumber = "3421"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Sanur"}) ON CREATE SET v4.slug = "desa-sanur"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Denpasar Selatan"}) ON CREATE SET v8.slug = "kec-denpasar-selatan"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kota Denpasar"}) ON CREATE SET v12.slug = "kab-denpasar"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Baris Gede Telek"}) ON CREATE SET l.slug = "3421", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Masjid Agung Jami’ Singaraja"})
  ON CREATE SET o.slug = "masjid-agung-jami-singaraja", o.alamatLengkap = "Jl. Imam Bonjol No.65, Kelurahan Kampung Kajanan, Kecamatan Buleleng, Kabupaten Buleleng, Bali", o.lintang = toFloat("-8.1058242"), o.bujur = toFloat("115.0894062"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/masjid-agung-jami-singaraja/", o.idSumber = "3423"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Masjid"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Kelurahan Kampung Kajanan"}) ON CREATE SET v8.slug = "kel-kampung-kajanan"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Buleleng"}) ON CREATE SET v12.slug = "kec-buleleng"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Buleleng"}) ON CREATE SET v16.slug = "kab-buleleng"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Inventarisasi Masjid Agung Jami’ Singaraja 2017"}) ON CREATE SET l.slug = "3423", l.jenisKegiatanLaporan = "Inventarisasi", l.tahunLaporan = toInteger("2017")
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Gandrung Bangunurip"})
  ON CREATE SET o.slug = "gandrung-bangunurip", o.alamatLengkap = "Banjar Bangunurip, Desa Batukandik, Kecamatan Nusa Penida, Kabupaten Klungkung, Provinsi Bali", o.lintang = toFloat("-8.7565854"), o.bujur = toFloat("115.5347743"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/gandrung-bangunurip/", o.idSumber = "3415"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Batukandik"}) ON CREATE SET v4.slug = "desa-batukandik"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Nusa Penida"}) ON CREATE SET v8.slug = "kec-nusa-penida"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v12.slug = "kab-klungkung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Gandrung Bangunurip"}) ON CREATE SET l.slug = "3415", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Meprani"})
  ON CREATE SET o.slug = "meprani", o.alamatLengkap = "Banjar Adat Nesa, Desa Banjarangkan, Kecamatan Banjarangkan, Kabupaten Klungkung, Provinsi Bali", o.lintang = toFloat("-8.5493826"), o.bujur = toFloat("115.3672466"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/meprani/", o.idSumber = "3397"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Banjarangkan"}) ON CREATE SET v4.slug = "desa-banjarangkan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Banjarangkan"}) ON CREATE SET v8.slug = "kec-banjarangkan"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v12.slug = "kab-klungkung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Meprani"}) ON CREATE SET l.slug = "3397", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Rumah Nyoman Rai Srimben"})
  ON CREATE SET o.slug = "rumah-nyoman-rai-srimben", o.alamatLengkap = "Dsn. Bale Agung, Jl. Gunung Batur No.24 Singaraja, Kelurahan Paket Agung, Kecamatan Buleleng, Kabupaten Buleleng, Bali", o.lintang = toFloat("-8.1268734"), o.bujur = toFloat("115.0968149"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/rumah-nyoman-rai-srimben/", o.idSumber = "3400"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "RumahTinggal"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Kelurahan Paket Agung"}) ON CREATE SET v8.slug = "kel-paket-agung"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Buleleng"}) ON CREATE SET v12.slug = "kec-buleleng"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Buleleng"}) ON CREATE SET v16.slug = "kab-buleleng"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Inventarisasi Rumah Nyoman Rai Srimben 2017"}) ON CREATE SET l.slug = "3400", l.jenisKegiatanLaporan = "Inventarisasi", l.tahunLaporan = toInteger("2017")
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Gamelan Gambang Desa Tangkas"})
  ON CREATE SET o.slug = "gamelan-gambang-desa-tangkas", o.alamatLengkap = "Desa Tangkas, Kecamatan Klungkung, Kabupaten Klungkung, Provinsi Bali", o.lintang = toFloat("-8.5609056"), o.bujur = toFloat("115.4244865"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/gamelan-gambang-desa-tangkas/", o.idSumber = "3387"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Tangkas"}) ON CREATE SET v4.slug = "desa-tangkas"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Klungkung"}) ON CREATE SET v8.slug = "kec-klungkung"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v12.slug = "kab-klungkung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Gamelan Gambang Desa Tangkas"}) ON CREATE SET l.slug = "3387", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Manusia Prasejarah Gilimanuk"})
  ON CREATE SET o.slug = "manusia-prasejarah-gilimanuk", o.alamatLengkap = "Kawasan Pantai Gilimanuk, Kelurahan Gilimanuk, Kecamatan Melaya, Kabupaten Jembrana, Bali", o.lintang = toFloat("-8.1676768"), o.bujur = toFloat("114.4406435"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/manusia-prasejarah-gilimanuk/", o.idSumber = "3366"
MERGE (k2:Class {name: "SitusCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k4)
MERGE (v6:Individual {name: "Kelurahan Gilimanuk"}) ON CREATE SET v6.slug = "kel-gilimanuk"
MERGE (k6:Class {name: "Desa"})
MERGE (v6)-[:IS_A]->(k6)
MERGE (o)-[:BERADA_DI]->(v6)
MERGE (v10:Individual {name: "Kecamatan Melaya"}) ON CREATE SET v10.slug = "kec-melaya"
MERGE (k10:Class {name: "Kecamatan"})
MERGE (v10)-[:IS_A]->(k10)
MERGE (v6)-[:BERADA_DI]->(v10)
MERGE (v14:Individual {name: "Kabupaten Jembrana"}) ON CREATE SET v14.slug = "kab-jembrana"
MERGE (k14:Class {name: "KabupatenKota"})
MERGE (v14)-[:IS_A]->(k14)
MERGE (v10)-[:BERADA_DI]->(v14)
MERGE (v18:Individual {name: "Provinsi Bali"}) ON CREATE SET v18.slug = "prov-bali"
MERGE (k18:Class {name: "Provinsi"})
MERGE (v18)-[:IS_A]->(k18)
MERGE (v14)-[:BERADA_DI]->(v18)
MERGE (j0:Individual {name: "I Kadek Suartama"}) ON CREATE SET j0.slug = "org-i-kadek-suartama"
MERGE (k22:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k22)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Pendokumentasian Manusia Prasejarah Gilimanuk"}) ON CREATE SET l.slug = "3366", l.jenisKegiatanLaporan = "Pendokumentasian"
MERGE (k26:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k26)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Taman Sukasada"})
  ON CREATE SET o.slug = "taman-sukasada", o.alamatLengkap = "Jalan Raya Ujung Hyang, Desa Tumbu, Kecamatan Karangasem, Kabupaten Karangasem, Bali", o.lintang = toFloat("-8.4630811"), o.bujur = toFloat("115.6306692"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/taman-sukasada/", o.idSumber = "3342"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k4)
MERGE (v6:Individual {name: "Desa Tumbu"}) ON CREATE SET v6.slug = "desa-tumbu"
MERGE (k6:Class {name: "Desa"})
MERGE (v6)-[:IS_A]->(k6)
MERGE (o)-[:BERADA_DI]->(v6)
MERGE (v10:Individual {name: "Kecamatan Karangasem"}) ON CREATE SET v10.slug = "kec-karangasem"
MERGE (k10:Class {name: "Kecamatan"})
MERGE (v10)-[:IS_A]->(k10)
MERGE (v6)-[:BERADA_DI]->(v10)
MERGE (v14:Individual {name: "Kabupaten Karangasem"}) ON CREATE SET v14.slug = "kab-karangasem"
MERGE (k14:Class {name: "KabupatenKota"})
MERGE (v14)-[:IS_A]->(k14)
MERGE (v10)-[:BERADA_DI]->(v14)
MERGE (v18:Individual {name: "Provinsi Bali"}) ON CREATE SET v18.slug = "prov-bali"
MERGE (k18:Class {name: "Provinsi"})
MERGE (v18)-[:IS_A]->(k18)
MERGE (v14)-[:BERADA_DI]->(v18)
MERGE (j0:Individual {name: "I Made Sumarta"}) ON CREATE SET j0.slug = "org-i-made-sumarta"
MERGE (k22:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k22)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Inventarisasi Taman Sukasada 2014"}) ON CREATE SET l.slug = "3342", l.jenisKegiatanLaporan = "Inventarisasi", l.tahunLaporan = toInteger("2014")
MERGE (k26:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k26)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Barong Brutuk"})
  ON CREATE SET o.slug = "barong-brutuk", o.alamatLengkap = "Desa Trunyan, Kecamatan Kintamani, Kabupaten Bangli, Provinsi Bali", o.lintang = toFloat("-8.2572152"), o.bujur = toFloat("115.4318914"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/barong-brutuk/", o.idSumber = "3252"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Trunyan"}) ON CREATE SET v4.slug = "desa-trunyan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Kintamani"}) ON CREATE SET v8.slug = "kec-kintamani"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Bangli"}) ON CREATE SET v12.slug = "kab-bangli"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Barong Brutuk"}) ON CREATE SET l.slug = "3252", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Dasar Bhuana Gelgel"})
  ON CREATE SET o.slug = "pura-dasar-bhuana-gelgel", o.alamatLengkap = "Desa Gelgel, Kec. Klungkung, Kab. Klungkung, Bali", o.lintang = toFloat("-8.5559378"), o.bujur = toFloat("115.4080172"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-dasar-bhuana-gelgel/", o.idSumber = "3220"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Gelgel"}) ON CREATE SET v8.slug = "desa-gelgel"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Klungkung"}) ON CREATE SET v12.slug = "kec-klungkung"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v16.slug = "kab-klungkung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Pendataan dan perekaman Pura Dasar Bhuana Gelgel"}) ON CREATE SET l.slug = "3220", l.jenisKegiatanLaporan = "Pendataan dan perekaman"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Bukit Samong"})
  ON CREATE SET o.slug = "pura-bukit-samong", o.alamatLengkap = "Dusun Dawan Kelod, Br Delod Buung, Desa Dawan, Kec. Dawan, Kab. Klungklung, Bali", o.lintang = toFloat("-8.5466573"), o.bujur = toFloat("115.4432828"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-bukit-samong/", o.idSumber = "3208"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Dawan"}) ON CREATE SET v8.slug = "desa-dawan"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Dawan"}) ON CREATE SET v12.slug = "kec-dawan"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v16.slug = "kab-klungkung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Pendataan dan perekaman Pura Bukit Samong"}) ON CREATE SET l.slug = "3208", l.jenisKegiatanLaporan = "Pendataan dan perekaman"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tari Baris Kekuwung"})
  ON CREATE SET o.slug = "tari-baris-kekuwung", o.alamatLengkap = "Desa Sandakan, Kecamatan Petang, Kabupaten Badung, Provinsi Bali", o.lintang = toFloat("-8.3573865"), o.bujur = toFloat("115.2284393"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tari-baris-kekuwung/", o.idSumber = "3195"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Sandakan"}) ON CREATE SET v4.slug = "desa-sandakan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Petang"}) ON CREATE SET v8.slug = "kec-petang"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Badung"}) ON CREATE SET v12.slug = "kab-badung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Tari Baris Kekuwung"}) ON CREATE SET l.slug = "3195", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Puseh Sari"})
  ON CREATE SET o.slug = "pura-puseh-sari", o.alamatLengkap = "Dusun Swelagiri Banjar Babakan, Desa Aan, Kecamatan Banjarangkan,Kab Klungkung, Bali", o.lintang = toFloat("-8.4965633"), o.bujur = toFloat("115.37581"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-puseh-sari/", o.idSumber = "3188"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraPuseh"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Aan"}) ON CREATE SET v8.slug = "desa-aan"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Banjarangkan"}) ON CREATE SET v12.slug = "kec-banjarangkan"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v16.slug = "kab-klungkung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Pendataan dan perekaman Pura Puseh Sari"}) ON CREATE SET l.slug = "3188", l.jenisKegiatanLaporan = "Pendataan dan perekaman"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Taman Sari"})
  ON CREATE SET o.slug = "pura-taman-sari", o.alamatLengkap = "Br. Sengguhan, Kelurahan Semarapura Kangin, Kec. Klungkung, Kab. Klungkung, Bali", o.lintang = toFloat("-8.5323602"), o.bujur = toFloat("115.4075017"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-taman-sari/", o.idSumber = "3178"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Kelurahan Semarapura Kangin"}) ON CREATE SET v8.slug = "kel-semarapura-kangin"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Klungkung"}) ON CREATE SET v12.slug = "kec-klungkung"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v16.slug = "kab-klungkung"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Dewa Gede Wirawan"}) ON CREATE SET j0.slug = "org-i-dewa-gede-wirawan"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Pendataan dan perekaman Pura Taman Sari"}) ON CREATE SET l.slug = "3178", l.jenisKegiatanLaporan = "Pendataan dan perekaman"
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Blanjong"})
  ON CREATE SET o.slug = "pura-blanjong", o.alamatLengkap = "Jl.Blanjong, Br.Blanjong, Desa Adat Intaran, Desa Sanur Kauh, Kec. Denpasar Selatan, Kota Denpasar, Bali", o.lintang = toFloat("-8.7059093"), o.bujur = toFloat("115.2541403"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-blanjong/", o.idSumber = "3167"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaProvinsi"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Sanur Kauh"}) ON CREATE SET v8.slug = "desa-sanur-kauh"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Denpasar Selatan"}) ON CREATE SET v12.slug = "kec-denpasar-selatan"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kota Denpasar"}) ON CREATE SET v16.slug = "kab-denpasar"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Blanjong 2016"}) ON CREATE SET l.slug = "3167", l.jenisKegiatanLaporan = "Inventarisasi", l.tahunLaporan = toInteger("2016")
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Prasasti Blanjong"})
  ON CREATE SET o.slug = "prasasti-blanjong", o.alamatLengkap = "Jl.Blanjong, Br.Blanjong, Desa Adat Intaran, Desa Sanur Kauh, Kec. Denpasar Selatan, Kota Denpasar, Bali", o.lintang = toFloat("-8.7060437"), o.bujur = toFloat("115.2542012"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/prasasti-blanjong/", o.idSumber = "3157"
MERGE (k2:Class {name: "BendaCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "CagarBudayaNasional"})
MERGE (o)-[:IS_A]->(k4)
MERGE (v6:Individual {name: "Desa Sanur Kauh"}) ON CREATE SET v6.slug = "desa-sanur-kauh"
MERGE (k6:Class {name: "Desa"})
MERGE (v6)-[:IS_A]->(k6)
MERGE (v9:Individual {name: "Kecamatan Denpasar Selatan"}) ON CREATE SET v9.slug = "kec-denpasar-selatan"
MERGE (k9:Class {name: "Kecamatan"})
MERGE (v9)-[:IS_A]->(k9)
MERGE (v6)-[:BERADA_DI]->(v9)
MERGE (v13:Individual {name: "Kota Denpasar"}) ON CREATE SET v13.slug = "kab-denpasar"
MERGE (k13:Class {name: "KabupatenKota"})
MERGE (v13)-[:IS_A]->(k13)
MERGE (v9)-[:BERADA_DI]->(v13)
MERGE (v17:Individual {name: "Provinsi Bali"}) ON CREATE SET v17.slug = "prov-bali"
MERGE (k17:Class {name: "Provinsi"})
MERGE (v17)-[:IS_A]->(k17)
MERGE (v13)-[:BERADA_DI]->(v17)
MERGE (l:Individual {name: "Laporan Inventarisasi Prasasti Blanjong 2016"}) ON CREATE SET l.slug = "3157", l.jenisKegiatanLaporan = "Inventarisasi", l.tahunLaporan = toInteger("2016")
MERGE (k21:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k21)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Hotel Inna Bali Heritage"})
  ON CREATE SET o.slug = "hotel-inna-bali-heritage", o.alamatLengkap = "Jln. Verteran No.3, Desa Dauh Puri Kaja, Kota Denpasar, Bali", o.lintang = toFloat("-8.6546738"), o.bujur = toFloat("115.216576"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/hotel-inna-bali-heritage/", o.idSumber = "3149"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Hotel"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Dauh Puri Kaja"}) ON CREATE SET v8.slug = "desa-dauh-puri-kaja"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kota Denpasar"}) ON CREATE SET v12.slug = "kab-denpasar"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Inventarisasi Hotel Inna Bali Heritage 2016"}) ON CREATE SET l.slug = "3149", l.jenisKegiatanLaporan = "Inventarisasi", l.tahunLaporan = toInteger("2016")
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Maospahit Gerenceng"})
  ON CREATE SET o.slug = "pura-maospahit-gerenceng", o.alamatLengkap = "Br. Gerenceng, Jln. Dr.Sutomo, Desa Pemecutan Kaja, Kec. Denpasar Utara, Kota Denpasar, Bali", o.lintang = toFloat("-8.6538408"), o.bujur = toFloat("115.2105013"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-maospahit-gerenceng/", o.idSumber = "3140"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Pemecutan Kaja"}) ON CREATE SET v8.slug = "desa-pemecutan-kaja"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Denpasar Utara"}) ON CREATE SET v12.slug = "kec-denpasar-utara"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kota Denpasar"}) ON CREATE SET v16.slug = "kab-denpasar"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Gede Sumantara Satrya"}) ON CREATE SET j0.slug = "org-i-gede-sumantara-satrya"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Maospahit Gerenceng 2016"}) ON CREATE SET l.slug = "3140", l.jenisKegiatanLaporan = "Inventarisasi", l.tahunLaporan = toInteger("2016")
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Desa, Bale Agung Lan Pura Puseh Desa Adat Tonja"})
  ON CREATE SET o.slug = "pura-desa-bale-agung-lan-pura-puseh-desa-adat-tonja", o.alamatLengkap = "Jl. Seroja, Gang Tunas Mekar, Keluraha Tonja, Kec. Denpasar Utara, Kota Denpasar, Bali", o.lintang = toFloat("-8.6312529"), o.bujur = toFloat("115.229782"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-desa-bale-agung-lan-pura-puseh-desa-adat-tonja/", o.idSumber = "3128"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraDesa"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "PuraPuseh"})
MERGE (o)-[:IS_A]->(k6)
MERGE (k8:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k8)
MERGE (v10:Individual {name: "Kelurahan Tonja"}) ON CREATE SET v10.slug = "kel-tonja"
MERGE (k10:Class {name: "Desa"})
MERGE (v10)-[:IS_A]->(k10)
MERGE (o)-[:BERADA_DI]->(v10)
MERGE (v14:Individual {name: "Kecamatan Denpasar Utara"}) ON CREATE SET v14.slug = "kec-denpasar-utara"
MERGE (k14:Class {name: "Kecamatan"})
MERGE (v14)-[:IS_A]->(k14)
MERGE (v10)-[:BERADA_DI]->(v14)
MERGE (v18:Individual {name: "Kota Denpasar"}) ON CREATE SET v18.slug = "kab-denpasar"
MERGE (k18:Class {name: "KabupatenKota"})
MERGE (v18)-[:IS_A]->(k18)
MERGE (v14)-[:BERADA_DI]->(v18)
MERGE (v22:Individual {name: "Provinsi Bali"}) ON CREATE SET v22.slug = "prov-bali"
MERGE (k22:Class {name: "Provinsi"})
MERGE (v22)-[:IS_A]->(k22)
MERGE (v18)-[:BERADA_DI]->(v22)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Desa, Bale Agung Lan Pura Puseh Desa Adat Tonja"}) ON CREATE SET l.slug = "3128", l.jenisKegiatanLaporan = "Inventarisasi"
MERGE (k26:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k26)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Nglampad"})
  ON CREATE SET o.slug = "nglampad", o.alamatLengkap = "Desa Pangsan, Kecamatan Petang, Kabupaten Badung, Provinsi Bali", o.lintang = toFloat("-8.4095864"), o.bujur = toFloat("115.2209602"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/nglampad/", o.idSumber = "3077"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Pangsan"}) ON CREATE SET v4.slug = "desa-pangsan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Petang"}) ON CREATE SET v8.slug = "kec-petang"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Badung"}) ON CREATE SET v12.slug = "kab-badung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Nglampad"}) ON CREATE SET l.slug = "3077", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Dalem Purwa Kubontingguh"})
  ON CREATE SET o.slug = "pura-dalem-purwa-kubontingguh", o.alamatLengkap = "Desa Denbatas, Kec. Tabanan, Kab. Tabanan, Bali", o.lintang = toFloat("-8.5120711"), o.bujur = toFloat("115.1387157"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-dalem-purwa-kubontingguh/", o.idSumber = "3078"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraDalem"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Denbatas"}) ON CREATE SET v8.slug = "desa-denbatas"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Tabanan"}) ON CREATE SET v12.slug = "kec-tabanan"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v16.slug = "kab-tabanan"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Fasilitasi pengkajian/penelitian Pura Dalem Purwa Kubontingguh"}) ON CREATE SET l.slug = "3078", l.jenisKegiatanLaporan = "Fasilitasi pengkajian/penelitian"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Batursari"})
  ON CREATE SET o.slug = "pura-batursari", o.alamatLengkap = "Desa Biaung, Kec.Penebel, Kab. Tabanan, Bali", o.lintang = toFloat("-8.4069375"), o.bujur = toFloat("115.1609219"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-batursari/", o.idSumber = "3060"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Biaung"}) ON CREATE SET v8.slug = "desa-biaung"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Penebel"}) ON CREATE SET v12.slug = "kec-penebel"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v16.slug = "kab-tabanan"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Peninjauan Pura Batursari 1994"}) ON CREATE SET l.slug = "3060", l.jenisKegiatanLaporan = "Peninjauan", l.tahunLaporan = toInteger("1994")
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Pucak Beluangan"})
  ON CREATE SET o.slug = "pura-pucak-beluangan", o.alamatLengkap = "Desa Luwus, Kec. Baturiti, Kab. Tabanan, Bali", o.lintang = toFloat("-8.3913369"), o.bujur = toFloat("115.2058226"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-pucak-beluangan/", o.idSumber = "3040"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Luwus"}) ON CREATE SET v8.slug = "desa-luwus"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Baturiti"}) ON CREATE SET v12.slug = "kec-baturiti"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v16.slug = "kab-tabanan"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Pendokumentasian Pura Pucak Beluangan"}) ON CREATE SET l.slug = "3040", l.jenisKegiatanLaporan = "Pendokumentasian"
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Luhur Sekartaji"})
  ON CREATE SET o.slug = "pura-luhur-sekartaji", o.alamatLengkap = "Desa Pekraman Sekartaji, Desa Sedandan, Kec. Tabanan, Kab. Tabanan, Bali", o.lintang = toFloat("-8.4799445"), o.bujur = toFloat("115.142758"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-luhur-sekartaji/", o.idSumber = "3009"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraLuhur"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Pekraman Sekartaji"}) ON CREATE SET v8.slug = "desa-pekraman-sekartaji"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Tabanan"}) ON CREATE SET v12.slug = "kec-tabanan"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v16.slug = "kab-tabanan"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Peninjauan Pura Luhur Sekartaji 2018"}) ON CREATE SET l.slug = "3009", l.jenisKegiatanLaporan = "Peninjauan", l.tahunLaporan = toInteger("2018")
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Gambang Kwanji"})
  ON CREATE SET o.slug = "gambang-kwanji", o.alamatLengkap = "Desa Adat Kwanji, Kelurahan Sempidi, Kecamatan Mengwi, Kabupaten Badung, Provinsi Bali", o.lintang = toFloat("-8.6140405"), o.bujur = toFloat("115.1795818"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/gambang-kwanji/", o.idSumber = "3006"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kelurahan Sempidi"}) ON CREATE SET v4.slug = "kel-sempidi"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Mengwi"}) ON CREATE SET v8.slug = "kec-mengwi"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Badung"}) ON CREATE SET v12.slug = "kab-badung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Gambang Kwanji"}) ON CREATE SET l.slug = "3006", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Entil"})
  ON CREATE SET o.slug = "entil", o.alamatLengkap = "Kabupaten Tabanan", o.lintang = toFloat("-8.4595561"), o.bujur = toFloat("115.0465991"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/entil/", o.idSumber = "2864"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v4.slug = "kab-tabanan"
MERGE (k4:Class {name: "KabupatenKota"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Provinsi Bali"}) ON CREATE SET v8.slug = "prov-bali"
MERGE (k8:Class {name: "Provinsi"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (l:Individual {name: "Laporan Entil"}) ON CREATE SET l.slug = "2864", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k12:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k12)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Ngrĕbĕg di Pura Puseh Batubulan"})
  ON CREATE SET o.slug = "ngrebeg-di-pura-puseh-batubulan", o.alamatLengkap = "Desa Batubulan, Kecamatan Sukawati, Kabupaten Gianyar, Provinsi Bali", o.lintang = toFloat("-8.6061359"), o.bujur = toFloat("115.2554551"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/ngrebeg-di-pura-puseh-batubulan/", o.idSumber = "2816"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Batubulan"}) ON CREATE SET v4.slug = "desa-batubulan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Sukawati"}) ON CREATE SET v8.slug = "kec-sukawati"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Gianyar"}) ON CREATE SET v12.slug = "kab-gianyar"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Ngrĕbĕg di Pura Puseh Batubulan"}) ON CREATE SET l.slug = "2816", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Batur Sri Murti"})
  ON CREATE SET o.slug = "pura-batur-sri-murti", o.alamatLengkap = "Dsn. Pemani, Desa Biaung, Kec. Penebel, Kab. Tabanan, Bali", o.lintang = toFloat("-8.4100374"), o.bujur = toFloat("115.1682622"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-batur-sri-murti/", o.idSumber = "2808"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Biaung"}) ON CREATE SET v8.slug = "desa-biaung"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Penebel"}) ON CREATE SET v12.slug = "kec-penebel"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v16.slug = "kab-tabanan"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Wayan Wetera"}) ON CREATE SET j0.slug = "org-i-wayan-wetera"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Pendokumentasian Pura Batur Sri Murti 2021"}) ON CREATE SET l.slug = "2808", l.jenisKegiatanLaporan = "Pendokumentasian", l.tahunLaporan = toInteger("2021")
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Ritus Nyelung Subak Gede Buahan"})
  ON CREATE SET o.slug = "ritus-nyelung-subak-gede-buahan", o.alamatLengkap = "Desa Buahan, Kecamatan Payangan, Kabupaten Gianyar, Provinsi Bali", o.lintang = toFloat("-8.3929864"), o.bujur = toFloat("115.2361842"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/ritus-nyelung-subak-gede-buahan/", o.idSumber = "2734"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Buahan"}) ON CREATE SET v4.slug = "desa-buahan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Payangan"}) ON CREATE SET v8.slug = "kec-payangan"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Gianyar"}) ON CREATE SET v12.slug = "kab-gianyar"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Ritus Nyelung Subak Gede Buahan"}) ON CREATE SET l.slug = "2734", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Batur Kaja Kalembang"})
  ON CREATE SET o.slug = "pura-batur-kaja-kalembang", o.alamatLengkap = "Desa Rejasa, Kec. Penebel, Kab. Tabanan, Bali", o.lintang = toFloat("-8.4470759"), o.bujur = toFloat("115.1116332"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-batur-kaja-kalembang/", o.idSumber = "2727"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Rejasa"}) ON CREATE SET v8.slug = "desa-rejasa"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Penebel"}) ON CREATE SET v12.slug = "kec-penebel"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v16.slug = "kab-tabanan"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Gusti Komang Sudiarta"}) ON CREATE SET j0.slug = "org-i-gusti-komang-sudiarta"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Pendokumentasian Pura Batur Kaja Kalembang 2021"}) ON CREATE SET l.slug = "2727", l.jenisKegiatanLaporan = "Pendokumentasian", l.tahunLaporan = toInteger("2021")
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Siat Sampian"})
  ON CREATE SET o.slug = "siat-sampian", o.alamatLengkap = "Desa Bedulu, Kecamatan Blahbatuh, Kabupaten Gianyar, Provinsi Bali", o.lintang = toFloat("-8.5235791"), o.bujur = toFloat("115.2953192"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/siat-sampian/", o.idSumber = "2691"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Bedulu"}) ON CREATE SET v4.slug = "desa-bedulu"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Blahbatuh"}) ON CREATE SET v8.slug = "kec-blahbatuh"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Gianyar"}) ON CREATE SET v12.slug = "kab-gianyar"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Siat Sampian"}) ON CREATE SET l.slug = "2691", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Batu Belig"})
  ON CREATE SET o.slug = "pura-batu-belig", o.alamatLengkap = "Dsn. Kalembang, Desa Rejasa, Kec. Penebel, Kab. Tabanan, Bali", o.lintang = toFloat("-8.444249"), o.bujur = toFloat("115.107909"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-batu-belig/", o.idSumber = "2653"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Rejasa"}) ON CREATE SET v8.slug = "desa-rejasa"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Penebel"}) ON CREATE SET v12.slug = "kec-penebel"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v16.slug = "kab-tabanan"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Pendokumentasian Pura Batu Belig 2021"}) ON CREATE SET l.slug = "2653", l.jenisKegiatanLaporan = "Pendokumentasian", l.tahunLaporan = toInteger("2021")
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Luhur Tamba Waras"})
  ON CREATE SET o.slug = "pura-tamba-waras", o.alamatLengkap = "Desa Sangketan, Kec. Penebel, Kab. Tabanan,Bali", o.lintang = toFloat("-8.4108258"), o.bujur = toFloat("115.0908571"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-tamba-waras/", o.idSumber = "2648"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraLuhur"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Sangketan"}) ON CREATE SET v8.slug = "desa-sangketan"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Penebel"}) ON CREATE SET v12.slug = "kec-penebel"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v16.slug = "kab-tabanan"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Nyoman Suka Adnyana"}) ON CREATE SET j0.slug = "org-i-nyoman-suka-adnyana"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Pura Luhur Tamba Waras"}) ON CREATE SET l.slug = "2648", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Luhur Pucak Petali"})
  ON CREATE SET o.slug = "pura-luhur-pucak-petali", o.alamatLengkap = "Desa Jatiluwih, Kec. Penebel, Kab. Tabanan, Bali", o.lintang = toFloat("-8.3623363"), o.bujur = toFloat("115.1157161"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-luhur-pucak-petali/", o.idSumber = "2640"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraLuhur"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Jatiluwih"}) ON CREATE SET v8.slug = "desa-jatiluwih"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Penebel"}) ON CREATE SET v12.slug = "kec-penebel"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v16.slug = "kab-tabanan"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Ketut Ratnawan"}) ON CREATE SET j0.slug = "org-i-ketut-ratnawan"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Pura Luhur Pucak Petali"}) ON CREATE SET l.slug = "2640", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Luhur Muncak Sari"})
  ON CREATE SET o.slug = "pura-luhur-muncak-sari", o.alamatLengkap = "Br. Anyar, Desa Sangketan, Kec. Penebel, Kab. Tabanan, Bali", o.lintang = toFloat("-8.3860596"), o.bujur = toFloat("115.0868762"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-luhur-muncak-sari/", o.idSumber = "2622"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraLuhur"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Sangketan"}) ON CREATE SET v8.slug = "desa-sangketan"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Penebel"}) ON CREATE SET v12.slug = "kec-penebel"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v16.slug = "kab-tabanan"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Wayan Sukasana"}) ON CREATE SET j0.slug = "org-i-wayan-sukasana"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Pura Luhur Muncak Sari"}) ON CREATE SET l.slug = "2622", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Luhur Besi Kalung"})
  ON CREATE SET o.slug = "pura-luhur-besi-kalung", o.alamatLengkap = "Desa Adat Utu, Desa Babahan, Kec. Penebel, Kab. Tabanan, Bali", o.lintang = toFloat("-8.3768296"), o.bujur = toFloat("115.1430658"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-luhur-besi-kalung/", o.idSumber = "2608"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "PuraLuhur"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Babahan"}) ON CREATE SET v8.slug = "desa-babahan"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Penebel"}) ON CREATE SET v12.slug = "kec-penebel"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v16.slug = "kab-tabanan"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Nengah Puja Arta"}) ON CREATE SET j0.slug = "org-i-nengah-puja-arta"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Pura Luhur Besi Kalung"}) ON CREATE SET l.slug = "2608", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Yeh Gangga"})
  ON CREATE SET o.slug = "pura-yeh-gangga", o.alamatLengkap = "Br. Tuka, Desa Perean Tengah, Kec. Baturiti, Kab. Tabanan, Bali", o.lintang = toFloat("-8.4291680219669"), o.bujur = toFloat("115.1971942652"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-yeh-gangga/", o.idSumber = "2242"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaProvinsi"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Perean Tengah"}) ON CREATE SET v8.slug = "desa-perean-tengah"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Baturiti"}) ON CREATE SET v12.slug = "kec-baturiti"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v16.slug = "kab-tabanan"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (l:Individual {name: "Laporan Inventarisasi Pura Yeh Gangga 2018"}) ON CREATE SET l.slug = "2242", l.jenisKegiatanLaporan = "Inventarisasi", l.tahunLaporan = toInteger("2018")
MERGE (k24:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k24)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tradisi Masuryak"})
  ON CREATE SET o.slug = "tradisi-masuryak", o.alamatLengkap = "Desa Adat Bongan Gede Tabanan", o.lintang = toFloat("-8.5611722"), o.bujur = toFloat("115.1118354"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tradisi-masuryak/", o.idSumber = "2228"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Adat Bongan Gede"}) ON CREATE SET v4.slug = "desa-adat-bongan-gede"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v8.slug = "kab-tabanan"
MERGE (k8:Class {name: "KabupatenKota"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Provinsi Bali"}) ON CREATE SET v12.slug = "prov-bali"
MERGE (k12:Class {name: "Provinsi"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (l:Individual {name: "Laporan Tradisi Masuryak"}) ON CREATE SET l.slug = "2228", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k16:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k16)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tari Baris Klemat"})
  ON CREATE SET o.slug = "tari-baris-klemat", o.alamatLengkap = "Desa adat, Jl. Raya Seseh, Cemagi, Kec. Mengwi, Kabupaten Badung, Bali", o.lintang = toFloat("-8.6455324"), o.bujur = toFloat("115.1151551"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tari-baris-klemat/", o.idSumber = "2203"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Cemagi"}) ON CREATE SET v4.slug = "desa-cemagi"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Mengwi"}) ON CREATE SET v8.slug = "kec-mengwi"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Badung"}) ON CREATE SET v12.slug = "kab-badung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Tari Baris Klemat"}) ON CREATE SET l.slug = "2203", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Natar Jemeng"})
  ON CREATE SET o.slug = "pura-natar-jemeng", o.alamatLengkap = "Dsn. Pinge, Desa Tua, Kec. Penebel, Kab. Tabanan, Bali", o.lintang = toFloat("-8.3742286"), o.bujur = toFloat("115.1765056"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-natar-jemeng/", o.idSumber = "2031"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaKabupatenKota"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Tua"}) ON CREATE SET v8.slug = "desa-tua"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Penebel"}) ON CREATE SET v12.slug = "kec-penebel"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v16.slug = "kab-tabanan"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "A. A. Ari Wirayuda"}) ON CREATE SET j0.slug = "org-a-a-ari-wirayuda"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (l:Individual {name: "Laporan Pendokumentasian Pura Natar Jemeng 2021"}) ON CREATE SET l.slug = "2031", l.jenisKegiatanLaporan = "Pendokumentasian", l.tahunLaporan = toInteger("2021")
MERGE (k28:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k28)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Tradisi Wong Perau"})
  ON CREATE SET o.slug = "tradisi-wong-perau", o.alamatLengkap = "Desa Laba Sari, Kecamatan Abang, Kabupaten Karangasem, Provinsi Bali", o.lintang = toFloat("-8.3350994"), o.bujur = toFloat("115.6209101"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/tradisi-wong-perau/", o.idSumber = "1891"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Laba Sari"}) ON CREATE SET v4.slug = "desa-laba-sari"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Abang"}) ON CREATE SET v8.slug = "kec-abang"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Karangasem"}) ON CREATE SET v12.slug = "kab-karangasem"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Tradisi Wong Perau"}) ON CREATE SET l.slug = "1891", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Lukat Geni"})
  ON CREATE SET o.slug = "lukat-geni", o.alamatLengkap = "Jl. Semarapura Kangin-Kusa, Semarapura Kelod Kangin, Kec. Dawan, Kabupaten Klungkung, Bali 80761", o.lintang = toFloat("-8.5366317"), o.bujur = toFloat("115.4143827"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/lukat-geni/", o.idSumber = "1724"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Semarapura Kelod Kangin"}) ON CREATE SET v4.slug = "desa-semarapura-kelod-kangin"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Dawan"}) ON CREATE SET v8.slug = "kec-dawan"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Klungkung"}) ON CREATE SET v12.slug = "kab-klungkung"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Lukat Geni"}) ON CREATE SET l.slug = "1724", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Lawar Bali"})
  ON CREATE SET o.slug = "lawar-bali", o.alamatLengkap = "Provinsi Bali", o.lintang = toFloat("-8.4248244"), o.bujur = toFloat("115.2600506"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/lawar-bali/", o.idSumber = "1697"
MERGE (k2:Class {name: "DomainKerajinanTradisional"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Provinsi Bali"}) ON CREATE SET v4.slug = "prov-bali"
MERGE (k4:Class {name: "Provinsi"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (l:Individual {name: "Laporan Lawar Bali"}) ON CREATE SET l.slug = "1697", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k8:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k8)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Aksara Bali"})
  ON CREATE SET o.slug = "aksara-bali", o.alamatLengkap = "Provinsi Bali", o.lintang = toFloat("-8.6683603"), o.bujur = toFloat("115.2361689"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/aksara-bali/", o.idSumber = "1686"
MERGE (k2:Class {name: "DomainTradisiLisan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Provinsi Bali"}) ON CREATE SET v4.slug = "prov-bali"
MERGE (k4:Class {name: "Provinsi"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (l:Individual {name: "Laporan Aksara Bali"}) ON CREATE SET l.slug = "1686", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k8:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k8)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Hari Raya Galungan dan Kuningan"})
  ON CREATE SET o.slug = "hari-raya-galungan-dan-kuningan", o.alamatLengkap = "Provinsi Bali", o.lintang = toFloat("-8.4095178"), o.bujur = toFloat("115.188916"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/hari-raya-galungan-dan-kuningan/", o.idSumber = "1598"
MERGE (k2:Class {name: "DomainAdatRitus"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Provinsi Bali"}) ON CREATE SET v4.slug = "prov-bali"
MERGE (k4:Class {name: "Provinsi"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (l:Individual {name: "Laporan Hari Raya Galungan dan Kuningan"}) ON CREATE SET l.slug = "1598", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k8:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k8)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Pura Pucak Penulisan"})
  ON CREATE SET o.slug = "pura-pucak-penulisan", o.alamatLengkap = "Jalan Raya Sukawana, Kintamani, Bangli, Bali 80652", o.lintang = toFloat("-8.2081822"), o.bujur = toFloat("115.3275212"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-pucak-penulisan/", o.idSumber = "1243"
MERGE (k2:Class {name: "BangunanCagarBudaya"})
MERGE (o)-[:IS_A]->(k2)
MERGE (k4:Class {name: "Pura"})
MERGE (o)-[:IS_A]->(k4)
MERGE (k6:Class {name: "CagarBudayaNasional"})
MERGE (o)-[:IS_A]->(k6)
MERGE (v8:Individual {name: "Desa Sukawana"}) ON CREATE SET v8.slug = "desa-sukawana"
MERGE (k8:Class {name: "Desa"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (o)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kecamatan Kintamani"}) ON CREATE SET v12.slug = "kec-kintamani"
MERGE (k12:Class {name: "Kecamatan"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Kabupaten Bangli"}) ON CREATE SET v16.slug = "kab-bangli"
MERGE (k16:Class {name: "KabupatenKota"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (v20:Individual {name: "Provinsi Bali"}) ON CREATE SET v20.slug = "prov-bali"
MERGE (k20:Class {name: "Provinsi"})
MERGE (v20)-[:IS_A]->(k20)
MERGE (v16)-[:BERADA_DI]->(v20)
MERGE (j0:Individual {name: "I Putu Artha Yoga"}) ON CREATE SET j0.slug = "org-i-putu-artha-yoga"
MERGE (k24:Class {name: "JuruPelihara"})
MERGE (j0)-[:IS_A]->(k24)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j0)
MERGE (j1:Individual {name: "I Komang Adiariasa"}) ON CREATE SET j1.slug = "org-i-komang-adiariasa"
MERGE (k28:Class {name: "JuruPelihara"})
MERGE (j1)-[:IS_A]->(k28)
MERGE (o)-[:MEMILIKI_JURU_PELIHARA]->(j1)
MERGE (l:Individual {name: "Laporan Infografis Pura Pucak Penulisan"}) ON CREATE SET l.slug = "1243", l.jenisKegiatanLaporan = "Infografis"
MERGE (k32:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k32)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Makepung"})
  ON CREATE SET o.slug = "makepung", o.alamatLengkap = "Kabupaten Jembrana", o.lintang = toFloat("-8.3605987"), o.bujur = toFloat("114.6256578"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/makepung/", o.idSumber = "764"
MERGE (k2:Class {name: "DomainTradisiLisan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Kabupaten Jembrana"}) ON CREATE SET v4.slug = "kab-jembrana"
MERGE (k4:Class {name: "KabupatenKota"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Provinsi Bali"}) ON CREATE SET v8.slug = "prov-bali"
MERGE (k8:Class {name: "Provinsi"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (l:Individual {name: "Laporan Makepung"}) ON CREATE SET l.slug = "764", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k12:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k12)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

MERGE (o:Individual {name: "Seni Pertunjukan Tektekan Bali"})
  ON CREATE SET o.slug = "pura-ulun-suwi-subak-pulagan", o.alamatLengkap = "Desa Kerambitan Kec. Kerambitan Kab. Tabanan Provinsi Bali", o.lintang = toFloat("-8.5521491"), o.bujur = toFloat("115.0777363"), o.urlSumber = "https://balaibudayabali.com/cagar-budaya/pura-ulun-suwi-subak-pulagan/", o.idSumber = "286"
MERGE (k2:Class {name: "DomainSeniPertunjukan"})
MERGE (o)-[:IS_A]->(k2)
MERGE (v4:Individual {name: "Desa Kerambitan"}) ON CREATE SET v4.slug = "desa-kerambitan"
MERGE (k4:Class {name: "Desa"})
MERGE (v4)-[:IS_A]->(k4)
MERGE (o)-[:BERADA_DI]->(v4)
MERGE (v8:Individual {name: "Kecamatan Kerambitan"}) ON CREATE SET v8.slug = "kec-kerambitan"
MERGE (k8:Class {name: "Kecamatan"})
MERGE (v8)-[:IS_A]->(k8)
MERGE (v4)-[:BERADA_DI]->(v8)
MERGE (v12:Individual {name: "Kabupaten Tabanan"}) ON CREATE SET v12.slug = "kab-tabanan"
MERGE (k12:Class {name: "KabupatenKota"})
MERGE (v12)-[:IS_A]->(k12)
MERGE (v8)-[:BERADA_DI]->(v12)
MERGE (v16:Individual {name: "Provinsi Bali"}) ON CREATE SET v16.slug = "prov-bali"
MERGE (k16:Class {name: "Provinsi"})
MERGE (v16)-[:IS_A]->(k16)
MERGE (v12)-[:BERADA_DI]->(v16)
MERGE (l:Individual {name: "Laporan Seni Pertunjukan Tektekan Bali"}) ON CREATE SET l.slug = "286", l.jenisKegiatanLaporan = "Tidak tercantum pada nama berkas"
MERGE (k20:Class {name: "Laporan"})
MERGE (l)-[:IS_A]->(k20)
MERGE (o)-[:DIDOKUMENTASIKAN_DALAM]->(l);

// 04 — Fakta terkurasi manual. Isinya sama dengan tambahan_manual.ttl dan buktinya dicatat di berkas itu.

// Prasasti Blanjong berada di lingkungan Pura Blanjong.
MERGE (a:Individual {name: "Prasasti Blanjong"})
MERGE (b:Individual {name: "Pura Blanjong"})
MERGE (a)-[:BERADA_DI]->(b);

// Kelompok objek Catur Angga.
MERGE (kp:Class {name: "KelompokObjek"})
MERGE (k:Individual {name: "Catur Angga"}) ON CREATE SET k.slug = "kel-catur-angga"
MERGE (k)-[:IS_A]->(kp);
MERGE (k:Individual {name: "Catur Angga"})
WITH k
UNWIND ["Pura Luhur Tamba Waras", "Pura Luhur Pucak Petali", "Pura Luhur Muncak Sari", "Pura Luhur Besi Kalung"] AS nama
MERGE (o:Individual {name: nama})
MERGE (o)-[:BAGIAN_DARI]->(k);

// Kelompok objek DAS Pakerisan.
MERGE (kp:Class {name: "KelompokObjek"})
MERGE (k:Individual {name: "DAS Pakerisan"}) ON CREATE SET k.slug = "kel-das-pakerisan"
MERGE (k)-[:IS_A]->(kp);
MERGE (k:Individual {name: "DAS Pakerisan"})
WITH k
UNWIND ["Candi Tebing Gunung Kawi", "Pura Mengening", "Pura Tirta Empul", "Pura Masceti Sanding", "Pura Puseh Sanding"] AS nama
MERGE (o:Individual {name: nama})
MERGE (o)-[:BAGIAN_DARI]->(k);
