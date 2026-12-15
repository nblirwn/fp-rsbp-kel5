// CQ4 — Kelas terdefinisi PenyimpanBendaCagarBudaya & invers memuat (perbandingan peringkat).
// Pertanyaan: Objek apa yang menyimpan Prasasti Blanjong, dan apakah objek itu berperingkat sama dengan prasasti?
// Fitur Cypher: pencocokan pola manual (membalik arah BERADA_DI + saring WarisanBudayaKebendaan), IS_A*1.., ekspresi boolean.
// Catatan Pasangan B: di Neo4j node :Class {name: "PenyimpanBendaCagarBudaya"} kosong (tidak ada reasoner)
//                     dan tidak ada invers otomatis memuat; logika definisi kelas harus ditulis manual pada query
//                     agar wilayah administratif (Desa Sanur Kauh) tidak ikut terjaring.

MATCH (benda:Individual {name: "Prasasti Blanjong"})-[:IS_A*1..]->(:Class {name: "BendaCagarBudaya"})
MATCH (benda)-[:BERADA_DI]->(penyimpan:Individual)-[:IS_A*1..]->(:Class {name: "WarisanBudayaKebendaan"})
MATCH (penyimpan)-[:IS_A*1..]->(kp:Class)
WHERE kp.name IN ["CagarBudayaNasional", "CagarBudayaProvinsi", "CagarBudayaKabupatenKota"]
MATCH (benda)-[:IS_A*1..]->(kb:Class)
WHERE kb.name IN ["CagarBudayaNasional", "CagarBudayaProvinsi", "CagarBudayaKabupatenKota"]
RETURN DISTINCT
       penyimpan.slug AS penyimpan,
       penyimpan.name AS namaPenyimpan,
       CASE kp.name
         WHEN "CagarBudayaNasional" THEN "nasional"
         WHEN "CagarBudayaProvinsi" THEN "provinsi"
         ELSE "kabupaten/kota"
       END AS peringkatPenyimpan,
       CASE kb.name
         WHEN "CagarBudayaNasional" THEN "nasional"
         WHEN "CagarBudayaProvinsi" THEN "provinsi"
         ELSE "kabupaten/kota"
       END AS peringkatPrasasti,
       (kp = kb) AS peringkatSama
ORDER BY namaPenyimpan;
