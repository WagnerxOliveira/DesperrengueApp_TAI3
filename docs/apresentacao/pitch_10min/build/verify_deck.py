"""Verificação final do deck: integridade, notas, transições, tempos, contas e contraste WCAG."""
import re, zipfile, sys
from pptx import Presentation

P = r"c:\00_Desperrengue\docs\apresentacao\pitch_10min\Desperrengue_Pitch_10min.pptx"
prs = Presentation(P)
print("slides:", len(prs.slides), "| tamanho:", f"{prs.slide_width/914400:.3f} x {prs.slide_height/914400:.3f} in")

total = 0
for i, s in enumerate(prs.slides, 1):
    n = s.notes_slide.notes_text_frame.text if s.has_notes_slide else ""
    m = re.match(r"\[(\d+):(\d+)\]", n)
    secs = int(m.group(1)) * 60 + int(m.group(2)) if m else 0
    total += secs
    script = n.split("\n\n")[1] if "\n\n" in n else ""
    words = len(script.split())
    wpm = words / (secs / 60) if secs else 0
    imgs = [sh for sh in s.shapes if sh.shape_type == 13]
    no_alt = [sh.name for sh in imgs if not (sh._element.xpath("./p:nvPicPr/p:cNvPr/@descr") or [""])[0]]
    print(f"{i:02d} notas={'OK' if n else 'FALTA'} tempo={secs:>3}s palavras={words:>3} ritmo={wpm:5.0f} ppm imagens={len(imgs)} sem_alt={len(no_alt)}")
print("tempo total (slides 1-12):", total, "s =", f"{total//60}:{total%60:02d}")
assert total == 600, "tempos não somam 10:00"

z = zipfile.ZipFile(P)
tr = {int(re.search(r"slide(\d+)", f).group(1)): ("morph" if "p159:morph" in z.read(f).decode() else ("fade" if "<p:fade/>" in z.read(f).decode() else "none"))
      for f in z.namelist() if re.match(r"ppt/slides/slide\d+\.xml$", f)}
print("transições:", dict(sorted(tr.items())))
fonts = set(re.findall(r'typeface="([^"]+)"', "".join(z.read(f).decode() for f in z.namelist() if f.startswith("ppt/slides/slide"))))
print("fontes usadas:", sorted(fonts))
ext = [f for f in z.namelist() if f.endswith(".rels") and "TargetMode=\"External\"" in z.read(f).decode()]
print("links externos:", ext or "nenhum")

# Contas
assert 255 + 200 + 40.5 + 4.5 == 500
assert abs((2.60 + 3.19 + 2.60) / 3 - 2.797) < 0.001
assert abs(0.5 / (2.8333 + 0.5) - 0.15) < 0.001
assert abs(4.23 * 3.0 / 1.6 ** 3 - 3.098) < 0.001
assert abs(0.30*0.90 + 0.25*1.25 + 0.15*1.40 + 0.10*1.0 + 0.10*0.70 + 0.05 + 0.05 - 1.0625) < 1e-9
print("contas: Smart Split = R$ 500,00 | média valuation 2,80 | 15% = 0,5/3,33 | VC pós 3,10 | Scorecard 1,0625 — OK")

def lum(h):
    c = [int(h[i:i+2], 16) / 255 for i in (0, 2, 4)]
    c = [x / 12.92 if x <= 0.03928 else ((x + 0.055) / 1.055) ** 2.4 for x in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
def cr(a, b):
    la, lb = sorted([lum(a), lum(b)], reverse=True)
    return (la + 0.05) / (lb + 0.05)
pairs = [("texto", "111827", "FAFBFD"), ("muted", "58606E", "FAFBFD"), ("muted/card", "58606E", "FFFFFF"), ("dText/dBg", "EAEFF6", "0E1218"),
         ("dMuted/dBg", "A3ADBB", "0E1218"), ("dMuted/d1", "A3ADBB", "141A22"), ("teal2/dBg", "2DD4BF", "0E1218"), ("gold/dBg", "F5B942", "0E1218"),
         ("branco/cliente", "FFFFFF", "0F766E"), ("branco/pro", "FFFFFF", "1B3A78"), ("branco/brand", "FFFFFF", "003366"), ("D6E4F0/brand", "D6E4F0", "003366"),
         ("cliente/branco", "0F766E", "FFFFFF"), ("pro/branco", "1B3A78", "FFFFFF"), ("danger/branco", "C0262D", "FFFFFF"), ("successInk/F1FBF6", "0E6440", "F1FBF6"),
         ("successInk/clientSoft", "0E6440", "E2F5F2"), ("warning/branco (só ícone)", "B87B00", "FFFFFF"), ("branco/6B7280", "FFFFFF", "6B7280"), ("blue2/pro", "8FB0FF", "1B3A78")]
bad = 0
for name, fg, bg in pairs:
    r = cr(fg, bg)
    flag = "OK" if r >= 4.5 else ("OK texto grande" if r >= 3 else "FALHA")
    bad += flag == "FALHA"
    print(f"  contraste {name:28s} {r:5.2f}:1  {flag}")
print("falhas de contraste:", bad)
