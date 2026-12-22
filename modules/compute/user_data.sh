#!/bin/bash
set -e

apt-get update -y
apt-get install -y docker.io
systemctl enable --now docker
usermod -aG docker ubuntu

mkdir -p /opt/sentinel
cat <<'EOF' > /opt/sentinel/default.conf
server {
    listen 8000;
    location /health {
        add_header Content-Type application/json;
        return 200 '{"status":"ok","service":"sentinel"}\n';
    }
    location / {
        add_header Content-Type text/plain;
        return 200 'Sentinel Dev App Ready\n';
    }
}
EOF

docker run -d --name sentinel-health --restart unless-stopped \
  -p 8000:8000 \
  -v /opt/sentinel/default.conf:/etc/nginx/conf.d/default.conf:ro \
  nginx:alpine
