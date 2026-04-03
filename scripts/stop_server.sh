#!/bin/bash
# ============================================================
# stop_server.sh — BeforeInstall Hook
# Dijalankan CodeDeploy SEBELUM file baru di-copy ke server.
# Tugasnya: hentikan web server agar tidak ada konflik file.
# ============================================================

set -e  # exit langsung jika ada error

echo "========================================"
echo "[stop_server] Memulai proses stop server"
echo "========================================"

# Cek apakah nginx sedang berjalan
if systemctl is-active --quiet nginx; then
    echo "[stop_server] nginx sedang berjalan, menghentikan..."
    sudo systemctl stop nginx
    echo "[stop_server] nginx berhasil dihentikan"
else
    echo "[stop_server] nginx tidak berjalan, skip"
fi

# Tunggu sebentar agar koneksi aktif selesai (graceful)
sleep 2

echo "[stop_server] Selesai ✓"
