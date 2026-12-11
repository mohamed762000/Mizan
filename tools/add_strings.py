"""Merge new UI strings into both ARB files.

Usage: python3 tools/add_strings.py tools/strings/phase2.py
Each strings file defines STRINGS = {key: (english, arabic)} and optionally
PLACEHOLDERS = {key: {name: type}}. Existing keys are overwritten.
"""
import json
import runpy
import sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent
arb_dir = root / 'apps/mobile/lib/l10n'
spec = runpy.run_path(sys.argv[1])
strings = spec['STRINGS']
placeholders = spec.get('PLACEHOLDERS', {})

for lang, idx in (('en', 0), ('ar', 1)):
    path = arb_dir / f'app_{lang}.arb'
    data = json.loads(path.read_text(encoding='utf-8'))
    for key, values in strings.items():
        data[key] = values[idx]
        if lang == 'en' and key in placeholders:
            data['@' + key] = {'placeholders': {n: {'type': t} for n, t in placeholders[key].items()}}
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
print(f'added {len(strings)} strings')
