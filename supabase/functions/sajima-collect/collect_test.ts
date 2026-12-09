// 실행: node --experimental-strip-types --test supabase/functions/sajima-collect/collect_test.ts
// 아래 입력은 공식 가이드 v2.2 의 필드명만 따른 "시험용 가짜 값"이다. 실제 응답이 아니다.
import { test } from "node:test";
import assert from "node:assert/strict";
import { categorize } from "./categorize.ts";
import {
  displayName,
  findPhone,
  hasDepositHint,
  normalizedName,
  parseRegion,
  pickCoords,
  plainText,
  rowFromDetail,
  rowFromList,
  safeUrl,
  ymd,
} from "./normalize.ts";
import { chunk, planList, pool } from "./plan.ts";
import { EshareClient, EshareError } from "./eshare.ts";

test("displayName: 자산번호 괄호 제거, 의미 있는 괄호는 유지", () => {
  assert.equal(displayName("캠핑용 랜턴스탠드(20230574)"), "캠핑용 랜턴스탠드");
  assert.equal(displayName("캠핑용 테이블(코베아)(0482)"), "캠핑용 테이블(코베아)");
  assert.equal(displayName("캠핑용LED(대)랜턴(20230635)"), "캠핑용LED(대)랜턴");
  assert.equal(displayName("3D 프린터 4호기 (성북창작소)"), "3D 프린터 4호기 (성북창작소)");
  assert.equal(displayName("충전드릴 세트 #3"), "충전드릴 세트");
  assert.equal(displayName("(12345)"), "(12345)"); // 전부 지워지면 원래 이름
  assert.equal(normalizedName("캠핑용 테이블(코베아)"), "캠핑용테이블");
});

test("pickCoords: 필드명과 무관하게 값 범위로 위도/경도 판별", () => {
  assert.deepEqual(pickCoords(37.5, 127.0), { lat: 37.5, lng: 127.0 });
  assert.deepEqual(pickCoords("127.0", "37.5"), { lat: 37.5, lng: 127.0 });
  assert.equal(pickCoords(0, 0), null);
  assert.equal(pickCoords(null, 37.5), null);
  assert.equal(pickCoords(37.5, 37.5), null);
});

test("parseRegion: 시도 정규화 + 시군구(시 구 두 단계)", () => {
  assert.deepEqual(parseRegion("서울 성북구 보문로 1"), { sido: "서울특별시", sigungu: "성북구" });
  assert.deepEqual(parseRegion("경기도 수원시 장안구 정조로 1"), { sido: "경기도", sigungu: "수원시 장안구" });
  assert.deepEqual(parseRegion("광주광역시 남구 봉선로 1"), { sido: "전남광주통합특별시", sigungu: "남구" });
  assert.deepEqual(parseRegion("전라남도 순천시 1"), { sido: "전남광주통합특별시", sigungu: "순천시" });
  assert.deepEqual(parseRegion("세종특별자치시 한누리대로 1"), { sido: "세종특별자치시", sigungu: "세종특별자치시" });
  assert.deepEqual(parseRegion("알수없음 어딘가"), { sido: null, sigungu: null });
  assert.deepEqual(parseRegion(null), { sido: null, sigungu: null });
});

test("categorize: 키워드 우선, 없으면 원본 분류", () => {
  assert.equal(categorize("충전드릴 세트", [], "020800"), "tools");
  assert.equal(categorize("휴대용 유모차", [], "020199"), "baby");
  assert.equal(categorize("캠핑용 테이블", [], "020800"), "camping");
  assert.equal(categorize("접이식 테이블", [], "020800"), "event");
  assert.equal(categorize("몽골텐트 3x3", [], "020500"), "event");
  assert.equal(categorize("원터치 텐트", [], "020800"), "camping");
  assert.equal(categorize("배드민턴 라켓", [], "020500"), "sports");
  assert.equal(categorize("빔프로젝터", [], "020199"), "digital");
  assert.equal(categorize("경운기", [], null), "farm");
  assert.equal(categorize("수동 휠체어", [], "020302"), "living");
  assert.equal(categorize("전동휠체어", [], "020302"), "mobility");
  assert.equal(categorize("이름만있는물건", [], "020102"), "farm");
  assert.equal(categorize("이름만있는물건", [], "020600"), "baby");
  assert.equal(categorize("이름만있는물건", [], null), "etc");
  assert.equal(categorize("물건", ["텐트"], null), "camping"); // 검색태그도 본다
  // 원본 분류가 엉뚱한 물품 (공유누리 실측: 육아용품 분류의 AED 등)
  assert.equal(categorize("자동심장충격기(AED)", [], "020600"), "living");
  assert.equal(categorize("민원인용 팩스", [], "020800"), "digital");
  assert.equal(categorize("양수기", [], "020199"), "farm");
});

test("findPhone: 지역번호까지 있는 번호만", () => {
  assert.equal(findPhone("문의 062-607-2872 (평일)"), "062-607-2872");
  assert.equal(findPhone("문의 : 671-6336"), null);
  assert.equal(findPhone(null, "대표 1588-1234"), "1588-1234");
  assert.equal(findPhone("02-123-4567"), "02-123-4567");
  assert.equal(findPhone("계좌 110-123-456789"), null);
});

test("safeUrl: http(s)만, 상대경로는 공유누리 기준", () => {
  assert.equal(safeUrl("javascript:alert(1)"), null);
  assert.equal(safeUrl("ftp://x"), null);
  assert.equal(safeUrl("/upload/a.jpg"), "https://www.eshare.go.kr/upload/a.jpg");
  assert.equal(safeUrl("https://example.go.kr/r?id=1"), "https://example.go.kr/r?id=1");
  assert.equal(safeUrl("  "), null);
});

test("plainText: 태그 제거·엔티티 복원", () => {
  assert.equal(plainText("<p>대여<br>안내</p><script>x</script>&amp;"), "대여\n안내\n&");
  assert.equal(plainText("<b></b>"), null);
});

test("ymd / hasDepositHint", () => {
  assert.equal(ymd("20251203"), "2025-12-03");
  assert.equal(ymd("2025-12-03"), "2025-12-03");
  assert.equal(ymd("abc"), null);
  assert.equal(hasDepositHint("보증금 1만원 별도"), true);
  assert.equal(hasDepositHint(null, "무료"), false);
});

const detail = {
  rsrcNo: "TEST00000001",
  rsrcNm: "충전드릴(20230001)",
  rsrcClsCd: "020101",
  rsrcClsNm: "생활공구",
  rsrcInstNm: "시험구청",
  freeYn: "N",
  usePsblYn: "Y",
  rsrcIntr: "<p>1일 대여. 문의 02-000-0000</p>",
  atpn: "파손 시 보증금 차감",
  addr: "서울특별시 시험구 시험로 1",
  daddr: "1층",
  lot: 126.97, // 상세는 lot=경도 (가이드 표기)
  lat: 37.56,
  inqTag: "드릴,공구",
  amt1: 1000,
  amt2: 0,
  updYmd: "20251201",
  bnrImgFileUrlAddr: "/img/a.jpg",
  delYn: "N",
  instUrlAddr: "https://example.go.kr/rent",
};

test("rowFromDetail: 전체 매핑", () => {
  const r = rowFromDetail(detail)!;
  assert.equal(r.name, "충전드릴");
  assert.equal(r.category, "tools");
  assert.equal(r.original_category, "생활공구");
  assert.equal(r.latitude, 37.56);
  assert.equal(r.longitude, 126.97);
  assert.equal(r.sido, "서울특별시");
  assert.equal(r.sigungu, "시험구");
  assert.equal(r.address, "서울특별시 시험구 시험로 1 1층");
  assert.equal(r.is_free, false);
  assert.equal(r.rental_fee, 1000);
  assert.equal(r.fee_verified, false);
  assert.equal(r.deposit, null);
  assert.equal(r.has_deposit_hint, true);
  assert.equal(r.phone, "02-000-0000");
  assert.equal(r.operating_hours, null);
  assert.equal(r.image_url, "https://www.eshare.go.kr/img/a.jpg");
  assert.equal(r.reservation_url, "https://example.go.kr/rent");
  assert.equal(r.source_updated_at, "2025-12-01");
  assert.equal(r.is_active, true);
  assert.ok(r.search_keywords.includes("공구"));
  assert.ok(r.search_text.includes("충전드릴"));
  assert.ok(r.place_key?.endsWith("|시험구청"));
});

test("rowFromDetail: 무료면 요금 0, 삭제 표시는 비활성, 좌표 없으면 null", () => {
  const r = rowFromDetail({ ...detail, freeYn: "Y", delYn: "Y", lot: null, lat: null })!;
  assert.equal(r.rental_fee, 0);
  assert.equal(r.is_active, false);
  assert.equal(r.latitude, null);
  assert.equal(r.place_key, null);
  assert.equal(rowFromDetail({ rsrcNo: "", rsrcNm: "x" }), null);
});

test("rowFromList: 목록(lot=위도, latl=경도) → 임시 행", () => {
  const r = rowFromList({ rsrcNo: "TEST2", rsrcNm: "텐트", addr: "부산 해운대구 1", lot: 35.16, latl: 129.16 })!;
  assert.equal(r.latitude, 35.16);
  assert.equal(r.longitude, 129.16);
  assert.equal(r.category, "camping");
  assert.equal(r.sido, "부산광역시");
  assert.equal(r.is_free, null);
});

test("planList: 신규/변경/오래됨/삭제/중복", () => {
  const now = new Date("2026-12-08T00:00:00Z");
  const fresh = "2026-12-07T00:00:00Z";
  const listed = [
    { rsrcNo: "A", rsrcNm: "드릴", addr: "서울 강남구 1" },
    { rsrcNo: "A", rsrcNm: "드릴", addr: "서울 강남구 1" }, // 중복
    { rsrcNo: "B", rsrcNm: "텐트(바뀜)" },
    { rsrcNo: "C", rsrcNm: "사다리" },
    { rsrcNo: "N", rsrcNm: "새물건" },
    { rsrcNo: "", rsrcNm: "잘못된행" },
  ];
  const existing = [
    { source_resource_id: "A", list_fingerprint: "드릴\u001f\u001f서울 강남구 1\u001f\u001f\u001f\u001f\u001f\u001f", detail_synced_at: fresh, is_active: true },
    { source_resource_id: "B", list_fingerprint: "old", detail_synced_at: fresh, is_active: true },
    { source_resource_id: "C", list_fingerprint: "사다리\u001f\u001f\u001f\u001f\u001f\u001f\u001f\u001f", detail_synced_at: "2026-11-01T00:00:00Z", is_active: true },
    { source_resource_id: "D", list_fingerprint: "x", detail_synced_at: fresh, is_active: true },
  ];
  const p = planList(existing, listed, new Set(), now);
  assert.deepEqual(p.inserts.map((i) => i.source_resource_id), ["N"]);
  assert.deepEqual(p.markPending.map((m) => m.id).sort(), ["B", "C"]);
  assert.deepEqual(p.seen.sort(), ["A", "B", "C"]);
  assert.deepEqual(p.deactivate, ["D"]);
  assert.equal(p.safe, true);
  assert.equal(p.skippedInvalid, 1);
});

test("planList: 목록이 비정상적으로 적으면 삭제 처리 안 함", () => {
  const existing = Array.from({ length: 10 }, (_, i) => ({
    source_resource_id: `X${i}`, list_fingerprint: "f", detail_synced_at: null, is_active: true,
  }));
  const p = planList(existing, [{ rsrcNo: "X0", rsrcNm: "a" }], new Set(), new Date());
  assert.equal(p.safe, false);
  assert.deepEqual(p.deactivate, []);
  const empty = planList(existing, [], new Set(), new Date());
  assert.equal(empty.safe, false);
});

test("chunk / pool", async () => {
  assert.deepEqual(chunk([1, 2, 3, 4, 5], 2), [[1, 2], [3, 4], [5]]);
  let running = 0, peak = 0;
  const out = await pool([1, 2, 3, 4, 5, 6], 2, async (n) => {
    running++; peak = Math.max(peak, running);
    await new Promise((r) => setTimeout(r, 5));
    running--;
    return n * 2;
  });
  assert.deepEqual(out, [2, 4, 6, 8, 10, 12]);
  assert.equal(peak, 2);
});

function fakeFetch(responses: Array<{ status: number; body: unknown }>, seen: string[] = []) {
  let i = 0;
  return (async (url: string, init?: RequestInit) => {
    seen.push(`${init?.method} ${url} ${init?.body}`);
    const r = responses[Math.min(i++, responses.length - 1)];
    return new Response(typeof r.body === "string" ? r.body : JSON.stringify(r.body), { status: r.status });
  }) as unknown as typeof fetch;
}

test("EshareClient: 페이지 끝까지, POST JSON 본문", async () => {
  const seen: string[] = [];
  const page = (n: number) => ({ resultCode: "00", data: Array.from({ length: n }, (_, k) => ({ rsrcNo: `R${k}` })) });
  const c = new EshareClient({ key: "KEY123", fetchImpl: fakeFetch([{ status: 200, body: page(1000) }, { status: 200, body: page(3) }], seen), sleep: async () => {} });
  const rows = await c.listAll();
  assert.equal(rows.length, 1003);
  assert.equal(seen.length, 2);
  assert.match(seen[0], /^POST https:\/\/www\.eshare\.go\.kr\/eshare-openapi\/rsrc\/list\/020000\/KEY123 /);
  assert.match(seen[1], /"pageNo":2/);
});

test("EshareClient: 500은 재시도, 401은 즉시 실패, 오류에 키가 없음", async () => {
  const c = new EshareClient({
    key: "SECRETKEY",
    fetchImpl: fakeFetch([{ status: 500, body: "x" }, { status: 200, body: { data: [{ rsrcNo: "A" }] } }]),
    sleep: async () => {},
  });
  assert.equal((await c.details(["A"])).length, 1);

  const bad = new EshareClient({ key: "SECRETKEY", fetchImpl: fakeFetch([{ status: 401, body: {} }]), sleep: async () => {} });
  await assert.rejects(bad.listPage(1), (e: unknown) => {
    assert.ok(e instanceof EshareError);
    assert.equal(e.status, 401);
    assert.ok(!e.message.includes("SECRETKEY"));
    return true;
  });
  assert.throws(() => new EshareClient({ key: "bad key/../" + " " }));
  await assert.rejects(c.details(Array.from({ length: 101 }, (_, i) => `${i}`)));
});
