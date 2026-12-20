#!/bin/sh
D="$(cd "$(dirname "$0")" && pwd)"
cd ~/rouleaux777 || exit 1
git pull --rebase --autostash -q origin main
mkdir -p remote
python3 - "$D" <<'PY'
import json, glob, sys
d0 = sys.argv[1]
titles = {}
for f in glob.glob("remote/[0-9][0-9][0-9].json"):
    x = json.load(open(f, encoding="utf-8"))
    titles[x["title"].lower()] = x["id"]
need = ("id", "collection", "title", "title_en", "intro", "intro_en", "story", "story_en")
n = 0
for f in sorted(glob.glob(d0 + "/stories/*.json")):
    d = json.load(open(f, encoding="utf-8"))
    for k in need:
        assert k in d, (f, k)
    t = titles.get(d["title"].lower())
    if t and t != d["id"]:
        print("Attention : le titre '%s' existe deja (histoire %d)" % (d["title"], t))
    json.dump(d, open("remote/%03d.json" % d["id"], "w", encoding="utf-8"), ensure_ascii=False)
    n += 1
print(n, "histoires copiees dans remote/")
PY
python3 tools/rebuild_remote_index.py
git add -A && git commit -qm "Lot d'histoires 2" && git push
