#!/bin/bash
set -e

# Tunggu nginx benar-benar ready
sleep 3

systemctl is-active --quiet nginx || { echo "❌ nginx tidak running"; exit 1; }
curl -sf --max-time 10 http://localhost/ > /dev/null || { echo "❌ HTTP check gagal"; exit 1; }

echo "✅ Service validated"
