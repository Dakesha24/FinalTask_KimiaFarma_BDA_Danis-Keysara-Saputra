-- PERINTAH UNTUK MEMBUAT TABEL ANALISA BARU
CREATE OR REPLACE TABLE `rakamin-kf-analytics-476810.kimia_farma.tabel_analisa` AS
SELECT
  -- Mengambil kolom dari tabel transaksi
  t.transaction_id,
  t.date,
  t.branch_id,
  t.customer_name,
  t.product_id,
  t.price AS actual_price,
  t.discount_percentage,
  t.rating AS rating_transaksi,

  -- Mengambil kolom dari tabel kantor cabang
  kc.branch_name,
  kc.kota,
  kc.provinsi,
  kc.rating AS rating_cabang,

  -- Mengambil kolom dari tabel produk
  p.product_name,

  -- MEMBUAT KOLOM KALKULASI BARU
  -- 1. Menghitung persentase gross laba berdasarkan harga
  CASE
    WHEN t.price <= 50000 THEN 0.10
    WHEN t.price > 50000 AND t.price <= 100000 THEN 0.15
    WHEN t.price > 100000 AND t.price <= 300000 THEN 0.20
    WHEN t.price > 300000 AND t.price <= 500000 THEN 0.25
    ELSE 0.30
  END AS persentase_gross_laba,

  -- 2. Menghitung harga bersih setelah diskon (Nett Sales)
  (t.price * (1 - t.discount_percentage)) AS nett_sales,

  -- 3. Menghitung keuntungan bersih (Nett Profit)
  (t.price * (1 - t.discount_percentage)) * (
    CASE
      WHEN t.price <= 50000 THEN 0.10
      WHEN t.price > 50000 AND t.price <= 100000 THEN 0.15
      WHEN t.price > 100000 AND t.price <= 300000 THEN 0.20
      WHEN t.price > 300000 AND t.price <= 500000 THEN 0.25
      ELSE 0.30
    END
  ) AS nett_profit

-- MENGGABUNGKAN (JOIN) TABEL-TABEL
FROM
  `rakamin-kf-analytics-476810.kimia_farma.kf_final_transaction` AS t
LEFT JOIN
  `rakamin-kf-analytics-476810.kimia_farma.kf_kantor_cabang` AS kc ON t.branch_id = kc.branch_id
LEFT JOIN
  `rakamin-kf-analytics-476810.kimia_farma.kf_product` AS p ON t.product_id = p.product_id;