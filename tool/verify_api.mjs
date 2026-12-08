// 공유누리 인증키 수령 후 실제 응답 검증 (DATA_REPORT §11).
// 사용: node tool/verify_api.mjs            (환경변수 ESHARE_API_KEY 사용)
//       ESHARE_API_KEY=xxxx node tool/verify_api.mjs --full   (전체 목록 집계까지)
// 키는 출력·파일에 남기지 않는다. 원문 샘플은 docs/api_samples/ 에 저장한다.
import { mkdirSync, writeFileSync } from "node:fs";

const KEY = process.env.ESHARE_API_KEY ?? "";
const FULL = process.argv.includes("--full");
if (!/^[A-Za-z0-9_\-=+/.]{8,}$/.test(KEY)) {
  console.error("ESHARE_API_KEY 환경변수에 공유누리 인증키를 넣어 주세요.");
  process.exit(1);
}
const BASE = "https://www.eshare.go.kr/eshare-openapi";
const OUT = new URL("../docs/api_samples/", import.meta.url);
mkdirSync(OUT, { recursive: true });

async function call(path, body, label) {
  const res = await fetch(`${BASE}/${path}/${encodeURIComponent(KEY)}`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Accept: "application/json" },
    body: JSON.stringify(body),
  });
  const text = await res.text();
  let json = null;
  try { json = JSON.parse(text); } catch { /* not json */ }
  console.log(`\n[${label}] HTTP ${res.status}, ${text.length} bytes, JSON=${json !== null}`);
  return { status: res.status, json, text };
}
const save = (name, v) => writeFileSync(new URL(name, OUT), JSON.stringify(v, null, 2));
const rowsOf = (j) => (Array.isArray(j?.data) ? j.data : Array.isArray(j?.data?.list) ? j.data.list : []);
const isLat = (n) => n >= 33 && n <= 39, isLng = (n) => n >= 124 && n <= 132;

// 1) 목록 1페이지
const l = await call("rsrc/list/020000", { pageNo: 1, numOfRows: 5 }, "list p1 x5");
if (!l.json) { console.log(l.text.slice(0, 500)); process.exit(1); }
save("list_p1.json", l.json);
console.log("최상위 키:", Object.keys(l.json));
const lr = rowsOf(l.json);
console.log("행 수:", lr.length, "| 첫 행 키:", lr[0] ? Object.keys(lr[0]) : "-");
for (const r of lr) {
  const a = Number(r.lot), b = Number(r.latl ?? r.lat);
  console.log(` ${r.rsrcNo} ${r.rsrcNm} | lot=${r.lot} latl=${r.latl} →`,
    isLat(a) && isLng(b) ? "lot=위도" : isLat(b) && isLng(a) ? "lot=경도" : "좌표 판별 불가");
}

// 2) 상세 5건
const ids = lr.map((r) => r.rsrcNo).filter(Boolean);
const d = await call("rsrc/detail", { rsrcNoList: ids }, `detail x${ids.length}`);
save("detail_x5.json", d.json ?? d.text);
for (const r of rowsOf(d.json)) {
  console.log(`\n ■ ${r.rsrcNo} ${r.rsrcNm}`);
  for (const k of ["rsrcClsCd", "rsrcClsNm", "rsrcInstNm", "freeYn", "usePsblYn", "amt1", "amt2", "lot", "lat", "sggCd",
    "instUrlAddr", "dtlUrlAddr", "bnrImgFileUrlAddr", "rsvtNdlsYn", "updYmd", "delYn"]) console.log(`   ${k}: ${JSON.stringify(r[k])}`);
  console.log("   gdsAtrbCn:", String(r.gdsAtrbCn ?? "").slice(0, 300));
  console.log("   rsrcIntr:", String(r.rsrcIntr ?? "").replace(/\s+/g, " ").slice(0, 200));
  console.log(`   포털 대조: https://www.eshare.go.kr/UserPortal/Upv/UprResrcGds/index.do?rsrc_no=${r.rsrcNo}`);
}

// 3) 증분 조회 동작 여부
const today = new Date(Date.now() + 9 * 3600e3).toISOString().slice(0, 10).replace(/-/g, "");
const weekAgo = new Date(Date.now() + 9 * 3600e3 - 7 * 86400e3).toISOString().slice(0, 10).replace(/-/g, "");
const inc = await call("rsrc/list/020000", { pageNo: 1, numOfRows: 1000, updBgngYmd: weekAgo, updEndYmd: today }, "list 최근 7일 수정분");
console.log("최근 7일 수정분 행 수:", rowsOf(inc.json).length, "(1000이면 그 이상)");

// 4) 전체 집계
if (FULL) {
  const all = [];
  for (let p = 1; p <= 40; p++) {
    const r = await call("rsrc/list/020000", { pageNo: p, numOfRows: 1000 }, `list p${p}`);
    const rows = rowsOf(r.json);
    all.push(...rows);
    if (rows.length < 1000) break;
  }
  const uniq = new Set(all.map((r) => r.rsrcNo));
  const pct = (n) => `${n} (${((n / all.length) * 100).toFixed(1)}%)`;
  const coords = all.filter((r) => { const a = +r.lot, b = +(r.latl ?? r.lat); return (isLat(a) && isLng(b)) || (isLat(b) && isLng(a)); }).length;
  console.log("\n=== 전체 목록 집계 ===");
  console.log("행:", all.length, "| 고유 rsrcNo:", uniq.size);
  console.log("좌표 보유:", pct(coords));
  console.log("이미지 URL:", pct(all.filter((r) => r.imgFileUrlAddr).length));
  console.log("기관 예약 URL:", pct(all.filter((r) => r.instUrlAddr).length));
  console.log("주소:", pct(all.filter((r) => r.addr).length));
  save("list_all_summary.json", { rows: all.length, unique: uniq.size, coords });
}
console.log("\n원문 저장:", OUT.pathname);
