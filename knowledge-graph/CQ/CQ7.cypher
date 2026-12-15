// CQ7 — Pengecualian lintas wilayah (UU 11/2010 Pasal 34 ayat (1)).
// Pertanyaan: Adakah situs atau kawasan cagar budaya yang menempati dua kabupaten/kota
//             atau lebih, sehingga seharusnya berperingkat provinsi?
// Fitur Cypher: IS_A*0.., BERADA_DI*1.., OPTIONAL MATCH, agregasi collect(DISTINCT), filter size() >= 2.
// Hasil pada snapshot 5 Des 2026: 0 baris (kedua situs hanya berada di 1 kabupaten).
// Untuk menguji skenario modifikasi langsung 3 menit saat demo, lihat demo_modifikasi_CQ7.cypher.

MATCH (o:Individual)-[:IS_A]->(:Class)-[:IS_A*0..]->(jenis:Class)
WHERE jenis.name IN ["SitusCagarBudaya", "KawasanCagarBudaya"]
WITH DISTINCT o, jenis
MATCH (o)-[:BERADA_DI*1..]->(kab:Individual)-[:IS_A]->(:Class {name: "KabupatenKota"})
OPTIONAL MATCH (o)-[:IS_A*1..]->(per:Class)
WHERE per.name IN ["CagarBudayaNasional", "CagarBudayaProvinsi", "CagarBudayaKabupatenKota"]
WITH o,
     collect(DISTINCT jenis.name)[0] AS jenisCB,
     collect(DISTINCT kab.name) AS daftarKabupatenKota,
     collect(DISTINCT per.name)[0] AS peringkatTercatat
WHERE size(daftarKabupatenKota) >= 2
RETURN o.slug AS objek,
       o.name AS nama,
       jenisCB,
       size(daftarKabupatenKota) AS jumlahKabupatenKota,
       daftarKabupatenKota,
       peringkatTercatat,
       CASE
         WHEN peringkatTercatat = "CagarBudayaProvinsi" THEN "sesuai (provinsi)"
         ELSE "seharusnya peringkat provinsi (Pasal 34)"
       END AS statusPasal34
ORDER BY nama;
