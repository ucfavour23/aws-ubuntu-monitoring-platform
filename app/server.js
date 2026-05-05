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
