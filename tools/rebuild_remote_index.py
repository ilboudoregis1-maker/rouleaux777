import json, glob
items = []
for f in sorted(glob.glob('remote/[0-9][0-9][0-9].json')):
    d = json.load(open(f, encoding='utf-8'))
    items.append({'id': d['id'], 'title': d['title'], 'collection': d['collection'], 'title_en': d['title_en']})
json.dump(items, open('remote/index.json', 'w', encoding='utf-8'), ensure_ascii=False)
print(len(items), 'histoires dans remote/index.json (+2 dans l\'APK =', len(items)+2, ')')
