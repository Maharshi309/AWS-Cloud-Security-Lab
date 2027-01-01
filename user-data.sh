#!/bin/bash
set -euo pipefail
dnf install -y httpd
printf 'Cloud Security Lab OK\n' > /var/www/html/index.html
systemctl enable --now httpd
