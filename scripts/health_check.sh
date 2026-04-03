#!/bin/bash
# ============================================================
# health_check.sh — ValidateService Hook
# Dijalankan CodeDeploy SETELAH server start untuk validasi.
# Jika script ini exit dengan kode non-0, deployment GAGAL
# dan CodeDeploy otomatis trigger rollback.
# ============================================================

set -e  # exit langsung jika ada error

echo "=========================================="
echo "[health_check] Memulai pengecekan layanan"
echo "=========================================="

URL="http://localhost"
MAX_RETRIES=5
RETRY_INTERVAL=3

# ── 1. Cek nginx berjalan ─────────────────────────────────
if ! systemctl is-active --quiet nginx; then
    echo "[health_check] ERROR: nginx tidak berjalan!" >&2
    exit 1
fi
echo "[health_check] ✓ nginx aktif"

# ── 2. Cek HTTP response ──────────────────────────────────
echo "[health_check] Mengecek HTTP response dari $URL ..."

for i in $(seq 1 $MAX_RETRIES); do
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" \
        --connect-timeout 5 \
        --max-time 10 \
        "$URL" || echo "000")

    if [ "$HTTP_CODE" = "200" ]; then
        echo "[health_check] ✓ HTTP $HTTP_CODE — server merespons normal"
        break
    fi

    echo "[health_check] HTTP $HTTP_CODE — retry $i/$MAX_RETRIES dalam ${RETRY_INTERVAL}s..."

    if [ "$i" = "$MAX_RETRIES" ]; then
        echo "[health_check] ERROR: Server tidak merespons setelah $MAX_RETRIES percobaan!" >&2
        exit 1
    fi

    sleep $RETRY_INTERVAL
done

# ── 3. Cek halaman utama ada kontennya ────────────────────
BODY=$(curl -s --connect-timeout 5 --max-time 10 "$URL")
if echo "$BODY" | grep -q "<html"; then
    echo "[health_check] ✓ Konten HTML ditemukan"
else
    echo "[health_check] ERROR: Response tidak mengandung HTML!" >&2
    exit 1
fi

# ── 4. Cek halaman checkout tersedia ─────────────────────
HTTP_CHECKOUT=$(curl -s -o /dev/null -w "%{http_code}" \
    --connect-timeout 5 \
    "$URL/checkout.html" || echo "000")

if [ "$HTTP_CHECKOUT" = "200" ]; then
    echo "[health_check] ✓ /checkout.html tersedia (HTTP $HTTP_CHECKOUT)"
else
    echo "[health_check] PERINGATAN: /checkout.html HTTP $HTTP_CHECKOUT"
    # Tidak exit 1 di sini — hanya warning, bukan blocker
fi

echo ""
echo "[health_check] ✓ Semua pengecekan lulus — deployment valid"
echo "=========================================="
exit 0
