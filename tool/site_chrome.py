"""Writes the same top menu and footer into every website page.

Run from the repo root: python3 tool/site_chrome.py
"""
import pathlib, re

SITE = pathlib.Path(__file__).resolve().parent.parent / 'site'
LINKS = [
    ('index.html', 'Home'),
    ('programme.html', 'This Sabbath'),
    ('hymns.html', 'Hymnal'),
    ('announcements.html', 'News'),
    ('give.html', 'Give'),
    ('shop.html', 'Shop'),
]
MORE = [
    ('bible.html', 'Bible'),
    ('lesson.html', 'Sabbath School lesson'),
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

# Pages hidden for now (jay, 2027-01-02). Add them back to LINKS2/MORE2 to show them again.
HIDDEN = ['sermons.html', 'egw.html']
LINKS2 = [
    ('index.html', 'Home'),
    ('programme.html', 'Today'),
    ('hymns.html', 'Hymnal'),
    ('bible.html', 'Bible'),
    ('give.html', 'Give'),
    ('shop.html', 'Shop'),
    ('announcements.html', 'News'),
]
MORE2 = [
    ('lesson.html', 'Sabbath School lesson'),
    ('about.html', 'Visit us'),
    ('receipts.html', 'My receipts'),
    ('app.html', 'Get the app'),
    ('staff.html', 'Staff sign in'),
]


def nav2(cur):
    def a(href, text):
        here = ' aria-current="page"' if href == cur else ''
        link = './' if href == 'index.html' else href
        return f'<a href="{link}"{here}>{text}</a>'
    main = ''.join(a(h, t) for h, t in LINKS2)
    more = ''.join(a(h, t) for h, t in MORE2)
    allm = ''.join(a(h, t) for h, t in LINKS2 + MORE2)
    return f'''<header class="nav"><div class="wrap">
  <a class="brand" href="./"><img src="img/icon-192.png" alt=""><span>Lusaka Central<small>Seventh-day Adventist Church</small></span></a>
  <nav class="pill" aria-label="Main">{main}<details class="more"><summary>More</summary><div class="menu">{more}</div></details></nav>
  <div class="nav-cta"><a class="btn btn-light btn-sm" href="staff.html">Staff</a><a class="btn btn-dark btn-sm" href="app.html">Get the app</a>
  <details class="burger"><summary aria-label="Menu"><span></span><span></span><span></span></summary><div class="menu">{allm}</div></details></div>
</div></header>'''


FOOT2 = '''<footer><div class="wrap">
  <div class="foot">
    <div><a class="brand" href="./" style="margin-bottom:14px"><img src="img/icon-192.png" alt=""><span>Lusaka Central<small>Seventh-day Adventist Church</small></span></a><p>Worshipping, learning and serving together in Lusaka, Zambia.</p><p style="margin-top:10px;color:var(--ink)"><b>Sabbath School 09:00 · Divine Service 11:00</b></p></div>
    <div><strong>Worship</strong><a href="programme.html">Today's programme</a><a href="hymns.html">Hymnal</a><a href="bible.html">Bible</a><a href="lesson.html">Lesson</a></div>
    <div><strong>Church</strong><a href="announcements.html">News</a><a href="receipts.html">My receipts</a><a href="give.html">Give</a><a href="shop.html">Shop</a></div>
    <div><strong>Connect</strong><a href="about.html">Visit us</a><a href="app.html">Get the app</a><a href="staff.html">Staff sign in</a></div>
  </div>
  <div class="legal"><span>© Lusaka Central SDA Church</span><span>Names, numbers and payments on this site are samples for now.</span></div>
</div></footer>'''

if __name__ == '__main__':
    for p in sorted(SITE.glob('*.html')):
        s = p.read_text()
        n = 0
        v2 = 'assets/ui.css' in s
        s, k = re.subn(r'<header class="nav">.*?</header>', lambda m: (nav2 if v2 else nav)(p.name), s, count=1, flags=re.S); n += k
        s, k = re.subn(r'<footer>.*?</footer>', lambda m: FOOT2 if v2 else FOOT, s, count=1, flags=re.S); n += k
        p.write_text(s)
        print(p.name, n)
