"""Writes the same top menu and footer into every website page.

Run from the repo root: python3 tool/site_chrome.py
"""
import pathlib, re

SITE = pathlib.Path(__file__).resolve().parent.parent / 'site'
LINKS = [
    ('index.html', 'Home'),
    ('programme.html', 'This Sabbath'),
    ('hymns.html', 'Hymnal'),
    ('sermons.html', 'Sermons'),
    ('announcements.html', 'News'),
    ('give.html', 'Give'),
    ('shop.html', 'Shop'),
]
MORE = [
    ('bible.html', 'Bible'),
    ('lesson.html', 'Sabbath School lesson'),
    ('egw.html', 'Ellen G. White'),
    ('about.html', 'Visit us'),
    ('staff.html', 'Staff sign in'),
]


def nav(cur):
    def a(href, text):
        here = ' aria-current="page"' if href == cur else ''
        link = './' if href == 'index.html' else href
        return f'<a href="{link}"{here}>{text}</a>'
    main = '\n    '.join(a(h, t) for h, t in LINKS)
    more = '\n      '.join(a(h, t) for h, t in MORE)
    allm = '\n      '.join(a(h, t) for h, t in LINKS + MORE)
    return f'''<header class="nav"><div class="wrap">
  <a class="brand" href="./"><img src="img/icon-192.png" alt="">Lusaka Central</a>
  <nav class="nav-links" aria-label="Main">
    {main}
    <details class="more"><summary>More</summary><div class="menu">
      {more}
    </div></details>
    <a class="btn btn-gold" href="app.html">Get the app</a>
  </nav>
  <details class="burger"><summary aria-label="Menu"><span></span><span></span><span></span></summary><div class="menu">
      {allm}
      <a class="btn btn-gold" href="app.html">Get the app</a>
  </div></details>
</div></header>'''


FOOT = '''<footer><div class="wrap foot">
  <div><strong>Lusaka Central SDA Church</strong><br>Seventh-day Adventist Church, Lusaka, Zambia<br><span class="hint-l">Sabbath School 09:00 · Divine Service 11:00</span></div>
  <div><strong>Worship</strong><br><a href="programme.html">This Sabbath</a><br><a href="hymns.html">Hymnal</a><br><a href="sermons.html">Sermons</a><br><a href="lesson.html">Lesson</a></div>
  <div><strong>Church</strong><br><a href="announcements.html">News</a><br><a href="give.html">Give</a><br><a href="shop.html">Shop</a><br><a href="about.html">Visit us</a></div>
  <div><strong>More</strong><br><a href="app.html">Get the app</a><br><a href="staff.html">Staff sign in</a><br><a href="egw.html">Ellen G. White</a></div>
</div></footer>'''

if __name__ == '__main__':
    for p in sorted(SITE.glob('*.html')):
        s = p.read_text()
        n = 0
        s, k = re.subn(r'<header class="nav">.*?</header>', lambda m: nav(p.name), s, count=1, flags=re.S); n += k
        s, k = re.subn(r'<footer>.*?</footer>', FOOT, s, count=1, flags=re.S); n += k
        p.write_text(s)
        print(p.name, n)
