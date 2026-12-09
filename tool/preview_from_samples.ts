// 공유누리 응답 JSON(미리보기에서 복사한 것) → 앱 미리보기 데이터.
// 사용: docs/api_samples/ 에 목록·상세 응답을 *.json 으로 저장한 뒤
//       node --experimental-strip-types tool/preview_from_samples.ts
//       flutter run --dart-define=PREVIEW=true
// 수집기와 같은 정규화(rowFromList / rowFromDetail)를 거치므로 실제 수집 후와 같은 값이 화면에 나온다.
import { mkdirSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { rowFromDetail, rowFromList } from "../supabase/functions/sajima-collect/normalize.ts";
import type { ItemRow, Raw } from "../supabase/functions/sajima-collect/normalize.ts";

const IN = new URL("../docs/api_samples/", import.meta.url);
const OUT = new URL("../assets/preview/items.json", import.meta.url);

// 응답 껍데기가 여러 모양이라 행 배열을 찾아 들어간다: [..] / {data:[..]} / {data:{list:[..]}} / {list:[..]}
function rowsOf(j: unknown): Raw[] {
  if (Array.isArray(j)) return j as Raw[];
  if (j && typeof j === "object") {
    const o = j as Record<string, unknown>;
    for (const k of ["data", "list", "items", "srchList", "body", "response"]) {
      const r = rowsOf(o[k]);
      if (r.length) return r;
    }
    if ("rsrcNo" in o) return [o as Raw]; // 상세 한 건만 붙여 넣은 경우
  }
  return [];
}

// 공유누리 웹 지도(selectUpcMap.do) 응답 행 → Open API 상세 응답 필드 이름으로 바꾼다.
// 인증키 승인 전 미리보기용. 기관명·설명은 이 응답에 없어 비워 둔다.
function fromWebMap(r: Raw): Raw {
  return {
    rsrcNo: r.rsrcNo, rsrcNm: r.rsrcNm, rsrcClsCd: r.rsrcClsCd, rsrcClsNm: r.rsrcClsNm,
    freeYn: r.freeYnNm, amt1: r.basFee, addr: r.addr, daddr: r.dtlAddr, lat: r.laVal, lot: r.loVal,
    // 사이트 상세 팝업이 쓰는 이미지 주소 (로그인 없이 열림, size=m 이 목록 카드에 맞는 크기)
    imgFileUrlAddr: r.dtlImageFileNo ? `/UserPortal/Upv/${r.dtlImageFileNo}/fileDetail.do?file_sn=1&size=m` : null,
  };
}

// 상세 응답에만 있는 필드가 하나라도 있으면 상세로 본다.
const isDetail = (r: Raw) => ["rsrcClsCd", "freeYn", "rsrcIntr", "rsrcInstNm"].some((k) => k in r);

const byId = new Map<string, { row: ItemRow; detail: boolean }>();
let files = 0;
for (const f of readdirSync(IN).filter((f) => f.endsWith(".json")).sort()) {
  files++;
  const rows = rowsOf(JSON.parse(readFileSync(new URL(f, IN), "utf8")));
  let used = 0;
  for (const r of rows) {
    const web = "laVal" in r;
    const detail = web || isDetail(r);
    const row = web ? rowFromDetail(fromWebMap(r)) : detail ? rowFromDetail(r) : rowFromList(r);
    if (!row) continue;
    if (web && !row.phone && typeof r.chrgrTel === "string" && r.chrgrTel) row.phone = r.chrgrTel;
    used++;
    const prev = byId.get(row.source_resource_id);
    if (!prev || detail || !prev.detail) byId.set(row.source_resource_id, { row, detail });
  }
  console.log(`${f}: 행 ${rows.length}개 중 ${used}개 사용`);
}

const now = new Date().toISOString();
const items = [...byId.values()]
  .filter(({ row }) => row.is_active)
  .map(({ row }) => ({ ...row, id: `preview-${row.source_resource_id}`, synced_at: now }));
mkdirSync(new URL(".", OUT), { recursive: true });
writeFileSync(OUT, JSON.stringify(items, null, 1));

const withCoords = items.filter((i) => i.latitude !== null).length;
const details = [...byId.values()].filter((v) => v.detail).length;
console.log(`\n파일 ${files}개 → 물품 ${items.length}개 (상세 ${details}, 좌표 있음 ${withCoords}) → assets/preview/items.json`);
if (items.length && withCoords === 0) console.log("좌표가 하나도 없어요. 지도에는 아무것도 안 나와요.");
