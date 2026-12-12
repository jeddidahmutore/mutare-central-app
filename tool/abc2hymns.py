import sys, os, re, json, glob

def clean_tokens(lines):
    """Join ABC 'w:' syllables into words."""
    text = ' '.join(lines)
    text = re.sub(r'\\-', '-', text)
    out = ''
    for tok in text.split():
        if tok in ('*', '|', '_'):
            continue
        tok = tok.replace('~', ' ').replace('_', '').replace('|', '')
        if tok.endswith('-') and not tok.endswith('\\-'):
            out += tok[:-1]
            out += '\x00'  # join marker
        else:
            out += tok + ' '
    out = out.replace('\x00', '')
    return re.sub(r'\s+', ' ', out).strip()

def syllables(lines):
    """List of (syllable_text, joins_next) from ABC w: lines."""
    out = []
    for tok in ' '.join(lines).split():
        if tok in ('*', '|', '_'):
            continue
        for part in re.split(r'(?<=-)(?=\S)', tok):
            part = part.replace('~', ' ').replace('_', '').replace('|', '')
            if not part: continue
            join = part.endswith('-')
            out.append((part[:-1] if join else part, join))
    return out

def by_meter(lines, meter):
    syl = syllables(lines)
    total = sum(meter)
    if not meter or not syl:
        return None
    if len(syl) % total != 0:
        # verses without the refrain: use the meter's leading lines, or its trailing ones for a refrain
        for k in range(1, len(meter)):
            if sum(meter[:k]) == len(syl): meter = meter[:k]; break
            if sum(meter[-k:]) == len(syl): meter = meter[-k:]; break
        else:
            return None
    out, line, count, mi = [], '', 0, 0
    for text, join in syl:
        line += text + ('' if join else ' ')
        count += 1
        if count == meter[mi % len(meter)]:
            out.append(re.sub(r'\s+', ' ', line).strip()); line = ''; count = 0; mi += 1
    return '\n'.join(out)

def lineify(text):
    words = text.split(' ')
    lines, cur = [], ''
    for w in words:
        cur = (cur + ' ' + w).strip()
        if re.search(r'[.;:!?]["\']?$', w) and len(cur) >= 18 or (w.endswith(',') and len(cur) >= 26) or len(cur) >= 44:
            lines.append(cur); cur = ''
    if cur: lines.append(cur)
    return '\n'.join(lines)

def strip_num(s):
    return re.sub(r'^\s*\d+\.\s*', '', s)

def parse(path):
    raw = open(path, encoding='latin-1').read().splitlines()
    title = None; author = ''; category = ''; pd = False; meter = []
    groups = []; cur_voice = None; group = None; W = []
    for ln in raw:
        if ln.startswith('T:') and title is None: title = ln[2:].strip()
        if ln.startswith('%OHAUTHOR'): author = ln[9:].strip()
        if ln.startswith('%OHCATEGORY'): category = ln[11:].strip().title()
        if ln.startswith('%OHMETRICAL'):
            nums = ln[11:].split()
            meter = [int(x) for x in nums] if nums and all(x.isdigit() for x in nums) else []
        if 'public domain' in ln.lower(): pd = True
        m = re.match(r'\[V:\s*(\S+)\]', ln)
        if m: cur_voice = m.group(1); group = None; continue
        if ln.startswith('w:'):
            if cur_voice not in (None, 'S1V1', '1'):
                continue
            if group is None: group = []; groups.append(group)
            group.append(ln[2:])
            continue
        if ln.startswith('W:'):
            W.append(ln[2:].strip()); continue
        if not ln.startswith('%'): group = None
    if not title or not pd: return None
    n = max((len(g) for g in groups), default=0)
    verse_groups = [g for g in groups if len(g) > 1 or n == 1]
    chorus_groups = [g for g in groups if len(g) == 1 and n > 1]
    def fmt(parts):
        return by_meter(parts, meter) or lineify(clean_tokens(parts))
    verses = []
    for i in range(n):
        parts = [g[i] for g in verse_groups if i < len(g)]
        parts = [re.sub(r'^\s*\d+\.~?', '', p) if j == 0 else p for j, p in enumerate(parts)]
        if parts and clean_tokens(parts): verses.append(fmt(parts))
    chorus = None
    if chorus_groups:
        cp = [g[0] for g in chorus_groups]
        chorus = by_meter(cp, meter) or lineify(clean_tokens(cp))
    # if groups had single-line segments (refrain) they get appended to verse 1 only; acceptable
    extra, buf = [], []
    for w in W + ['']:
        if not w:
            if buf: extra.append('\n'.join(strip_num(x) if j == 0 else x for j, x in enumerate(buf))); buf = []
        else: buf.append(w)
    verses += extra
    verses = [v for v in verses if len(v) > 20]
    if not verses: return None
    author = re.sub(r'\s*\(.*?\)', '', author.split(';')[0]).strip()
    if ',' in author:
        last, first = [x.strip() for x in author.split(',', 1)]; author = f'{first} {last}'
    return {'title': title, 'chorus': chorus, 'author': '' if author.lower() == 'none' else author, 'category': category, 'verses': verses}

root = sys.argv[1]
seen = {}
for d in sorted(glob.glob(os.path.join(root, 'Complete', '*'))):
    files = sorted(glob.glob(os.path.join(d, '*.abc')))
    for f in files:
        h = parse(f)
        if h and h['title'].lower() not in seen:
            seen[h['title'].lower()] = h; break
hymns = sorted(seen.values(), key=lambda h: re.sub(r'[^a-z0-9 ]', '', h['title'].lower()))
for i, h in enumerate(hymns, 1): h['number'] = i
json.dump(hymns, open(sys.argv[2], 'w'), indent=1, ensure_ascii=False)
print(len(hymns))
