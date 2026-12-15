// CQ2 — Inferensi subkelas (inheritance) + transitivitas lokasi.
// Pertanyaan: Warisan budaya apa saja, cagar budaya maupun takbenda, yang berada di Kabupaten Klungkung?
// Fitur Cypher: IS_A*1.., BERADA_DI*1.., DISTINCT, CASE, ORDER BY.
// Catatan Pasangan B: di Ontologi reasoner menutup subkelas & beradaDi otomatis;
//                     di Neo4j traversal ditulis eksplisit dengan *1.. dan DISTINCT mencegah duplikasi jalur IS_A.

MATCH (o:Individual)-[:IS_A*1..]->(c:Class)
WHERE c.name IN ["CagarBudaya", "WarisanBudayaTakbenda"]
MATCH (o)-[:BERADA_DI*1..]->(:Individual {name: "Kabupaten Klungkung"})
RETURN DISTINCT
       o.slug AS objek,
       o.name AS nama,
       CASE c.name
         WHEN "CagarBudaya" THEN "cagar budaya"
         ELSE "warisan budaya takbenda"
       END AS jenis
ORDER BY jenis, nama;
