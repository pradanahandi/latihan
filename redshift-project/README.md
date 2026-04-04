# AWS Redshift — Proyek Standalone

Implementasi sederhana koneksi dan operasi dasar AWS Redshift menggunakan Python.
Proyek ini **terpisah** dari CI/CD pipeline dan openclaude.

## Struktur

```
redshift-project/
├── .env.example     # Template konfigurasi koneksi
├── requirements.txt # Dependensi Python
├── connection.py    # Modul koneksi ke Redshift
├── setup_table.py   # Buat tabel 'orders'
├── insert_data.py   # Insert data contoh
└── query_data.py    # Query dan tampilkan data
```

## Setup

```bash
# 1. Install dependensi
pip install -r requirements.txt

# 2. Buat file .env dari template
cp .env.example .env

# 3. Isi kredensial Redshift di .env
```

Isi `.env`:
```
REDSHIFT_HOST=your-cluster.xxxxxxxxxxxx.us-east-1.redshift.amazonaws.com
REDSHIFT_PORT=5439
REDSHIFT_DB=dev
REDSHIFT_USER=awsuser
REDSHIFT_PASSWORD=your_password
```

## Cara Pakai

```bash
# Test koneksi
python connection.py

# Buat tabel
python setup_table.py

# Insert data contoh
python insert_data.py

# Query data
python query_data.py
```

## Catatan

- Pastikan cluster Redshift sudah running dan publicly accessible (atau pakai VPC yang sama)
- Port default Redshift: `5439`
- Jangan commit file `.env` ke Git
