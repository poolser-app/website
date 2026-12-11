#!/usr/bin/env bash
# Static checks for the website: pinned copies, local links, page metadata and public copy rules.
set -euo pipefail
cd "$(dirname "$0")/.."

python3 - <<'PY'
import hashlib, html.parser, json, os, re, sys

failures = []
def fail(message): failures.append(message)
def sha(path): return hashlib.sha256(open(path, "rb").read()).hexdigest()

# Pinned brand copies, derived art and native captures must match their manifests.
for manifest, sections in (("docs/brand/manifest.json", ("files", "derived")), ("screenshots/manifest.json", ("files",))):
    data = json.load(open(manifest))
    if not re.fullmatch(r"[0-9a-f]{40}", data["revision"]):
        fail(f"{manifest}: revision is not a full commit hash")
    for section in sections:
        for path, item in data.get(section, {}).items():
            if not os.path.isfile(path):
                fail(f"{manifest}: missing {path}")
            elif sha(path) != item["sha256"]:
                fail(f"{manifest}: {path} differs from the recorded copy")
listed = set(json.load(open("screenshots/manifest.json"))["files"])
for name in os.listdir("screenshots"):
    if name.endswith(".webp") and f"screenshots/{name}" not in listed:
        fail(f"screenshots/{name} has no provenance entry")

pages = ["index.html", "support/index.html", "privacy/index.html", "404.html"]

class Page(html.parser.HTMLParser):
    def __init__(self):
        super().__init__()
        self.refs, self.ids, self.imgs, self.meta, self.title, self.lang, self.h1 = [], set(), [], {}, "", None, 0
        self._in_title = False
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if "id" in a: self.ids.add(a["id"])
        if tag == "html": self.lang = a.get("lang")
        if tag == "title": self._in_title = True
        if tag == "h1": self.h1 += 1
        if tag == "img": self.imgs.append(a)
        if tag == "meta": self.meta[a.get("name") or a.get("property")] = a.get("content")
        for key in ("href", "src", "srcset"):
            if a.get(key): self.refs.append(a[key])
        if tag == "meta" and a.get("property") == "og:image": self.refs.append(a["content"])
    def handle_endtag(self, tag):
        if tag == "title": self._in_title = False
    def handle_data(self, data):
        if self._in_title: self.title += data

parsed = {}
for page in pages:
    p = Page(); p.feed(open(page, encoding="utf-8").read()); parsed[page] = p
    if p.lang != "en": fail(f"{page}: missing lang")
    if not p.title.strip(): fail(f"{page}: missing title")
    if not p.meta.get("description"): fail(f"{page}: missing description")
    if p.h1 != 1: fail(f"{page}: expected one h1, found {p.h1}")
    for img in p.imgs:
        if "alt" not in img: fail(f"{page}: image without alt: {img.get('src')}")
        if not (img.get("width") and img.get("height")): fail(f"{page}: image without dimensions: {img.get('src')}")

def resolve(ref):
    path = ref.split("#")[0].split("?")[0]
    if path.endswith("/"): path += "index.html"
    return path.lstrip("/")

for page, p in parsed.items():
    for ref in p.refs:
        if re.match(r"(https?:|mailto:)", ref): continue
        target, _, anchor = ref.partition("#")
        local = resolve(target) if target else page
        if not os.path.isfile(local):
            fail(f"{page}: broken local link {ref}")
        elif anchor and anchor not in parsed.get(local, Page()).ids and local in parsed:
            fail(f"{page}: missing anchor {ref}")
        if target and not target.startswith("/"):
            fail(f"{page}: use a root-relative path for {ref}")

# Public copy rules shared with the native marketing guide.
banned = r"\b(seamless(ly)?|effortless(ly)?|elevate|unlock|unleash|empower|supercharge|revolutioni[sz]e|game-?changer|cutting-edge|next-level|robust|leverage|harness|streamline|delve|tapestry|testament|boasts|ensures|fingertips|all-in-one)\b"
for page in pages:
    text = re.sub(r"<(script|style)[^>]*>.*?</\1>", "", open(page, encoding="utf-8").read(), flags=re.S)
    visible = re.sub(r"<[^>]+>", " ", text)
    if re.search(r"[—–]", visible): fail(f"{page}: em or en dash in copy")
    if re.search(banned, visible, re.I): fail(f"{page}: stock phrase: {re.search(banned, visible, re.I).group(0)}")
    if re.search(r"!(?!--)", visible): fail(f"{page}: exclamation mark in copy")
    if re.search(r"\bcolour\b", visible, re.I): fail(f"{page}: use US spelling")
    if "not affiliated" not in visible and "no affiliation" not in visible: fail(f"{page}: missing Uniswap disclaimer")
    if re.search(r"<(script|link|img)[^>]+(src|href)=\"https?://", text): fail(f"{page}: loads a third-party resource")

if failures:
    print("\n".join(failures)); sys.exit(1)
print(f"Checked {len(pages)} pages, brand and screenshot manifests")
PY

git diff --check
