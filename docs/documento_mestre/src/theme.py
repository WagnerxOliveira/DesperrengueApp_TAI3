# -*- coding: utf-8 -*-
"""Tema, estilos e componentes do Documento Mestre Desperrengue (somente tons de cinza)."""
from reportlab.lib import colors
from reportlab.lib.enums import TA_LEFT, TA_CENTER, TA_RIGHT
from reportlab.lib.pagesizes import A4, landscape
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.units import cm, mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (Flowable, KeepTogether, Paragraph, Spacer, Table, TableStyle,
                                ListFlowable, ListItem, PageBreak, Image, CondPageBreak)
from reportlab.platypus.tableofcontents import TableOfContents

FONT_DIR = r"C:\Windows\Fonts"
pdfmetrics.registerFont(TTFont("Body", FONT_DIR + r"\arial.ttf"))
pdfmetrics.registerFont(TTFont("Body-Bold", FONT_DIR + r"\arialbd.ttf"))
pdfmetrics.registerFont(TTFont("Body-Italic", FONT_DIR + r"\ariali.ttf"))
pdfmetrics.registerFont(TTFont("Body-BoldItalic", FONT_DIR + r"\arialbi.ttf"))
pdfmetrics.registerFontFamily("Body", normal="Body", bold="Body-Bold", italic="Body-Italic",
                              boldItalic="Body-BoldItalic")
pdfmetrics.registerFont(TTFont("Mono", FONT_DIR + r"\consola.ttf"))
pdfmetrics.registerFont(TTFont("Mono-Bold", FONT_DIR + r"\consolab.ttf"))
pdfmetrics.registerFontFamily("Mono", normal="Mono", bold="Mono-Bold", italic="Mono", boldItalic="Mono-Bold")

# ---- paleta (cinza) ----
BLACK = colors.HexColor("#111111")
DARK = colors.HexColor("#2B2B2B")
MID = colors.HexColor("#5C5C5C")
SOFT = colors.HexColor("#8C8C8C")
RULE = colors.HexColor("#B5B5B5")
LIGHT = colors.HexColor("#DADADA")
PALE = colors.white
ZEBRA = colors.white
WHITE = colors.white

PAGE = A4
PW, PH = A4
LPW, LPH = landscape(A4)
MARGIN_X = 2.0 * cm
MARGIN_TOP = 2.3 * cm
MARGIN_BOT = 2.1 * cm
CONTENT_W = PW - 2 * MARGIN_X          # ~17 cm
LCONTENT_W = LPW - 2 * 1.6 * cm

# ---- estilos ----
def _ps(name, **kw):
    base = dict(fontName="Body", fontSize=10.5, leading=15, textColor=BLACK, alignment=TA_LEFT,
                spaceAfter=6, spaceBefore=0)
    base.update(kw)
    return ParagraphStyle(name, **base)

S = {}
S["body"] = _ps("body")
S["bodyj"] = _ps("bodyj", alignment=4)
S["lead"] = _ps("lead", fontSize=12, leading=17.5, textColor=DARK, spaceAfter=8)
S["h1"] = _ps("H1", fontName="Body-Bold", fontSize=23, leading=27, spaceAfter=10, spaceBefore=0)
S["h1label"] = _ps("H1label", fontName="Body-Bold", fontSize=10, leading=12, textColor=MID, spaceAfter=2)
S["h2"] = _ps("H2", fontName="Body-Bold", fontSize=14.5, leading=18, spaceBefore=14, spaceAfter=6, keepWithNext=1)
S["h3"] = _ps("H3", fontName="Body-Bold", fontSize=12, leading=15.5, spaceBefore=10, spaceAfter=4, textColor=DARK, keepWithNext=1)
S["h4"] = _ps("h4", fontName="Body-Bold", fontSize=10.5, leading=14, spaceBefore=6, spaceAfter=2, textColor=MID)
S["small"] = _ps("small", fontSize=9, leading=12, textColor=MID)
S["caption"] = _ps("Caption", fontName="Body-Italic", fontSize=9, leading=12, textColor=MID, alignment=TA_CENTER,
                   spaceBefore=3, spaceAfter=10)
S["tcaption"] = _ps("TCaption", fontName="Body-Bold", fontSize=9.5, leading=12.5, textColor=DARK, spaceBefore=8,
                    spaceAfter=4, keepWithNext=1)
S["tc"] = _ps("tc", fontSize=9.3, leading=12, spaceAfter=0)
S["tcb"] = _ps("tcb", fontName="Body-Bold", fontSize=9.3, leading=12, spaceAfter=0)
S["tcc"] = _ps("tcc", fontSize=9.3, leading=12, spaceAfter=0, alignment=TA_CENTER)
S["tcr"] = _ps("tcr", fontSize=9.3, leading=12, spaceAfter=0, alignment=TA_RIGHT)
S["th"] = _ps("th", fontName="Body-Bold", fontSize=9.3, leading=12, textColor=BLACK, spaceAfter=0)
S["thc"] = _ps("thc", fontName="Body-Bold", fontSize=9.3, leading=12, textColor=BLACK, spaceAfter=0, alignment=TA_CENTER)
S["code"] = _ps("code", fontName="Mono", fontSize=9, leading=12, backColor=PALE, borderPadding=4, spaceAfter=8)
S["bullet"] = _ps("bullet", spaceAfter=3)
S["coverT"] = _ps("coverT", fontName="Body-Bold", fontSize=44, leading=48, alignment=TA_LEFT, textColor=BLACK)
S["coverS"] = _ps("coverS", fontSize=17, leading=23, textColor=DARK)
S["toc0"] = _ps("toc0", fontName="Body-Bold", fontSize=11, leading=14, spaceBefore=6, spaceAfter=1, leftIndent=0)
S["toc1"] = _ps("toc1", fontSize=10.2, leading=13.2, spaceBefore=0, spaceAfter=0, leftIndent=14)
S["toc2"] = _ps("toc2", fontSize=9.5, leading=12, textColor=MID, leftIndent=34)
S["lof"] = _ps("lof", fontSize=9.4, leading=12.2, spaceAfter=0, leftIndent=0)


def P(text, style="body"):
    return Paragraph(text, S[style] if isinstance(style, str) else style)


def sp(h=6):
    return Spacer(1, h)


def bullets(items, style="bullet", left=14, size=None):
    st = S[style]
    lis = [ListItem(Paragraph(t, st), leftIndent=left, bulletColor=BLACK) for t in items]
    return ListFlowable(lis, bulletType="bullet", start="•", leftIndent=left, bulletFontSize=10,
                        bulletOffsetY=0, spaceAfter=6)


def numbered(items, left=18):
    lis = [ListItem(Paragraph(t, S["bullet"]), leftIndent=left) for t in items]
    return ListFlowable(lis, bulletType="1", bulletFormat="%s.", leftIndent=left, bulletFontName="Body-Bold",
                        spaceAfter=6)


def _cell(x, style, fs=None):
    if isinstance(x, (Flowable, list)):
        return x
    st = S[style]
    if fs:
        st = ParagraphStyle(st.name + "_fs%s" % fs, parent=st, fontSize=fs, leading=fs * 1.28)
    return Paragraph(str(x), st)


def tbl(data, widths, header=True, zebra=True, align=None, bold_first_col=False, fs=None, pad=4,
        header_rows=1, valign="TOP", extra=None, repeat=True):
    """Tabela com quebra automática de linha. 'widths' em pontos ou frações (somam 1)."""
    if widths and sum(widths) <= 1.01:
        widths = [w * CONTENT_W for w in widths]
    rows = []
    for ri, row in enumerate(data):
        is_head = header and ri < header_rows
        r = []
        for ci, x in enumerate(row):
            if is_head:
                st = "thc" if (align and align[ci] == "C") else "th"
            elif bold_first_col and ci == 0:
                st = "tcb"
            elif align and align[ci] == "C":
                st = "tcc"
            elif align and align[ci] == "R":
                st = "tcr"
            else:
                st = "tc"
            r.append(_cell(x, st, fs))
        rows.append(r)
    t = Table(rows, colWidths=widths, repeatRows=header_rows if (header and repeat) else 0, hAlign="LEFT")
    cmds = [("VALIGN", (0, 0), (-1, -1), valign),
            ("LEFTPADDING", (0, 0), (-1, -1), pad + 1), ("RIGHTPADDING", (0, 0), (-1, -1), pad + 1),
            ("TOPPADDING", (0, 0), (-1, -1), pad), ("BOTTOMPADDING", (0, 0), (-1, -1), pad),
            ("LINEBELOW", (0, 0), (-1, -1), 0.4, RULE),
            ("BOX", (0, 0), (-1, -1), 0.8, DARK)]
    if header:
        cmds += [("BACKGROUND", (0, 0), (-1, header_rows - 1), WHITE),
                 ("LINEABOVE", (0, 0), (-1, 0), 1.5, BLACK),
                 ("LINEBELOW", (0, header_rows - 1), (-1, header_rows - 1), 1.2, BLACK)]
    if zebra:
        for i in range(header_rows if header else 0, len(rows)):
            if (i - (header_rows if header else 0)) % 2 == 1:
                cmds.append(("BACKGROUND", (0, i), (-1, i), ZEBRA))
    if extra:
        cmds += extra
    t.setStyle(TableStyle(cmds))
    return t


class Rule(Flowable):
    def __init__(self, width=None, thickness=1.2, color=BLACK, space=4):
        super().__init__()
        self.w = width
        self.t = thickness
        self.c = color
        self.space = space

    def wrap(self, aw, ah):
        self.aw = self.w or aw
        return self.aw, self.t + 2 * self.space

    def draw(self):
        self.canv.setStrokeColor(self.c)
        self.canv.setLineWidth(self.t)
        self.canv.line(0, self.space, self.aw, self.space)


def callout(title, content, kind="resumo", width=None):
    """Caixa de destaque. kind: resumo | atencao | premissa | exemplo | formula"""
    width = width or CONTENT_W
    inner = []
    if title:
        inner.append(Paragraph("<b>%s</b>" % title.upper(), _ps("cl", fontName="Body-Bold", fontSize=8.8, leading=11,
                                                              textColor=MID, spaceAfter=2)))
    if isinstance(content, (list, tuple)) and content and not isinstance(content[0], Flowable):
        inner.append(bullets(list(content)))
    elif isinstance(content, (list, tuple)):
        inner.extend(content)
    elif isinstance(content, str):
        inner.append(Paragraph(content, _ps("clb", fontSize=10.3, leading=14.5, spaceAfter=2)))
    else:
        inner.append(content)
    t = Table([[inner]], colWidths=[width])
    base = [("LEFTPADDING", (0, 0), (-1, -1), 11), ("RIGHTPADDING", (0, 0), (-1, -1), 10),
            ("TOPPADDING", (0, 0), (-1, -1), 7), ("BOTTOMPADDING", (0, 0), (-1, -1), 7)]
    if kind == "resumo":
        base += [("BACKGROUND", (0, 0), (-1, -1), PALE), ("LINEBEFORE", (0, 0), (0, -1), 4, BLACK)]
    elif kind == "atencao":
        base += [("BOX", (0, 0), (-1, -1), 1.2, BLACK), ("LINEBEFORE", (0, 0), (0, -1), 5, BLACK),
                 ("BACKGROUND", (0, 0), (-1, -1), WHITE)]
    elif kind == "premissa":
        base += [("BOX", (0, 0), (-1, -1), 0.9, SOFT, None, (3, 2)), ("BACKGROUND", (0, 0), (-1, -1), ZEBRA)]
    elif kind == "exemplo":
        base += [("BACKGROUND", (0, 0), (-1, -1), WHITE), ("BOX", (0, 0), (-1, -1), 0.8, DARK),
                 ("LINEBEFORE", (0, 0), (0, -1), 2.5, MID)]
    elif kind == "formula":
        base += [("BACKGROUND", (0, 0), (-1, -1), PALE), ("BOX", (0, 0), (-1, -1), 0.6, RULE)]
    t.setStyle(TableStyle(base))
    return KeepTogether([t, Spacer(1, 8)]) if kind != "atencao_long" else t


def two_col(left, right, wl=0.5, gap=10):
    w = CONTENT_W
    lw = w * wl - gap / 2
    rw = w * (1 - wl) - gap / 2
    t = Table([[left, right]], colWidths=[lw, rw])
    t.setStyle(TableStyle([("VALIGN", (0, 0), (-1, -1), "TOP"), ("LEFTPADDING", (0, 0), (-1, -1), 0),
                           ("RIGHTPADDING", (0, 0), (0, 0), gap), ("RIGHTPADDING", (1, 0), (1, 0), 0)]))
    return t


# ---- numeração de legendas ----
COUNT = {"fig": 0, "tab": 0}


class Caption(Paragraph):
    def __init__(self, text, kind):
        COUNT[kind] += 1
        self.num = COUNT[kind]
        self.kind = kind
        self.plain = text
        label = "Figura" if kind == "fig" else "Tabela"
        if kind == "fig":
            super().__init__("<b>%s %d</b> — %s" % (label, self.num, text), S["caption"])
        else:
            super().__init__("<b>%s %d</b> — %s" % (label, self.num, text), S["tcaption"])
        self.key = "%s%d" % (kind, self.num)


def reset_counts():
    COUNT["fig"] = 0
    COUNT["tab"] = 0


class FigureBlock(Flowable):
    """Figura + legenda como um bloco indivisível que NÃO é KeepTogether
    (assim um título anterior com keepWithNext permanece junto da figura)."""
    def __init__(self, flow, caption_flow, gap=2):
        super().__init__()
        self.flow = flow
        self.caption = caption_flow
        self.gap = gap
        self.keepWithNext = 0

    def wrap(self, aw, ah):
        self.aw = aw
        w1, h1 = self.flow.wrap(aw, ah)
        w2, h2 = self.caption.wrap(aw, ah)
        self.h1, self.h2 = h1, h2
        self.w1 = w1
        self.width = aw
        self.height = h1 + self.gap + h2
        return aw, self.height

    def draw(self):
        c = self.canv
        self.caption.drawOn(c, 0, 0)
        ha = getattr(self.flow, 'hAlign', 'LEFT')
        x = (self.aw - self.w1) / 2.0 if ha == 'CENTER' else ((self.aw - self.w1) if ha == 'RIGHT' else 0)
        self.flow.drawOn(c, x, self.h2 + self.gap)


def figure(flow, caption, keep=True):
    c = Caption(caption, "fig")
    if keep:
        return FigureBlock(flow, c)
    return [flow, c]


def table_with_caption(caption, tbl_flow):
    c = Caption(caption, "tab")
    return [c, tbl_flow, Spacer(1, 8)]


class ScaledImage(Flowable):
    def __init__(self, path, width, height=None):
        super().__init__()
        from PIL import Image as PILImage
        im = PILImage.open(path)
        self.iw, self.ih = im.size
        self.path = path
        self.width = width
        self.height = height or width * self.ih / self.iw

    def wrap(self, aw, ah):
        return self.width, self.height

    def draw(self):
        self.canv.drawImage(self.path, 0, 0, self.width, self.height)
