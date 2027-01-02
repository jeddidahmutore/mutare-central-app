"""Builds the hymnal data files.

  python3 tool/build_hymnals.py /path/to/adventhymnals

- data/cis-en.json: Christ in Song (F. E. Belden, 1908), English. Public
  domain. Text from github.com/GospelSounders/adventhymnals (Apache-2.0).
- data/sdah-en.json: SDA Hymnal (1985) index: numbers and titles only. The
  book is copyrighted, so words are filled in only where the same hymn is in
  our public-domain library or in Christ in Song; otherwise "words": null.
- assets/data/hymns.json (the public-domain library) is left as it is.
"""
import glob, json, os, re, sys

src = sys.argv[1]
here = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def norm(t):
    return re.sub(r'[^a-z0-9]', '', t.lower().replace('&', 'and'))

def parse(path):
    s = open(path, encoding='utf-8').read()
    m = re.search(r'^## (\d+)\.\s*(.+)$', s, re.M)
    t = re.search(r'^title:\s*\|?\s*\n?\s*(\d+)\.\s*(.+?)\s+-\s+', s, re.M)
    num = int(m.group(1))
    title = t.group(2).strip() if t else m.group(2).title()
    body = re.search(r'```txt\n(.*?)```', s, re.S)
    text = body.group(1) if body else ''
    verses, chorus = [], ''
    for block in re.split(r'\n\s*\n', text.strip()):
        lines = [l.rstrip() for l in block.strip().split('\n') if l.strip()]
        if not lines:
            continue
        head = lines[0].strip()
        if re.match(r'^(refrain|chorus)\s*:?$', head, re.I):
            if not chorus:
                chorus = '\n'.join(lines[1:])
        elif re.match(r'^\d+\.?$', head):
            if lines[1:]:
                verses.append('\n'.join(lines[1:]))
        elif verses or not lines:
            verses[-1] += '\n' + '\n'.join(lines) if verses else None
        else:
            verses.append('\n'.join(lines))
    return num, title, verses, chorus

cis = {}
for f in glob.glob(f'{src}/content/02.christ-in-song/**/docs.md', recursive=True):
    try:
        n, title, verses, chorus = parse(f)
    except Exception:
        continue
    if verses:
        cis[n] = {'n': n, 'number': n, 'title': title, 'verses': verses, 'chorus': chorus}
cis_list = [cis[k] for k in sorted(cis)]

library = json.load(open(f'{here}/assets/data/hymns.json'))
words = {norm(h['title']): {'verses': h['verses'], 'chorus': h.get('chorus') or ''} for h in library}
for h in cis_list:
    words.setdefault(norm(h['title']), {'verses': h['verses'], 'chorus': h['chorus']})

sdah = {}
for f in glob.glob(f'{src}/content/04.seventh-day-adventist-hymnal/**/docs.md', recursive=True):
    s = open(f, encoding='utf-8').read()
    t = re.search(r'^title:\s*(\d+)\.\s*(.+?)\s+-\s+Seventh', s, re.M)
    if not t:
        continue
    n, title = int(t.group(1)), t.group(2).strip()
    w = words.get(norm(title))
    sdah[n] = {'n': n, 'number': n, 'title': title, **({'verses': w['verses'], 'chorus': w['chorus']} if w else {'verses': None})}
sdah_list = [sdah[k] for k in sorted(sdah)]

for name, data in [('cis-en', cis_list), ('sdah-en', sdah_list)]:
    for out in [f'{here}/site/data/{name}.json', f'{here}/assets/data/{name}.json']:
        json.dump(data, open(out, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
print('Christ in Song:', len(cis_list), '| SDA Hymnal index:', len(sdah_list),
      '| SDA with public-domain words:', sum(1 for h in sdah_list if h['verses']))
