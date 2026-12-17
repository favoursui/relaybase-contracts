import { readFileSync } from 'node:fs';
import { createServer } from 'node:http';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

const networks = new Map([
  ['onyx-1', { name: 'Onyx', port: 4317, gpas: 'https://gpas.onyx.testnets.gno.land' }],
  ['gnoland-1', { name: 'Mainnet', port: 4318, gpas: 'https://gpas.gno.land' }],
]);

function readPackages(address) {
  if (!/^g1[023456789acdefghjklmnpqrstuvwxyz]{38}$/.test(address)) {
    throw new Error('Provide the prepared public g1 wallet address.');
  }
  const root = fileURLToPath(new URL('../', import.meta.url));
  return ['registry', 'demo'].map(name => {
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
}

export function serveDeployment(chainId, address) {
  const network = networks.get(chainId);
  if (!network) throw new Error('Unknown Gno network');
  const { name, port, gpas } = network;
  const host = '127.0.0.1:' + port;
  const packages = readPackages(address);
  const page = readFileSync(new URL('./deploy.html', import.meta.url), 'utf8')
    .replaceAll('{{network}}', name)
    .replaceAll('{{chainId}}', chainId)
    .replaceAll('{{funds}}', chainId === 'gnoland-1' ? 'real GNOT' : 'test GNOT');
  const payload = JSON.stringify({ address, packages, chainId, gpas });
  return createServer((request, response) => {
    if (request.headers.host !== host || request.method !== 'GET') {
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
  }).listen(port, '127.0.0.1', () => console.log('Review ' + name + ' packages at http://' + host + '/'));
}
