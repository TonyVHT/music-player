"""Generate pinned Unicode 17 full case-fold mappings; use --source for offline input."""
import argparse
import hashlib
from pathlib import Path
import urllib.request

URL = 'https://www.unicode.org/Public/17.0.0/ucd/CaseFolding.txt'
SHA256 = 'ff8d8fefbf123574205085d6714c36149eb946d717a0c585c27f0f4ef58c4183'
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--source', type=Path)
args = parser.parse_args()
data = args.source.read_bytes() if args.source else urllib.request.urlopen(URL, timeout=30).read()
if hashlib.sha256(data).hexdigest() != SHA256:
    raise SystemExit('Unicode source checksum mismatch')
pairs = {}
for line in data.decode('utf-8').splitlines():
    fields = line.split('#')[0].strip().split(';')
    if len(fields) >= 3 and fields[1].strip() in ('C', 'F'):
        pairs[int(fields[0], 16)] = [int(value, 16) for value in fields[2].split()]
lines = [
    '// Generated from Unicode 17.0.0 CaseFolding.txt; do not edit.',
    '// Source SHA256: ' + SHA256,
    '// Unicode License v3: assets/legal/unicode.txt.',
    'const unicodeCaseFolding = <int, String>{',
]
for rune, mapping in sorted(pairs.items()):
    value = ''.join('\\u{' + format(cp, 'x') + '}' for cp in mapping)
    lines.append(f"  0x{rune:x}: '{value}',")
lines.append('};\n')
root = Path(__file__).resolve().parent.parent
(root / 'lib/core/text/unicode_case_folding.g.dart').write_text('\n'.join(lines))
print(f'Generated {len(pairs)} Unicode 17.0.0 full case-fold mappings.')
