#!/usr/bin/env python3
"""build/store/<기기>/*.png 캡처에 홍보 문구를 얹어 스토어 업로드용 이미지를 만든다.
사용: python3 tool/store_marketing.py  → build/store/upload/<기기>/NN.png (원본과 같은 크기, 알파 없음)
캡처는 SHOTS=... tool/record_flow.sh 로 먼저 만든다. 렌더는 헤드리스 크롬, 글꼴은 앱의 Pretendard.
"""
import os, subprocess, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STORE = os.path.join(ROOT, 'build/store')
CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
FONT = f'file://{ROOT}/assets/fonts/Pretendard-'

# (캡처 이름, 제목 HTML, 부제). 형광펜(<b>)은 "빌려"·"무료"에만(디자인 규칙).
SLIDES = [
    ('01_home', '사지 말고,<br><b>빌려</b> 쓰세요.', '주민센터·도서관이 빌려주는 물품을 한곳에서'),
    ('02_search', '사기 전에<br>먼저 찾아보세요', '전국 공공기관 대여 물품 1만 6천여 건'),
    ('03_detail', '<b>무료</b>인지<br>한눈에 확인해요', '요금·위치·예약 페이지까지 바로'),
    ('04_map', '내 주변 대여처를<br>지도로 봐요', '가까운 주민센터·도서관부터'),
    ('05_category', '캠핑·공구·육아용품<br>골라서 찾아요', '10가지 분류, 무료만 보기'),
]

HTML = '''<!doctype html><html><head><meta charset="utf-8"><style>
@font-face{{font-family:P;src:url({font}Medium.otf);font-weight:500}}
@font-face{{font-family:P;src:url({font}SemiBold.otf);font-weight:600}}
html,body{{margin:0;width:{w}px;height:{h}px;overflow:hidden;background:#F7F5F0;font-family:P;color:#24272C}}
.top{{position:absolute;left:0;right:0;top:{top}px;text-align:center}}
h1{{margin:0;font-size:{fs}px;font-weight:600;letter-spacing:-.02em;line-height:1.22}}
b{{font-weight:600;background:linear-gradient(transparent 52%,#F5B5A1 52%,#F5B5A1 88%,transparent 88%)}}
p{{margin:{gap}px 0 0;font-size:{ss}px;font-weight:500;color:#6B6F76}}
img{{position:absolute;left:50%;transform:translateX(-50%);top:{it}px;width:{iw}px;
  border:{bw}px solid #24272C;border-radius:{r}px;box-sizing:border-box}}
</style></head><body><div class="top"><h1>{title}</h1><p>{sub}</p></div><img src="file://{img}"></body></html>'''


def size(path):
    out = subprocess.run(['sips', '-g', 'pixelWidth', '-g', 'pixelHeight', path], capture_output=True, text=True).stdout
    vals = [int(l.split()[-1]) for l in out.splitlines() if 'pixel' in l]
    return vals[0], vals[1]


def render(src, dst, title, sub):
    w, h = size(src)
    u = min(w, h * 0.56)  # 기준 폭: 넓은 iPad에서 글자가 과하게 커지지 않게
    fs, ss = round(u * 0.085), round(u * 0.04)
    top = round(h * 0.06)
    it = top + round(fs * 1.22 * 2 + u * 0.03 + ss * 1.3 + h * 0.045)
    iw = round(min(w * 0.8, u * 0.8 * (1.25 if w / h > 0.6 else 1)))
    html = HTML.format(font=FONT, w=w, h=h, top=top, fs=fs, ss=ss, gap=round(u * 0.025), it=it, iw=iw,
                       bw=max(2, round(u * 0.003)), r=round(u * 0.06), title=title, sub=sub, img=src)
    with tempfile.NamedTemporaryFile('w', suffix='.html', delete=False) as f:
        f.write(html)
    raw = dst + '.raw.png'
    subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--allow-file-access-from-files', '--hide-scrollbars',
                    '--force-device-scale-factor=1', f'--window-size={w},{h}', f'--screenshot={raw}', f'file://{f.name}'],
                   check=True, capture_output=True)
    # App Store는 알파 채널을 받지 않는다
    subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-i', raw, '-pix_fmt', 'rgb24', dst], check=True)
    os.remove(raw); os.remove(f.name)
    assert size(dst) == (w, h), dst


for dev in sorted(os.listdir(STORE)):
    d = os.path.join(STORE, dev)
    if not os.path.isdir(d) or dev == 'upload':
        continue
    out = os.path.join(STORE, 'upload', dev)
    os.makedirs(out, exist_ok=True)
    for i, (name, title, sub) in enumerate(SLIDES, 1):
        render(os.path.join(d, name + '.png'), os.path.join(out, f'{i:02d}.png'), title, sub)
    print(dev, 'ok')
