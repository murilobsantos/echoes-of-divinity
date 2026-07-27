// Gateway local do Retro Diffusion. A chave e a geração permanecem no servidor;
// o navegador só recebe o caminho de um artefato já produzido.
import { createServer } from 'http';
import { spawn } from 'child_process';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const root = path.dirname(fileURLToPath(import.meta.url));
const jobsPath = path.join(root, 'tools', 'retro_jobs.json');
const pythonScript = path.join(root, 'tools', 'retro_diffusion.py');
const endpoint = 'https://api.retrodiffusion.ai/v1/inferences';

// Nenhuma rota aceita prompt ou caminho arbitrário: o catálogo é a fronteira
// de segurança, consistência estética e controle de custo.
const ROUTES = Object.freeze({
  '/gerar-ui': { health: 'ui-health-bar', inventory: 'ui-inventory-slot', abilities: 'ui-ability-icons' },
  '/gerar-dialogo': { default: 'ui-dialogue-box' },
  '/gerar-inimigo': { sentinel: 'sentinel-animation-sheet', gargoyle: 'gargoyle-animation-sheet' },
  '/gerar-vfx': { slash: 'vfx-cyan-slash', impact: 'vfx-neon-impact' },
  '/gerar-prop': { altar: 'prop-echo-altar', chest: 'prop-obsidian-chest', statue: 'prop-broken-statue' },
});

function loadLocalEnv() {
  const envFile = path.join(root, '.env');
  if (!fs.existsSync(envFile)) return;
  for (const rawLine of fs.readFileSync(envFile, 'utf8').split(/\r?\n/)) {
    const line = rawLine.trim();
    if (!line || line.startsWith('#') || !line.includes('=')) continue;
    const [name, ...value] = line.split('=');
    if (name.trim() === 'RD_API_KEY' && !process.env.RD_API_KEY) process.env.RD_API_KEY = value.join('=').trim().replace(/^['"]|['"]$/g, '');
  }
}

export function getRetroJobs() {
  return JSON.parse(fs.readFileSync(jobsPath, 'utf8')).jobs;
}

function toRetroPayload(job, checkCost) {
  const payload = { prompt: job.prompt, prompt_style: job.prompt_style, width: job.width, height: job.height, num_images: 1, check_cost: checkCost };
  for (const field of ['return_spritesheet', 'remove_bg', 'seed', 'tile_x', 'tile_y', 'model']) if (field in job) payload[field] = job[field];
  if (job.remove_background) payload.remove_bg = true;
  if (job.input_image) {
    const source = path.resolve(root, job.input_image);
    if (!source.startsWith(root) || !fs.existsSync(source)) throw new Error('Imagem de referência do job não existe dentro do projeto.');
    payload.input_image = `data:image/png;base64,${fs.readFileSync(source).toString('base64')}`;
    payload.denoising_strength = job.denoising_strength ?? 0.65;
  }
  return payload;
}

export async function requestRetroAsset(jobName, { checkCost = true } = {}) {
  loadLocalEnv();
  const key = process.env.RD_API_KEY;
  if (!key) throw new Error('RD_API_KEY não está definida no ambiente local.');
  const job = getRetroJobs()[jobName];
  if (!job) throw new Error(`Job Retro Diffusion inexistente: ${jobName}`);
  const payload = toRetroPayload(job, checkCost);
  const response = await fetch(endpoint, { method: 'POST', headers: { 'Content-Type': 'application/json', 'X-RD-Token': key }, body: JSON.stringify(payload) });
  const data = await response.json();
  if (!response.ok) throw new Error(data?.detail?.message || `Retro Diffusion HTTP ${response.status}`);
  return data;
}

function readBody(request) {
  return new Promise((resolve, reject) => {
    let body = '';
    request.on('data', (chunk) => { body += chunk; if (body.length > 8_192) reject(new Error('Corpo da requisição excede 8 KB.')); });
    request.on('end', () => {
      if (!body) return resolve({});
      try { resolve(JSON.parse(body)); } catch { reject(new Error('JSON inválido.')); }
    });
  });
}

function runRetroJob(job) {
  return new Promise((resolve, reject) => {
    // O CLI já carrega .env, exige --yes e grava apenas em artifacts/ ignorado.
    const child = spawn('python', [pythonScript, 'generate', '--job', job, '--yes'], { cwd: root, windowsHide: true });
    let stdout = ''; let stderr = '';
    child.stdout.on('data', (data) => { stdout += data; });
    child.stderr.on('data', (data) => { stderr += data; });
    child.on('error', (error) => reject(error));
    child.on('close', (code) => {
      if (code !== 0) return reject(new Error(stderr || `Retro Diffusion finalizou com código ${code}.`));
      const paths = [...stdout.matchAll(/Gerado:\s*(.+\.png)/g)].map((match) => match[1].trim().replaceAll('\\', '/'));
      resolve({ job, artifacts: paths, output: stdout.trim() });
    });
  });
}

function respond(response, status, payload) {
  response.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store', 'Access-Control-Allow-Origin': 'http://127.0.0.1:5173' });
  response.end(JSON.stringify(payload));
}

export function startRetroServer({ port = 8787, host = '127.0.0.1' } = {}) {
  const server = createServer(async (request, response) => {
    const url = new URL(request.url || '/', `http://${host}:${port}`);
    if (request.method === 'OPTIONS') {
      response.writeHead(204, { 'Access-Control-Allow-Origin': 'http://127.0.0.1:5173', 'Access-Control-Allow-Methods': 'GET, POST, OPTIONS', 'Access-Control-Allow-Headers': 'Content-Type' });
      return response.end();
    }
    if (request.method === 'GET' && url.pathname === '/health') return respond(response, 200, { ok: true, service: 'echoes-retro-gateway' });
    if (request.method === 'GET' && url.pathname === '/catalogo-assets') return respond(response, 200, { routes: ROUTES });
    if (request.method !== 'POST' || !ROUTES[url.pathname]) return respond(response, 404, { error: 'Rota não encontrada.' });
    try {
      const body = await readBody(request);
      const kind = String(body.kind || '').toLowerCase();
      const job = ROUTES[url.pathname][kind];
      if (!job) return respond(response, 400, { error: 'Tipo de asset inválido para esta rota.', available: Object.keys(ROUTES[url.pathname]) });
      const result = await runRetroJob(job);
      return respond(response, 201, result);
    } catch (error) {
      return respond(response, 502, { error: error.message });
    }
  });
  server.listen(port, host, () => console.log(`Gateway Retro Diffusion: http://${host}:${port}`));
  return server;
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) startRetroServer();
