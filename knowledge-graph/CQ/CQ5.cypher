// CQ5 — Simetri & property chain kelompok objek + transitivitas lokasi kecamatan.
// Pertanyaan: Cagar budaya apa yang satu kelompok dengan Pura Luhur Muncak Sari,
//             dan di kecamatan mana kelompok itu berada?
// Fitur Cypher: pola simpul perantara BAGIAN_DARI (menggantikan simetri/property chain), IS_A*1..,
//               OPTIONAL MATCH + BERADA_DI*1.., ORDER BY.
// Catatan Pasangan B: di Ontologi satuKelompokDengan diinferensi otomatis dari property chain bagianDari;
//                     di Neo4j tidak ada relasi SATU_KELOMPOK_DENGAN terinferensi, sehingga query melintasi node kelompok (g).

MATCH (s:Individual {name: "Pura Luhur Muncak Sari"})-[:BAGIAN_DARI]->(g:Individual)-[:IS_A]->(:Class {name: "KelompokObjek"})
MATCH (o:Individual)-[:BAGIAN_DARI]->(g)
WHERE o <> s
MATCH (o)-[:IS_A*1..]->(:Class {name: "CagarBudaya"})
OPTIONAL MATCH (o)-[:BERADA_DI*1..]->(k:Individual)-[:IS_A]->(:Class {name: "Kecamatan"})
RETURN DISTINCT
       o.slug AS objek,
       o.name AS nama,
       g.name AS kelompok,
       k.name AS kecamatan
ORDER BY kelompok, nama, kecamatan;
