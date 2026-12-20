import json, glob
items = []
for f in sorted(glob.glob('assets/rouleaux/[0-9][0-9][0-9].json')):
    d = json.load(open(f, encoding='utf-8'))
    items.append({'id': d['id'], 'title': d['title'], 'collection': d['collection']})
json.dump(items, open('assets/rouleaux/index.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(len(items), 'rouleaux indexés')
