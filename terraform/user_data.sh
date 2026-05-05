#!/bin/bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y ca-certificates curl gnupg

install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg
echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x nodistro main" > /etc/apt/sources.list.d/nodesource.list

apt-get update -y
apt-get install -y nodejs

mkdir -p /opt/ubuntu-monitoring-platform

cat >/opt/ubuntu-monitoring-platform/server.js <<'APP'
const http = require("http");
const os = require("os");

const PORT = process.env.PORT || 3000;

function sendJson(res, statusCode, payload) {
  res.writeHead(statusCode, { "Content-Type": "application/json" });
  res.end(JSON.stringify(payload));
}

const server = http.createServer((req, res) => {
  if (req.url === "/health") {
    return sendJson(res, 200, {
      status: "healthy",
      service: "ubuntu-monitoring-platform",
      hostname: os.hostname(),
      timestamp: new Date().toISOString(),
    });
  }

  if (req.url === "/") {
    return sendJson(res, 200, {
      message: "Ubuntu Monitoring Platform is running",
      service: "ubuntu-monitoring-platform",
      hostname: os.hostname(),
    });
  }

  return sendJson(res, 404, {
    error: "not_found",
    message: "Route not found",
  });
});

server.listen(PORT, () => {
  console.log(`Ubuntu Monitoring Platform listening on port ${PORT}`);
});
APP

cat >/etc/systemd/system/ubuntu-monitoring-platform.service <<'SERVICE'
[Unit]
Description=Ubuntu Monitoring Platform Node.js Service
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
Environment=PORT=3000
WorkingDirectory=/opt/ubuntu-monitoring-platform
ExecStart=/usr/bin/node /opt/ubuntu-monitoring-platform/server.js
Restart=always
RestartSec=5
User=ubuntu
Group=ubuntu

[Install]
WantedBy=multi-user.target
SERVICE

chown -R ubuntu:ubuntu /opt/ubuntu-monitoring-platform
systemctl daemon-reload
systemctl enable ubuntu-monitoring-platform
systemctl start ubuntu-monitoring-platform
