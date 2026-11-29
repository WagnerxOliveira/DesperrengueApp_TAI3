# -*- coding: utf-8 -*-
"""Estrutura do documento: capítulos, cabeçalhos, sumário e gerador do PDF."""
import json
import os
from reportlab.lib.pagesizes import A4, landscape
from reportlab.lib.units import cm
from reportlab.pdfgen import canvas as rl_canvas
from reportlab.platypus import (BaseDocTemplate, Frame, PageTemplate, NextPageTemplate, PageBreak, Paragraph,
                                Spacer, Flowable, KeepTogether, CondPageBreak)
from reportlab.platypus.tableofcontents import TableOfContents

from theme import *
from theme import _ps
import theme

# ----------------------------------------------------------------------------------------------
# Estrutura (ordem definitiva do documento)
# ----------------------------------------------------------------------------------------------
PARTS = [
    ("I", "O Projeto", "Por que o Desperrengue existe, como nasceu, em que acredita e que tipo de empresa é.",
     [("intro", "Introdução, motivação e objetivos"),
      ("historia", "A história do Desperrengue"),
      ("identidade", "Missão, visão, valores e ODS"),
      ("empresa", "Elementos essenciais da empresa"),
      ("startup", "O Desperrengue como startup")]),
    ("II", "Problema, Pesquisa e Mercado", "A dor real, as evidências coletadas em campo, quem são as pessoas e quão grande é a oportunidade.",
     [("problema", "O problema e as dores do mercado"),
      ("pesquisa_plano", "Planejamento da pesquisa"),
      ("pesquisa_result", "Resultados da pesquisa"),
      ("publico", "Público-alvo e personas"),
      ("empatia", "Mapa de empatia"),
      ("mercado", "Oportunidade e potencial de mercado")]),
    ("III", "Solução e Proposta de Valor", "Como o Desperrengue resolve cada dor e por que é diferente de tudo o que existe.",
     [("vp", "Canvas de Proposta de Valor"),
      ("solucao", "A solução e seus diferenciais"),
      ("ambientes", "Análise de ambientes: PESTEL, Cinco Forças e SWOT")]),
    ("IV", "Modelo de Negócio", "Como o negócio cria, entrega e captura valor — nos formatos Business Model Canvas e Lean Canvas.",
     [("bmc", "Business Model Canvas (BMC)"),
      ("custos_receitas", "Estrutura de custos e fontes de receita"),
      ("lean", "Lean Canvas (resumo)")]),
    ("V", "Produto: MVP, Protótipo e Validação", "O que já foi construído, como se parece, como foi validado e o que o produto precisa fazer (requisitos).",
     [("mvp", "Escopo do MVP e visão geral do produto"),
      ("prototipo", "Protótipo e telas do aplicativo"),
      ("validacao", "Validação da proposta de valor e interação com o público"),
      ("rf", "Requisitos funcionais"),
      ("rnf", "Requisitos não funcionais"),
      ("regras", "Regras de negócio normativas"),
      ("us", "Histórias de usuário e backlog"),
      ("uc", "Diagrama de casos de uso"),
      ("jornadas", "Jornadas completas por perfil")]),
    ("VI", "Arquitetura e Técnica", "Como o sistema é construído, protegido e testado.",
     [("arquitetura", "Arquitetura de software e decisões arquiteturais"),
      ("dados", "Dados, banco relacional e integrações"),
      ("seguranca", "Segurança, antifraude, KYC e custódia"),
      ("qualidade", "Qualidade e testes")]),
    ("VII", "Marketing e Go-to-Market", "Como o Desperrengue chega ao mercado e conquista os dois lados da plataforma.",
     [("gtm", "Estratégia de entrada no mercado"),
      ("funil", "Funil de vendas e jornada do cliente"),
      ("mktdigital", "Ferramentas de marketing digital e canais")]),
    ("VIII", "Financeiro", "Quanto custa, como se cobra, quanto se paga de imposto e quanto se espera ganhar.",
     [("preco", "Modelo e estratégia de precificação"),
      ("tributos", "Tributos e regime tributário"),
      ("unit", "Economia unitária (unit economics)"),
      ("projecao", "Projeção de vendas, lucros e fluxo de caixa"),
      ("bsc", "Indicadores e Balanced Scorecard")]),
    ("IX", "Jurídico e Governança", "A empresa, os contratos, a privacidade e os riscos.",
     [("societario", "Estrutura societária e abertura da empresa"),
      ("termos", "Termos de uso e cláusula-mandato"),
      ("lgpd", "Privacidade e proteção de dados (LGPD)"),
      ("riscos", "Riscos, conformidade e plano de contingência")]),
    ("X", "Gestão do Aplicativo e Guia do Usuário", "Como o app é operado no dia a dia e como cada usuário o utiliza.",
     [("gestao", "Gestão e operação do aplicativo"),
      ("guia", "Guia rápido do usuário e perguntas frequentes")]),
    ("XI", "Futuro", "Para onde o projeto vai e o que ainda precisa ser feito.",
     [("roadmap", "Roadmap e visão de futuro"),
      ("conclusao", "Conclusão")]),
]

CH_NUM = {}
CH_TITLE = {}
CH_PART = {}
_n = 0
for pi, (roman, ptitle, pdesc, chs) in enumerate(PARTS):
    for cid, ctitle in chs:
        _n += 1
        CH_NUM[cid] = _n
        CH_TITLE[cid] = ctitle
        CH_PART[cid] = roman
TOTAL_CHAPTERS = _n

PAGES = {}        # id -> página
HEAD_AT = {}      # página -> (rótulo do cabeçalho)
PAGE_PATH = os.path.join(os.path.dirname(__file__), "..", "pages.json")
if os.path.exists(PAGE_PATH):
    try:
        PAGES.update(json.load(open(PAGE_PATH, encoding="utf-8")))
    except Exception:
        pass


def newpage():
    """Quebra de página que não gera página em branco quando já estamos no topo."""
    return CondPageBreak(PH - MARGIN_TOP - MARGIN_BOT - 40)


def R(cid):
    """Referência cruzada a um capítulo (com link interno)."""
    if os.environ.get("NOLINK"):
        return "Cap. %d" % CH_NUM[cid]
    return '<a href="#ch_%s">Cap. %d</a>' % (cid, CH_NUM[cid])


def RT(cid):
    if os.environ.get("NOLINK"):
        return "Cap. %d (%s)" % (CH_NUM[cid], CH_TITLE[cid])
    return '<a href="#ch_%s">Cap. %d (%s)</a>' % (cid, CH_NUM[cid], CH_TITLE[cid])


class LazyP(Flowable):
    """Parágrafo calculado só na hora de desenhar (usa páginas já conhecidas)."""
    def __init__(self, fn, style="tc"):
        super().__init__()
        self.fn = fn
        self.style = style

    def wrap(self, aw, ah):
        self.p = Paragraph(self.fn(), S[self.style])
        return self.p.wrap(aw, ah)

    def draw(self):
        self.p.drawOn(self.canv, 0, 0)


def pageof(*cids):
    def fn():
        out = []
        for c in cids:
            pg = PAGES.get("ch_" + c)
            out.append("%s (p. %s)" % (R(c), pg if pg else "?"))
        return "; ".join(out)
    return LazyP(fn)


# ----------------------------------------------------------------------------------------------
# Cabeçalhos
# ----------------------------------------------------------------------------------------------
class Head(Paragraph):
    def __init__(self, text, level, key, plain=None, style="h1", label=None):
        st = S[style] if isinstance(style, str) else style
        super().__init__(text, st)
        self.level = level
        self.key = key
        self.toc_text = plain or text
        self.label = label


def chapter(cid, resumo=None):
    """Abre um capítulo (nova página) com rótulo, título e (opcional) caixa 'Em resumo'."""
    n = CH_NUM[cid]
    title = CH_TITLE[cid]
    out = [newpage()]
    out.append(Paragraph("PARTE %s  ·  CAPÍTULO %d" % (CH_PART[cid], n), S["h1label"]))
    out.append(Head(title, 1, "ch_" + cid, plain="%d.  %s" % (n, title), style="h1", label="Cap. %d · %s" % (n, title)))
    out.append(Rule(thickness=1.6, space=3))
    out.append(Spacer(1, 6))
    if resumo:
        out.append(callout("Em resumo", resumo, "resumo"))
    return out


_sec_counters = {}


def sec(cid, text, level=2):
    """Título de seção numerado: N.M"""
    c = _sec_counters.get(cid, 0) + 1
    _sec_counters[cid] = c
    label = "%d.%d  %s" % (CH_NUM[cid], c, text)
    key = "sec_%s_%d" % (cid, c)
    return Head(label, 2, key, plain=label, style="h2")


def reset_sections():
    _sec_counters.clear()


def h3(text):
    return Paragraph(text, S["h3"])


def h4(text):
    return Paragraph(text, S["h4"])


def front_head(text, key):
    out = [newpage()]
    out.append(Head(text, 0, key, plain=text, style="h1", label=text))
    out.append(Rule(thickness=1.6, space=3))
    out.append(Spacer(1, 8))
    return out


def part_page(idx):
    roman, ptitle, pdesc, chs = PARTS[idx]
    out = [NextPageTemplate("part"), newpage()]
    out.append(Spacer(1, 5.2 * cm))
    out.append(Paragraph("PARTE %s" % roman, _ps("pl", fontName="Body-Bold", fontSize=16, leading=20, textColor=MID)))
    out.append(Head(ptitle, 0, "part_" + roman, plain="PARTE %s — %s" % (roman, ptitle),
                    style=_ps("pt", fontName="Body-Bold", fontSize=34, leading=39, spaceAfter=14),
                    label="Parte %s · %s" % (roman, ptitle)))
    out.append(Rule(width=5 * cm, thickness=3, space=2))
    out.append(Spacer(1, 10))
    out.append(Paragraph(pdesc, _ps("pd", fontSize=14, leading=20, textColor=DARK, spaceAfter=18)))
    out.append(Paragraph("<b>Capítulos desta parte</b>", S["h4"]))
    for cid, ctitle in chs:
        out.append(Paragraph("%d.&nbsp;&nbsp;%s" % (CH_NUM[cid], ctitle), _ps("pc", fontSize=11.5, leading=16, spaceAfter=2)))
    out.append(NextPageTemplate("main"))
    return out


# ----------------------------------------------------------------------------------------------
# Listas (sumário / figuras / tabelas)
# ----------------------------------------------------------------------------------------------
class ListOf(TableOfContents):
    def __init__(self, kind, **kw):
        super().__init__(**kw)
        self.kind = kind

    def notify(self, kind, stuff):
        if kind == self.kind:
            self.addEntry(*stuff)


def make_toc():
    toc = TableOfContents(dotsMinLevel=0)
    toc.levelStyles = [S["toc0"], S["toc1"], S["toc2"]]
    return toc


def make_list(kind):
    lo = ListOf(kind, dotsMinLevel=0)
    lo.levelStyles = [S["lof"]]
    return lo


# ----------------------------------------------------------------------------------------------
# Canvas com "Página X de Y" + cabeçalho/rodapé
# ----------------------------------------------------------------------------------------------
DOC_VERSION = "Versão 1.0 — novembro de 2026"


class NumberedCanvas(rl_canvas.Canvas):
    def __init__(self, *a, **k):
        super().__init__(*a, **k)
        self._saved = []
        self.kind = "main"

    def showPage(self):
        self._saved.append(dict(self.__dict__))
        self._startPage()

    def save(self):
        total = len(self._saved)
        for st in self._saved:
            self.__dict__.update(st)
            self._decorate(total)
            super().showPage()
        super().save()

    def _decorate(self, total):
        kind = self.__dict__.get("kind", "main")
        pg = self._pageNumber
        if kind == "cover":
            return
        W, H = (LPW, LPH) if kind == "land" else (PW, PH)
        mx = 1.6 * cm if kind == "land" else MARGIN_X
        self.setStrokeColor(RULE)
        self.setLineWidth(0.6)
        self.setFillColor(MID)
        self.setFont("Body", 8.5)
        # rodapé
        self.line(mx, 1.5 * cm, W - mx, 1.5 * cm)
        self.drawString(mx, 1.0 * cm, "DESPERRENGUE  ·  Documento Mestre do Projeto  ·  " + DOC_VERSION)
        self.drawRightString(W - mx, 1.0 * cm, "Página %d de %d" % (pg, total))
        if kind in ("main", "land", "front"):
            # cabeçalho
            label = ""
            for p in sorted(HEAD_AT):
                if p <= pg:
                    label = HEAD_AT[p]
            self.setFont("Body-Bold", 8.5)
            self.drawString(mx, H - 1.35 * cm, "DESPERRENGUE")
            self.setFont("Body", 8.5)
            lab = label if len(label) < 95 else label[:92] + "…"
            self.drawRightString(W - mx, H - 1.35 * cm, lab)
            self.line(mx, H - 1.55 * cm, W - mx, H - 1.55 * cm)


def _mark(kind):
    def f(canv, doc):
        canv.kind = kind
    return f


class MasterDoc(BaseDocTemplate):
    def __init__(self, filename, **kw):
        super().__init__(filename, pagesize=A4, title="Desperrengue — Documento Mestre do Projeto",
                         author="Equipe Desperrengue (Alex, Gabriel Araújo, Wagner Oliveira, Washington Freitas)",
                         subject="Plano de negócios, produto, arquitetura, jurídico, finanças e gestão",
                         keywords="Desperrengue, plano de negócios, MVP, requisitos, Lean Canvas, BMC", **kw)
        fr_main = Frame(MARGIN_X, MARGIN_BOT, CONTENT_W, PH - MARGIN_TOP - MARGIN_BOT, id="fmain",
                        leftPadding=0, rightPadding=0, topPadding=0, bottomPadding=0)
        fr_cover = Frame(2.2 * cm, 2.2 * cm, PW - 4.4 * cm, PH - 4.4 * cm, id="fcover", leftPadding=0,
                         rightPadding=0, topPadding=0, bottomPadding=0)
        fr_land = Frame(1.6 * cm, 2.0 * cm, LPW - 3.2 * cm, LPH - 2.0 * cm - 2.0 * cm, id="fland", leftPadding=0,
                        rightPadding=0, topPadding=0, bottomPadding=0)
        fr_part = Frame(MARGIN_X + 0.5 * cm, MARGIN_BOT, CONTENT_W - 1 * cm, PH - 2 * cm - MARGIN_BOT, id="fpart",
                        leftPadding=0, rightPadding=0, topPadding=0, bottomPadding=0)
        self.addPageTemplates([
            PageTemplate("cover", frames=[fr_cover], onPage=_mark("cover"), pagesize=A4),
            PageTemplate("main", frames=[fr_main], onPage=_mark("main"), pagesize=A4),
            PageTemplate("land", frames=[fr_land], onPage=_mark("land"), pagesize=landscape(A4)),
            PageTemplate("part", frames=[fr_part], onPage=_mark("part"), pagesize=A4),
        ])

    def beforeDocument(self):
        HEAD_AT.clear()

    def afterFlowable(self, fl):
        if isinstance(fl, Head):
            self.canv.bookmarkPage(fl.key)
            lvl = fl.level
            self.canv.addOutlineEntry(fl.toc_text, fl.key, level=lvl, closed=(lvl >= 1))
            if lvl <= 1:
                self.notify("TOCEntry", (lvl, fl.toc_text, self.page, fl.key))
            PAGES[fl.key] = self.page
            if lvl <= 1 and fl.label:
                HEAD_AT[self.page] = fl.label
        elif isinstance(fl, (Caption, FigureBlock)):
            if isinstance(fl, FigureBlock):
                fl = fl.caption
            self.canv.bookmarkPage(fl.key)
            self.notify("LOFEntry" if fl.kind == "fig" else "LOTEntry",
                        (0, ("Figura %d — " if fl.kind == "fig" else "Tabela %d — ") % fl.num + fl.plain,
                         self.page, fl.key))


def build_pdf(story, path):
    doc = MasterDoc(path)
    doc.multiBuild(story, canvasmaker=NumberedCanvas)
    json.dump(PAGES, open(PAGE_PATH, "w", encoding="utf-8"), ensure_ascii=False, indent=0)
    return doc
