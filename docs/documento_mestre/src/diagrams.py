# -*- coding: utf-8 -*-
"""Diagramas vetoriais (tons de cinza) do Documento Mestre."""
import math
import re
from reportlab.lib import colors
from reportlab.lib.utils import simpleSplit
from reportlab.platypus import Flowable
from reportlab.pdfbase.pdfmetrics import stringWidth

from theme import (BLACK, DARK, MID, SOFT, RULE, LIGHT, PALE, ZEBRA, WHITE, CONTENT_W, LCONTENT_W, cm)

FONT = "Body"
FONTB = "Body-Bold"
FONTI = "Body-Italic"


# ------------------------------------------------------------------------------------------------
# utilidades de desenho
# ------------------------------------------------------------------------------------------------
def _lines_for(text, font, size, w):
    out = []
    for para in str(text).split("\n"):
        if para.strip() == "":
            out.append("")
            continue
        out.extend(simpleSplit(para, font, size, w))
    return out


def fit(text, font, size, minsize, w, h, lead=1.18):
    s = size
    while True:
        lines = _lines_for(text, font, s, w)
        need = len(lines) * s * lead
        if need <= h or s <= minsize:
            return lines, s
        s -= 0.25


def _runs(text):
    paras = []
    for para in str(text).split("\n"):
        bold = False
        words = []
        for tok in re.split(r"(</?b>)", para):
            if tok == "<b>":
                bold = True
            elif tok == "</b>":
                bold = False
            else:
                for wd in tok.split(" "):
                    if wd != "":
                        words.append((wd, bold))
        paras.append(words)
    return paras


def rich_layout(text, size, w, base_bold=False):
    bf = FONTB
    nf = FONTB if base_bold else FONT
    space = stringWidth(" ", nf, size)
    lines = []
    for words in _runs(text):
        if not words:
            lines.append([])
            continue
        cur = []
        curw = 0
        for wd, b in words:
            f = bf if (b or base_bold) else nf
            ww = stringWidth(wd, f, size)
            if cur and curw + space + ww > w:
                lines.append(cur)
                cur = []
                curw = 0
            if cur:
                curw += space
            cur.append((wd, b or base_bold))
            curw += ww
        lines.append(cur)
    return lines


def _line_width(line, size, base_bold=False):
    nf = FONTB if base_bold else FONT
    sp_ = stringWidth(" ", nf, size)
    tot = 0
    for i, (wd, b) in enumerate(line):
        tot += stringWidth(wd, FONTB if b else nf, size) + (sp_ if i else 0)
    return tot


def box(c, x, y, w, h, text="", size=9, minsize=7.2, bold=False, fill=None, stroke=DARK, lw=0.8, r=0,
        align="center", valign="middle", color=BLACK, pad=4, dash=None, lead=1.18, font=None):
    if fill is not None and fill != WHITE:
        if fill in (DARK, BLACK) or color == WHITE:
            lw = max(lw, 1.5)
            bold = True
        fill = WHITE
        if stroke is None:
            stroke = BLACK
    if color == WHITE:
        color = BLACK
    c.saveState()
    if dash:
        c.setDash(*dash)
    c.setLineWidth(lw)
    if fill is not None:
        c.setFillColor(fill)
    if stroke is not None:
        c.setStrokeColor(stroke)
    if r:
        c.roundRect(x, y, w, h, r, stroke=1 if stroke is not None else 0, fill=1 if fill is not None else 0)
    else:
        c.rect(x, y, w, h, stroke=1 if stroke is not None else 0, fill=1 if fill is not None else 0)
    c.restoreState()
    if text:
        s = size
        while True:
            lines = rich_layout(text, s, w - 2 * pad, bold)
            if len(lines) * s * lead <= h - 2 * pad or s <= minsize:
                break
            s -= 0.25
        c.saveState()
        c.setFillColor(color)
        total = len(lines) * s * lead
        if valign == "middle":
            ty = y + h / 2 + total / 2 - s * 0.82
        elif valign == "top":
            ty = y + h - pad - s * 0.82
        else:
            ty = y + pad + total - s * 0.82
        nf = FONTB if bold else FONT
        sp_ = stringWidth(" ", nf, s)
        for ln in lines:
            lw_ = _line_width(ln, s, bold)
            if align == "center":
                tx = x + w / 2 - lw_ / 2
            elif align == "left":
                tx = x + pad
            else:
                tx = x + w - pad - lw_
            for i, (wd, b) in enumerate(ln):
                f = FONTB if b else nf
                c.setFont(f, s)
                if i:
                    tx += sp_
                c.drawString(tx, ty, wd)
                tx += stringWidth(wd, f, s)
            ty -= s * lead
        c.restoreState()


def label(c, x, y, text, size=9, bold=False, align="left", color=BLACK, font=None):
    c.saveState()
    c.setFillColor(color)
    c.setFont(font or (FONTB if bold else FONT), size)
    if align == "center":
        c.drawCentredString(x, y, text)
    elif align == "right":
        c.drawRightString(x, y, text)
    else:
        c.drawString(x, y, text)
    c.restoreState()


def arrow(c, x1, y1, x2, y2, lw=1.1, dash=None, head=5.5, color=DARK, both=False):
    c.saveState()
    c.setStrokeColor(color)
    c.setFillColor(color)
    c.setLineWidth(lw)
    if dash:
        c.setDash(*dash)
    ang = math.atan2(y2 - y1, x2 - x1)
    # encurta para a ponta da seta
    ex, ey = x2 - head * 0.6 * math.cos(ang), y2 - head * 0.6 * math.sin(ang)
    c.line(x1, y1, ex, ey)
    c.setDash()
    def tip(x, y, a):
        p = c.beginPath()
        p.moveTo(x, y)
        p.lineTo(x - head * math.cos(a - 0.4), y - head * math.sin(a - 0.4))
        p.lineTo(x - head * math.cos(a + 0.4), y - head * math.sin(a + 0.4))
        p.close()
        c.drawPath(p, fill=1, stroke=0)
    tip(x2, y2, ang)
    if both:
        tip(x1, y1, ang + math.pi)
    c.restoreState()


def hatch(c, x, y, w, h, spacing=4, angle=45, color=SOFT, lw=0.5):
    c.saveState()
    p = c.beginPath()
    p.rect(x, y, w, h)
    c.clipPath(p, stroke=0, fill=0)
    c.setStrokeColor(color)
    c.setLineWidth(lw)
    n = int((w + h) / spacing) + 2
    for i in range(n):
        off = i * spacing
        if angle == 45:
            c.line(x + off - h, y, x + off, y + h)
        else:
            c.line(x + off, y, x + off - h, y + h)
    c.restoreState()


def dots(c, x, y, w, h, spacing=4, color=SOFT):
    c.saveState()
    p = c.beginPath()
    p.rect(x, y, w, h)
    c.clipPath(p, stroke=0, fill=0)
    c.setFillColor(color)
    yy = y + 2
    while yy < y + h:
        xx = x + 2 + (spacing / 2 if int((yy - y) / spacing) % 2 else 0)
        while xx < x + w:
            c.circle(xx, yy, 0.6, stroke=0, fill=1)
            xx += spacing
        yy += spacing
    c.restoreState()


def fill_pattern(c, x, y, w, h, kind, stroke=DARK):
    """kind: 0 branco, 1 cinza claro, 2 cinza médio, 3 preto, 4 hachura, 5 pontos, 6 hachura cruzada"""
    c.saveState()
    c.setLineWidth(0.8)
    c.setStrokeColor(stroke)
    if kind == 0:
        c.setFillColor(WHITE)
    elif kind == 1:
        c.setFillColor(LIGHT)
    elif kind == 2:
        c.setFillColor(SOFT)
    elif kind == 3:
        c.setFillColor(DARK)
    else:
        c.setFillColor(WHITE)
    c.rect(x, y, w, h, stroke=1, fill=1)
    c.restoreState()
    if kind == 4:
        hatch(c, x, y, w, h, 4, 45, MID)
    elif kind == 5:
        dots(c, x, y, w, h, 4, MID)
    elif kind == 6:
        hatch(c, x, y, w, h, 4, 45, MID)
        hatch(c, x, y, w, h, 4, 135, MID)


class Diagram(Flowable):
    def __init__(self, width, height):
        super().__init__()
        self.width = width
        self.height = height

    def wrap(self, aw, ah):
        return self.width, self.height

    def draw(self):
        self.paint(self.canv)

    def paint(self, c):
        pass


# ------------------------------------------------------------------------------------------------
# 1. Linha do tempo da história
# ------------------------------------------------------------------------------------------------
class Timeline(Diagram):
    def __init__(self, events, width=CONTENT_W, height=330):
        super().__init__(width, height)
        self.events = events

    def paint(self, c):
        W, H = self.width, self.height
        mid = H / 2
        c.setStrokeColor(DARK)
        c.setLineWidth(3)
        c.line(10, mid, W - 10, mid)
        n = len(self.events)
        step = (W - 40) / (n - 1) if n > 1 else 0
        bw = min(118, step * 1.9)
        for i, (date, title, desc) in enumerate(self.events):
            x = 20 + i * step
            up = (i % 2 == 0)
            c.setFillColor(WHITE)
            c.setStrokeColor(DARK)
            c.setLineWidth(2)
            c.circle(x, mid, 5.5, stroke=1, fill=1)
            by = mid + 18 if up else mid - 18 - 112
            bx = min(max(x - bw / 2, 0), W - bw)
            c.setStrokeColor(RULE)
            c.setLineWidth(0.8)
            c.line(x, mid + (5.5 if up else -5.5), x, by if not up else by)
            box(c, bx, by, bw, 112, "", fill=PALE if up else WHITE, stroke=DARK, lw=0.7)
            c.saveState()
            c.setFillColor(BLACK)
            c.setFont(FONTB, 8.6)
            c.drawString(bx + 5, by + 112 - 12, date)
            c.restoreState()
            lines, s = fit(title, FONTB, 8.4, 7.2, bw - 10, 28)
            yy = by + 112 - 24
            c.setFont(FONTB, s)
            for ln in lines:
                c.drawString(bx + 5, yy, ln)
                yy -= s * 1.18
            lines, s = fit(desc, FONT, 7.7, 6.8, bw - 10, 112 - 34 - len(lines) * s * 1.18 + 10)
            yy -= 1
            c.setFont(FONT, s)
            c.setFillColor(DARK)
            for ln in lines:
                c.drawString(bx + 5, yy, ln)
                yy -= s * 1.18


# ------------------------------------------------------------------------------------------------
# 2. Mapa dores -> pilares
# ------------------------------------------------------------------------------------------------
class PainSolutionMap(Diagram):
    def __init__(self, rows, width=CONTENT_W, height=300, heads=("Dor (patologia)", "Causa", "Solução Desperrengue")):
        super().__init__(width, height)
        self.rows = rows
        self.heads = heads

    def paint(self, c):
        W, H = self.width, self.height
        n = len(self.rows)
        gap = 22
        cw = (W - 2 * gap) / 3
        rh = (H - 26) / n - 10
        for j, h in enumerate(self.heads):
            box(c, j * (cw + gap), H - 20, cw, 20, h.upper(), size=8.5, bold=True, fill=DARK, color=WHITE, stroke=DARK)
        for i, (a, b, d) in enumerate(self.rows):
            y = H - 26 - (i + 1) * (rh + 10) + 10
            box(c, 0, y, cw, rh, a, size=9, minsize=7.2, fill=PALE, stroke=DARK)
            box(c, cw + gap, y, cw, rh, b, size=9, minsize=7.2, fill=WHITE, stroke=DARK)
            box(c, 2 * (cw + gap), y, cw, rh, d, size=9, minsize=7.2, fill=WHITE, stroke=BLACK, lw=1.6)
            arrow(c, cw + 1, y + rh / 2, cw + gap - 1, y + rh / 2)
            arrow(c, 2 * cw + gap + 1, y + rh / 2, 2 * (cw + gap) - 1, y + rh / 2)


# ------------------------------------------------------------------------------------------------
# 3. Gráfico de barras horizontais
# ------------------------------------------------------------------------------------------------
class HBar(Diagram):
    def __init__(self, items, width=CONTENT_W, bar_h=20, gap=26, label_w=0.5, maxv=100, unit="%"):
        super().__init__(width, len(items) * (bar_h + gap) + 24)
        self.items = items
        self.bar_h = bar_h
        self.gap = gap
        self.label_w = label_w
        self.maxv = maxv
        self.unit = unit

    def paint(self, c):
        W, H = self.width, self.height
        lw = W * self.label_w
        bx = lw + 6
        bw = W - bx - 70
        y = H - 20
        # eixo
        c.setStrokeColor(RULE)
        c.setLineWidth(0.5)
        for t in (0, 25, 50, 75, 100):
            xx = bx + bw * t / self.maxv
            c.line(xx, 0, xx, H - 14)
            label(c, xx, H - 10, "%d%s" % (t, self.unit), 7.5, align="center", color=MID)
        for i, it in enumerate(self.items):
            name, val, extra, kind = it
            yy = y - i * (self.bar_h + self.gap) - self.bar_h
            lines, s = fit(name, FONT, 9, 7.5, lw, self.bar_h + self.gap - 4)
            tot = len(lines) * s * 1.15
            ty = yy + self.bar_h / 2 + tot / 2 - s * 0.85
            c.setFont(FONT, s)
            c.setFillColor(BLACK)
            for ln in lines:
                c.drawRightString(lw, ty, ln)
                ty -= s * 1.15
            fill_pattern(c, bx, yy, bw * val / self.maxv, self.bar_h, kind)
            label(c, bx + bw * val / self.maxv + 5, yy + 6, ("%.1f%s" % (val, self.unit)).replace(".", ",") + "  " + extra, 8.8, True)


# ------------------------------------------------------------------------------------------------
# 4. TAM / SAM / SOM
# ------------------------------------------------------------------------------------------------
class TamSamSom(Diagram):
    def __init__(self, width=CONTENT_W, height=250):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        left = W * 0.50
        # retângulos aninhados à esquerda
        layers = [("TAM", 0, LIGHT), ("SAM", 1, PALE), ("SOM", 2, WHITE)]
        for i, (nm, k, f) in enumerate(layers):
            inset = i * 26
            bw = left - 2 * inset
            bh = H - 2 * inset
            c.setFillColor(f)
            c.setStrokeColor(DARK)
            c.setLineWidth(1.2 if nm == "SOM" else 0.8)
            c.roundRect(inset, inset, bw, bh, 8, stroke=1, fill=1)
            label(c, inset + 10, inset + bh - 18, nm, 12, True)
        # textos à direita
        data = [
            ("TAM — Mercado total (Brasil)", "R$ 142,8 bi/ano", "42,0 mi de domicílios × R$ 3.400/ano de gasto médio com reparos e manutenção (premissa do projeto)."),
            ("SAM — Mercado endereçável", "R$ 38,4 bi/ano", "19,2 mi de domicílios em cidades com mais de 150 mil habitantes e uso de Pix × ticket R$ 320 × 6,25 serviços/ano."),
            ("SOM — Meta em 36 meses", "R$ 45,6 mi/ano de GMV", "25 polos urbanos, 142,5 mil serviços/ano (≈ 0,12% do SAM). Receita líquida estimada: R$ 4,23 mi/ano."),
        ]
        x = left + 20
        wtxt = W - x
        yy = H - 6
        for t, v, d in data:
            c.setFont(FONTB, 10.2)
            c.setFillColor(BLACK)
            c.drawString(x, yy - 10, t)
            c.setFont(FONTB, 15)
            c.drawString(x, yy - 30, v)
            lines = _lines_for(d, FONT, 8.8, wtxt)
            c.setFont(FONT, 8.8)
            c.setFillColor(DARK)
            ty = yy - 44
            for ln in lines:
                c.drawString(x, ty, ln)
                ty -= 11.2
            yy -= 84
        # setas de afunilamento
        c.setStrokeColor(RULE)


# ------------------------------------------------------------------------------------------------
# 5. Barra de divisão do pagamento (Smart Split)
# ------------------------------------------------------------------------------------------------
class SplitBars(Diagram):
    def __init__(self, width=CONTENT_W, height=250):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        bw = W - 120
        x0 = 118
        total = 500.0

        def bar(y, segs, title):
            label(c, 0, y + 30, title, 9.5, True)
            x = x0
            for name, val, kind in segs:
                w = bw * val / total
                fill_pattern(c, x, y, w, 26, kind)
                if w > 44:
                    c.saveState()
                    c.setFillColor(WHITE if kind in (3, 2) else BLACK)
                    c.setFont(FONTB, 8.5)
                    c.drawCentredString(x + w / 2, y + 9, ("R$ %.2f" % val).replace(".", ","))
                    c.restoreState()
                x += w
            return

        label(c, 0, H - 12, "Ordem de serviço exemplo: R$ 500,00 = R$ 300,00 de mão de obra + R$ 200,00 de peças com nota fiscal", 9, False, color=DARK)
        # legado
        y1 = H - 78
        bar(y1, [("Prestador", 400, 4), ("Plataforma 20%", 100, 3)], "Apps legados (20% sobre o total)")
        # Desperrengue
        y2 = H - 150
        bar(y2, [("Peças", 200, 5), ("MO líquida", 255, 4), ("Receita", 40.5, 3), ("Fundo", 4.5, 2)],
            "Desperrengue (Smart Split)")
        # legenda
        ly = 40
        items = [("Valor que fica com o profissional (legado)", 4), ("Retenção da plataforma", 3),
                 ("Reembolso de peças (0% de taxa)", 5), ("Mão de obra líquida do profissional (85%)", 4),
                 ("Receita da plataforma (13,5% da MO)", 3), ("Fundo de Garantia (1,5% da MO)", 2)]
        # legenda compacta em 2 colunas
        for i, (t, k) in enumerate(items):
            col = i % 2
            row = i // 2
            lx = col * (W / 2)
            yy = ly - row * 15
            fill_pattern(c, lx, yy, 16, 9, k)
            label(c, lx + 21, yy + 1.5, t, 8.5)
        # setas anotando totais
        label(c, x0, y1 - 14, "Profissional recebe R$ 400,00 (80% do total; 33% da mão de obra é confiscada pela taxa sobre peças).", 8.4, color=DARK)
        label(c, x0, y2 - 14, "Profissional recebe R$ 455,00 (91% do total). Plataforma fica com R$ 45,00 brutos (9% do total).", 8.4, color=DARK)


# ------------------------------------------------------------------------------------------------
# 6. Gráfico de linhas: margem vs peças
# ------------------------------------------------------------------------------------------------
class LineChart(Diagram):
    def __init__(self, xs, series, width=CONTENT_W, height=230, ymax=200, ytitle="", xtitle="", yfmt="%d", xfmt=str):
        super().__init__(width, height)
        self.xs = xs
        self.series = series  # [(nome, valores, dash, lw)]
        self.ymax = ymax
        self.ytitle = ytitle
        self.xtitle = xtitle
        self.yfmt = yfmt
        self.xfmt = xfmt

    def paint(self, c):
        W, H = self.width, self.height
        ox, oy = 46, 34
        pw, ph = W - ox - 10, H - oy - 22
        c.setStrokeColor(RULE)
        c.setLineWidth(0.4)
        steps = 5
        for i in range(steps + 1):
            y = oy + ph * i / steps
            c.line(ox, y, ox + pw, y)
            label(c, ox - 4, y - 3, self.yfmt % (self.ymax * i / steps), 8, align="right", color=MID)
        n = len(self.xs)
        for i, xv in enumerate(self.xs):
            x = ox + pw * i / (n - 1)
            label(c, x, oy - 12, self.xfmt(xv), 8, align="center", color=MID)
        c.setStrokeColor(DARK)
        c.setLineWidth(1)
        c.line(ox, oy, ox, oy + ph)
        c.line(ox, oy, ox + pw, oy)
        label(c, ox + pw / 2, 8, self.xtitle, 8.5, align="center", color=DARK)
        c.saveState()
        c.translate(11, oy + ph / 2)
        c.rotate(90)
        c.setFont(FONT, 8.5)
        c.setFillColor(DARK)
        c.drawCentredString(0, 0, self.ytitle)
        c.restoreState()
        # séries
        for si, (name, vals, dash, lw) in enumerate(self.series):
            c.setStrokeColor(BLACK if si == 0 else MID)
            c.setLineWidth(lw)
            if dash:
                c.setDash(*dash)
            p = c.beginPath()
            for i, v in enumerate(vals):
                x = ox + pw * i / (n - 1)
                y = oy + ph * v / self.ymax
                if i == 0:
                    p.moveTo(x, y)
                else:
                    p.lineTo(x, y)
            c.drawPath(p, stroke=1, fill=0)
            c.setDash()
            for i, v in enumerate(vals):
                x = ox + pw * i / (n - 1)
                y = oy + ph * v / self.ymax
                c.setFillColor(BLACK if si == 0 else WHITE)
                c.setStrokeColor(DARK)
                c.setLineWidth(0.8)
                c.circle(x, y, 2.6, stroke=1, fill=1)
        # legenda
        lx = ox + 8
        ly = H - 14
        for si, (name, vals, dash, lw) in enumerate(self.series):
            c.setStrokeColor(BLACK if si == 0 else MID)
            c.setLineWidth(lw)
            if dash:
                c.setDash(*dash)
            c.line(lx, ly + 3, lx + 24, ly + 3)
            c.setDash()
            label(c, lx + 29, ly, name, 8.5)
            lx += 34 + stringWidth(name, FONT, 8.5) + 14


# ------------------------------------------------------------------------------------------------
# 7. Fluxo de caixa 12 meses (barras + linha)
# ------------------------------------------------------------------------------------------------
class CashChart(Diagram):
    def __init__(self, rev, bal, width=CONTENT_W, height=250, ymax=6500):
        super().__init__(width, height)
        self.rev = rev
        self.bal = bal
        self.ymax = ymax

    def paint(self, c):
        W, H = self.width, self.height
        ox, oy = 50, 34
        pw, ph = W - ox - 10, H - oy - 26
        c.setStrokeColor(RULE)
        c.setLineWidth(0.4)
        for i in range(6):
            y = oy + ph * i / 5
            c.line(ox, y, ox + pw, y)
            label(c, ox - 4, y - 3, "R$ %s" % format(int(self.ymax * i / 5), ",").replace(",", "."), 7.8, align="right", color=MID)
        n = len(self.rev)
        slot = pw / n
        for i, v in enumerate(self.rev):
            x = ox + slot * i + slot * 0.18
            h = ph * v / self.ymax
            fill_pattern(c, x, oy, slot * 0.64, h, 4)
            label(c, ox + slot * i + slot / 2, oy - 12, "M%d" % (i + 1), 8, align="center", color=MID)
        c.setStrokeColor(DARK)
        c.setLineWidth(1)
        c.line(ox, oy, ox, oy + ph)
        c.line(ox, oy, ox + pw, oy)
        c.setStrokeColor(BLACK)
        c.setLineWidth(2)
        p = c.beginPath()
        for i, v in enumerate(self.bal):
            x = ox + slot * i + slot / 2
            y = oy + ph * v / self.ymax
            if i == 0:
                p.moveTo(x, y)
            else:
                p.lineTo(x, y)
        c.drawPath(p, stroke=1, fill=0)
        for i, v in enumerate(self.bal):
            x = ox + slot * i + slot / 2
            y = oy + ph * v / self.ymax
            c.setFillColor(BLACK)
            c.circle(x, y, 2.8, stroke=0, fill=1)
        # marcos
        def mark(idx, text, dy, dx=0):
            x = ox + slot * idx + slot / 2
            y = oy + ph * self.bal[idx] / self.ymax
            c.setStrokeColor(MID)
            c.setLineWidth(0.7)
            c.setDash(2, 2)
            c.line(x, y, x + dx, y + dy)
            c.setDash()
            box(c, x + dx - 52, y + dy - (22 if dy < 0 else 0), 104, 22, text, size=8, minsize=7, fill=WHITE, stroke=DARK, lw=0.7, pad=2)
        mark(2, "Ponto de equilíbrio\nMês 3 (40 OS)", 40)
        mark(5, "Retorno do aporte\nMês 6", 52)
        mark(11, "Caixa M12:\nR$ 5.605,54", -78, -50)
        # legenda
        fill_pattern(c, ox + 6, H - 14, 16, 9, 4)
        label(c, ox + 27, H - 13, "Receita bruta mensal da plataforma", 8.5)
        c.setStrokeColor(BLACK)
        c.setLineWidth(2)
        c.line(ox + 230, H - 9, ox + 254, H - 9)
        label(c, ox + 259, H - 13, "Saldo de caixa acumulado (aporte inicial R$ 2.500)", 8.5)


# ------------------------------------------------------------------------------------------------
# 8. Fluxo em serpentina (n passos)
# ------------------------------------------------------------------------------------------------
class Flow(Diagram):
    def __init__(self, steps, per_row=3, width=CONTENT_W, box_h=70, row_gap=34, size=8.8, numbered=True, bold_title=True,
                 height=None):
        rows = math.ceil(len(steps) / per_row)
        h = height or rows * box_h + (rows - 1) * row_gap + 4
        super().__init__(width, h)
        self.steps = steps
        self.per_row = per_row
        self.box_h = box_h
        self.row_gap = row_gap
        self.size = size
        self.numbered = numbered

    def paint(self, c):
        W, H = self.width, self.height
        n = self.per_row
        gap = 26
        bw = (W - gap * (n - 1)) / n
        rows = math.ceil(len(self.steps) / n)
        pos = []
        for i, st in enumerate(self.steps):
            r = i // n
            k = i % n
            if r % 2 == 1:
                k = n - 1 - k
            x = k * (bw + gap)
            y = H - 2 - (r + 1) * self.box_h - r * self.row_gap
            pos.append((x, y))
            title, desc = st if isinstance(st, tuple) else (st, "")
            box(c, x, y, bw, self.box_h, "", fill=WHITE, stroke=DARK, lw=1)
            # cabeçalho
            c.setFillColor(DARK)
            c.rect(x, y + self.box_h - 18, bw, 18, stroke=0, fill=1)
            c.setFillColor(WHITE)
            c.setFont(FONTB, 8.8)
            ttl = ("%d. " % (i + 1) if self.numbered else "") + title
            lines, s = fit(ttl, FONTB, 8.8, 7.4, bw - 8, 16)
            c.setFont(FONTB, s)
            c.drawString(x + 5, y + self.box_h - 12.5, lines[0] if lines else "")
            if desc:
                lines, s2 = fit(desc, FONT, self.size, 7, bw - 10, self.box_h - 24)
                c.setFillColor(BLACK)
                c.setFont(FONT, s2)
                ty = y + self.box_h - 31
                for ln in lines:
                    c.drawString(x + 5, ty, ln)
                    ty -= s2 * 1.17
        for i in range(len(self.steps) - 1):
            (x1, y1), (x2, y2) = pos[i], pos[i + 1]
            if y1 == y2:
                if x2 > x1:
                    arrow(c, x1 + bw, y1 + self.box_h / 2, x2, y2 + self.box_h / 2)
                else:
                    arrow(c, x1, y1 + self.box_h / 2, x2 + bw, y2 + self.box_h / 2)
            else:
                xm = x1 + bw / 2
                arrow(c, xm, y1, xm, y2 + self.box_h)


# ------------------------------------------------------------------------------------------------
# 9. Arquitetura em camadas
# ------------------------------------------------------------------------------------------------
class Layers(Diagram):
    def __init__(self, layers, width=CONTENT_W, layer_h=88, gap=18):
        super().__init__(width, len(layers) * layer_h + (len(layers) - 1) * gap)
        self.layers = layers
        self.layer_h = layer_h
        self.gap = gap

    def paint(self, c):
        W, H = self.width, self.height
        lh, gap = self.layer_h, self.gap
        for i, (title, items) in enumerate(self.layers):
            y = H - (i + 1) * lh - i * gap
            box(c, 0, y, W, lh, "", fill=PALE if i % 2 == 0 else WHITE, stroke=DARK, lw=1)
            c.setFillColor(DARK)
            c.rect(0, y + lh - 17, W, 17, stroke=0, fill=1)
            label(c, 6, y + lh - 12, title, 8.8, True, color=WHITE)
            n = len(items)
            iw = (W - 12 - 6 * (n - 1)) / n
            for j, (t, d) in enumerate(items):
                x = 6 + j * (iw + 6)
                box(c, x, y + 5, iw, lh - 25, "", fill=WHITE, stroke=MID, lw=0.7)
                lines, s = fit(t, FONTB, 8.4, 7.2, iw - 8, 22)
                c.setFillColor(BLACK)
                c.setFont(FONTB, s)
                ty = y + lh - 34
                for ln in lines:
                    c.drawString(x + 4, ty, ln)
                    ty -= s * 1.15
                lines, s2 = fit(d, FONT, 7.8, 6.6, iw - 8, (ty - (y + 8)) + 6)
                c.setFont(FONT, s2)
                c.setFillColor(DARK)
                for ln in lines:
                    c.drawString(x + 4, ty, ln)
                    ty -= s2 * 1.15
            if i < len(self.layers) - 1:
                arrow(c, W / 2, y - 1, W / 2, y - gap + 1, both=True)


# ------------------------------------------------------------------------------------------------
# 10. Diagrama entidade-relacionamento simplificado
# ------------------------------------------------------------------------------------------------
class ERD(Diagram):
    def __init__(self, width=CONTENT_W, height=300):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height

        def ent(x, y, w, name, fields):
            h = 17 + len(fields) * 11.5 + 4
            c.setFillColor(WHITE)
            c.setStrokeColor(DARK)
            c.setLineWidth(1)
            c.rect(x, y, w, h, stroke=1, fill=1)
            c.setFillColor(DARK)
            c.rect(x, y + h - 17, w, 17, stroke=0, fill=1)
            label(c, x + 5, y + h - 12, name, 8.6, True, color=WHITE, font=FONTB)
            yy = y + h - 29
            for f in fields:
                label(c, x + 5, yy, f, 7.6, font="Mono")
                yy -= 11.5
            return (x, y, w, h)

        e = {}
        e["profiles"] = ent(0, H - 128, 150, "profiles", ["id (= auth.uid)", "active_role · is_provider", "cpf_hash · face_hash", "kyc_status · rts_score", "waterfall_tier_rank", "clawback_debt_cents", "last_latitude/longitude"])
        e["jobs"] = ent(W / 2 - 78, H - 150, 156, "jobs", ["id · client_id", "provider_id · category", "labor_amount_cents", "materials_amount_cents", "escrow_status", "checkout_pin_hash", "auto_release_at", "photo hashes (dHash)"])
        e["kyc"] = ent(0, 8, 150, "kyc_submissions", ["id · user_id", "document hashes", "liveness · ocr flags", "face_match_score", "status"])
        e["escrow"] = ent(W - 160, H - 118, 160, "escrow_maturation_entries", ["id · job_id (UNIQUE)", "provider_id", "amount_cents", "release_at (D+2/5/7)", "status"])
        e["pool"] = ent(W - 160, 8, 160, "warranty_pool_ledger", ["id · job_id", "entry_type (carve_out | rework)", "amount_cents", "balance_after_cents"])
        e["med"] = ent(W / 2 - 78, 8, 156, "job_mediations", ["id · job_id", "opened_by · reason", "sla_first_response", "layer (1|2|3)", "status"])

        def link(a, b, ax, ay, bx, by, txt=""):
            c.setStrokeColor(MID)
            c.setLineWidth(1)
            c.line(ax, ay, bx, by)
            if txt:
                label(c, (ax + bx) / 2 + 2, (ay + by) / 2 + 3, txt, 7.5, color=MID)

        p, j, k, es, po, me = (e[x] for x in ("profiles", "jobs", "kyc", "escrow", "pool", "med"))
        link(0, 0, p[0] + p[2], p[1] + p[3] - 50, j[0], j[1] + j[3] - 40, "1 : N")
        link(0, 0, p[0] + 40, p[1], k[0] + 40, k[1] + k[3], "1 : N")
        link(0, 0, j[0] + j[2], j[1] + j[3] - 60, es[0], es[1] + es[3] - 40, "1 : 1")
        link(0, 0, j[0] + j[2] - 20, j[1], po[0] + 30, po[1] + po[3], "1 : N")
        link(0, 0, j[0] + 78, j[1], me[0] + 78, me[1] + me[3], "1 : N")


# ------------------------------------------------------------------------------------------------
# 11. Caso de uso UML
# ------------------------------------------------------------------------------------------------
class UseCase(Diagram):
    def __init__(self, width=LCONTENT_W, height=410):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        # fronteira do sistema
        bx0, bx1 = 150, W - 160
        by0, by1 = 4, H - 4
        c.setStrokeColor(DARK)
        c.setLineWidth(1.4)
        c.setFillColor(ZEBRA)
        c.rect(bx0, by0, bx1 - bx0, by1 - by0, stroke=1, fill=1)
        label(c, (bx0 + bx1) / 2, by1 - 15, "«system» Ecossistema Desperrengue (app público dual-role + cofre CEO + motor KYC/Escrow)", 9, True, align="center")
        ucs = [
            ("UC01", "Onboarding e KYC 3D"), ("UC02", "Abrir OS (voz / SOS)"), ("UC03", "Contratar e custodiar (Smart Escrow)"),
            ("UC04", "Validar PIN de 4 dígitos"), ("UC05", "Enviar orçamento grátis (Smart Split)"), ("UC06", "Check-in / check-out forense"),
            ("UC07", "Auditar VIO / NF-e (44 dígitos)"), ("UC08", "Geo-Privacy Lock (HMAC)"), ("UC09", "Passaporte ABNT NBR 5674"),
            ("UC10", "Mediação em 3 camadas"), ("UC11", "Maturação D+N e saque PIX"), ("UC12", "Cockpit CEO e DRE CPC 47"),
        ]
        cols = 3
        rows = 4
        cw = (bx1 - bx0 - 20) / cols
        rh = (by1 - by0 - 36) / rows
        pos = {}
        for i, (code, name) in enumerate(ucs):
            col = i % cols
            row = i // cols
            cx = bx0 + 10 + cw * col + cw / 2
            cy = by1 - 34 - rh * row - rh / 2
            pos[code] = (cx, cy)
            c.setFillColor(WHITE)
            c.setStrokeColor(DARK)
            c.setLineWidth(1)
            c.ellipse(cx - cw / 2 + 8, cy - rh / 2 + 8, cx + cw / 2 - 8, cy + rh / 2 - 8, stroke=1, fill=1)
            lines, s = fit(code + " — " + name, FONT, 8.6, 7.4, cw - 40, rh - 20)
            c.setFillColor(BLACK)
            c.setFont(FONTB if False else FONT, s)
            ty = cy + len(lines) * s * 1.15 / 2 - s * 0.85
            for ln in lines:
                c.drawCentredString(cx, ty, ln)
                ty -= s * 1.15

        def actor(x, y, name, sub=None):
            c.setStrokeColor(BLACK)
            c.setLineWidth(1.3)
            c.setFillColor(WHITE)
            c.circle(x, y + 30, 7, stroke=1, fill=1)
            c.line(x, y + 23, x, y + 6)
            c.line(x - 11, y + 17, x + 11, y + 17)
            c.line(x, y + 6, x - 9, y - 7)
            c.line(x, y + 6, x + 9, y - 7)
            label(c, x, y - 19, name, 8.6, True, align="center")
            if sub:
                label(c, x, y - 29, sub, 7.4, align="center", color=MID)
            return (x, y + 17)

        ax = 62
        a_user = actor(ax, H * 0.78, "Usuário unificado", "(autenticação dual-role)")
        a_cli = actor(ax, H * 0.50, "Cliente / Morador", "(demanda B2C)")
        a_pro = actor(ax, H * 0.20, "Profissional MEI", "(33 categorias)")
        # herança
        c.setStrokeColor(BLACK)
        c.setLineWidth(1)
        arrow(c, ax, H * 0.50 + 40, ax, H * 0.78 - 36, head=7)
        arrow(c, ax - 18, H * 0.20 + 40, ax - 18, H * 0.50 - 36, head=0.1, lw=0.01)
        c.setStrokeColor(BLACK)
        c.line(ax + 18, H * 0.20 + 40, ax + 18, H * 0.50 - 34)
        arrow(c, ax + 18, H * 0.20 + 40, ax + 18, H * 0.50 - 34, head=7)
        label(c, ax + 24, H * 0.64, "herança", 7.4, color=MID)

        rx = W - 80
        a_gw = actor(rx, H * 0.80, "Gateway PIX", "Asaas · Efí · Inter")
        a_gv = actor(rx, H * 0.50, "Governo e fiscal", "SEFAZ · SERPRO · ICP-Brasil")
        a_ceo = actor(rx, H * 0.20, "CEO soberano", "(app Dual-APK isolado)")

        def assoc(a, code, dx=0):
            px, py = pos[code]
            c.setStrokeColor(MID)
            c.setLineWidth(0.8)
            if a[0] < bx0:
                c.line(a[0] + 12, a[1], px - cw / 2 + 10, py)
            else:
                c.line(a[0] - 12, a[1], px + cw / 2 - 10, py)

        for code in ("UC01",):
            assoc(a_user, code)
        for code in ("UC02", "UC03", "UC04", "UC09", "UC10"):
            assoc(a_cli, code)
        for code in ("UC05", "UC06", "UC04", "UC11"):
            assoc(a_pro, code)
        assoc(a_gw, "UC03")
        assoc(a_gw, "UC11")
        assoc(a_gv, "UC07")
        assoc(a_gv, "UC01")
        assoc(a_ceo, "UC12")

        def rel(a, b, kind):
            (x1, y1), (x2, y2) = pos[a], pos[b]
            dx, dy = x2 - x1, y2 - y1
            d = math.hypot(dx, dy)
            ux, uy = dx / d, dy / d
            sx, sy = x1 + ux * (cw / 2 - 10), y1 + uy * (rh / 2 - 8)
            ex, ey = x2 - ux * (cw / 2 - 10), y2 - uy * (rh / 2 - 8)
            arrow(c, sx, sy, ex, ey, lw=0.9, dash=(4, 3), head=6, color=BLACK)
            label(c, (sx + ex) / 2 + 3, (sy + ey) / 2 + 3, "«%s»" % kind, 7.4, font=FONTI, color=BLACK)

        rel("UC01", "UC07", "include")
        rel("UC05", "UC07", "include")
        rel("UC02", "UC08", "include")
        rel("UC04", "UC11", "include")
        rel("UC10", "UC03", "extend")


# ------------------------------------------------------------------------------------------------
# 12. Funil AARRR
# ------------------------------------------------------------------------------------------------
class Funnel(Diagram):
    def __init__(self, stages, width=CONTENT_W, height=290):
        super().__init__(width, height)
        self.stages = stages

    def paint(self, c):
        W, H = self.width, self.height
        n = len(self.stages)
        gap = 5
        fh = (H - gap * (n - 1)) / n
        fw = W * 0.40
        cx = fw / 2 + 4
        for i, (name, desc, kpi) in enumerate(self.stages):
            top = H - i * (fh + gap)
            w_top = fw * (1 - 0.14 * i)
            w_bot = fw * (1 - 0.14 * (i + 1))
            p = c.beginPath()
            p.moveTo(cx - w_top / 2, top)
            p.lineTo(cx + w_top / 2, top)
            p.lineTo(cx + w_bot / 2, top - fh)
            p.lineTo(cx - w_bot / 2, top - fh)
            p.close()
            shade = [DARK, MID, SOFT, LIGHT, PALE][min(i, 4)]
            c.setFillColor(shade)
            c.setStrokeColor(DARK)
            c.setLineWidth(0.8)
            c.drawPath(p, stroke=1, fill=1)
            c.setFillColor(WHITE if i < 3 else BLACK)
            c.setFont(FONTB, 10)
            c.drawCentredString(cx, top - fh / 2 - 3, "%d. %s" % (i + 1, name))
            x = fw + 22
            tw = W - x
            lines = _lines_for(desc, FONT, 8.9, tw * 0.62)
            c.setFillColor(BLACK)
            c.setFont(FONT, 8.9)
            ty = top - 14
            for ln in lines:
                c.drawString(x, ty, ln)
                ty -= 11
            # KPI
            box(c, x + tw * 0.64, top - fh + 8, tw * 0.36, fh - 16, "KPI: " + kpi, size=8.2, minsize=7, fill=PALE, stroke=RULE, pad=3, align="left")
            c.setStrokeColor(RULE)
            c.setLineWidth(0.5)
            c.line(cx + w_top / 2 + 4, top - fh / 2, x - 6, top - fh / 2)


# ------------------------------------------------------------------------------------------------
# 13. Gantt / roadmap
# ------------------------------------------------------------------------------------------------
class Gantt(Diagram):
    def __init__(self, rows, start, end, width=CONTENT_W, row_h=19, label_w=0.40, months=None):
        super().__init__(width, len(rows) * row_h + 40)
        self.rows = rows
        self.start = start
        self.end = end
        self.row_h = row_h
        self.label_w = label_w

    def paint(self, c):
        from datetime import date
        W, H = self.width, self.height
        lw = W * self.label_w
        gx = lw + 6
        gw = W - gx
        total = (self.end - self.start).days

        def xpos(d):
            return gx + gw * (d - self.start).days / total

        # eixo de meses
        d = date(self.start.year, self.start.month, 1)
        names = ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"]
        while d <= self.end:
            x = xpos(d) if d >= self.start else gx
            nm = date(d.year + (d.month // 12), d.month % 12 + 1, 1)
            x2 = xpos(min(nm, self.end))
            c.setStrokeColor(RULE)
            c.setLineWidth(0.4)
            c.line(x, 0, x, H - 18)
            label(c, (x + x2) / 2, H - 13, "%s/%02d" % (names[d.month - 1], d.year % 100), 7.4, align="center", color=MID)
            d = nm
        c.line(gx + gw, 0, gx + gw, H - 18)
        # hoje
        today = date(2026, 11, 28)
        if self.start <= today <= self.end:
            c.setStrokeColor(BLACK)
            c.setLineWidth(1.2)
            c.setDash(3, 2)
            c.line(xpos(today), 0, xpos(today), H - 18)
            c.setDash()
        y = H - 22
        for r in self.rows:
            name, s, e, kind = r
            if kind == "section":
                c.setFillColor(PALE)
                c.rect(0, y - self.row_h + 3, W, self.row_h - 3, stroke=0, fill=1)
                label(c, 4, y - 12, name, 8.6, True)
            else:
                lines, sz = fit(name, FONT, 8.3, 7, lw - 14, self.row_h - 2)
                label(c, 10, y - 12, lines[0], sz)
                x1, x2 = xpos(s), xpos(e)
                fill_pattern(c, x1, y - self.row_h + 5, max(x2 - x1, 3), self.row_h - 8, 3 if kind == "done" else 4 if kind == "active" else 0, stroke=DARK)
            y -= self.row_h
        # legenda
        fill_pattern(c, gx, 2, 14, 8, 3)
        label(c, gx + 18, 3, "concluído", 7.6)
        fill_pattern(c, gx + 70, 2, 14, 8, 4)
        label(c, gx + 88, 3, "em andamento", 7.6)
        fill_pattern(c, gx + 160, 2, 14, 8, 0)
        label(c, gx + 178, 3, "planejado", 7.6)
        c.setStrokeColor(BLACK)
        c.setLineWidth(1.2)
        c.setDash(3, 2)
        c.line(gx + 230, 2, gx + 230, 11)
        c.setDash()
        label(c, gx + 236, 3, "hoje (28/11/2026)", 7.6)


# ------------------------------------------------------------------------------------------------
# 14. Degraus de reputação (RTS)
# ------------------------------------------------------------------------------------------------
class Stairs(Diagram):
    def __init__(self, steps, width=CONTENT_W, height=210):
        super().__init__(width, height)
        self.steps = steps

    def paint(self, c):
        W, H = self.width, self.height
        n = len(self.steps)
        sw = W / n
        for i, (name, cond, perk, kind) in enumerate(self.steps):
            h = 52 + (H - 80) * i / (n - 1)
            x = i * sw
            fill_pattern(c, x + 2, 0, sw - 4, h, kind)
            tc = WHITE if kind in (3, 2) else BLACK
            c.setFillColor(tc)
            c.setFont(FONTB, 9.5)
            c.drawCentredString(x + sw / 2, h - 14, name)
            lines, s = fit(cond, FONT, 8.2, 7, sw - 14, 28)
            c.setFont(FONT, s)
            ty = h - 27
            for ln in lines:
                c.drawCentredString(x + sw / 2, ty, ln)
                ty -= s * 1.15
        # legendas de benefício acima das barras
        for i, (name, cond, perk, kind) in enumerate(self.steps):
            h = 52 + (H - 80) * i / (n - 1)
            x = i * sw
            lines, s = fit(perk, FONT, 8.2, 7, sw - 8, 40)
            c.setFillColor(DARK)
            c.setFont(FONTI, s)
            ty = h + 8 + (len(lines) - 1) * s * 1.15
            for ln in lines:
                c.drawCentredString(x + sw / 2, ty, ln)
                ty -= s * 1.15


# ------------------------------------------------------------------------------------------------
# 15. Dual APK / ecossistema
# ------------------------------------------------------------------------------------------------
class Ecosystem(Diagram):
    def __init__(self, width=CONTENT_W, height=260):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        box(c, 0, H - 86, W * 0.44, 86, "", fill=PALE, stroke=DARK, lw=1)
        label(c, 8, H - 17, "APP PÚBLICO  ·  Desperrengue", 9.5, True)
        label(c, 8, H - 31, "Android · iOS · Web/PWA (480 px)", 8.4, color=DARK)
        lines = ["Cliente e Profissional na mesma conta", "KYC, voz, mapa, custódia, PIN, garantia", "Passaporte ABNT, gamificação, carteira"]
        for i, t in enumerate(lines):
            label(c, 8, H - 47 - i * 11.5, "• " + t, 8.2)
        box(c, W * 0.56, H - 86, W * 0.44, 86, "", fill=DARK, stroke=BLACK, lw=1)
        label(c, W * 0.56 + 8, H - 17, "APP CEO  ·  Desperrengue CEO", 9.5, True, color=WHITE)
        label(c, W * 0.56 + 8, H - 31, "APK separado · ofuscado · FLAG_SECURE", 8.4, color=LIGHT)
        lines = ["Sala de guerra em tempo real (5 abas)", "Tesouraria bivalente · DRE CPC 47", "Cofre monocrático · semáforo SLU"]
        for i, t in enumerate(lines):
            label(c, W * 0.56 + 8, H - 47 - i * 11.5, "• " + t, 8.2, color=WHITE)
        # backend
        by = H - 200
        box(c, 0, by, W, 70, "", fill=WHITE, stroke=DARK, lw=1.2)
        label(c, 8, by + 55, "BACKEND COMPARTILHADO  ·  Supabase (PostgreSQL 17 + Auth + Realtime + Storage)", 9.2, True)
        sub = [("42 migrações SQL", "RLS forçado · RPCs SECURITY DEFINER"), ("11 Edge Functions", "Deno / TypeScript · TLS 1.3"), ("kyc_engine (Python)", "FastAPI · Argon + Carbon")]
        sw = (W - 30) / 3
        for i, (t, d) in enumerate(sub):
            box(c, 8 + i * (sw + 7), by + 6, sw, 38, t + "\n" + d, size=8.2, minsize=7, fill=PALE, stroke=MID, lw=0.7, pad=2)
        arrow(c, W * 0.22, H - 87, W * 0.22, by + 71, both=True)
        arrow(c, W * 0.78, H - 87, W * 0.78, by + 71, both=True)
        label(c, W * 0.22 + 6, H - 112, "RPC / Realtime (JWT)", 7.8, color=MID)
        label(c, W * 0.78 + 6, H - 112, "Ponte em tempo real", 7.8, color=MID)
        # externos
        ey = 0
        ext = ["Asaas · Efí · Banco Inter (PIX)", "SEFAZ · SERPRO · VIO ICP-Brasil", "OSRM · OpenStreetMap · ViaCEP", "Gemini · Resend (e-mail)"]
        ew = (W - 18) / 4
        for i, t in enumerate(ext):
            box(c, i * (ew + 6), ey, ew, 34, t, size=8, minsize=7, fill=WHITE, stroke=SOFT, lw=0.7, dash=(3, 2), pad=3)
        arrow(c, W / 2, by - 1, W / 2, 36, both=True, dash=(3, 2))
        label(c, W / 2 + 6, 44, "APIs e serviços externos", 7.8, color=MID)


# ------------------------------------------------------------------------------------------------
# 16. Mapa de causa e efeito do BSC
# ------------------------------------------------------------------------------------------------
class BscMap(Diagram):
    def __init__(self, width=CONTENT_W, height=330):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        rows = [
            ("1. FINANCEIRA", ["Fundo de Garantia autossustentável (carve-out 1,5%)", "Margem líquida 13,5% da MO", "LTV/CAC ≥ 9×"]),
            ("2. CLIENTE E PATRIMÔNIO", ["Atendimento SOS em menos de 60 s", "Garantia de 3 camadas e liquidação por PIN", "Passaporte do imóvel (ABNT NBR 5674)"]),
            ("3. PROCESSOS INTERNOS", ["Busca geoespacial < 12 ms", "Bloqueio de foto falsa 100%", "Mediação decidida em até 24 h"]),
            ("4. APRENDIZADO E TECNOLOGIA", ["KYC e liveness no aparelho (R$ 0,00)", "Reputação RTS atualizada em O(1)", "Testes automatizados (Flutter, SQL, Python)"]),
        ]
        n = len(rows)
        rh = (H - (n - 1) * 26) / n
        for i, (title, items) in enumerate(rows):
            y = H - (i + 1) * rh - i * 26
            box(c, 0, y, W * 0.22, rh, title, size=9.5, bold=True, fill=DARK, color=WHITE, stroke=DARK)
            iw = (W * 0.78 - 20 - 2 * 10) / 3
            for j, t in enumerate(items):
                box(c, W * 0.22 + 20 + j * (iw + 10), y + 8, iw, rh - 16, t, size=9, minsize=7.4, fill=WHITE if i % 2 else PALE, stroke=DARK)
            if i < n - 1:
                arrow(c, W * 0.5, y - 2, W * 0.5, y + 26 - 24 if False else y - 24 + 2, head=7)
        # seta lateral explicativa
        label(c, W - 2, 2, "Causa → efeito: de baixo para cima", 8, align="right", color=MID, font=FONTI)


# ------------------------------------------------------------------------------------------------
# 17. Gráfico de quadrantes (posicionamento competitivo)
# ------------------------------------------------------------------------------------------------
class Quadrant(Diagram):
    def __init__(self, points, width=CONTENT_W * 0.92, height=300):
        super().__init__(width, height)
        self.points = points

    def paint(self, c):
        W, H = self.width, self.height
        ox, oy = 24, 28
        pw, ph = W - ox - 6, H - oy - 6
        c.setFillColor(ZEBRA)
        c.setStrokeColor(DARK)
        c.setLineWidth(1)
        c.rect(ox, oy, pw, ph, stroke=1, fill=1)
        c.setStrokeColor(RULE)
        c.line(ox + pw / 2, oy, ox + pw / 2, oy + ph)
        c.line(ox, oy + ph / 2, ox + pw, oy + ph / 2)
        label(c, ox + 6, oy + ph - 12, "Rápido, porém vulnerável a fraudes", 8, color=MID, font=FONTI)
        label(c, ox + pw - 6, oy + ph - 12, "Liderança tecnológica", 8, align="right", color=BLACK, font=FONTB)
        label(c, ox + 6, oy + 6, "Obsoleto (catálogos passivos)", 8, color=MID, font=FONTI)
        label(c, ox + pw - 6, oy + 6, "Seguro, porém burocrático e caro", 8, align="right", color=MID, font=FONTI)
        label(c, ox + pw / 2, 8, "Segurança transacional e garantia real  →", 8.5, align="center", color=DARK)
        c.saveState()
        c.translate(10, oy + ph / 2)
        c.rotate(90)
        c.setFont(FONT, 8.5)
        c.setFillColor(DARK)
        c.drawCentredString(0, 0, "Velocidade de despacho e liquidez  →")
        c.restoreState()
        for name, x, y, hero in self.points:
            px, py = ox + pw * x, oy + ph * y
            c.setFillColor(BLACK if hero else WHITE)
            c.setStrokeColor(BLACK)
            c.setLineWidth(1.2)
            c.circle(px, py, 6 if hero else 4.5, stroke=1, fill=1)
            w = stringWidth(name, FONTB if hero else FONT, 8.4)
            tx = px + 9 if px + 9 + w < ox + pw else px - 9 - w
            label(c, tx, py - 3, name, 8.4, bold=hero)


# ------------------------------------------------------------------------------------------------
# 18. Cinco forças de Porter
# ------------------------------------------------------------------------------------------------
class Porter(Diagram):
    def __init__(self, forces, width=CONTENT_W, height=310):
        super().__init__(width, height)
        self.f = forces

    def paint(self, c):
        W, H = self.width, self.height
        bw, bh = W * 0.30, 82
        cx = W / 2
        top = box(c, cx - bw / 2, H - bh, bw, bh, self.f["novos"], size=8.6, minsize=7, fill=WHITE, stroke=DARK, lw=1, valign="top", align="left")
        box(c, cx - bw / 2, 0, bw, bh, self.f["subst"], size=8.6, minsize=7, fill=WHITE, stroke=DARK, lw=1, valign="top", align="left")
        box(c, 0, H / 2 - bh / 2, bw, bh, self.f["forn"], size=8.6, minsize=7, fill=WHITE, stroke=DARK, lw=1, valign="top", align="left")
        box(c, W - bw, H / 2 - bh / 2, bw, bh, self.f["cli"], size=8.6, minsize=7, fill=WHITE, stroke=DARK, lw=1, valign="top", align="left")
        box(c, cx - bw * 0.34, H / 2 - 36, bw * 0.68, 72, self.f["riv"], size=8.6, minsize=7, fill=DARK, color=WHITE, stroke=BLACK, lw=1.4, valign="middle")
        arrow(c, cx, H - bh, cx, H / 2 + 37)
        arrow(c, cx, bh, cx, H / 2 - 37)
        arrow(c, bw, H / 2, cx - bw * 0.34, H / 2)
        arrow(c, W - bw, H / 2, cx + bw * 0.34, H / 2)


# ------------------------------------------------------------------------------------------------
# 19. Marketplace de dois lados
# ------------------------------------------------------------------------------------------------
class TwoSided(Diagram):
    def __init__(self, width=CONTENT_W, height=250):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        bw = W * 0.26
        mid_w = W * 0.30
        # lados
        box(c, 0, H / 2 - 40, bw, 118, "CLIENTE / MORADOR\n\nProprietário ou locatário urbano.\nPede, paga em custódia, aprova com PIN, recebe garantia e Passaporte.", size=8.6, fill=PALE, stroke=DARK, lw=1, valign="middle")
        box(c, W - bw, H / 2 - 40, bw, 118, "PROFISSIONAL\n\nEletricista, encanador, HVAC, chaveiro e outros 33 ofícios (MEI/autônomo).\nOrça de graça, recebe em custódia, ganha reputação (RTS).", size=8.6, fill=PALE, stroke=DARK, lw=1, valign="middle")
        box(c, W / 2 - mid_w / 2, H / 2 - 60, mid_w, 138, "PLATAFORMA DESPERRENGUE\n\nConfiança (KYC 3D)\nCustódia e Smart Split\nGarantia de 3 camadas\nPassaporte ABNT\nMediação", size=8.8, fill=DARK, color=WHITE, stroke=BLACK, lw=1.4)
        # fluxos
        arrow(c, bw, H / 2 + 50, W / 2 - mid_w / 2, H / 2 + 50, both=True)
        label(c, (bw + W / 2 - mid_w / 2) / 2, H / 2 + 55, "pedido · dados", 7.6, align="center", color=DARK)
        arrow(c, bw, H / 2 + 10, W / 2 - mid_w / 2, H / 2 + 10)
        label(c, (bw + W / 2 - mid_w / 2) / 2, H / 2 + 15, "pagamento 100% em custódia", 7.6, align="center", color=DARK)
        arrow(c, W / 2 - mid_w / 2, H / 2 - 22, bw, H / 2 - 22)
        label(c, (bw + W / 2 - mid_w / 2) / 2, H / 2 - 17, "garantia · laudo PDF", 7.6, align="center", color=DARK)
        arrow(c, W - bw, H / 2 + 50, W / 2 + mid_w / 2, H / 2 + 50, both=True)
        label(c, (W - bw + W / 2 + mid_w / 2) / 2, H / 2 + 55, "orçamento · agenda", 7.6, align="center", color=DARK)
        arrow(c, W / 2 + mid_w / 2, H / 2 + 10, W - bw, H / 2 + 10)
        label(c, (W - bw + W / 2 + mid_w / 2) / 2, H / 2 + 15, "repasse 85% + peças 100%", 7.6, align="center", color=DARK)
        arrow(c, W - bw, H / 2 - 22, W / 2 + mid_w / 2, H / 2 - 22)
        label(c, (W - bw + W / 2 + mid_w / 2) / 2, H / 2 - 17, "fotos · NF-e · PIN", 7.6, align="center", color=DARK)
        # externos abaixo
        ext = [("B2B: imobiliárias, condomínios, seguradoras", "recebem o laudo certificado"),
               ("Bancos e gateways de PIX", "liquidam o split na fonte"),
               ("Órgãos e fiscais (SEFAZ, SERPRO)", "validam notas e identidades")]
        ew = (W - 16) / 3
        for i, (t, d) in enumerate(ext):
            box(c, i * (ew + 8), 0, ew, 46, t + "\n" + d, size=8.3, minsize=7, fill=WHITE, stroke=SOFT, lw=0.8, dash=(3, 2))
            arrow(c, i * (ew + 8) + ew / 2, 47, W / 2 + (i - 1) * 30, H / 2 - 61, dash=(3, 2), lw=0.8, color=SOFT)


# ------------------------------------------------------------------------------------------------
# 20. Fluxo do dinheiro (waterfall de uma ordem)
# ------------------------------------------------------------------------------------------------
class MoneyFlow(Diagram):
    def __init__(self, width=CONTENT_W, height=300):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        bw = 122
        box(c, 0, H / 2 - 28, bw, 56, "Cliente paga\nR$ 500,00 via PIX\n(MO R$ 300 + peças R$ 200)", size=8.6, fill=PALE, stroke=DARK, lw=1.2)
        box(c, 150, H / 2 - 28, bw, 56, "Custódia condicional\n(Smart Escrow)\n100% retido", size=8.6, fill=WHITE, stroke=BLACK, lw=1.6)
        arrow(c, bw, H / 2, 150, H / 2)
        box(c, 300, H / 2 - 22, 74, 44, "Aprovação:\nPIN de 4 dígitos\nou 24 h", size=8, fill=WHITE, stroke=DARK, lw=1)
        arrow(c, 150 + bw, H / 2, 300, H / 2)
        # saídas
        outs = [("Reembolso de peças\nR$ 200,00 (0% de taxa)", 5), ("Mão de obra líquida (85%)\nR$ 255,00 → maturação D+2/D+5/D+7", 4),
                ("Receita da plataforma (13,5%)\nR$ 40,50 → NFS-e e DAS", 3), ("Fundo de Garantia (1,5%)\nR$ 4,50 → ledger append-only", 2)]
        ow = W - 420
        oh = 48
        gap = 20
        total = len(outs) * oh + (len(outs) - 1) * gap
        y0 = H / 2 + total / 2 - oh
        for i, (t, k) in enumerate(outs):
            y = y0 - i * (oh + gap)
            fill_pattern(c, 410, y, 14, oh, k)
            box(c, 428, y, ow, oh, t, size=8.4, minsize=7, fill=WHITE, stroke=DARK, lw=0.9, align="left", pad=5)
            arrow(c, 374, H / 2, 408, y + oh / 2, lw=0.9)
        # disputa
        box(c, 150, 6, bw + 40, 56, "Contestação em até 24 h\nou defeito em até 90 dias:\nmediação em 3 camadas\n(valores congelados)", size=8.2, fill=PALE, stroke=DARK, lw=1, dash=(4, 3))
        arrow(c, 200, H / 2 - 29, 200, 63, dash=(4, 3))
        arrow(c, 272, 34, 300, H / 2 - 24, dash=(4, 3))


# ------------------------------------------------------------------------------------------------
# 21. Garantia em 3 camadas
# ------------------------------------------------------------------------------------------------
class ThreeLayers(Diagram):
    def __init__(self, width=CONTENT_W, height=170):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        data = [
            ("CAMADA 1", "Custódia e retorno técnico", "100% retido até PIN ou 24 h. Defeito em 90 dias: o 1º profissional tem 6 h para aceitar e 24 h para consertar sem custo."),
            ("CAMADA 2", "Mediação documentada", "4ª aba “Em Mediação”: comparador ANTES · DEPOIS · RECLAMAÇÃO, cronômetro de SLA e congelamento da maturação (circuit breaker)."),
            ("CAMADA 3", "Resgate cego e Fundo 1,5%", "Se o SLA estoura: 2º especialista sorteado no servidor (grafo zero-vínculo), pago pelo Fundo; o infrator sofre clawback."),
        ]
        bw = (W - 2 * 24) / 3
        for i, (a, b, d) in enumerate(data):
            x = i * (bw + 24)
            c.setFillColor(DARK)
            c.rect(x, H - 24, bw, 24, stroke=0, fill=1)
            label(c, x + 6, H - 16, a, 9.5, True, color=WHITE)
            box(c, x, 0, bw, H - 24, "", fill=PALE if i != 1 else WHITE, stroke=DARK, lw=1)
            label(c, x + 6, H - 40, b, 9.2, True)
            lines, s = fit(d, FONT, 8.8, 7.2, bw - 12, H - 56)
            c.setFont(FONT, s)
            c.setFillColor(BLACK)
            ty = H - 54
            for ln in lines:
                c.drawString(x + 6, ty, ln)
                ty -= s * 1.18
            if i < 2:
                arrow(c, x + bw + 1, H / 2, x + bw + 23, H / 2, lw=1.4)


# ------------------------------------------------------------------------------------------------
# 22. Grade de protótipos (imagens)
# ------------------------------------------------------------------------------------------------
class ProtoGrid(Diagram):
    def __init__(self, files, captions, width=CONTENT_W, cols=4, img_w=None):
        self.files = files
        self.captions = captions
        self.cols = cols
        gap = 10
        iw = img_w or (width - gap * (cols - 1)) / cols
        from PIL import Image
        im = Image.open(files[0])
        ih = iw * im.size[1] / im.size[0]
        rows = math.ceil(len(files) / cols)
        self.iw, self.ih, self.gap = iw, ih, gap
        super().__init__(width, rows * (ih + 30) + (rows - 1) * 6)

    def paint(self, c):
        H = self.height
        rows = math.ceil(len(self.files) / self.cols)
        for i, f in enumerate(self.files):
            r, k = divmod(i, self.cols)
            x = k * (self.iw + self.gap)
            y = H - (r + 1) * (self.ih + 30) - r * 6 + 30
            c.drawImage(f, x, y, self.iw, self.ih)
            c.setStrokeColor(RULE)
            c.setLineWidth(0.6)
            c.rect(x, y, self.iw, self.ih, stroke=1, fill=0)
            cap = self.captions[i]
            lines = _lines_for(cap, FONT, 8, self.iw)
            ty = y - 10
            c.setFont(FONT, 8)
            c.setFillColor(DARK)
            for ln in lines[:2]:
                c.drawCentredString(x + self.iw / 2, ty, ln)
                ty -= 9.5


# ------------------------------------------------------------------------------------------------
# 23. Linha do tempo de abertura da SLU (D-30 a D+0)
# ------------------------------------------------------------------------------------------------
class MilestoneBar(Diagram):
    def __init__(self, marks, width=CONTENT_W, height=150):
        super().__init__(width, height)
        self.marks = marks

    def paint(self, c):
        W, H = self.width, self.height
        n = len(self.marks)
        y = H / 2
        c.setStrokeColor(DARK)
        c.setLineWidth(3)
        c.line(8, y, W - 8, y)
        step = (W - 70) / (n - 1)
        bw = step * 0.96
        for i, (t, d) in enumerate(self.marks):
            x = 35 + i * step
            c.setFillColor(BLACK if i == n - 1 else WHITE)
            c.setStrokeColor(DARK)
            c.setLineWidth(2)
            c.circle(x, y, 6, stroke=1, fill=1)
            up = i % 2 == 0
            by = y + 16 if up else y - 16 - 52
            box(c, x - bw / 2, by, bw, 52, t + "\n" + d, size=8, minsize=6.8, fill=PALE if up else WHITE, stroke=DARK, lw=0.7, pad=3)


# ------------------------------------------------------------------------------------------------
# 24. Mapa de navegação de telas
# ------------------------------------------------------------------------------------------------
class NavMap(Diagram):
    def __init__(self, width=CONTENT_W, height=300):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        # raiz
        rw = 150
        box(c, W / 2 - rw / 2, H - 30, rw, 30, "Abertura do app (UpdateGate · BootGate)", size=8.2, bold=True, fill=DARK, color=WHITE, stroke=BLACK, minsize=7)
        box(c, W / 2 - 80, H - 76, 160, 28, "Login · Cadastro · OTP · Termos", size=8.2, fill=PALE, stroke=DARK)
        arrow(c, W / 2, H - 30, W / 2, H - 48)
        box(c, W / 2 - 80, H - 122, 160, 28, "Roteador multimodo (profiles.active_role)", size=8, fill=WHITE, stroke=BLACK, lw=1.4, minsize=7)
        arrow(c, W / 2, H - 76, W / 2, H - 94)
        # dois ramos
        cw = W / 2 - 14
        cl = ["Setup do cliente (4 etapas: dados, endereço, liveness, scanner ID-1)", "Home · 33 categorias · SOS", "Pedido: voz + fotos + triagem por IA", "Mapa com profissionais 1º · 2º · 3º", "Orçamentos · comparação · pagamento em custódia",
              "Pedidos (4 abas): andamento · mediação · concluídos · cancelados", "PIN de 4 dígitos · avaliação cega · gorjeta", "Passaporte do imóvel (PDF SHA-256) · conquistas · perfil"]
        pr = ["Verificação profissional (5 etapas) + termos e mandato", "Radar de chamados (cascata de 5 degraus)", "Detalhe do chamado (endereço protegido até 00:00)", "Orçamento gratuito: mão de obra × peças com NF-e",
              "Agenda · chat · check-in por GPS (≤ 150 m)", "Fotos antes/depois (câmera traseira + dHash)", "Conclusão com PIN · carteira bipartida · saque PIX", "Portfólio · cofre de certificados · conquistas · medalhas"]
        for side, items in ((0, cl), (1, pr)):
            x0 = side * (W / 2 + 14)
            label(c, x0 + cw / 2, H - 140, "JORNADA DO CLIENTE" if side == 0 else "JORNADA DO PROFISSIONAL", 9, True, align="center")
            arrow(c, W / 2 + (-20 if side == 0 else 20), H - 122, x0 + cw / 2, H - 146, lw=0.9)
            n = len(items)
            bh = (H - 160 - (n - 1) * 5) / n
            for i, t in enumerate(items):
                y = H - 152 - (i + 1) * bh - i * 5 + 5
                box(c, x0, y, cw, bh, t, size=8.2, minsize=7, fill=WHITE if i % 2 else PALE, stroke=DARK, align="left", pad=5)
                if i < n - 1:
                    arrow(c, x0 + 14, y, x0 + 14, y - 5 + 0.5, lw=0.8, head=3.5)


# ------------------------------------------------------------------------------------------------
# 25. Gráfico simples de pizza em barra empilhada para distribuição (opcional)
# ------------------------------------------------------------------------------------------------
class StackBar(Diagram):
    def __init__(self, parts, width=CONTENT_W, height=60):
        super().__init__(width, height)
        self.parts = parts

    def paint(self, c):
        W, H = self.width, self.height
        total = sum(p[1] for p in self.parts)
        x = 0
        for name, val, kind in self.parts:
            w = W * val / total
            fill_pattern(c, x, 24, w, 24, kind)
            if w > 36:
                c.setFillColor(WHITE if kind in (2, 3) else BLACK)
                c.setFont(FONTB, 8.5)
                c.drawCentredString(x + w / 2, 33, ("%.1f%%" % (100 * val / total)).replace(".", ","))
            x += w
        x = 0
        for i, (name, val, kind) in enumerate(self.parts):
            col = i % 2
            lx = (i % len(self.parts)) * 0
        # legenda
        lx = 0
        for name, val, kind in self.parts:
            fill_pattern(c, lx, 6, 12, 8, kind)
            label(c, lx + 16, 7, name, 8.2)
            lx += 22 + stringWidth(name, FONT, 8.2) + 10


# ================================================================================================
# Versões revisadas (substituem as definições anteriores com o mesmo nome)
# ================================================================================================
class TwoSided(Diagram):
    def __init__(self, width=CONTENT_W, height=300):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        bw = W * 0.21
        mw = W * 0.27
        cy = H - 128
        by = cy - 70
        bh = 150
        left_x, right_x = 0, W - bw
        mid_x = W / 2 - mw / 2
        box(c, left_x, by, bw, bh, "<b>CLIENTE / MORADOR</b>\n\nProprietário ou locatário urbano. Pede, paga em custódia, aprova com PIN, recebe garantia e Passaporte.", size=8.6, fill=PALE, stroke=DARK, lw=1.1)
        box(c, right_x, by, bw, bh, "<b>PROFISSIONAL</b>\n\nEletricista, encanador, HVAC, chaveiro e outros ofícios (MEI ou autônomo). Orça de graça, recebe em custódia, ganha reputação (RTS).", size=8.6, fill=PALE, stroke=DARK, lw=1.1)
        box(c, mid_x, by - 20, mw, bh + 40, "<b>PLATAFORMA DESPERRENGUE</b>\n\nConfiança (KYC 3D)\nCustódia e Smart Split\nGarantia de 3 camadas\nPassaporte ABNT\nMediação e antifraude", size=9, fill=DARK, color=WHITE, stroke=BLACK, lw=1.5)
        gx1, gx2 = left_x + bw, mid_x
        hx1, hx2 = mid_x + mw, right_x
        left_flows = [("pedido e dados", "both", 60), ("pagamento em custódia", "to", 18), ("garantia e laudo PDF", "from", -24)]
        for t, mode, dy in left_flows:
            y = cy + dy
            if mode == "from":
                arrow(c, gx2, y, gx1, y)
            elif mode == "to":
                arrow(c, gx1, y, gx2, y)
            else:
                arrow(c, gx1, y, gx2, y, both=True)
            label(c, (gx1 + gx2) / 2, y + 4, t, 7.8, align="center", color=DARK)
        right_flows = [("orçamento e agenda", "both", 60), ("repasse 85% + peças 100%", "to", 18), ("fotos, NF-e e PIN", "from", -24)]
        for t, mode, dy in right_flows:
            y = cy + dy
            if mode == "from":
                arrow(c, hx2, y, hx1, y)
            elif mode == "to":
                arrow(c, hx1, y, hx2, y)
            else:
                arrow(c, hx1, y, hx2, y, both=True)
            label(c, (hx1 + hx2) / 2, y + 4, t, 7.8, align="center", color=DARK)
        ext = [("<b>B2B</b>: imobiliárias, condomínios e seguradoras\nrecebem o laudo certificado", W * 0.18),
               ("<b>Bancos e gateways PIX</b>\nliquidam o split na fonte", W * 0.50),
               ("<b>SEFAZ, SERPRO, ICP-Brasil</b>\nvalidam notas e identidades", W * 0.82)]
        ew = W * 0.30
        for t, xc in ext:
            box(c, xc - ew / 2, 0, ew, 50, t, size=8.3, minsize=7, fill=WHITE, stroke=SOFT, lw=0.9, dash=(3, 2))
        for (t, xc), tx in zip(ext, (W / 2 - 40, W / 2, W / 2 + 40)):
            arrow(c, xc, 51, tx, by - 21, dash=(3, 2), lw=0.8, color=SOFT)


class MoneyFlow(Diagram):
    def __init__(self, width=CONTENT_W, height=330):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        bw = (W - 2 * 30) / 3
        by = H - 70
        box(c, 0, by, bw, 62, "<b>Cliente paga R$ 500,00</b>\nvia PIX\n(mão de obra R$ 300 + peças R$ 200)", size=8.8, fill=PALE, stroke=DARK, lw=1.2)
        box(c, bw + 30, by, bw, 62, "<b>Custódia condicional</b>\n(Smart Escrow)\n100% retido durante a execução", size=8.8, fill=WHITE, stroke=BLACK, lw=1.8)
        box(c, 2 * (bw + 30), by, bw, 62, "<b>Aprovação</b>\nPIN de 4 dígitos do cliente\nou liberação automática em 24 h", size=8.8, fill=WHITE, stroke=DARK, lw=1.2)
        arrow(c, bw, by + 31, bw + 30, by + 31)
        arrow(c, 2 * bw + 30, by + 31, 2 * (bw + 30), by + 31)
        outs = [("Reembolso integral de peças (taxa 0%)", "R$ 200,00", "crédito direto ao profissional", 5),
                ("Mão de obra líquida do profissional (85%)", "R$ 255,00", "maturação D+2, D+5 ou D+7 conforme o RTS", 4),
                ("Receita da plataforma (13,5% da mão de obra)", "R$ 40,50", "NFS-e e Simples Nacional sobre este valor", 3),
                ("Fundo de Garantia (1,5% da mão de obra)", "R$ 4,50", "ledger append-only; paga retrabalho", 2)]
        oh = 36
        gap = 10
        top = by - 30
        x0 = 36
        ow = W - x0
        trunk_x = 14
        c.setStrokeColor(DARK)
        c.setLineWidth(1.4)
        c.line(2 * (bw + 30) + bw / 2, by, 2 * (bw + 30) + bw / 2, by - 14)
        c.line(2 * (bw + 30) + bw / 2, by - 14, trunk_x, by - 14)
        c.line(trunk_x, by - 14, trunk_x, top - 3 * (oh + gap) - oh / 2)
        for i, (t, v, d, k) in enumerate(outs):
            y = top - i * (oh + gap) - oh
            arrow(c, trunk_x, y + oh / 2, x0 - 2, y + oh / 2, lw=1.2)
            fill_pattern(c, x0, y, 14, oh, k)
            box(c, x0 + 18, y, ow - 18 - 110, oh, "<b>%s</b>\n%s" % (t, d), size=8.6, fill=WHITE, stroke=DARK, lw=0.9, align="left", pad=6)
            box(c, W - 106, y, 106, oh, "<b>%s</b>" % v, size=12, fill=PALE, stroke=DARK, lw=0.9)
        dy = top - 4 * (oh + gap) - 6
        hh = dy - 4 if dy - 4 > 40 else 40
        box(c, 0, 0, W, hh, "<b>Se houver contestação em até 24 h ou defeito em até 90 dias:</b> os valores são congelados e a mediação em 3 camadas começa (retorno do 1º profissional, mediação documentada e resgate por 2º especialista pago pelo Fundo).",
            size=8.8, fill=PALE, stroke=DARK, lw=1, dash=(4, 3), align="left", pad=7)


class Quadrant(Diagram):
    def __init__(self, points, width=CONTENT_W * 0.94, height=300):
        super().__init__(width, height)
        self.points = points

    def paint(self, c):
        W, H = self.width, self.height
        ox, oy = 24, 28
        pw, ph = W - ox - 6, H - oy - 6
        c.setFillColor(ZEBRA)
        c.setStrokeColor(DARK)
        c.setLineWidth(1)
        c.rect(ox, oy, pw, ph, stroke=1, fill=1)
        c.setStrokeColor(RULE)
        c.line(ox + pw / 2, oy, ox + pw / 2, oy + ph)
        c.line(ox, oy + ph / 2, ox + pw, oy + ph / 2)
        label(c, ox + 6, oy + ph - 12, "Rápido, porém vulnerável a fraudes", 8, color=MID, font=FONTI)
        label(c, ox + pw - 6, oy + ph - 12, "Liderança tecnológica", 8, align="right", color=BLACK, font=FONTB)
        label(c, ox + 6, oy + 6, "Obsoleto (catálogos passivos)", 8, color=MID, font=FONTI)
        label(c, ox + pw - 6, oy + 6, "Seguro, porém burocrático e caro", 8, align="right", color=MID, font=FONTI)
        label(c, ox + pw / 2, 8, "Segurança transacional e garantia real  →", 8.5, align="center", color=DARK)
        c.saveState()
        c.translate(10, oy + ph / 2)
        c.rotate(90)
        c.setFont(FONT, 8.5)
        c.setFillColor(DARK)
        c.drawCentredString(0, 0, "Velocidade de despacho e liquidez  →")
        c.restoreState()
        for p in self.points:
            name, x, y, hero = p[:4]
            side = p[4] if len(p) > 4 else "r"
            px, py = ox + pw * x, oy + ph * y
            c.setFillColor(BLACK if hero else WHITE)
            c.setStrokeColor(BLACK)
            c.setLineWidth(1.2)
            c.circle(px, py, 6 if hero else 4.5, stroke=1, fill=1)
            f = FONTB if hero else FONT
            w = stringWidth(name, f, 8.4)
            if side == "r":
                tx, ty = px + 9, py - 3
            elif side == "l":
                tx, ty = px - 9 - w, py - 3
            elif side == "t":
                tx, ty = px - w / 2, py + 9
            else:
                tx, ty = px - w / 2, py - 15
            tx = min(max(tx, ox + 2), ox + pw - w - 2)
            label(c, tx, ty, name, 8.4, bold=hero)


class UseCase(Diagram):
    """Diagrama UML de casos de uso: associações desenhadas atrás das elipses (sem sobrepor textos)."""
    def __init__(self, width=LCONTENT_W, height=400):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        bx0, bx1 = 128, W - 138
        by0, by1 = 2, H - 2
        c.setStrokeColor(DARK)
        c.setLineWidth(1.5)
        c.setFillColor(ZEBRA)
        c.rect(bx0, by0, bx1 - bx0, by1 - by0, stroke=1, fill=1)
        label(c, (bx0 + bx1) / 2, by1 - 15, "«system»  Ecossistema Desperrengue (app público dual-role + cofre CEO + motor KYC/Escrow)", 9, True, align="center")
        names = {
            "UC01": "UC01 — Onboarding e KYC 3D", "UC02": "UC02 — Abrir OS (voz / SOS)", "UC03": "UC03 — Contratar e custodiar (Smart Escrow)",
            "UC04": "UC04 — Validar PIN de 4 dígitos", "UC05": "UC05 — Enviar orçamento grátis (Smart Split)", "UC06": "UC06 — Check-in / check-out forense",
            "UC07": "UC07 — Auditar VIO / NF-e (44 dígitos)", "UC08": "UC08 — Geo-Privacy Lock (HMAC)", "UC09": "UC09 — Passaporte ABNT NBR 5674",
            "UC10": "UC10 — Mediação em 3 camadas", "UC11": "UC11 — Maturação D+N e saque PIX", "UC12": "UC12 — Cockpit CEO e DRE CPC 47",
        }
        grid = [["UC02", "UC08", "UC03", "UC09"], ["UC01", "UC07", "UC10", "UC11"], ["UC05", "UC06", "UC04", "UC12"]]
        cols, rows = 4, 3
        cw = (bx1 - bx0 - 16) / cols
        rh = (by1 - by0 - 34) / rows
        pos = {}
        for r in range(rows):
            for k in range(cols):
                code = grid[r][k]
                pos[code] = (bx0 + 8 + cw * k + cw / 2, by1 - 30 - rh * r - rh / 2)
        ew, eh = cw - 22, rh - 24      # semi-eixos x2

        def actor(x, y, name, sub=None):
            c.setStrokeColor(BLACK)
            c.setLineWidth(1.3)
            c.setFillColor(WHITE)
            c.circle(x, y + 30, 7, stroke=1, fill=1)
            c.line(x, y + 23, x, y + 6)
            c.line(x - 11, y + 17, x + 11, y + 17)
            c.line(x, y + 6, x - 9, y - 7)
            c.line(x, y + 6, x + 9, y - 7)
            label(c, x, y - 19, name, 8.6, True, align="center")
            if sub:
                label(c, x, y - 29, sub, 7.4, align="center", color=MID)
            return (x, y + 17)

        ax = 56
        rx = W - 66
        y_r1, y_r2, y_r3 = pos["UC02"][1], pos["UC01"][1], pos["UC05"][1]
        a_cli = actor(ax, y_r1 + 8, "Cliente / Morador", "(demanda B2C)")
        a_usr = actor(ax, (y_r1 + y_r3) / 2 + 6, "Usuário unificado", "(login dual-role)")
        a_pro = actor(ax, y_r3 - 8, "Profissional MEI", "(33 categorias)")
        a_gw = actor(rx, y_r1 + 8, "Gateway PIX", "Asaas · Efí · Inter")
        a_gv = actor(rx, y_r2 - 4, "Governo e fiscal", "SEFAZ · SERPRO · ICP-Brasil")
        a_ceo = actor(rx, y_r3 - 8, "CEO soberano", "(app Dual-APK isolado)")

        def assoc(a, code):
            px, py = pos[code]
            c.setStrokeColor(MID)
            c.setLineWidth(0.9)
            c.line(a[0] + (12 if a[0] < bx0 else -12), a[1], px, py)

        for code in ("UC02", "UC03", "UC04", "UC09", "UC10"):
            assoc(a_cli, code)
        assoc(a_usr, "UC01")
        for code in ("UC05", "UC06", "UC04", "UC11"):
            assoc(a_pro, code)
        for code in ("UC03", "UC11"):
            assoc(a_gw, code)
        for code in ("UC07", "UC01"):
            assoc(a_gv, code)
        assoc(a_ceo, "UC12")

        def rel(a, b, kind):
            (x1, y1), (x2, y2) = pos[a], pos[b]
            dx, dy = x2 - x1, y2 - y1
            d = math.hypot(dx, dy)
            ux, uy = dx / d, dy / d
            # ponto na borda da elipse
            def edge(cx, cy, ux_, uy_):
                t = 1.0 / math.sqrt((ux_ / (ew / 2)) ** 2 + (uy_ / (eh / 2)) ** 2)
                return cx + ux_ * t, cy + uy_ * t
            sx, sy = edge(x1, y1, ux, uy)
            ex, ey = edge(x2, y2, -ux, -uy)
            arrow(c, sx, sy, ex, ey, lw=1.0, dash=(4, 3), head=6.5, color=BLACK)
            mx, my = (sx + ex) / 2, (sy + ey) / 2
            tw = stringWidth("«%s»" % kind, FONTI, 7.6)
            c.setFillColor(ZEBRA)
            c.rect(mx - tw / 2 - 2, my - 4, tw + 4, 10, stroke=0, fill=1)
            label(c, mx, my - 2, "«%s»" % kind, 7.6, align="center", font=FONTI)

        # elipses por cima das associações
        for code, (cx, cy) in pos.items():
            c.setFillColor(WHITE)
            c.setStrokeColor(DARK)
            c.setLineWidth(1.1)
            c.ellipse(cx - ew / 2, cy - eh / 2, cx + ew / 2, cy + eh / 2, stroke=1, fill=1)
            lines, s = fit(names[code], FONT, 8.8, 7.4, ew * 0.78, eh * 0.78)
            c.setFillColor(BLACK)
            c.setFont(FONT, s)
            ty = cy + len(lines) * s * 1.15 / 2 - s * 0.85
            for ln in lines:
                c.drawCentredString(cx, ty, ln)
                ty -= s * 1.15
        rel("UC02", "UC08", "include")
        rel("UC01", "UC07", "include")
        rel("UC05", "UC07", "include")
        rel("UC04", "UC11", "include")
        rel("UC10", "UC03", "extend")
        # herança dos atores
        c.setStrokeColor(BLACK)
        c.setLineWidth(1)
        arrow(c, ax - 20, a_cli[1] - 22, ax - 20, a_usr[1] + 26, head=7, lw=1)
        arrow(c, ax + 20, a_pro[1] + 28, ax + 20, a_usr[1] - 12, head=7, lw=1)
        label(c, ax + 26, (a_usr[1] + a_cli[1]) / 2 - 4, "herança", 7.2, color=MID)


# ================================================================================================
# Revisões 2
# ================================================================================================
class ERD(Diagram):
    def __init__(self, width=CONTENT_W, height=300):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        ew = (W - 2 * 46) / 3
        gx = ew + 46

        def ent(col, row, name, fields):
            x = col * gx
            h = 18 + len(fields) * 12 + 6
            top = H - row * 150
            y = top - h
            c.setFillColor(WHITE)
            c.setStrokeColor(DARK)
            c.setLineWidth(1.1)
            c.rect(x, y, ew, h, stroke=1, fill=1)
            c.setFillColor(DARK)
            c.rect(x, y + h - 18, ew, 18, stroke=0, fill=1)
            label(c, x + 6, y + h - 13, name, 9, True, color=WHITE)
            yy = y + h - 31
            for f in fields:
                label(c, x + 6, yy, f, 8, font="Mono")
                yy -= 12
            return dict(x=x, y=y, w=ew, h=h)

        p = ent(0, 0, "profiles", ["id (= auth.uid)", "active_role · is_provider", "cpf_hash · face_hash", "kyc_status · rts_score", "waterfall_tier_rank", "clawback_debt_cents"])
        j = ent(1, 0, "jobs", ["id · client_id", "provider_id · category", "labor_amount_cents", "materials_amount_cents", "escrow_status", "checkout_pin_hash", "photo hashes (dHash)"])
        e = ent(2, 0, "escrow_maturation", ["id · job_id (UNIQUE)", "provider_id", "amount_cents", "release_at (D+2/5/7)", "status"])
        k = ent(0, 1, "kyc_submissions", ["id · user_id", "document hashes", "liveness · ocr flags", "face_match_score", "status"])
        m = ent(1, 1, "job_mediations", ["id · job_id", "opened_by · reason", "sla_first_response", "layer (1 | 2 | 3)", "status"])
        w = ent(2, 1, "warranty_pool_ledger", ["id · job_id", "entry_type", "amount_cents", "balance_after_cents"])

        def hline(a, b, label_txt, ya=None):
            y = (a["y"] + a["h"] - 40) if ya is None else ya
            c.setStrokeColor(MID)
            c.setLineWidth(1.2)
            c.line(a["x"] + a["w"], y, b["x"], y)
            label(c, (a["x"] + a["w"] + b["x"]) / 2, y + 4, label_txt, 8, align="center", color=DARK)

        def vline(a, b, label_txt, xo=0.5):
            x = a["x"] + a["w"] * xo
            c.setStrokeColor(MID)
            c.setLineWidth(1.2)
            c.line(x, a["y"], x, b["y"] + b["h"])
            label(c, x + 5, (a["y"] + b["y"] + b["h"]) / 2 - 3, label_txt, 8, color=DARK)

        hline(p, j, "1 : N")
        hline(j, e, "1 : 1")
        vline(p, k, "1 : N")
        vline(j, m, "1 : N")
        # jobs -> warranty_pool_ledger (cotovelo)
        x1 = j["x"] + j["w"] * 0.85
        y1 = j["y"]
        ymid = (j["y"] + m["y"] + m["h"]) / 2 + 4
        x2 = w["x"] + w["w"] * 0.5
        y2 = w["y"] + w["h"]
        c.setStrokeColor(MID)
        c.setLineWidth(1.2)
        p_ = c.beginPath()
        p_.moveTo(x1, y1)
        p_.lineTo(x1, ymid)
        p_.lineTo(x2, ymid)
        p_.lineTo(x2, y2)
        c.drawPath(p_, stroke=1, fill=0)
        label(c, (x1 + x2) / 2, ymid + 4, "1 : N", 8, align="center", color=DARK)


class BscMap(Diagram):
    def __init__(self, width=CONTENT_W, height=330):
        super().__init__(width, height)

    def paint(self, c):
        W, H = self.width, self.height
        rows = [
            ("1. FINANCEIRA", ["Fundo de Garantia autossustentável (carve-out 1,5%)", "Margem líquida de 13,5% da mão de obra", "LTV/CAC ≥ 9×"]),
            ("2. CLIENTE E PATRIMÔNIO", ["Atendimento SOS em menos de 60 s", "Garantia de 3 camadas e liquidação por PIN", "Passaporte do imóvel (ABNT NBR 5674)"]),
            ("3. PROCESSOS INTERNOS", ["Busca geoespacial em menos de 12 ms", "Bloqueio de foto falsa 100%", "Mediação decidida em até 24 h"]),
            ("4. APRENDIZADO E TECNOLOGIA", ["KYC e liveness no aparelho (R$ 0,00)", "Reputação RTS atualizada em O(1)", "Testes automatizados (Flutter, SQL, Python)"]),
        ]
        n = len(rows)
        gap = 26
        rh = (H - (n - 1) * gap) / n
        for i, (title, items) in enumerate(rows):
            y = H - (i + 1) * rh - i * gap
            box(c, 0, y, W * 0.22, rh, title, size=9.5, bold=True, fill=DARK, color=WHITE, stroke=DARK)
            iw = (W * 0.78 - 20 - 2 * 10) / 3
            for j, t in enumerate(items):
                box(c, W * 0.22 + 20 + j * (iw + 10), y + 8, iw, rh - 16, t, size=9, minsize=7.4, fill=WHITE if i % 2 else PALE, stroke=DARK)
            if i < n - 1:
                arrow(c, W * 0.5, y - gap + 2, W * 0.5, y - 2, head=7)
                label(c, W * 0.5 + 12, y - gap / 2 - 3, "gera", 8, color=MID, font=FONTI)
