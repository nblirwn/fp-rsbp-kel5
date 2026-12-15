// CQ8 — Informasi tidak lengkap (Closed World Assumption).
// Pertanyaan: Cagar budaya mana yang belum memiliki juru pelihara tercatat,
//             dan mana yang belum terpetakan sampai kecamatan?
// Fitur Cypher: IS_A*1.., OPTIONAL MATCH, BERADA_DI*1.., count(DISTINCT) = 0 (CWA), CASE, ORDER BY.
// Catatan Pasangan B: Neo4j bekerja di bawah Closed World Assumption (ketiadaan relasi langsung
//                     dianggap count = 0), sedangkan OWL (OWA) membedakan "belum tercatat" dari "tidak ada".
// Hasil pada snapshot 5 Des 2026: 29 baris unik
//   - 29 objek tanpa juru pelihara tercatat
//   -  1 objek tanpa kecamatan (Hotel Inna Bali Heritage, di baris paling atas)

MATCH (o:Individual)-[:IS_A*1..]->(:Class {name: "CagarBudaya"})
WITH DISTINCT o
OPTIONAL MATCH (o)-[:MEMILIKI_JURU_PELIHARA]->(j:Individual)
OPTIONAL MATCH (o)-[:BERADA_DI*1..]->(k:Individual)-[:IS_A]->(:Class {name: "Kecamatan"})
WITH o,
     count(DISTINCT j) = 0 AS tanpaJuruPelihara,
     count(DISTINCT k) = 0 AS tanpaKecamatan
WHERE tanpaJuruPelihara OR tanpaKecamatan
RETURN o.slug AS objek,
       o.name AS nama,
       tanpaJuruPelihara,
       tanpaKecamatan,
       CASE
         WHEN tanpaJuruPelihara AND tanpaKecamatan THEN "tanpa juru pelihara & tanpa kecamatan"
         WHEN tanpaJuruPelihara THEN "tanpa juru pelihara"
         ELSE "tanpa kecamatan"
       END AS keteranganTidakLengkap
ORDER BY tanpaKecamatan DESC, nama;
