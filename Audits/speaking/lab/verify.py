"""Check an unpacked openai_whisper-tiny directory without loading Core ML."""
from pathlib import Path
import hashlib
import sys

root = Path(sys.argv[1])
expected = {}
for row in Path(__file__).with_name("model.lock").read_text().splitlines():
    digest, size, name = row.split(" ", 2)
    expected[Path(name).relative_to("openai_whisper-tiny")] = (digest, int(size))
if len(expected) != 19 or sum(size for _, size in expected.values()) != 76635397:
    sys.exit("Incomplete model inventory")
if root.is_symlink() or not root.is_dir():
    sys.exit("Expected a local model directory")
seen = set()
for file in root.rglob("*"):
    if file.is_symlink():
        sys.exit("Symlink rejected")
    if file.is_dir():
        continue
    key = file.relative_to(root)
    if not file.is_file() or key not in expected:
        sys.exit("Unexpected file")
    digest, size = expected[key]
    if file.stat().st_size != size:
        sys.exit("Size mismatch")
    data = file.read_bytes()
    actual = (hashlib.sha256(data) if len(digest) == 64 else
              hashlib.sha1(f"blob {size}\0".encode() + data))
    if actual.hexdigest() != digest:
        sys.exit("Digest mismatch")
    seen.add(key)
if seen != set(expected):
    sys.exit("Missing files")
print("Inventory matches publisher metadata. Malware review still required.")
