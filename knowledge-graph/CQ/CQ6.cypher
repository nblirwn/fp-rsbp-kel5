// CQ6 — Default & exception aturan adaptasi (UU 11/2010 Pasal 83).
// Pertanyaan: Cagar budaya mana yang boleh diadaptasi untuk kepentingan masa kini,
//             dan mana yang tidak boleh?
// Fitur Cypher: IS_A*0.., nearest-ancestor inheritance (length(p), collect()[0]), ORDER BY.
// Catatan Pasangan B: default ("tidak") ditaruh di WarisanBudaya, pengecualian ("ya") di
//                     BangunanCagarBudaya & StrukturCagarBudaya; query mengambil leluhur terdekat.
// Hasil pada snapshot 5 Des 2026: 49 baris (3 "tidak" di paling atas + 46 "ya").

MATCH (o:Individual)-[:IS_A*1..]->(:Class {name: "CagarBudaya"})
WITH DISTINCT o
MATCH p = (o)-[:IS_A]->(:Class)-[:IS_A*0..]->(c:Class)
WHERE c.boleh_adaptasi IS NOT NULL
WITH o, c, length(p) AS jarak
ORDER BY o.name, jarak
WITH o, collect(c)[0] AS terdekat
RETURN o.slug AS objek,
       o.name AS nama,
       terdekat.name AS sumberAturan,
       terdekat.boleh_adaptasi AS bolehDiadaptasi
ORDER BY bolehDiadaptasi, nama;
