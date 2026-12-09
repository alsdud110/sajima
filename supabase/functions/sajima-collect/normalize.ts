// 공유누리 응답 → sajima_items 행 정규화.
// 실제 응답에 없는 값은 null 로 둔다. 좌표·전화 등을 지어내지 않는다.
import { categorize, CATEGORY_LABELS, compact } from "./categorize.ts";
import type { CategoryId } from "./categorize.ts";

export type Raw = Record<string, unknown>;

// 인증키 수령 후 실제 응답으로 확정할 매핑 (DATA_REPORT §7, §11).
// fee: 대여료 후보 필드. verified 가 false 인 동안 앱은 금액 옆에 "기관 확인"을 붙인다.
export const FIELD_MAP = {
  fee: "amt1",
  feeVerified: false,
} as const;

export const PORTAL_DETAIL_URL =
  "https://www.eshare.go.kr/UserPortal/Upv/UprResrcGds/index.do?rsrc_no=";
const PORTAL_ORIGIN = "https://www.eshare.go.kr";

export interface ItemRow {
  source_resource_id: string;
  name: string;
  normalized_name: string;
  category: CategoryId;
  original_category: string | null;
  original_category_code: string | null;
  institution_name: string | null;
  address: string | null;
  latitude: number | null;
  longitude: number | null;
  region: string | null;
  sido: string | null;
  sigungu: string | null;
  sgg_code: string | null;
  rental_fee: number | null;
  fee_verified: boolean;
  deposit: number | null;
  has_deposit_hint: boolean;
  is_free: boolean | null;
  use_possible: boolean | null;
  rental_period: string | null;
  eligibility: string | null;
  operating_hours: string | null;
  phone: string | null;
  image_url: string | null;
  reservation_url: string | null;
  description: string | null;
  caution: string | null;
  usage_purpose: string | null;
  search_keywords: string[];
  search_text: string;
  source_url: string;
  source_updated_at: string | null;
  place_key: string | null;
  is_active: boolean;
}

// ---------- 기본 변환 ----------

export function str(v: unknown): string | null {
  if (v === null || v === undefined) return null;
  const s = String(v).trim();
  return s === "" || s.toLowerCase() === "null" ? null : s;
}

export function num(v: unknown): number | null {
  if (v === null || v === undefined || v === "") return null;
  const n = typeof v === "number" ? v : Number(String(v).replace(/[,\s원]/g, ""));
  return Number.isFinite(n) ? n : null;
}

export function yn(v: unknown): boolean | null {
  const s = str(v)?.toUpperCase();
  if (s === "Y") return true;
  if (s === "N") return false;
  return null;
}

/** HTML 태그·엔티티 제거 → 평문. 앱은 이 값을 평문으로만 그린다. */
export function plainText(v: unknown): string | null {
  const s = str(v);
  if (!s) return null;
  const out = s
    .replace(/<(script|style)[^>]*>[\s\S]*?<\/\1\s*>/gi, "")
    .replace(/<br\s*\/?>/gi, "\n")
    .replace(/<\/(p|div|li)>/gi, "\n")
    .replace(/<[^>]*>/g, "")
    .replace(/&nbsp;/g, " ")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&amp;/g, "&")
    .replace(/[ \t]+/g, " ")
    .replace(/\n\s*\n+/g, "\n")
    .trim();
  return out === "" ? null : out;
}

/** http(s) URL 만 허용. 상대경로(/...)는 공유누리 도메인 기준으로 완성. */
export function safeUrl(v: unknown): string | null {
  const s = str(v);
  if (!s) return null;
  const full = s.startsWith("/") && !s.startsWith("//") ? PORTAL_ORIGIN + s : s;
  try {
    const u = new URL(full);
    if (u.protocol !== "https:" && u.protocol !== "http:") return null;
    return u.toString();
  } catch {
    return null;
  }
}

// ---------- 좌표 ----------

const inLat = (n: number) => n >= 33 && n <= 39;
const inLng = (n: number) => n >= 124 && n <= 132;

/** 필드명이 문서마다 뒤바뀌어 있어(DATA_REPORT §2) 값 범위로 위도/경도를 판별한다. */
export function pickCoords(a: unknown, b: unknown): { lat: number; lng: number } | null {
  const x = num(a);
  const y = num(b);
  if (x === null || y === null) return null;
  if (inLat(x) && inLng(y)) return { lat: x, lng: y };
  if (inLat(y) && inLng(x)) return { lat: y, lng: x };
  return null;
}

// ---------- 이름 ----------

/**
 * 표시용 이름: 자산번호 같은 괄호 속 숫자·코드 제거.
 * "캠핑용 랜턴스탠드(20230574)" → "캠핑용 랜턴스탠드", "캠핑용 테이블(코베아)(0482)" → "캠핑용 테이블(코베아)"
 */
export function displayName(raw: string): string {
  let s = raw.replace(/\s+/g, " ").trim();
  // 괄호 안이 숫자/영문코드/기호만인 경우 제거 (예: (0482), (A-12), [No.3])
  s = s.replace(/\s*[\(\[]\s*(no\.?\s*)?[0-9A-Za-z\-_#./\s]{1,20}[\)\]]/gi, (m) =>
    /[0-9]/.test(m) ? "" : m
  );
  // 끝의 "-12", "#3" 같은 일련번호 제거 (단, "4호기" 같은 의미 있는 표기는 유지)
  s = s.replace(/\s*[-#]\s*\d{1,6}$/g, "");
  s = s.trim();
  return s === "" ? raw.trim() : s;
}

export function normalizedName(display: string): string {
  return compact(display.replace(/\([^)]*\)/g, " "));
}

// ---------- 지역 ----------

// 2026 행정구역 기준. 주소에는 옛 이름이 섞여 있을 수 있다(DATA_REPORT §5).
const SIDO_ALIASES: Array<[RegExp, string]> = [
  [/^서울(특별시|시)?$/, "서울특별시"],
  [/^부산(광역시|시)?$/, "부산광역시"],
  [/^대구(광역시|시)?$/, "대구광역시"],
  [/^인천(광역시|시)?$/, "인천광역시"],
  [/^대전(광역시|시)?$/, "대전광역시"],
  [/^울산(광역시|시)?$/, "울산광역시"],
  [/^세종(특별자치시|시)?$/, "세종특별자치시"],
  [/^경기(도)?$/, "경기도"],
  [/^강원(특별자치도|도)?$/, "강원특별자치도"],
  [/^충(청)?북(도)?$/, "충청북도"],
  [/^충(청)?남(도)?$/, "충청남도"],
  [/^전(라)?북(특별자치도|도)?$/, "전북특별자치도"],
  [/^경(상)?북(도)?$/, "경상북도"],
  [/^경(상)?남(도)?$/, "경상남도"],
  [/^제주(특별자치도|도)?$/, "제주특별자치도"],
  [/^(전남광주통합특별시|광주(광역시|시)?|전(라)?남(도)?)$/, "전남광주통합특별시"],
];

export function normalizeSido(token: string | undefined): string | null {
  if (!token) return null;
  for (const [re, name] of SIDO_ALIASES) if (re.test(token)) return name;
  return null;
}

export function parseRegion(addr: string | null): { sido: string | null; sigungu: string | null } {
  if (!addr) return { sido: null, sigungu: null };
  const t = addr.replace(/[(),]/g, " ").split(/\s+/).filter(Boolean);
  const sido = normalizeSido(t[0]);
  if (!sido) return { sido: null, sigungu: null };
  if (sido === "세종특별자치시") return { sido, sigungu: "세종특별자치시" };
  let sigungu: string | null = null;
  const a = t[1];
  if (a && /(시|군|구)$/.test(a)) {
    sigungu = a;
    const b = t[2];
    if (a.endsWith("시") && b && b.endsWith("구")) sigungu = `${a} ${b}`;
  }
  return { sido, sigungu };
}

// ---------- 텍스트에서 확실한 값만 추출 ----------

/** 지역번호까지 갖춘 전화번호만 (예: 062-607-2872, 02-123-4567, 1588-0000). */
export function findPhone(...texts: Array<string | null>): string | null {
  const re = /(?<![\d-])(0\d{1,2}-\d{3,4}-\d{4}|1[568]\d{2}-\d{4})(?![\d-])/;
  for (const t of texts) {
    const m = t?.match(re);
    if (m) return m[1];
  }
  return null;
}

export function hasDepositHint(...texts: Array<string | null>): boolean {
  return texts.some((t) => !!t && /보증금|예치금|담보금/.test(t));
}

export function splitTags(v: unknown): string[] {
  const s = str(v);
  if (!s) return [];
  return s.split(/[,#\s/|]+/).map((x) => x.trim()).filter((x) => x.length >= 2 && x.length <= 20);
}

// ---------- 행 만들기 ----------

export function placeKey(lat: number | null, lng: number | null, inst: string | null): string | null {
  if (lat === null || lng === null) return null;
  return `${lat.toFixed(4)},${lng.toFixed(4)}|${inst ?? ""}`;
}

function buildSearch(
  display: string,
  normalized: string,
  category: CategoryId,
  originalCategory: string | null,
  inst: string | null,
  tags: string[],
): { keywords: string[]; text: string } {
  const set = new Set<string>();
  for (const k of [...tags, CATEGORY_LABELS[category], originalCategory ?? ""]) {
    const v = k.trim();
    if (v) set.add(v);
  }
  const keywords = [...set].slice(0, 30);
  const text = [display, normalized, ...keywords, inst ?? ""].join(" ").toLowerCase();
  return { keywords, text };
}

/** 목록 응답 한 줄 → 상세를 받기 전 임시 행 (상세가 오면 덮어씀). */
export function rowFromList(r: Raw): ItemRow | null {
  const id = str(r.rsrcNo);
  const rawName = str(r.rsrcNm);
  if (!id || !rawName) return null;
  const coords = pickCoords(r.lot, r.latl ?? r.lat);
  const addr = [str(r.addr), str(r.daddr)].filter(Boolean).join(" ") || null;
  const { sido, sigungu } = parseRegion(str(r.addr));
  const display = displayName(rawName);
  const normalized = normalizedName(display);
  const category = categorize(display, [], null);
  const s = buildSearch(display, normalized, category, null, null, []);
  return {
    source_resource_id: id,
    name: display,
    normalized_name: normalized,
    category,
    original_category: null,
    original_category_code: null,
    institution_name: null,
    address: addr,
    latitude: coords?.lat ?? null,
    longitude: coords?.lng ?? null,
    region: [sido, sigungu].filter(Boolean).join(" ") || null,
    sido,
    sigungu,
    sgg_code: null,
    rental_fee: null,
    fee_verified: false,
    deposit: null,
    has_deposit_hint: false,
    is_free: null,
    use_possible: null,
    rental_period: null,
    eligibility: null,
    operating_hours: null,
    phone: null,
    image_url: safeUrl(r.imgFileUrlAddr),
    reservation_url: safeUrl(r.instUrlAddr),
    description: null,
    caution: null,
    usage_purpose: null,
    search_keywords: s.keywords,
    search_text: s.text,
    source_url: PORTAL_DETAIL_URL + encodeURIComponent(id),
    source_updated_at: null,
    place_key: placeKey(coords?.lat ?? null, coords?.lng ?? null, null),
    is_active: true,
  };
}

/** YYYYMMDD / YYYY-MM-DD → ISO 날짜. 해석 불가면 null. */
export function ymd(v: unknown): string | null {
  const s = str(v)?.replace(/[^0-9]/g, "");
  if (!s || s.length < 8) return null;
  const iso = `${s.slice(0, 4)}-${s.slice(4, 6)}-${s.slice(6, 8)}`;
  return Number.isNaN(Date.parse(iso)) ? null : iso;
}

/** 상세 응답 한 줄 → 완전한 행. */
export function rowFromDetail(r: Raw): ItemRow | null {
  const id = str(r.rsrcNo);
  const rawName = str(r.rsrcNm);
  if (!id || !rawName) return null;

  const coords = pickCoords(r.lat, r.lot) ?? pickCoords(r.lot, r.latl);
  const addrMain = str(r.addr);
  const addr = [addrMain, str(r.daddr)].filter(Boolean).join(" ") || null;
  const { sido, sigungu } = parseRegion(addrMain);
  const inst = str(r.rsrcInstNm) ?? str(r.lcInsttNm);
  const classCode = str(r.rsrcClsCd);
  const classNm = str(r.rsrcClsNm);
  const tags = splitTags(r.inqTag);

  const display = displayName(rawName);
  const normalized = normalizedName(display);
  const category = categorize(display, tags, classCode);

  const description = plainText(r.rsrcIntr);
  const caution = plainText(r.atpn);
  const usage = plainText(r.usePrpse);

  const isFree = yn(r.freeYn);
  const feeRaw = num(r[FIELD_MAP.fee]);
  const rentalFee = isFree === true ? 0 : feeRaw !== null && feeRaw > 0 ? feeRaw : null;

  const lat = coords?.lat ?? null;
  const lng = coords?.lng ?? null;
  const s = buildSearch(display, normalized, category, classNm, inst, tags);

  return {
    source_resource_id: id,
    name: display,
    normalized_name: normalized,
    category,
    original_category: classNm,
    original_category_code: classCode,
    institution_name: inst,
    address: addr,
    latitude: lat,
    longitude: lng,
    region: [sido, sigungu].filter(Boolean).join(" ") || null,
    sido,
    sigungu,
    sgg_code: str(r.sggCd),
    rental_fee: rentalFee,
    fee_verified: FIELD_MAP.feeVerified,
    deposit: null, // 명세에 없음 (DATA_REPORT §8)
    has_deposit_hint: hasDepositHint(description, caution, usage),
    is_free: isFree,
    use_possible: yn(r.usePsblYn),
    rental_period: null,
    eligibility: null,
    operating_hours: null,
    phone: findPhone(description, caution, usage),
    // 실제 상세 응답은 bnrImgFileUrl(2026-12 확인). 명세 표기 bnrImgFileUrlAddr도 받아 둔다.
    image_url: safeUrl(r.bnrImgFileUrl) ?? safeUrl(r.bnrImgFileUrlAddr) ?? safeUrl(r.imgFileUrlAddr),
    reservation_url: safeUrl(r.instUrlAddr) ?? safeUrl(r.dtlUrlAddr),
    description,
    caution,
    usage_purpose: usage,
    search_keywords: s.keywords,
    search_text: s.text,
    source_url: PORTAL_DETAIL_URL + encodeURIComponent(id),
    source_updated_at: ymd(r.updYmd),
    place_key: placeKey(lat, lng, inst),
    is_active: yn(r.delYn) !== true,
  };
}

/** 목록 행의 지문: 바뀌면 상세를 다시 받는다. */
export function listFingerprint(r: Raw): string {
  const keys = ["rsrcNm", "zip", "addr", "daddr", "lot", "latl", "lat", "instUrlAddr", "imgFileUrlAddr"];
  return keys.map((k) => str(r[k]) ?? "").join("\u001f");
}
