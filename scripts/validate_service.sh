#!/bin/bash
# Cek nginx berjalan dan HTTP 200
systemctl is-active --quiet nginx || exit 1
curl -sf http://localhost/ > /dev/null || exit 1
echo "✅ Service validated"
