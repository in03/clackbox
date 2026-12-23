"""Build the public site (the page that can drive a box over USB and share it with a friend).

    python dev/build_site.py        ->  site/dist/   (upload that folder to any static host, e.g. Vercel)

It is the box's own page, byte for byte, with two script tags added: PeerJS (vendored in site/) and site/remote.js.
The 3D models of the printed case in site/box/ are copied alongside, to /box/.
"""
import os
import shutil

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..")
SITE = os.path.join(ROOT, "site")
DIST = os.path.join(SITE, "dist")
MARK = "<script>\nconst $=id=>"


def build():
    html = open(os.path.join(ROOT, "firmware", "index.html"), encoding="utf-8").read()
    assert html.count(MARK) == 1, "the page's main script moved: update MARK"
    html = html.replace(MARK, '<script src="peerjs.min.js"></script>\n<script src="remote.js"></script>\n' + MARK, 1)
    html = html.replace("<head>", '<head>\n<meta name="robots" content="noindex">', 1)
    os.makedirs(DIST, exist_ok=True)
    with open(os.path.join(DIST, "index.html"), "w", encoding="utf-8") as f:
        f.write(html)
    for name in ("remote.js", "peerjs.min.js", "vercel.json"):
        shutil.copy(os.path.join(SITE, name), os.path.join(DIST, name))
    box = os.path.join(SITE, "box")  # the 3D models of the printed case, served at /box/
    if os.path.isdir(box):
        shutil.copytree(box, os.path.join(DIST, "box"), dirs_exist_ok=True)
    return DIST


if __name__ == "__main__":
    print("built", build())
