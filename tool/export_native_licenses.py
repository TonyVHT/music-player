"""Export the resolved mpv_audio_kit's unmodified native notices as offline data."""
import hashlib
import json
from pathlib import Path
import re
from urllib.parse import unquote, urlparse

root = Path(__file__).resolve().parent.parent
config = json.loads((root / '.dart_tool/package_config.json').read_text())
package = next(p for p in config['packages'] if p['name'] == 'mpv_audio_kit')
uri = urlparse(package['rootUri'])
package_root = Path(unquote(uri.path)) if uri.scheme == 'file' else (root / '.dart_tool' / package['rootUri']).resolve()
source = package_root / 'lib/src/internals/libmpv_licenses.dart'
text = source.read_text()
version = re.search(r'^version:\s*(\S+)', (package_root / 'pubspec.yaml').read_text(), re.M).group(1)
release = re.search(r"libmpvLicensesRelease = '([^']+)'", text).group(1)
string = r'"(?:\\.|[^"\\])*"'
record = re.compile(r'\(\s*\[([^\]]*)\],\s*((?:' + string + r'\s*)+),?\s*\)', re.S)
entries = []
for match in record.finditer(text):
    packages = json.loads('[' + match.group(1) + ']')
    fragments = re.findall(string, match.group(2))
    notice = ''.join(json.loads(fragment.replace(r'\$', '$')) for fragment in fragments)
    entries.append({'packages': packages, 'text': notice})
expected = len(re.findall(r'^  \($', text, re.M))
if not entries or len(entries) != expected:
    raise SystemExit(f'Incomplete native notice export: {len(entries)} of {expected}')
manifest = {
    'package': 'mpv_audio_kit',
    'version': version,
    'nativeRelease': release,
    'sourceSha256': hashlib.sha256(source.read_bytes()).hexdigest(),
    'licenses': entries,
}
destination = root / 'assets/legal/native_licenses.json'
destination.parent.mkdir(parents=True, exist_ok=True)
destination.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n')
print(f'Exported {len(entries)} native notice groups from mpv_audio_kit {version}, libmpv {release}.')
