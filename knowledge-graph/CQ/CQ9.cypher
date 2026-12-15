// CQ9 (Opsi 1: Semua Jalur) — Pencarian jalur variabel (keunggulan Knowledge Graph atas OWL + SPARQL).
// Pertanyaan: Bagaimana rantai lokasi Prasasti Blanjong sampai Provinsi Bali?
// Fitur Cypher: path variable p, BERADA_DI*1.., nodes(p), length(p), list comprehension, reduce().
// Hasil pada snapshot 5 Des 2026 (2 baris, urut dari terpanjang):
//   1) 5 langkah: Prasasti Blanjong -> Pura Blanjong -> Desa Sanur Kauh -> Kecamatan Denpasar Selatan -> Kota Denpasar -> Provinsi Bali
//   2) 4 langkah: Prasasti Blanjong -> Desa Sanur Kauh -> Kecamatan Denpasar Selatan -> Kota Denpasar -> Provinsi Bali
//
// Versi visual graf di Neo4j Browser (opsional untuk screenshot graf):
//   MATCH p = (:Individual {name: "Prasasti Blanjong"})-[:BERADA_DI*1..]->(:Individual {name: "Provinsi Bali"})
//   RETURN p;

MATCH p = (:Individual {name: "Prasasti Blanjong"})-[:BERADA_DI*1..]->(:Individual {name: "Provinsi Bali"})
WITH p,
     [n IN nodes(p) | n.name] AS simpul,
     length(p) AS jumlahLangkah
RETURN jumlahLangkah,
       reduce(s = "", x IN simpul | CASE WHEN s = "" THEN x ELSE s + " -> " + x END) AS rantaiLokasi,
       simpul
ORDER BY jumlahLangkah DESC;
