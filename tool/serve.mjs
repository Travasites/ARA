// Serves the two web builds. Run:  node tool/serve.mjs     Stop: Ctrl+C
//   build/web_iphone17  → port 8088, this computer only: the app inside an iPhone 17 Pro Max frame
//   build/web_phone     → port 8090, for a real phone on the same Wi-Fi or hotspot
// To rebuild them:
//   flutter build web --profile --no-web-resources-cdn --no-wasm-dry-run -o build/web_iphone17
//   flutter build web --release --no-web-resources-cdn --no-wasm-dry-run -o build/web_phone
import { createServer } from 'node:http';
import { readFile, stat } from 'node:fs/promises';
import { networkInterfaces } from 'node:os';
import { extname, join, normalize, sep } from 'node:path';
import { fileURLToPath } from 'node:url';
import { promisify } from 'node:util';
import { gzip } from 'node:zlib';

const compress = promisify(gzip);
const build = fileURLToPath(new URL('../build/', import.meta.url));
const types = {
  '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json',
  '.wasm': 'application/wasm', '.png': 'image/png', '.ttf': 'font/ttf', '.otf': 'font/otf', '.txt': 'text/plain; charset=utf-8',
};
const zipped = new Map(); // file → { tag, body }: each file is compressed once, until it changes

function serve(folder, host, port) {
  const root = join(build, folder);
  createServer(async (req, res) => {
    try {
      let path = decodeURIComponent(new URL(req.url, 'http://x').pathname);
      if (path.endsWith('/')) path += 'index.html';
      const file = normalize(join(root, path));
      if (!file.startsWith(root + sep)) throw new Error('outside the build folder');
      const info = await stat(file);
      const tag = `"${info.size.toString(36)}-${Math.round(info.mtimeMs).toString(36)}"`;
      // The browser keeps its copy and asks each time whether it is still current.
      const headers = { 'content-type': types[extname(file)] ?? 'application/octet-stream', 'cache-control': 'no-cache', etag: tag, vary: 'accept-encoding' };
      if (req.headers['if-none-match'] === tag) return res.writeHead(304, headers).end();
      let body;
      if (/gzip/.test(req.headers['accept-encoding'] ?? '') && extname(file) !== '.png') {
        if (zipped.get(file)?.tag !== tag) zipped.set(file, { tag, body: await compress(await readFile(file), { level: 6 }) });
        body = zipped.get(file).body;
        headers['content-encoding'] = 'gzip';
      } else {
        body = await readFile(file);
      }
      res.writeHead(200, headers).end(body);
    } catch {
      res.writeHead(404, { 'content-type': 'text/plain' }).end('Not found');
    }
  }).listen(port, host);
}

serve('web_iphone17', '127.0.0.1', 8088);
serve('web_phone', '0.0.0.0', 8090);

const lan = Object.values(networkInterfaces()).flat().filter((n) => n.family === 'IPv4' && !n.internal).map((n) => n.address);
console.log('On this computer (iPhone 17 Pro Max frame):  http://localhost:8088');
for (const ip of lan) console.log(`On your phone (same Wi-Fi or hotspot):       http://${ip}:8090`);
