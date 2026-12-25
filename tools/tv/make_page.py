#!/usr/bin/env python3
"""data/newconv/review/tv.txt → 필수 회화 한 장(HTML). 쓰기: python3 tools/tv/make_page.py <출력.html>"""
import html, json, sys, pathlib
src = pathlib.Path(__file__).resolve().parents[2] / 'data/newconv/review/tv.txt'
eps = []
for raw in src.read_text().splitlines():
    l = raw.strip()
    if not l or l.startswith('#'):
        continue
    p = l.split('|')
    if p[0].startswith('@'):
        eps.append(dict(id=p[0][1:], b=p[1], title=p[2], emoji=p[3] if len(p) > 4 else '', scene=p[-1], topic='', why='', lines=[], ex=[]))
    elif p[0] == '?':
        eps[-1]['topic'], eps[-1]['why'] = p[1], p[2]
    elif p[0] == '+':
        eps[-1]['ex'].append(p[1:4])
    else:
        eps[-1]['lines'].append(p[:3])
e = lambda s: html.escape(s or '')
def card(i, ep):
    rows = ''.join(
        f'<div class="ln {"me" if sp=="A" else ""}"><span class="who">{e("나" if sp=="A" else sp)}</span>'
        f'<div class="bub"><p class="lo" lang="lo">{e(lo).replace("{name}", "{이름}")}</p><p class="ko">{e(ko).replace("{name}", "{이름}")}</p></div></div>'
        for sp, lo, ko in ep['lines'])
    ex = ''.join(f'<li><b lang="lo">{e(a)}</b> {e(b)}<small> — {e(c)}</small></li>' for a, b, c in ep['ex'])
    return (f'<section class="ep" id="{e(ep["id"])}"><header><span class="no">{i+1}/{len(eps)}</span>'
            f'<h2>{e(ep["title"])}</h2><p class="topic"><b>{e(ep["topic"])}</b> · {e(ep["why"])}</p>'
            f'<p class="scene">{e(ep["scene"])}</p></header><div class="chat">{rows}</div>'
            + (f'<ul class="ex">{ex}</ul>' if ex else '') + '</section>')
nav = ''.join(f'<a href="#{e(ep["id"])}">{i+1}. {e(ep["topic"])}</a>' for i, ep in enumerate(eps))
page = f'''<!DOCTYPE html><html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>라오어 필수 회화</title>
<meta name="claude:search" content="라오어 학습 앱의 필수 회화 {len(eps)}편을 한 화면에 한 편씩 넘겨 보는 원고 모음. 편마다 주제와 고른 까닭, 장면, 채팅 말풍선으로 화자·라오 문자 원문·한국어 뜻, 핵심 표현이 있다. 대본 검토용 페이지.">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Noto+Sans+Lao:wght@400;600&family=Noto+Sans+KR:wght@400;700;800&display=swap">
<style>
:root{{color-scheme:light dark;--bg:light-dark(#fbf7ee,#10202f);--ink:light-dark(#14212e,#eef2f5);--deep:light-dark(#0f3a5c,#0b1824);--acc:#e8a317;--me:light-dark(#d9ecf7,#1d4a6b);--you:light-dark(#fff,#18334a);--mut:light-dark(#4d5b67,#a9b7c3)}}
:root[data-theme=light]{{color-scheme:light}}:root[data-theme=dark]{{color-scheme:dark}}
*{{box-sizing:border-box;min-width:0}}
body{{margin:0;background:var(--bg);color:var(--ink);font:16px/1.55 "Noto Sans KR",sans-serif;overflow-x:clip}}
.top{{background:var(--deep);color:#fff;padding:20px 16px 0}}
.top h1{{margin:0 auto;max-width:860px;font-size:clamp(32px,6vw,48px);line-height:1.05;font-weight:800}}
.top p{{margin:6px auto 0;max-width:860px;color:#cfe0ee}}
.scroll{{display:flex;gap:6px;overflow-x:auto;max-width:860px;margin:14px auto 0;padding-bottom:12px}}
.scroll a{{flex:none;color:#fff;text-decoration:none;border:1px solid #ffffff55;border-radius:99px;padding:8px 12px;font-size:14px}}
.scroll a:focus-visible,button:focus-visible{{outline:3px solid var(--acc)}}
.deck{{display:flex;overflow-x:auto;scroll-snap-type:x mandatory}}
.ep{{flex:0 0 100%;scroll-snap-align:start;padding:20px 16px 32px}}
.ep>*{{max-width:860px;margin-inline:auto}}
.no{{color:var(--acc);font-weight:800}}
h2{{font-size:clamp(24px,4vw,34px);line-height:1.15;margin:4px 0 8px}}
.topic{{margin:0 0 6px}}.topic b{{background:var(--acc);color:#14212e;padding:1px 8px;border-radius:4px}}
.scene{{color:var(--mut);margin:0 0 16px}}
.chat{{display:grid;gap:10px}}
.ln{{display:flex;gap:8px;align-items:flex-start}}.ln.me{{flex-direction:row-reverse}}
.who{{flex:none;width:44px;height:44px;border-radius:50%;background:var(--deep);color:#fff;display:grid;place-items:center;font-weight:700;font-size:14px}}
.me .who{{background:var(--acc);color:#14212e}}
.bub{{background:var(--you);border-radius:14px;padding:8px 12px;max-width:80%;box-shadow:0 1px 2px #0002}}
.me .bub{{background:var(--me)}}
.bub p{{margin:0}}.lo{{font:20px/1.7 "Noto Sans Lao",sans-serif}}.ko{{color:var(--mut);font-size:15px}}
.ex{{margin-top:18px;padding:12px 16px 12px 32px;border-radius:10px;background:var(--you)}}.ex b{{font-family:"Noto Sans Lao";font-weight:600}}.ex small{{color:var(--mut)}}
.pager{{position:sticky;bottom:0;display:flex;justify-content:center;gap:12px;padding:10px;background:var(--bg)}}
button{{min-height:44px;min-width:96px;border:0;border-radius:99px;background:var(--deep);color:#fff;font:inherit;font-weight:700}}
.note{{text-align:center;color:var(--mut);font-size:13px;padding:0 16px 16px}}
</style></head><body>
<div class="top"><h1>라오어 필수 회화</h1><p>기초 하나를 웃기는 장면 하나로 외우는 짧은 회화 {len(eps)}편 · 한 화면에 한 편 · 「나」 = 학습자</p><nav class="scroll">{nav}</nav></div>
<main class="deck" id="deck">{''.join(card(i, ep) for i, ep in enumerate(eps))}</main>
<div class="pager"><button id="prev">이전</button><button id="next">다음</button></div>
<p class="note">Fable 작성 원고(2026-12-21) · 제미나이 검수 반영(2026-12-25) · 20개 언어 번역 끝 · 음성·그림 없음</p>
<script>{{
const d=document.getElementById('deck'),eps=[...d.children];
const cur=()=>Math.round(d.scrollLeft/d.clientWidth*(getComputedStyle(d).direction=='rtl'?-1:1));
const go=i=>eps[Math.max(0,Math.min(eps.length-1,i))].scrollIntoView({{behavior:'smooth',block:'nearest',inline:'start'}});
document.getElementById('prev').onclick=()=>go(cur()-1);
document.getElementById('next').onclick=()=>go(cur()+1);
addEventListener('keydown',e=>{{if(e.key=='ArrowLeft')go(cur()-1);if(e.key=='ArrowRight')go(cur()+1)}});
for(const a of document.querySelectorAll('.scroll a'))a.onclick=e=>{{e.preventDefault();document.getElementById(a.hash.slice(1)).scrollIntoView({{behavior:'smooth',block:'nearest',inline:'start'}})}};
}}</script></body></html>'''
pathlib.Path(sys.argv[1]).write_text(page)
print(len(eps), 'eps', sum(len(x['lines']) for x in eps), 'lines')
