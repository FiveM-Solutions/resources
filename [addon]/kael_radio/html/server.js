// Kael Radio Localhost Development Server
// Serves UI files on http://localhost:3000 outside FiveM with realistic mock data.

const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = process.env.PORT || 3000;
const HTML_DIR = __dirname;
const RESOURCE_DIR = path.resolve(__dirname, '..');

const MIME_TYPES = {
    '.html': 'text/html; charset=UTF-8',
    '.css': 'text/css; charset=UTF-8',
    '.js': 'application/javascript; charset=UTF-8',
    '.mjs': 'application/javascript; charset=UTF-8',
    '.json': 'application/json; charset=UTF-8',
    '.webp': 'image/webp',
    '.png': 'image/png',
    '.jpg': 'image/jpeg',
    '.svg': 'image/svg+xml',
    '.ico': 'image/x-icon',
    '.wav': 'audio/wav',
    '.mp3': 'audio/mpeg',
    '.ogg': 'audio/ogg',
    '.woff2': 'font/woff2',
    '.woff': 'font/woff',
    '.ttf': 'font/ttf',
};

const server = http.createServer((req, res) => {
    // Parse URL and sanitize path
    const parsedUrl = new URL(req.url, `http://${req.headers.host}`);
    let reqPath = decodeURIComponent(parsedUrl.pathname);

    if (reqPath === '/' || reqPath === '') {
        reqPath = '/index.html';
    }

    let filePath;
    // Allow accessing locales from parent directory (e.g. /locales/en.json)
    if (reqPath.startsWith('/locales/')) {
        filePath = path.join(RESOURCE_DIR, reqPath);
    } else {
        filePath = path.join(HTML_DIR, reqPath);
    }

    fs.stat(filePath, (err, stats) => {
        if (err || !stats.isFile()) {
            res.writeHead(404, { 'Content-Type': 'text/plain; charset=UTF-8' });
            res.end(`404 Not Found: ${reqPath}`);
            return;
        }

        const ext = path.extname(filePath).toLowerCase();
        const contentType = MIME_TYPES[ext] || 'application/octet-stream';

        res.writeHead(200, {
            'Content-Type': contentType,
            'Cache-Control': 'no-cache, no-store, must-revalidate',
            'Access-Control-Allow-Origin': '*',
        });

        fs.createReadStream(filePath).pipe(res);
    });
});

server.on('error', (err) => {
    if (err.code === 'EADDRINUSE') {
        const nextPort = Number(PORT) + 1;
        console.warn(`[Kael Radio] Port ${PORT} in use, trying http://localhost:${nextPort}/...`);
        server.listen(nextPort);
    } else {
        console.error('[Kael Radio Dev Server Error]', err);
    }
});

server.listen(PORT, () => {
    const activePort = server.address().port;
    console.log('\n======================================================');
    console.log('       KAEL RADIO - LOCALHOST DEV PREVIEW             ');
    console.log('======================================================');
    console.log(`\n  ➜  Local Preview URL: http://localhost:${activePort}/`);
    console.log(`  ➜  Realistic Mock Data: Active`);
    console.log(`  ➜  Interactive TX/RX Simulator: Ready\n`);
    console.log('======================================================\n');
});
