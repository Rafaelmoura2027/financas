// Gera www/config.js a partir das variáveis de ambiente (usado pelo GitHub Actions).
// Se a variável não existir, mantém o valor que já está em www/config.js.
import fs from 'node:fs';
const file = 'www/config.js';
const cur = {};
try {
  const src = fs.readFileSync(file, 'utf8');
  for (const k of ['supabaseUrl', 'supabaseKey', 'siteUrl', 'apkUrl']) {
    const m = src.match(new RegExp(k + '\\s*:\\s*"([^"]*)"'));
    if (m) cur[k] = m[1];
  }
} catch {}
const e = process.env;
const cfg = {
  supabaseUrl: e.SUPABASE_URL || cur.supabaseUrl || '',
  supabaseKey: e.SUPABASE_ANON_KEY || cur.supabaseKey || '',
  siteUrl: e.SITE_URL || cur.siteUrl || '',
  apkUrl: e.APK_URL || cur.apkUrl || '',
  version: e.APP_VERSION || 'dev'
};
fs.writeFileSync(file, 'window.FIN_CONFIG = ' + JSON.stringify(cfg, null, 2) + ';\n');
console.log('config.js gerado, versão', cfg.version, cfg.supabaseUrl ? '(com Supabase)' : '(SEM Supabase)');
