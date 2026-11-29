import sys, os
import pymupdf as fitz
from PIL import Image
pdf = r"c:\00_Desperrengue\docs\documento_mestre\Desperrengue_Documento_Mestre_v1.0.pdf"
out = r"C:\Users\Wagner Oliveira\.gemini\antigravity\brain\d507332c-5a89-4ae1-ae5b-c0608fa4198b\scratch\rv"
os.makedirs(out, exist_ok=True)
d = fitz.open(pdf)
mode = sys.argv[1]
if mode == "single":
    for p in sys.argv[2:]:
        p = int(p)
        pix = d[p - 1].get_pixmap(dpi=100)
        pix.save(os.path.join(out, "p%03d.png" % p))
        print("saved", p, pix.width, pix.height)
elif mode == "sheet":
    a, b = int(sys.argv[2]), int(sys.argv[3])
    cols = int(sys.argv[4]) if len(sys.argv) > 4 else 3
    imgs = []
    for p in range(a, b + 1):
        pix = d[p - 1].get_pixmap(dpi=62)
        im = Image.frombytes("RGB", (pix.width, pix.height), pix.samples)
        imgs.append(im)
    w = max(i.width for i in imgs); h = max(i.height for i in imgs)
    rows = (len(imgs) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * (w + 6), rows * (h + 6)), "#888888")
    for k, im in enumerate(imgs):
        sheet.paste(im, ((k % cols) * (w + 6), (k // cols) * (h + 6)))
    name = "sheet_%d_%d.png" % (a, b)
    sheet.save(os.path.join(out, name))
    print(name, sheet.size)
elif mode == "info":
    print(len(d))
    # lista páginas por título curto
    for i in range(len(d)):
        t = d[i].get_text()[:80].replace("\n", " | ")
        print(i + 1, t)
