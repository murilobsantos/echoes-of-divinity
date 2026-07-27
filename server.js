// Integração server-side do Retro Diffusion. Não importe isto no navegador.
// A chave é lida apenas de RD_API_KEY quando uma geração/custo é solicitado.
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const root = path.dirname(fileURLToPath(import.meta.url));
const jobsPath = path.join(root, 'tools', 'retro_jobs.json');
const endpoint = 'https://api.retrodiffusion.ai/v1/inferences';

export function getRetroJobs() {
  return JSON.parse(fs.readFileSync(jobsPath, 'utf8')).jobs;
}

export async function requestRetroAsset(jobName, { checkCost = true } = {}) {
  const key = process.env.RD_API_KEY;
  if (!key) throw new Error('RD_API_KEY não está definida no ambiente local.');
  const job = getRetroJobs()[jobName];
  if (!job) throw new Error(`Job Retro Diffusion inexistente: ${jobName}`);
  const payload = { ...job, num_images: 1, check_cost: checkCost };
  const response = await fetch(endpoint, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'X-RD-Token': key },
    body: JSON.stringify(payload)
  });
  const data = await response.json();
  if (!response.ok) throw new Error(data?.detail?.message || `Retro Diffusion HTTP ${response.status}`);
  return data;
}
