// CQ3 — Inferensi aturan peringkat & pejabat pemberi izin pemindahan (UU 11/2010 Pasal 67).
// Pertanyaan: Kepada pejabat siapa izin pemindahan Prasasti Blanjong harus diminta,
//             dan cagar budaya mana lagi yang izinnya diajukan kepada pejabat itu?
// Fitur Cypher: IS_A*1.. (naik ke kelas peringkat), relasi aturan di level kelas, OPTIONAL MATCH, ORDER BY.
// Catatan Pasangan B: di Ontologi restriction hasValue diwariskan reasoner ke tiap individu;
//                     di Neo4j relasi IZIN_PEMINDAHAN_DARI menempel di :Class peringkat dan diakses lewat traversal.

MATCH (s:Individual {name: "Prasasti Blanjong"})-[:IS_A*1..]->(:Class)-[:IZIN_PEMINDAHAN_DARI]->(p:Individual)
OPTIONAL MATCH (lain:Individual)-[:IS_A*1..]->(:Class)-[:IZIN_PEMINDAHAN_DARI]->(p)
WHERE lain <> s
RETURN DISTINCT
       p.name AS pejabat,
       lain.slug AS objekLain,
       lain.name AS namaObjekLain
ORDER BY pejabat, namaObjekLain;
