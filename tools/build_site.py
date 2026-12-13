"""Builds docs/site (privacy policy + app-ads.txt) from docs/store/*.md.
Run: pip install markdown && python3 tools/build_site.py"""
import markdown, re, shutil, os
out = 'docs/site'
os.makedirs(out, exist_ok=True)
css = '''*{box-sizing:border-box}body{margin:0;font-family:"Noto Sans Arabic","Segoe UI",Tahoma,Arial,sans-serif;line-height:1.75;color:#14213D;background:#F5F7FB}
main{max-width:760px;margin:0 auto;padding:32px 20px 56px}header{display:flex;align-items:center;gap:14px;margin-bottom:24px}
header img{width:56px;height:56px;border-radius:14px}header b{font-size:26px;letter-spacing:.5px}
.card{background:#fff;border-radius:16px;padding:24px 28px;box-shadow:0 1px 3px rgba(20,33,61,.08)}
h1{font-size:26px;margin:0 0 4px}h2{font-size:19px;margin:28px 0 8px;color:#1F4E9C}a{color:#1F4E9C}
nav{margin:16px 0 0;display:flex;gap:16px;flex-wrap:wrap}footer{text-align:center;color:#6B7280;font-size:13px;margin-top:28px}
.btn{display:inline-block;background:#1F4E9C;color:#fff;text-decoration:none;padding:10px 18px;border-radius:10px}'''
open(f'{out}/style.css', 'w').write(css)
from PIL import Image
Image.open('apps/mobile/assets/brand/mizan_icon.png').convert('RGB').resize((96, 96), Image.LANCZOS).save(f'{out}/icon.png', optimize=True)


def page(lang, title, body, nav):
    d = 'rtl' if lang == 'ar' else 'ltr'
    name = 'ميزان' if lang == 'ar' else 'MIZAN'
    return f'''<!DOCTYPE html>
<html lang="{lang}" dir="{d}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{title}</title><link rel="icon" href="/icon.png"><link rel="stylesheet" href="/style.css"></head>
<body><main><header><img src="/icon.png" alt=""><b>{name}</b></header>
<div class="card">{body}</div><nav>{nav}</nav><footer>© 2026 MIZAN</footer></main></body></html>
'''


def conv(p):
    s = open(p).read()
    s = re.sub(r'(?<![(<])(https://[^\s)]+)', r'<\1>', s)
    return markdown.markdown(s)


open(f'{out}/privacy-ar.html', 'w').write(page('ar', 'ميزان — سياسة الخصوصية', conv('docs/store/PRIVACY_POLICY_AR.md'),
     '<a href="/">الرئيسية</a><a href="/privacy-en.html">English</a>'))
open(f'{out}/privacy-en.html', 'w').write(page('en', 'MIZAN — Privacy Policy', conv('docs/store/PRIVACY_POLICY_EN.md'),
     '<a href="/">Home</a><a href="/privacy-ar.html">العربية</a>'))
idx = '''<h1>ميزان — تطبيق المالية الشخصية</h1>
<p>تابع حساباتك ومصروفاتك وميزانياتك وديونك وأهدافك. بياناتك المالية تبقى مشفّرة على جهازك.</p>
<p><a class="btn" href="/privacy-ar.html">سياسة الخصوصية</a></p>
<hr style="border:none;border-top:1px solid #E5E7EB;margin:24px 0">
<div dir="ltr" lang="en"><h1>MIZAN — Personal finance</h1>
<p>Track accounts, spending, budgets, debts and goals. Your financial data stays encrypted on your device.</p>
<p><a class="btn" href="/privacy-en.html">Privacy Policy</a></p></div>'''
open(f'{out}/index.html', 'w').write(page('ar', 'ميزان — MIZAN', idx,
     '<a href="/privacy-ar.html">سياسة الخصوصية</a><a href="/privacy-en.html">Privacy Policy</a>'))
