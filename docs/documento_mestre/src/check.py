import sys, os, traceback
sys.path.insert(0, r"c:\00_Desperrengue\docs\documento_mestre\src")
os.environ["NOLINK"] = "1"
import theme
from doc import *
import part1, part2, part3, part4, part5, part6, part7, part8
mods = [part1, part2, part3, part4, part5, part6, part7, part8]
bad = 0
for m in mods:
    for name in dir(m):
        if name.startswith("cap_") or name.startswith("apendice_") or name in ("resumo_executivo", "ficha", "guia_leitura"):
            f = getattr(m, name)
            if callable(f):
                try:
                    reset_sections()
                    f()
                except Exception as e:
                    bad += 1
                    tb = traceback.extract_tb(e.__traceback__)
                    last = [t for t in tb if "part" in os.path.basename(t.filename)][-1]
                    print("ERRO", m.__name__, name, type(e).__name__, str(e)[:120], "linha", last.lineno)
print("falhas:", bad)
