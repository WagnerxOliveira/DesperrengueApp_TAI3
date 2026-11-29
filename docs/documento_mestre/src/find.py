import sys
import pymupdf as fitz
d = fitz.open(r"c:\00_Desperrengue\docs\documento_mestre\Desperrengue_Documento_Mestre_v1.0.pdf")
for q in sys.argv[1:]:
    hits = [i + 1 for i in range(len(d)) if q.lower() in d[i].get_text().lower()]
    print(q, hits[:12])
# páginas quase vazias
low = []
for i in range(len(d)):
    t = d[i].get_text().strip()
    if len(t) < 400:
        low.append((i + 1, len(t)))
print("pouco texto:", low)
print("total", len(d))
