#!/bin/sh
D="$(cd "$(dirname "$0")" && pwd)"
cd ~/rouleaux777 || exit 1
git pull --rebase --autostash -q origin main
mkdir -p remote
python3 - "$D" <<'PY'
import json, glob, os, sys
d0 = sys.argv[1]
idx = []
if os.path.exists("remote/index.json"):
    idx = json.load(open("remote/index.json", encoding="utf-8"))
for f in sorted(glob.glob(d0 + "/stories/*.json")):
    d = json.load(open(f, encoding="utf-8"))
    json.dump(d, open("remote/%03d.json" % d["id"], "w", encoding="utf-8"), ensure_ascii=False)
    idx = [e for e in idx if e["id"] != d["id"]]
    idx.append({"id": d["id"], "title": d["title"], "collection": d["collection"]})
idx.sort(key=lambda e: e["id"])
json.dump(idx, open("remote/index.json", "w", encoding="utf-8"), ensure_ascii=False)
print(len(idx), "histoires distantes")
PY
git add -A && git commit -qm "Lot d'histoires" && git push
