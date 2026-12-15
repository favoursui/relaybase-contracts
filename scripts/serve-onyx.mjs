import { readFileSync } from 'node:fs';
import { createServer } from 'node:http';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

const address = process.argv[2];
if (!/^g1[023456789acdefghjklmnpqrstuvwxyz]{38}$/.test(address)) {
  throw new Error('Usage: node scripts/serve-onyx.mjs <prepared g1 address>');
}

const root = fileURLToPath(new URL('../', import.meta.url));
const packages = ['registry', 'demo'].map(name => {
  const path = `gno.land/r/${address}/${name}`;
  const directory = join(root, '.deploy', address, name);
  const files = ['gnomod.toml', name + '.gno'].sort().map(filename => {
    const body = readFileSync(join(directory, filename), 'utf8');
    const source = readFileSync(join(root, name, filename), 'utf8');
    const expected = filename === 'gnomod.toml'
      ? source.replace('gno.land/r/relaybase/' + name, path)
      : source;
    if (body !== expected) throw new Error('Prepared file differs from source: ' + filename);
    return { name: filename, body };
  });
  return { name, path, files };
});

const page = readFileSync(new URL('./onyx.html', import.meta.url));
const payload = JSON.stringify({ address, packages });
createServer((request, response) => {
  if (request.headers.host !== '127.0.0.1:4317' || request.method !== 'GET') {
    response.writeHead(403).end();
    return;
  }
  response.setHeader('Cache-Control', 'no-store');
  response.setHeader('X-Frame-Options', 'DENY');
  response.setHeader('X-Content-Type-Options', 'nosniff');
  if (request.url === '/') {
    response.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' }).end(page);
  } else if (request.url === '/packages') {
    response.writeHead(200, { 'Content-Type': 'application/json' }).end(payload);
  } else {
    response.writeHead(404).end();
  }
}).listen(4317, '127.0.0.1', () => console.log('Review Onyx packages at http://127.0.0.1:4317/'));
