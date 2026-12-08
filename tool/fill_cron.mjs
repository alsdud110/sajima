// 0003_cron.sql 의 자리표시자를 채운 사본을 build/ 에 만든다 (build/ 와 .env.sajima 는 커밋되지 않는다).
// 값은 .env.sajima 에서 읽는다. 없으면 SAJIMA_COLLECT_SECRET 을 새로 만들어 저장한다.
// 실행: node tool/fill_cron.mjs  → build/sajima/0003_cron.local.sql
// 비밀값은 화면에 출력하지 않는다.
import fs from 'node:fs';
import crypto from 'node:crypto';
import { fileURLToPath } from 'node:url';

// 어느 폴더에서 실행해도 프로젝트 루트 기준으로 동작한다.
process.chdir(fileURLToPath(new URL('..', import.meta.url)));

const ENV = '.env.sajima';
const PROJECT_REF_RE = /^[a-z0-9]{20}$/;

function readEnv() {
  if (!fs.existsSync(ENV)) return {};
  const out = {};
  for (const line of fs.readFileSync(ENV, 'utf8').split(/\r?\n/)) {
    const m = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/);
    if (m) out[m[1]] = m[2];
  }
  return out;
}

const env = readEnv();
if (!env.SAJIMA_COLLECT_SECRET) {
  env.SAJIMA_COLLECT_SECRET = crypto.randomBytes(24).toString('hex');
  console.log('새 SAJIMA_COLLECT_SECRET 을 만들었습니다.');
}
if (!env.SAJIMA_PROJECT_REF) {
  try {
    const url = JSON.parse(fs.readFileSync('config/app.json', 'utf8')).SUPABASE_URL ?? '';
    env.SAJIMA_PROJECT_REF = new URL(url).hostname.split('.')[0];
  } catch {
    // config/app.json 이 없으면 아래에서 안내한다
  }
}
if (!PROJECT_REF_RE.test(env.SAJIMA_PROJECT_REF ?? '')) {
  console.error(`SAJIMA_PROJECT_REF 를 알 수 없습니다. ${ENV} 에 SAJIMA_PROJECT_REF=<ref> 를 적어 주세요.`);
  process.exit(1);
}
if (!/^[0-9a-f]{32,}$/i.test(env.SAJIMA_COLLECT_SECRET)) {
  console.error('SAJIMA_COLLECT_SECRET 은 16진수 32자 이상이어야 합니다.');
  process.exit(1);
}

const lines = [
  '# 사지마 로컬 비밀값 (커밋 금지). Supabase Edge Function Secrets 에 같은 값을 넣는다.',
  `SAJIMA_PROJECT_REF=${env.SAJIMA_PROJECT_REF}`,
  `SAJIMA_COLLECT_SECRET=${env.SAJIMA_COLLECT_SECRET}`,
];
fs.writeFileSync(ENV, lines.join('\n') + '\n');
console.log(`${ENV} 에 저장했습니다.`);

// Vault 에 넣는 두 리터럴만 바꾼다. 함수 본문의 "자리표시자 남아 있으면 호출 안 함" 검사는 그대로 둬야 한다.
const URL_LITERAL = "'https://<PROJECT_REF>.supabase.co/functions/v1/sajima-collect'";
const SECRET_LITERAL = "'<SAJIMA_COLLECT_SECRET>'";
const template = fs.readFileSync('supabase/migrations/0003_cron.sql', 'utf8');
for (const lit of [URL_LITERAL, SECRET_LITERAL]) {
  if (template.split(lit).length !== 2) {
    console.error(`0003_cron.sql 에서 ${lit} 를 정확히 한 번 찾지 못했습니다.`);
    process.exit(1);
  }
}
const sql = template
  .replace(URL_LITERAL, `'https://${env.SAJIMA_PROJECT_REF}.supabase.co/functions/v1/sajima-collect'`)
  .replace(SECRET_LITERAL, `'${env.SAJIMA_COLLECT_SECRET}'`);
fs.mkdirSync('build/sajima', { recursive: true });
fs.writeFileSync('build/sajima/0003_cron.local.sql', sql);
console.log('build/sajima/0003_cron.local.sql 을 만들었습니다. (비밀값 포함 — 공유·커밋 금지)');
