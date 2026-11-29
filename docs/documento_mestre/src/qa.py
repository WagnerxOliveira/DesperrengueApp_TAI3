import re, sys
import pymupdf as fitz
d = fitz.open(r"c:\00_Desperrengue\docs\documento_mestre\Desperrengue_Documento_Mestre_v1.0.pdf")
pats = {"entidade html": r"&(lt|gt|amp|nbsp);", "tag": r"</?b>|</?i>", "None": r"\bNone\b", "pagina ?": r"\(p\. \?\)", "quadrado": "\u25a1|\ufffd", "mojibake": r"Ã.|Â.", "dupla": r"\s{3,}"}
tot = 0
for i in range(len(d)):
    t = d[i].get_text()
    for name, p in pats.items():
        if name == "dupla":
            continue
        for m in re.finditer(p, t):
            tot += 1
            if tot < 40:
                print("p.%d" % (i + 1), name, repr(t[max(0, m.start() - 30):m.end() + 30]))
print("achados:", tot, "paginas:", len(d))
# páginas com pouco texto
low = [(i + 1, len(d[i].get_text().strip())) for i in range(len(d)) if len(d[i].get_text().strip()) < 300]
print("pouco texto:", low)
# fontes embutidas
fonts = set()
for i in range(0, len(d), 20):
    for f in d[i].get_fonts():
        fonts.add(f[3])
print("fontes:", fonts)
# cores (checa se há imagens coloridas)
import pymupdf
col = 0
for i in range(len(d)):
    for img in d[i].get_images(full=True):
        xref = img[0]
        pix = pymupdf.Pixmap(d, xref)
        if pix.n >= 3 and pix.colorspace and pix.colorspace.n >= 3:
            col += 1
print("imagens coloridas:", col)
