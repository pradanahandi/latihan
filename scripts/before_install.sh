#!/bin/bash
set -e

# Pastikan nginx terinstall (Green instance baru mungkin belum selesai user data)
if ! command -v nginx &>/dev/null; then
  apt-get update -y
  apt-get install -y nginx
fi

# Bersihkan direktori deploy sebelumnya
rm -rf /var/www/html/*
mkdir -p /var/www/html
