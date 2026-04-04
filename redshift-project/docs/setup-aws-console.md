# Setup AWS Redshift + CloudWatch Dashboard via AWS Console

> Menggunakan **LabRole** dari AWS Learner Lab — tidak perlu membuat IAM Role baru.

## Nilai Referensi

| Parameter | Nilai |
|---|---|
| Region | `us-east-1` |
| Cluster Identifier | `redshift-cluster-demo` |
| Database Name | `dev` |
| Master Username | `awsuser` |
| Node Type | `dc2.large` |
| Number of Nodes | `1` (single node) |
| Port | `5439` |
| IAM Role | `LabRole` (sudah tersedia di Learner Lab) |

---

## STEP 1 — Buat Security Group untuk Redshift

1. Buka **EC2** → sidebar **Network & Security** → **Security Groups**
2. Klik **Create security group**
3. Name: `redshift-sg`
4. Description: `Security group for Redshift cluster`
5. VPC: pilih **Default VPC**
6. **Inbound rules** → klik **Add rule**:
   - Type: `Custom TCP`
   - Port range: `5439`
   - Source: `My IP` (akses dari lokal) atau `0.0.0.0/0` (akses publik)
7. Klik **Create security group**

---

## STEP 2 — Buat Redshift Cluster

1. Buka **Amazon Redshift** → sidebar **Clusters** → klik **Create cluster**

### Cluster Configuration
2. Cluster identifier: `redshift-cluster-demo`
3. Node type: `dc2.large`
4. Number of nodes: `1`

### Database Configuration
5. Database name: `dev`
6. Database port: `5439`
7. Master user name: `awsuser`
8. Master user password: buat password kuat (min 8 karakter, huruf besar + angka)
   > Simpan password ini, akan dipakai di `.env`

### Associated IAM Roles
9. Scroll ke **Cluster permissions** → klik **Associate IAM role**
10. Pilih **LabRole** → klik **Associate IAM role**

### Network and Security
11. Scroll ke **Network and security**
12. VPC: Default VPC
13. VPC security group: pilih `redshift-sg`
14. Publicly accessible: **Turn on** (agar bisa diakses dari lokal)

### Monitoring
15. Scroll ke **Maintenance** → pastikan **Enable CloudWatch logs** dicentang:
    - Connection log: ✅
    - User log: ✅
    - User activity log: ✅

16. Klik **Create cluster**

> Tunggu ~5-10 menit sampai status cluster berubah dari `Creating` → `Available`

---

## STEP 3 — Ambil Endpoint Cluster

1. Buka **Redshift** → **Clusters** → klik `redshift-cluster-demo`
2. Di tab **General information**, catat nilai **Endpoint**:
   ```
   redshift-cluster-demo.xxxxxxxxxxxx.us-east-1.redshift.amazonaws.com:5439/dev
   ```
3. Bagian sebelum `:5439` adalah `REDSHIFT_HOST` untuk file `.env`

---

## STEP 4 — Isi File .env di Proyek

```bash
cd redshift-project
cp .env.example .env
```

Isi file `.env`:

```env
REDSHIFT_HOST=redshift-cluster-demo.xxxxxxxxxxxx.us-east-1.redshift.amazonaws.com
REDSHIFT_PORT=5439
REDSHIFT_DB=dev
REDSHIFT_USER=awsuser
REDSHIFT_PASSWORD=password_yang_kamu_buat
```

---

## STEP 5 — Test Koneksi dan Jalankan Script

```bash
# Install dependensi
pip install -r requirements.txt

# Test koneksi
python connection.py
# Output: Koneksi ke Redshift berhasil!

# Buat tabel
python setup_table.py

# Insert data contoh
python insert_data.py

# Query data
python query_data.py
```

---

## STEP 6 — Buat CloudWatch Dashboard

1. Buka **CloudWatch** → sidebar **Dashboards** → klik **Create dashboard**
2. Dashboard name: `Redshift-Demo-Dashboard`
3. Klik **Create dashboard**

### Widget 1 — CPU Utilization

4. Pilih widget type: **Line** → klik **Next**
5. Di **Metrics**, pilih tab **Browse**
6. Cari: `AWS/Redshift` → pilih **ClusterIdentifier**
7. Centang `CPUUtilization` untuk cluster `redshift-cluster-demo`
8. Klik **Create widget**

### Widget 2 — Database Connections

9. Klik **+ Add widget** → pilih **Line** → klik **Next**
10. Browse → `AWS/Redshift` → **ClusterIdentifier**
11. Centang `DatabaseConnections`
12. Klik **Create widget**

### Widget 3 — Read/Write Latency

13. Klik **+ Add widget** → pilih **Line** → klik **Next**
14. Browse → `AWS/Redshift` → **ClusterIdentifier**
15. Centang `ReadLatency` dan `WriteLatency`
16. Klik **Create widget**

### Widget 4 — Disk Space Used

17. Klik **+ Add widget** → pilih **Gauge** → klik **Next**
18. Browse → `AWS/Redshift` → **ClusterIdentifier**
19. Centang `PercentageDiskSpaceUsed`
20. Klik **Create widget**

### Widget 5 — Query Duration

21. Klik **+ Add widget** → pilih **Number** → klik **Next**
22. Browse → `AWS/Redshift` → **ClusterIdentifier**
23. Centang `QueryDuration`
24. Klik **Create widget**

25. Klik **Save dashboard**

---

## STEP 7 — Buat CloudWatch Alarm (CPU Tinggi)

1. Buka **CloudWatch** → sidebar **Alarms** → **All alarms** → klik **Create alarm**
2. Klik **Select metric**
3. Browse → `AWS/Redshift` → **ClusterIdentifier** → centang `CPUUtilization`
4. Klik **Select metric**

### Kondisi Alarm
5. Threshold type: **Static**
6. Whenever CPUUtilization is: **Greater than** → `80`
7. Datapoints to alarm: `2 out of 3`

### Notifikasi
8. Alarm state trigger: **In alarm**
9. Send notification to: **Create new SNS topic**
   - Topic name: `redshift-alerts`
   - Email: masukkan email kamu
10. Klik **Create topic** → **Next**

### Nama Alarm
11. Alarm name: `Redshift-CPU-High`
12. Klik **Next** → **Create alarm**

> Cek email dan klik **Confirm subscription** dari SNS

---

## STEP 8 — Buat CloudWatch Alarm (Disk Space)

1. Ulangi langkah STEP 7, tapi pilih metric `PercentageDiskSpaceUsed`
2. Threshold: **Greater than** `85`
3. Alarm name: `Redshift-DiskSpace-High`
4. Gunakan SNS topic `redshift-alerts` yang sudah ada

---

## Ringkasan Metrics CloudWatch

| Metric | Deskripsi |
|---|---|
| `CPUUtilization` | Persentase CPU yang dipakai |
| `DatabaseConnections` | Jumlah koneksi aktif |
| `HealthStatus` | Status kesehatan cluster (1=sehat) |
| `PercentageDiskSpaceUsed` | Persentase disk yang terpakai |
| `ReadLatency` | Rata-rata waktu baca disk (detik) |
| `WriteLatency` | Rata-rata waktu tulis disk (detik) |
| `ReadThroughput` | Bytes dibaca per detik |
| `WriteThroughput` | Bytes ditulis per detik |
| `NetworkReceiveThroughput` | Data masuk ke cluster (bytes/detik) |
| `NetworkTransmitThroughput` | Data keluar dari cluster (bytes/detik) |
| `QueryDuration` | Durasi rata-rata query (mikrodetik) |
| `QueriesCompletedPerSecond` | Query selesai per detik |

---

## Akses Query Editor di Console (Tanpa Koneksi Lokal)

1. Buka **Redshift** → sidebar **Query editor v2**
2. Di panel kiri, expand cluster `redshift-cluster-demo`
3. Masukkan kredensial (username + password)
4. Pilih database `dev`
5. Tulis query dan klik **Run**

```sql
-- Lihat semua tabel
SELECT tablename FROM pg_tables WHERE schemaname = 'public';

-- Query data orders
SELECT * FROM orders ORDER BY created_at DESC LIMIT 10;

-- Ringkasan per produk
SELECT product, COUNT(*) AS total_orders, SUM(total_price) AS revenue
FROM orders
GROUP BY product
ORDER BY revenue DESC;
```

---

## Catatan Learner Lab

> Credentials Learner Lab expire ~4 jam. Jika koneksi Python gagal, update kredensial AWS di environment atau gunakan **Query Editor v2** di console yang tidak memerlukan credentials lokal.
