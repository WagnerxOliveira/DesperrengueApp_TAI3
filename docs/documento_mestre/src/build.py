# -*- coding: utf-8 -*-
import sys, importlib, os
sys.path.insert(0, os.path.dirname(__file__))
from doc import *
import theme

OUT = os.path.join(os.path.dirname(__file__), "..", "Desperrengue_Documento_Mestre_v1.0.pdf")


def assemble(parts_modules):
    theme.reset_counts()
    reset_sections()
    story = []
    import part1
    story += [NextPageTemplate("cover")]
    story += part1.cover()
    story += [NextPageTemplate("main")]
    story += part1.ficha()
    story += part1.guia_leitura()
    toc = make_toc()
    lof = make_list("LOFEntry")
    lot = make_list("LOTEntry")
    story += front_head("Sumário", "front_sumario") + [toc]
    story += front_head("Lista de figuras", "front_lof") + [lof]
    story += front_head("Lista de tabelas", "front_lot") + [lot]
    story += part1.resumo_executivo()
    return story, parts_modules


def body(story):
    import part1, part2, part3
    mods = {}
    for name in ("part4", "part5", "part6", "part7", "part8", "part9"):
        try:
            mods[name] = importlib.import_module(name)
        except ModuleNotFoundError as e:
            if e.name != name:
                raise
    story += part_page(0)
    for f in (part1.cap_intro, part1.cap_historia, part1.cap_identidade, part1.cap_empresa, part1.cap_startup):
        story += f()
    story += part_page(1)
    for f in (part2.cap_problema, part2.cap_pesquisa_plano, part2.cap_pesquisa_result, part2.cap_publico, part2.cap_empatia, part2.cap_mercado):
        story += f()
    story += part_page(2)
    for f in (part3.cap_vp, part3.cap_solucao, part3.cap_ambientes):
        story += f()
    story += part_page(3)
    for f in (part3.cap_bmc, part3.cap_custos_receitas, part3.cap_lean):
        story += f()
    if "part4" in mods:
        story += mods["part4"].build_part_v(part_page)
    if "part5" in mods:
        story += mods["part5"].build_parts_vi_vii(part_page)
    if "part6" in mods:
        story += mods["part6"].build_parts_viii_ix(part_page)
    if "part7" in mods:
        story += mods["part7"].build_parts_x_xi(part_page)
    if "part8" in mods:
        story += mods["part8"].build_appendices()
    return story


def postprocess(story):
    """Evita títulos e legendas órfãos no fim da página."""
    out = []
    for fl in story:
        out.append(fl)
    return out


if __name__ == "__main__":
    for run in range(2):
        story, _ = assemble([])
        story = postprocess(body(story))
        doc = build_pdf(story, OUT)
        print("run", run, "pages:", doc.page)
    print("OK", OUT)
