// CQ1 — Fakta dasar + inheritance peringkat + transitivitas lokasi + opsional juru pelihara.
// Pertanyaan: Di desa mana Pura Tirta Empul berada, pada peringkat apa ia ditetapkan,
//             dan siapa juru peliharanya bila tercatat?
// Fitur Cypher: IS_A*1.., BERADA_DI*1.., OPTIONAL MATCH, collect(), reduce().

MATCH (o:Individual {name: "Pura Tirta Empul"})-[:IS_A*1..]->(p:Class)
WHERE p.name IN ["CagarBudayaNasional", "CagarBudayaProvinsi", "CagarBudayaKabupatenKota"]
MATCH (o)-[:BERADA_DI*1..]->(d:Individual)-[:IS_A]->(:Class {name: "Desa"})
OPTIONAL MATCH (o)-[:MEMILIKI_JURU_PELIHARA]->(j:Individual)
WITH p, d, collect(DISTINCT j.name) AS daftarJuru
RETURN CASE p.name
         WHEN "CagarBudayaNasional" THEN "nasional"
         WHEN "CagarBudayaProvinsi" THEN "provinsi"
         ELSE "kabupaten/kota"
       END AS peringkat,
       d.name AS desa,
       reduce(s = "", x IN daftarJuru | CASE WHEN s = "" THEN x ELSE s + ", " + x END) AS juruPelihara;
