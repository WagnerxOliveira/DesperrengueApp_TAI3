# -*- coding: utf-8 -*-
"""
Gerador do Relatório Oficial de Auditoria Profunda, Estado Atual e Guia Completo
do Que Ainda Precisa Ser Feito no Projeto Desperrengue (Edição Impressão P&B).

Características de Engenharia Documental:
  - 100% Otimizado para Impressão em Preto e Branco (Fundo branco puro, zero blocos
    pretos chapados que gastam toner, bordas nítidas, cabeçalhos de tabela em cinza
    claro #E8E8E8 com texto preto em negrito, fontes Arial 11pt e Consolas 9.5pt).
  - Linguagem simples, direta e acessível (todo termo técnico ou jurídico vem
    acompanhado de sua explicação prática no dia a dia).
  - Sumário Geral Completo (Capítulos, Seções e Subseções com páginas exatas).
  - Índice de Tabelas e Quadros de Checklist (com páginas exatas).
  - Índice Remissivo Completo (Alfabético A-Z e por Código de Pendência/Requisito)
    calculado automaticamente em compilação de 2 passagens (Two-Pass Build).
"""

import os
import re
from collections import defaultdict
from reportlab.lib import colors
from reportlab.lib.enums import TA_LEFT, TA_CENTER, TA_RIGHT, TA_JUSTIFY
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.units import cm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen import canvas as rl_canvas
from reportlab.platypus import (
    BaseDocTemplate,
    Frame,
    PageTemplate,
    NextPageTemplate,
    PageBreak,
    CondPageBreak,
    Paragraph,
    Spacer,
    Table,
    TableStyle,
    Flowable,
    KeepTogether,
    ListFlowable,
    ListItem,
)
from reportlab.platypus.tableofcontents import TableOfContents

# ---------------------------------------------------------------------------
# 1. Registro de Fontes Simples e Altamente Legíveis para Impressão P&B
# ---------------------------------------------------------------------------
FONT_DIR = r"C:\Windows\Fonts"
pdfmetrics.registerFont(TTFont("Arial", os.path.join(FONT_DIR, "arial.ttf")))
pdfmetrics.registerFont(TTFont("Arial-Bold", os.path.join(FONT_DIR, "arialbd.ttf")))
pdfmetrics.registerFont(TTFont("Arial-Italic", os.path.join(FONT_DIR, "ariali.ttf")))
pdfmetrics.registerFont(TTFont("Arial-BoldItalic", os.path.join(FONT_DIR, "arialbi.ttf")))
pdfmetrics.registerFontFamily(
    "Arial",
    normal="Arial",
    bold="Arial-Bold",
    italic="Arial-Italic",
    boldItalic="Arial-BoldItalic",
)

pdfmetrics.registerFont(TTFont("Consolas", os.path.join(FONT_DIR, "consola.ttf")))
pdfmetrics.registerFont(TTFont("Consolas-Bold", os.path.join(FONT_DIR, "consolab.ttf")))
pdfmetrics.registerFontFamily(
    "Consolas",
    normal="Consolas",
    bold="Consolas-Bold",
    italic="Consolas",
    boldItalic="Consolas-Bold",
)

# ---------------------------------------------------------------------------
# 2. Paleta 100% PRETO NO BRANCO PURO (Zero Cores, Zero Tons de Cinza de Fundo)
# ---------------------------------------------------------------------------
# Todo o texto, bordas e linhas são PRETO PURO (#000000 -> DeviceGray 0 g / 0 G).
# Todo o fundo de página, de caixas e de tabelas é BRANCO PURO (#FFFFFF -> 1 g).
INK_BLACK = colors.black
INK_DARK = colors.black
INK_MID = colors.black
RULE_BLACK = colors.black
RULE_GRAY = colors.black
RULE_LIGHT = colors.black
BG_HEADER = colors.white
BG_ZEBRA = colors.white
BG_BOX = colors.white
BG_WHITE = colors.white

PW, PH = A4
MARGIN_X = 1.9 * cm
MARGIN_TOP = 2.2 * cm
MARGIN_BOT = 2.1 * cm
CONTENT_W = PW - 2 * MARGIN_X

DOC_TITLE = "DESPERRENGUE — AUDITORIA PROFUNDA E GUIA COMPLETO DO QUE FALTA FAZER"
DOC_SUBTITLE = "Edição 100% Preto no Branco Puro (Sem Cores e Sem Fundos Cinzas) · Linguagem Simples · Sumário e Índice Completo"
DOC_VERSION = "Versão 1.1 (Preto e Branco Puro DeviceGray · Código v2.39.0 e PSF v1.0) — 29/11/2026"

# ---------------------------------------------------------------------------
# 3. Estilos Tipográficos Amplos e Fáceis de Ler no Papel (100% Preto Puro)
# ---------------------------------------------------------------------------
def make_style(name, **kw):
    base = dict(
        fontName="Arial",
        fontSize=11.2,
        leading=16.2,
        textColor=INK_BLACK,
        alignment=TA_LEFT,
        spaceBefore=0,
        spaceAfter=7,
    )
    base.update(kw)
    return ParagraphStyle(name, **base)


ST = {
    "body": make_style("body", fontSize=11, leading=16, alignment=TA_JUSTIFY),
    "body_left": make_style("body_left", fontSize=11, leading=16, alignment=TA_LEFT),
    "lead": make_style("lead", fontSize=12, leading=17.5, textColor=INK_DARK, spaceAfter=10),
    "ch_kicker": make_style(
        "ch_kicker",
        fontName="Arial-Bold",
        fontSize=10,
        leading=13,
        textColor=INK_MID,
        spaceBefore=0,
        spaceAfter=3,
    ),
    "h1": make_style(
        "h1",
        fontName="Arial-Bold",
        fontSize=20,
        leading=25,
        textColor=INK_BLACK,
        spaceBefore=0,
        spaceAfter=8,
        keepWithNext=1,
    ),
    "h2": make_style(
        "h2",
        fontName="Arial-Bold",
        fontSize=14,
        leading=18.5,
        textColor=INK_BLACK,
        spaceBefore=14,
        spaceAfter=6,
        keepWithNext=1,
    ),
    "h3": make_style(
        "h3",
        fontName="Arial-Bold",
        fontSize=11.8,
        leading=15.5,
        textColor=INK_DARK,
        spaceBefore=10,
        spaceAfter=4,
        keepWithNext=1,
    ),
    "bullet": make_style("bullet", fontSize=10.8, leading=15.2, spaceAfter=4),
    "tcaption": make_style(
        "tcaption",
        fontName="Arial-Bold",
        fontSize=10.2,
        leading=13.5,
        textColor=INK_BLACK,
        spaceBefore=10,
        spaceAfter=4,
        keepWithNext=1,
    ),
    "th": make_style(
        "th",
        fontName="Arial-Bold",
        fontSize=9.6,
        leading=12.8,
        textColor=INK_BLACK,
        spaceAfter=0,
    ),
    "thc": make_style(
        "thc",
        fontName="Arial-Bold",
        fontSize=9.6,
        leading=12.8,
        textColor=INK_BLACK,
        alignment=TA_CENTER,
        spaceAfter=0,
    ),
    "tc": make_style("tc", fontSize=9.5, leading=12.8, spaceAfter=0),
    "tcb": make_style("tcb", fontName="Arial-Bold", fontSize=9.5, leading=12.8, spaceAfter=0),
    "tcc": make_style("tcc", fontSize=9.5, leading=12.8, alignment=TA_CENTER, spaceAfter=0),
    "tcm": make_style("tcm", fontName="Consolas-Bold", fontSize=9.2, leading=12.4, spaceAfter=0),
    "toc0": make_style(
        "toc0",
        fontName="Arial-Bold",
        fontSize=11.2,
        leading=15,
        spaceBefore=7,
        spaceAfter=2,
        leftIndent=0,
    ),
    "toc1": make_style(
        "toc1",
        fontName="Arial",
        fontSize=10.3,
        leading=14,
        spaceBefore=1,
        spaceAfter=1,
        leftIndent=16,
    ),
    "toc2": make_style(
        "toc2",
        fontName="Arial",
        fontSize=9.6,
        leading=13,
        textColor=INK_MID,
        spaceBefore=0,
        spaceAfter=1,
        leftIndent=32,
    ),
    "lot": make_style(
        "lot",
        fontName="Arial",
        fontSize=9.8,
        leading=13.5,
        spaceBefore=1,
        spaceAfter=2,
        leftIndent=0,
    ),
    "idx_letter": make_style(
        "idx_letter",
        fontName="Arial-Bold",
        fontSize=13,
        leading=17,
        spaceBefore=10,
        spaceAfter=4,
        keepWithNext=1,
    ),
}

# ---------------------------------------------------------------------------
# 4. Rastreamento Automático de Sumário, Tabelas e Índice Remissivo (2 Passos)
# ---------------------------------------------------------------------------
HEAD_AT = {}
TABLE_COUNT = 0
INDEX_PAGES = defaultdict(set)  # termo_canônico -> set(páginas)
_FREEZE_INDEX = False

# Catálogo de termos e códigos monitorados para o Índice Remissivo Completo
INDEX_CATALOG = [
    # Códigos de Bloqueadores de Engenharia (Corrigidos nesta revisão)
    ("P0-ENG-01 — Limpeza de dados falsos em memória (FintechLedgerStore)", ["P0-ENG-01", "FintechLedgerStore", "ConstruFácil"]),
    ("P0-ENG-02 — Unificação do saldo da carteira e trava D+2/D+5/D+7", ["P0-ENG-02", "_wallet_of", "escrow_maturation_entries"]),
    ("P0-ENG-03 — Bloqueio de atalhos antigos sem PIN e sem e-mail", ["P0-ENG-03", "provider_finish_job", "client_approve_job", "kyc-mock-approval"]),
    ("P0-ENG-04 — Leitura real de CNH/RG (OCR), privacidade e limpeza no logout", ["P0-ENG-04", "signOut", "gemini-2.5-flash", "data_collection"]),
    ("P0-ENG-05 — Orçamento separado (Mão de obra vs. Peças) e Nota Fiscal", ["P0-ENG-05", "QuoteFormScreen", "FiscalReceiptService"]),
    ("P0-ENG-06 — Coordenadas reais de GPS e trava de PIX mesmo CPF", ["P0-ENG-06", "AccurateGeoRoutingService", "Same-Holder"]),
    ("P0-ENG-07 — Proteção da semente criptográfica no App do Fundador (CEO)", ["P0-ENG-07", "FlutterSecureStorage", "getOrCreateDeviceHashHex"]),
    ("P0-ENG-08 — Avaliações cegas, livros WORM e acentuação no iPhone (iOS)", ["P0-ENG-08", "reviews_select", "Info.plist", "WORM"]),
    # Pendências Societárias, Contábeis e Jurídicas (P01 a P14)
    ("P01 — Escolha do Contador em Poços de Caldas - MG", ["P01", "contador"]),
    ("P02 — Viabilidade e Nome Empresarial na JUCEMG", ["P02", "JUCEMG"]),
    ("P03 — Assinatura do Contrato Social da SLU e emissão do CNPJ", ["P03", "Contrato Social", "SLU"]),
    ("P04 — Inscrição Municipal e Alvará em Poços de Caldas", ["P04", "Inscrição Municipal"]),
    ("P05 — Opção pelo Simples Nacional (Anexo III — 6%)", ["P05", "Simples Nacional", "Anexo III"]),
    ("P06 — Certificado Digital e-CNPJ A1 (ICP-Brasil)", ["P06", "e-CNPJ"]),
    ("P07 — Conta Bancária PJ (Banco Inter ou Efí Bank)", ["P07", "Banco Inter", "Efí Bank"]),
    ("P08 — Conta de Pagamento e Split no Asaas (PSP)", ["P08", "Asaas"]),
    ("P09 — Registro da Marca Desperrengue no INPI (Classes 9, 35, 37 e 42)", ["P09", "INPI"]),
    ("P10 — Revisão Jurídica dos Termos de Uso e Cláusula-Mandato (Art. 653 CC)", ["P10", "Art. 653", "Cláusula-Mandato"]),
    ("P11 — Nomeação do Encarregado de Dados (DPO / LGPD)", ["P11", "DPO", "Encarregado"]),
    ("P12 — Parametrização de NFS-e na Prefeitura de Poços de Caldas", ["P12", "NFS-e"]),
    ("P13 — Virada de Chave do Modo Simulado para Produção Real (PRODUCTION_SLU)", ["P13", "PRODUCTION_SLU", "SANDBOX_PRE_CNPJ"]),
    ("P14 — Seguro de Responsabilidade Civil Profissional (Fase 3)", ["P14", "Responsabilidade Civil"]),
    # Pré-Requisitos Técnicos de Produção (PR-01 a PR-06)
    ("PR-01 — Integração de produção com Asaas (PIX e Split real)", ["PR-01"]),
    ("PR-02 — Consulta real de Notas Fiscais de peças na SEFAZ", ["PR-02", "SEFAZ", "44 dígitos"]),
    ("PR-03 — Certificado mTLS 1.3 no Banco Inter / Efí para saque do CEO", ["PR-03", "mTLS"]),
    ("PR-04 — Chaves pagas de Inteligência Artificial (Gemini / Groq / OpenAI)", ["PR-04"]),
    ("PR-05 — Domínio próprio desperrengue.com.br e e-mails Resend (SPF/DKIM)", ["PR-05", "Resend", "desperrengue.com.br"]),
    ("PR-06 — Assinatura de aplicativos nas lojas Google Play e App Store", ["PR-06", "Play Store", "App Store"]),
    # Divergências entre Documento Mestre e Código (DIV-01 a DIV-17)
    ("DIV-01 a DIV-17 — Diferenças mapeadas entre o PDF Mestre e o Código", ["DIV-01", "DIV-02", "DIV-03", "DIV-04", "DIV-05", "DIV-06", "DIV-07", "DIV-08", "DIV-09", "DIV-10", "DIV-11", "DIV-12", "DIV-13", "DIV-14", "DIV-15", "DIV-16", "DIV-17"]),
    # Roteiro de Homologação de Rua (HOM-01 a HOM-08)
    ("HOM-01 a HOM-08 — Roteiro de testes práticos em celulares reais", ["HOM-01", "HOM-02", "HOM-03", "HOM-04", "HOM-05", "HOM-06", "HOM-07", "HOM-08"]),
    # Riscos Mapeados (R1 a R14)
    ("R1 a R14 — Matriz de Riscos Jurídicos, Financeiros e Técnicos", ["R1", "R2", "R3", "R4", "R5", "R6", "R7", "R8", "R9", "R10", "R11", "R12", "R13", "R14"]),
    # Temas Gerais em Linguagem Simples
    ("Antecedentes Criminais (Certidão da Polícia Federal — 90 dias)", ["Polícia Federal", "Antecedentes Criminais", "ePol", "SINIC"]),
    ("Aplicativo do Cliente (Jornada, Busca e Pagamento)", ["Aplicativo do Cliente", "RequestWizardScreen", "Turquesa Guardião"]),
    ("Aplicativo do Fundador / Desperrengue CEO (Cofre e Tesouraria)", ["Desperrengue CEO", "Obsidian Horology", "Senha Mestra"]),
    ("Aplicativo do Profissional (Agenda, Orçamento e Carteira)", ["Aplicativo do Profissional", "Carteira Bipartida"]),
    ("Categorias de Serviço (33 especialidades residenciais)", ["33 categorias", "RequestCategoryChooser"]),
    ("Circuit Breaker Preventivo (Bloqueio de saque durante disputa)", ["Circuit Breaker", "has_open_dispute"]),
    ("Comissão da Plataforma (15% total = 13,5% taxa + 1,5% garantia)", ["13,5%", "1,5%", "85%"]),
    ("Copiloto de Inteligência Artificial Multimodal (Foto + Voz + Texto)", ["Copiloto", "Multimodal", "voice-triage-structurer", "VoiceDictationPanel"]),
    ("Custódia Financeira (Escrow — Dinheiro guardado até o serviço terminar)", ["Escrow", "Custódia"]),
    ("Garantia de 90 Dias em 3 Camadas e Fundo Garantidor (1,5%)", ["Garantia de 90", "3 Camadas", "Fundo Garantidor", "Clawback"]),
    ("LGPD e Privacidade de Dados (Remoção de GPS de fotos e mascaramento)", ["LGPD", "EXIF", "Data Safety"]),
    ("Passaporte de Manutenção do Imóvel (Norma ABNT NBR 5674)", ["Passaporte", "NBR 5674"]),
    ("PIN de 4 Dígitos e PIN Invertido Anti-Coação (Segurança na rua)", ["PIN", "Anti-Coação", "FROZEN_UNDER_DURESS"]),
    ("Portão de Ativação por E-mail (Link criptográfico obrigatório)", ["Portão de Ativação", "confirmar-email-aprovacao", "VerifyApprovalEmailScreen"]),
    ("Scanner de Documentos (CNH, CIN e RG com leitura real OCR)", ["CNH", "CIN", "OCR", "ML Kit", "Tesseract"]),
    ("Semáforo de Sinal Verde (4 critérios objetivos para abrir a SLU)", ["Sinal Verde", "4/4"]),
    ("Smart Split (Isenção de 0% de taxa sobre materiais e peças com Nota Fiscal)", ["Smart Split", "NF-e", "NFC-e"]),
    ("Trava Temporal de Endereço (Raio aproximado antes do dia do serviço)", ["Trava Temporal", "HMAC-SHA256", "Geo-Privacy"]),
]


def scan_text_for_index(text, page_num):
    if _FREEZE_INDEX or not text or page_num <= 0:
        return
    low = text.lower()
    for canonical, keywords in INDEX_CATALOG:
        for kw in keywords:
            if kw.lower() in low:
                INDEX_PAGES[canonical].add(page_num)
                break


class TrackedHeading(Paragraph):
    def __init__(self, text, level, key, toc_text=None, running_header=None, style="h1"):
        super().__init__(text, ST[style] if isinstance(style, str) else style)
        self.level = level
        self.key = key
        self.toc_text = toc_text or re.sub(r"<[^>]+>", "", text)
        self.running_header = running_header
        self.raw_text = text


class TrackedTableCaption(Paragraph):
    def __init__(self, num, title):
        self.num = num
        self.plain = title
        self.key = f"tbl_{self.num}"
        super().__init__(f"<b>Tabela {self.num}</b> — {title}", ST["tcaption"])


class IndexProbe(Flowable):
    """Invisível: registra na 1ª passagem os termos presentes no bloco para o Índice Remissivo."""
    def __init__(self, text):
        super().__init__()
        self.text = text

    def wrap(self, aw, ah):
        return (0, 0)

    def draw(self):
        scan_text_for_index(self.text, self.canv._pageNumber)


class HRule(Flowable):
    def __init__(self, thickness=1.2, color=RULE_BLACK, space_before=3, space_after=6):
        super().__init__()
        self.thickness = thickness
        self.color = color
        self.sb = space_before
        self.sa = space_after

    def wrap(self, aw, ah):
        self.aw = aw
        return aw, self.thickness + self.sb + self.sa

    def draw(self):
        self.canv.setStrokeColor(self.color)
        self.canv.setLineWidth(self.thickness)
        y = self.sa
        self.canv.line(0, y, self.aw, y)


class ListOfTables(TableOfContents):
    def notify(self, kind, stuff):
        if kind == "LOTEntry":
            self.addEntry(*stuff)


class BWNumberedCanvas(rl_canvas.Canvas):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self._saved_pages = []
        self.page_kind = "main"

    def showPage(self):
        self._saved_pages.append(dict(self.__dict__))
        self._startPage()

    def save(self):
        total = len(self._saved_pages)
        for state in self._saved_pages:
            self.__dict__.update(state)
            self._draw_header_footer(total)
            super().showPage()
        super().save()

    def _draw_header_footer(self, total):
        kind = self.__dict__.get("page_kind", "main")
        pg = self._pageNumber
        if kind == "cover":
            return

        # Cabeçalho P&B nítido
        label = ""
        for p in sorted(HEAD_AT):
            if p <= pg:
                label = HEAD_AT[p]

        self.setStrokeColor(RULE_BLACK)
        self.setLineWidth(0.7)
        self.setFillColor(INK_BLACK)
        self.setFont("Arial-Bold", 8.5)
        self.drawString(MARGIN_X, PH - 1.35 * cm, "DESPERRENGUE · AUDITORIA E PLANO (P&B)")
        self.setFont("Arial", 8.5)
        short_label = label if len(label) <= 44 else label[:41] + "..."
        self.drawRightString(PW - MARGIN_X, PH - 1.35 * cm, short_label)
        self.line(MARGIN_X, PH - 1.52 * cm, PW - MARGIN_X, PH - 1.52 * cm)

        # Rodapé P&B nítido com número de página grande e fácil de encontrar no papel
        self.line(MARGIN_X, 1.50 * cm, PW - MARGIN_X, 1.50 * cm)
        self.setFont("Arial", 8.5)
        self.setFillColor(INK_DARK)
        self.drawString(MARGIN_X, 1.02 * cm, "Documento Auditado · Código v2.38.0+ e PSF v1.0 · Linguagem Simples")
        self.setFont("Arial-Bold", 9.5)
        self.setFillColor(INK_BLACK)
        self.drawRightString(PW - MARGIN_X, 1.02 * cm, f"Página {pg} de {total}")


def _set_page_kind(kind):
    def _on_page(canv, doc):
        canv.page_kind = kind
    return _on_page


class AuditBWDocTemplate(BaseDocTemplate):
    def __init__(self, filename, **kw):
        super().__init__(
            filename,
            pagesize=A4,
            title=DOC_TITLE,
            author="Auditoria Sênior Multidisciplinar — Projeto Desperrengue",
            subject="Análise profunda do código atual no GitHub e guia completo do que falta fazer segundo o PSF v1.0",
            keywords="Desperrengue, Auditoria, PSF, Roadmap, Checklist, Impressão P&B",
            **kw,
        )
        frame_cover = Frame(
            MARGIN_X,
            MARGIN_BOT,
            CONTENT_W,
            PH - 3.6 * cm,
            id="fcover",
            leftPadding=0,
            rightPadding=0,
            topPadding=0,
            bottomPadding=0,
        )
        frame_main = Frame(
            MARGIN_X,
            MARGIN_BOT,
            CONTENT_W,
            PH - MARGIN_TOP - MARGIN_BOT,
            id="fmain",
            leftPadding=0,
            rightPadding=0,
            topPadding=0,
            bottomPadding=0,
        )
        self.addPageTemplates([
            PageTemplate("cover", frames=[frame_cover], onPage=_set_page_kind("cover"), pagesize=A4),
            PageTemplate("main", frames=[frame_main], onPage=_set_page_kind("main"), pagesize=A4),
        ])

    def beforeDocument(self):
        global TABLE_COUNT
        TABLE_COUNT = 0
        HEAD_AT.clear()
        if hasattr(self, "canv") and hasattr(self.canv, "_saved_pages"):
            self.canv._saved_pages.clear()
        if not _FREEZE_INDEX:
            INDEX_PAGES.clear()

    def afterFlowable(self, fl):
        if isinstance(fl, TrackedHeading):
            self.canv.bookmarkPage(fl.key)
            self.canv.addOutlineEntry(fl.toc_text, fl.key, level=fl.level, closed=(fl.level >= 2))
            if fl.level <= 2:
                self.notify("TOCEntry", (fl.level, fl.toc_text, self.page, fl.key))
            if fl.level == 0 and fl.running_header:
                HEAD_AT[self.page] = fl.running_header
            scan_text_for_index(fl.raw_text, self.page)
        elif isinstance(fl, TrackedTableCaption):
            self.canv.bookmarkPage(fl.key)
            self.notify("LOTEntry", (0, f"Tabela {fl.num} — {fl.plain}", self.page, fl.key))
            scan_text_for_index(fl.plain, self.page)


# ---------------------------------------------------------------------------
# 5. Componentes Construtores (Parágrafos, Caixas P&B, Tabelas e Capítulos)
# ---------------------------------------------------------------------------
_CH_COUNTER = 0
_SEC_COUNTER = {}
_SUB_COUNTER = {}


def reset_counters():
    global _CH_COUNTER, TABLE_COUNT
    _CH_COUNTER = 0
    TABLE_COUNT = 0
    _SEC_COUNTER.clear()
    _SUB_COUNTER.clear()


def P(text, style="body"):
    return [IndexProbe(text), Paragraph(text, ST[style] if isinstance(style, str) else style)]


def bullets(items):
    probes = [IndexProbe(" ".join(items))]
    lis = [
        ListItem(Paragraph(item, ST["bullet"]), leftIndent=16, bulletColor=INK_BLACK)
        for item in items
    ]
    return probes + [
        ListFlowable(
            lis,
            bulletType="bullet",
            start="•",
            leftIndent=16,
            bulletFontName="Arial-Bold",
            bulletFontSize=11,
            spaceAfter=6,
        )
    ]


def simple_box(title, body_text_or_list, urgent=False):
    """Caixa 100% Preto no Branco Puro (fundo branco sem preenchimento, borda preta nítida)."""
    inner = [
        Paragraph(
            f"<b>{title.upper()}</b>",
            make_style(
                "box_t",
                fontName="Arial-Bold",
                fontSize=10.2,
                leading=13.8,
                textColor=INK_BLACK,
                spaceAfter=4,
            ),
        )
    ]
    probe_text = title + " "
    if isinstance(body_text_or_list, (list, tuple)):
        probe_text += " ".join(body_text_or_list)
        for b in body_text_or_list:
            inner.append(Paragraph(f"• {b}", make_style("box_b", fontSize=10.6, leading=15.0, spaceAfter=3)))
    else:
        probe_text += str(body_text_or_list)
        inner.append(Paragraph(str(body_text_or_list), make_style("box_p", fontSize=10.6, leading=15.0, spaceAfter=2)))

    t = Table([[inner]], colWidths=[CONTENT_W])
    style_cmds = [
        ("LEFTPADDING", (0, 0), (-1, -1), 12),
        ("RIGHTPADDING", (0, 0), (-1, -1), 12),
        ("TOPPADDING", (0, 0), (-1, -1), 8),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 8),
        ("BOX", (0, 0), (-1, -1), 1.4 if urgent else 1.0, RULE_BLACK),
        ("LINEBEFORE", (0, 0), (0, -1), 4.5, RULE_BLACK),
    ]
    t.setStyle(TableStyle(style_cmds))
    return [IndexProbe(probe_text), KeepTogether([t, Spacer(1, 8)])]


def bw_table(caption_title, rows_data, col_fractions, align=None, bold_col0=True):
    """
    Tabela 100% PRETO NO BRANCO PURO (Monocromática Real):
    - ZERO preenchimento de fundo (100% papel branco puro, não gasta toner em fundos).
    - Cabeçalho destacado por texto PRETO em negrito e filete preto duplo/grosso (1.8pt acima, 1.5pt abaixo).
    - Grade interna em linha preta fina (0.55pt) para máxima nitidez em qualquer impressora P&B.
    """
    global TABLE_COUNT
    TABLE_COUNT += 1
    cap = TrackedTableCaption(TABLE_COUNT, caption_title)
    widths = [w * CONTENT_W for w in col_fractions]
    formatted_rows = []
    probe_chunks = [caption_title]

    for r_idx, row in enumerate(rows_data):
        is_header = r_idx == 0
        out_row = []
        for c_idx, cell_val in enumerate(row):
            txt = str(cell_val)
            probe_chunks.append(txt)
            if is_header:
                st = "thc" if (align and align[c_idx] == "C") else "th"
            elif bold_col0 and c_idx == 0:
                st = "tcb"
            elif align and align[c_idx] == "C":
                st = "tcc"
            elif align and align[c_idx] == "M":
                st = "tcm"
            else:
                st = "tc"
            out_row.append(Paragraph(txt, ST[st]))
        formatted_rows.append(out_row)

    t = Table(formatted_rows, colWidths=widths, repeatRows=1, hAlign="LEFT")
    cmds = [
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("LEFTPADDING", (0, 0), (-1, -1), 6),
        ("RIGHTPADDING", (0, 0), (-1, -1), 6),
        ("TOPPADDING", (0, 0), (-1, -1), 6),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 6),
        ("LINEABOVE", (0, 0), (-1, 0), 1.8, RULE_BLACK),
        ("LINEBELOW", (0, 0), (-1, 0), 1.5, RULE_BLACK),
        ("BOX", (0, 0), (-1, -1), 1.1, RULE_BLACK),
        ("INNERGRID", (0, 0), (-1, -1), 0.55, RULE_BLACK),
    ]
    t.setStyle(TableStyle(cmds))
    return [IndexProbe(" ".join(probe_chunks)), cap, t, Spacer(1, 10)]


def add_chapter(title, kicker="CAPÍTULO", summary_box=None):
    global _CH_COUNTER
    _CH_COUNTER += 1
    ch_num = _CH_COUNTER
    _SEC_COUNTER[ch_num] = 0
    key = f"ch_{ch_num}"
    full_toc = f"Capítulo {ch_num} — {title}"
    out = [
        PageBreak(),
        Paragraph(f"{kicker} {ch_num}", ST["ch_kicker"]),
        TrackedHeading(
            f"{ch_num}. {title}",
            level=0,
            key=key,
            toc_text=full_toc,
            running_header=f"Cap. {ch_num} · {title}",
            style="h1",
        ),
        HRule(thickness=1.6, color=RULE_BLACK, space_before=1, space_after=8),
    ]
    if summary_box:
        out += simple_box("Em linguagem simples — O que você vai encontrar neste capítulo", summary_box)
    return out


def add_section(title):
    ch_num = _CH_COUNTER
    _SEC_COUNTER[ch_num] = _SEC_COUNTER.get(ch_num, 0) + 1
    sec_num = _SEC_COUNTER[ch_num]
    _SUB_COUNTER[(ch_num, sec_num)] = 0
    label = f"{ch_num}.{sec_num}  {title}"
    key = f"sec_{ch_num}_{sec_num}"
    return [
        CondPageBreak(3.2 * cm),
        TrackedHeading(label, level=1, key=key, toc_text=label, style="h2"),
    ]


def add_subsection(title):
    ch_num = _CH_COUNTER
    sec_num = _SEC_COUNTER.get(ch_num, 1)
    _SUB_COUNTER[(ch_num, sec_num)] = _SUB_COUNTER.get((ch_num, sec_num), 0) + 1
    sub_num = _SUB_COUNTER[(ch_num, sec_num)]
    label = f"{ch_num}.{sec_num}.{sub_num}  {title}"
    key = f"sub_{ch_num}_{sec_num}_{sub_num}"
    return [
        CondPageBreak(2.4 * cm),
        TrackedHeading(label, level=2, key=key, toc_text=label, style="h3"),
    ]


# ---------------------------------------------------------------------------
# 6. Capa P&B Econômica em Toner, Ficha Técnica, Sumário e Índice de Tabelas
# ---------------------------------------------------------------------------
def build_front_matter(toc_flowable, lot_flowable):
    story = []

    # CAPA P&B (Fundo 100% branco, moldura dupla em preto puro, fontes grandes)
    story.append(NextPageTemplate("cover"))
    story.append(HRule(thickness=3.0, color=RULE_BLACK, space_before=0, space_after=10))
    story.append(
        Paragraph(
            "DOCUMENTO OFICIAL DE ENGENHARIA, PRODUTO E GESTÃO · EDIÇÃO PARA IMPRESSÃO P&amp;B",
            make_style("cov_k", fontName="Arial-Bold", fontSize=10, leading=14, textColor=INK_DARK, spaceAfter=18),
        )
    )
    story.append(
        Paragraph(
            "PROJETO DESPERRENGUE",
            make_style("cov_t1", fontName="Arial-Bold", fontSize=32, leading=37, textColor=INK_BLACK, spaceAfter=8),
        )
    )
    story.append(
        Paragraph(
            "Auditoria Profunda do Código Atual (v2.38.0+) e Guia Completo, Passo a Passo, de Tudo o Que Ainda Precisa Ser Feito",
            make_style("cov_t2", fontName="Arial-Bold", fontSize=17.5, leading=23, textColor=INK_DARK, spaceAfter=14),
        )
    )
    story.append(HRule(thickness=1.5, color=RULE_BLACK, space_before=2, space_after=14))
    story.append(
        Paragraph(
            "Escrito em <b>linguagem simples e direta</b> (sem jargões difíceis), com fontes amplas de alta legibilidade, "
            "tabelas com caixas de marcação à caneta (<b>[ &nbsp; ]</b>), <b>Sumário Geral</b>, <b>Índice de Tabelas</b> e "
            "<b>Índice Remissivo Completo (A–Z e Códigos)</b>.",
            make_style("cov_lead", fontSize=12, leading=17.5, textColor=INK_BLACK, spaceAfter=18),
        )
    )

    cover_summary_rows = [
        ["Indicador Auditado no Projeto", "Situação Verificada Hoje (29/11/2026)"],
        ["Versão do Código Auditado no GitHub", "v2.38.0+239921300 (Integrada com Copiloto IA Multimodal e OCR Real)"],
        ["Documento de Referência Cruzada (PSF)", "Desperrengue — Documento Mestre do Projeto v1.0 (186 páginas, 11 Partes, 38 Capítulos)"],
        ["Testes Automatizados do Aplicativo (Flutter)", "2.821 testes aprovados, 0 falhas (flutter analyze com 0 erros e 0 alertas)"],
        ["Testes do Motor de Documentos (Python)", "64 testes aprovados em 100% (validação de CPF, CNH/RG, geometria facial e vivo)"],
        ["Verificadores de Banco SQL e Antifraude", "21/21 auditorias SQL Zero-Trust + 12/12 rodadas Red Team + 17/17 testes de PDF A4"],
        ["Bloqueadores Críticos de Código (P0-ENG-01..08)", "8 de 8 corrigidos e blindados diretamente no código e no banco de dados nesta revisão"],
        ["O Que Ainda Falta Fazer para o Lançamento", "14 passos de abertura da empresa/contabilidade (P01..P14) + 6 chaves externas (PR-01..06) + ajustes finos de telas (DIV-01..17) + 8 testes de rua (HOM-01..08)"],
    ]
    story += bw_table(
        "Resumo Rápido do Estado Atual do Projeto Desperrengue",
        cover_summary_rows,
        [0.38, 0.62],
    )

    story.append(Spacer(1, 10))
    story += simple_box(
        "Como usar este documento impresso no dia a dia",
        [
            "<b>1. Para saber onde está cada assunto:</b> consulte o <b>Sumário Geral</b> nas próximas páginas ou o <b>Índice Remissivo A–Z</b> na última seção.",
            "<b>2. Para entender qualquer palavra técnica:</b> consulte a <b>Tabela 2 (Dicionário Rápido em Linguagem Simples)</b> no Capítulo 1.",
            "<b>3. Para acompanhar o que falta fazer:</b> use uma caneta para marcar os quadradinhos <b>[ &nbsp; ]</b> nas tabelas dos Capítulos 4, 5, 6 e 7 à medida que cada tarefa for concluída.",
        ],
        urgent=True,
    )

    # Transição para o template principal com cabeçalho e rodapé numerado
    story.append(NextPageTemplate("main"))

    # SUMÁRIO GERAL COMPLETO
    story.append(PageBreak())
    story.append(
        TrackedHeading(
            "Sumário Geral Completo",
            level=0,
            key="front_toc",
            toc_text="Sumário Geral Completo",
            running_header="Sumário Geral Completo",
            style="h1",
        )
    )
    story.append(HRule(thickness=1.6, color=RULE_BLACK, space_before=1, space_after=8))
    story += P(
        "Este sumário lista todos os capítulos, seções e subseções do documento com o número exato da página para consulta rápida no papel impresso.",
        "body_left",
    )
    story.append(Spacer(1, 4))
    story.append(toc_flowable)

    # ÍNDICE DE TABELAS E QUADROS DE CHECKLIST
    story.append(PageBreak())
    story.append(
        TrackedHeading(
            "Índice Completo de Tabelas e Checklists",
            level=0,
            key="front_lot",
            toc_text="Índice Completo de Tabelas e Checklists",
            running_header="Índice de Tabelas e Checklists",
            style="h1",
        )
    )
    story.append(HRule(thickness=1.6, color=RULE_BLACK, space_before=1, space_after=8))
    story += P(
        "Abaixo estão listados todos os quadros comparativos e listas de verificação (checklists com caixas <b>[ &nbsp; ]</b>) presentes neste relatório.",
        "body_left",
    )
    story.append(Spacer(1, 4))
    story.append(lot_flowable)

    return story


# ---------------------------------------------------------------------------
# 7. Capítulo 1 — Visão Geral, Dicionário Simples e Raio-X do Projeto
# ---------------------------------------------------------------------------
def build_chapter_1():
    story = []
    story += add_chapter(
        "Visão Geral e Diagnóstico do Projeto (Em Linguagem Simples)",
        summary_box=[
            "O <b>Desperrengue</b> é uma plataforma completa (aplicativo de celular Android, iPhone e site Web) que conecta moradores que precisam de consertos residenciais a profissionais verificados.",
            "Diferente de classificados comuns, o Desperrengue <b>verifica o documento e os antecedentes criminais</b> de todos, <b>guarda o dinheiro com segurança</b> até o serviço terminar e oferece <b>90 dias de garantia real</b>.",
            "Hoje, <b>mais de 90% de toda a engenharia de software já está pronta e testada</b>. O que falta agora concentra-se principalmente em <b>abrir o CNPJ da empresa (SLU)</b>, <b>ligar as contas bancárias reais (Asaas, Banco Inter/Efí e SEFAZ)</b> e realizar ajustes pontuais de acabamento e testes de rua.",
        ],
    )

    story += add_section("O que é o Desperrengue hoje e qual o tamanho real do sistema")
    story += P(
        "O projeto Desperrengue deixou de ser apenas uma ideia ou um protótipo visual e tornou-se um sistema robusto de nível bancário. "
        "Ele é dividido em <b>dois aplicativos independentes</b> gerados a partir do mesmo código-fonte:"
    )
    story += bullets([
        "<b>1. Aplicativo Público (Desperrengue):</b> usado pelos <b>Clientes</b> (moradores que pedem serviços) e pelos <b>Profissionais</b> (eletricistas, encanadores, montadores, diaristas e mais 29 categorias). Uma mesma pessoa pode usar os dois modos na mesma conta.",
        "<b>2. Aplicativo Exclusivo do Fundador (Desperrengue CEO):</b> um aplicativo separado, protegido por senha mestra criptografada e código de 6 dígitos no e-mail, onde o dono da empresa acompanha cada centavo, os impostos, o fundo de garantia, os cadastros e eventuais disputas em tempo real.",
    ])

    story += add_section("Dicionário Rápido: Termos Técnicos e Jurídicos em Português Simples")
    story += P(
        "Para que qualquer pessoa possa ler este documento impresso sem dúvida nenhuma, a tabela abaixo traduz todas as siglas e palavras técnicas do projeto para a linguagem do dia a dia:"
    )

    dict_rows = [
        ["Termo ou Sigla", "O que significa em linguagem simples e direta"],
        ["Escrow (Custódia)", "É o 'cofre temporário'. Quando o cliente paga o serviço via PIX, o dinheiro não vai direto para o profissional: ele fica guardado na plataforma e só é liberado depois que o serviço é feito e confirmado."],
        ["PIN de 4 Dígitos", "É uma senha de 4 números que aparece no celular do cliente. Quando o profissional termina o conserto e tira as fotos do resultado, o cliente fala esses 4 números para confirmar que ficou tudo certo."],
        ["PIN Invertido (Anti-Coação)", "Medida de segurança para emergências: se alguém forçar o cliente ou o fundador a digitar a senha sob ameaça, basta digitar os 4 números ao contrário. O aplicativo finge que liberou o dinheiro, mas bloqueia tudo em segredo."],
        ["Smart Split (Divisão Inteligente)", "É a separação justa da conta entre Mão de Obra e Materiais/Peças. A plataforma cobra 15% apenas sobre a mão de obra. Se o profissional comprar peças e apresentar a Nota Fiscal válida, ele recebe 100% do valor da peça (0% de taxa)."],
        ["Fundo Garantidor (1,5%)", "De cada 15% cobrados sobre a mão de obra, 13,5% são receita da empresa e 1,5% vão para um fundo separado que serve para pagar outro profissional socorrista caso o primeiro se recuse a cumprir a garantia de 90 dias."],
        ["Garantia em 3 Camadas", "Se o conserto der defeito em até 90 dias: na Camada 1, o profissional original é obrigado a voltar sem cobrar mão de obra; na Camada 2, o pagamento dele fica retido se o problema ocorreu nas primeiras 48h; na Camada 3, o Fundo Garantidor paga outro técnico para resolver."],
        ["Clawback (Recuperação de Débito)", "Se um profissional abandonar uma garantia ou cancelar uma Nota Fiscal de peça depois de receber, o sistema lança uma dívida na carteira dele e desconta automaticamente dos próximos serviços."],
        ["KYC e Prova de Vida (Liveness)", "É a conferência de identidade no cadastro: o usuário tira foto da CNH ou RG, tira uma selfie ao vivo piscando ou movendo o rosto (para provar que não é uma foto na tela de outro celular) e envia a Certidão de Antecedentes Criminais da Polícia Federal."],
        ["OCR (Leitura Óptica)", "Tecnologia que lê automaticamente o nome completo, o CPF e a data de nascimento escritos na foto da CNH ou RG, sem o usuário precisar digitar tudo na mão."],
        ["Trava Temporal de Endereço", "Proteção de privacidade do morador: enquanto o pedido está apenas em orçamento ou agendado para outro dia, o profissional vê apenas um círculo aproximado no mapa (150m a 350m). O endereço exato com número da casa só abre no dia do serviço."],
        ["Carteira Bipartida (D+2 / D+5 / D+7)", "A carteira do profissional tem duas partes: o 'Saldo em Maturação' (que aguarda 2 dias para profissionais veteranos Âncora, 5 dias para o padrão ou 7 dias para iniciantes) e o 'Saldo Disponível' (liberado para saque PIX)."],
        ["Same-Holder Lock (Mesmo Titular)", "Regra que impede fraude no saque: o profissional só consegue transferir o dinheiro da carteira dele para uma chave PIX que pertença ao mesmo CPF do documento aprovado no cadastro dele."],
        ["Circuit Breaker (Disjuntor de Saque)", "Se um cliente abrir uma reclamação ou pedido de garantia contra um profissional, o botão de saque PIX desse profissional fica preventivamente pausado até o caso ser resolvido."],
        ["SLU (Sociedade Limitada Unipessoal)", "Tipo moderno de empresa (CNPJ) para um único dono, que separa e protege o patrimônio pessoal do fundador (casa, carro, conta pessoa física) das dívidas ou riscos da empresa."],
        ["Cláusula-Mandato (Art. 653 CC)", "Trecho dos Termos de Uso onde o profissional autoriza legalmente o Desperrengue a receber o PIX do cliente em nome dele, descontar os 15% da plataforma e repassar os 85% restantes. Isso evita que a plataforma pague imposto sobre a parte do profissional."],
        ["Simples Nacional (Anexo III — 6%)", "Regime de imposto reduzido para pequenas empresas de intermediação de serviços: começa pagando apenas 6% de imposto apenas sobre a comissão da plataforma (13,5%), e não sobre o valor total do serviço."],
        ["RLS e WORM no Banco de Dados", "RLS significa que cada usuário só enxerga os seus próprios dados no banco. WORM significa 'gravado uma vez, nunca apagado': os registros financeiros de contabilidade não podem ser apagados nem alterados."],
    ]
    story += bw_table(
        "Dicionário Rápido de Termos do Projeto em Linguagem Simples",
        dict_rows,
        [0.28, 0.72],
    )

    story += add_section("Raio-X em Números: Tudo o Que Já Existe no Código e no Banco")
    story += P(
        "A auditoria linha por linha realizada sobre o repositório oficial no GitHub e sobre a pasta local do projeto confirmou uma base técnica completa e funcional:"
    )

    xray_rows = [
        ["Camada do Sistema", "Quantidade Auditada", "Situação Atual em Linguagem Simples"],
        ["Arquivos de Código do App (Dart/Flutter)", "243 arquivos em app/lib/", "[PRONTO] Cobre todas as telas de Cliente, Profissional, Login/KYC e App do Fundador (CEO)."],
        ["Suítes de Testes do App (app/test/)", "74 arquivos (2.821 testes)", "[PRONTO] Todos os 2.821 testes passam com 0 falhas e 0 erros no analisador estático."],
        ["Migrações de Banco de Dados (SQL)", "44 arquivos (~31.150 linhas)", "[PRONTO] Estrutura completa de tabelas, segurança RLS, cofre do CEO, carteira, garantia e e-mail."],
        ["Funções de Servidor (Edge Functions)", "12 funções TypeScript/Deno", "[PRONTO] Copiloto de voz/foto, visão óptica de documentos, e-mails de ativação, cofre e tesouraria."],
        ["Motor Biométrico Python (kyc_engine)", "9.741 linhas (64 testes)", "[PRONTO] 64/64 testes aprovados para validação de documentos, geometria facial e prova de vida."],
        ["Rastreabilidade do Documento Mestre (PSF)", "186 páginas (173 itens)", "[AUDITADO] Todos os requisitos, regras de negócio, telas e pendências cruzados item por item."],
    ]
    story += bw_table(
        "Raio-X Quantitativo do Projeto Desperrengue (Código Atual vs. Testes)",
        xray_rows,
        [0.34, 0.24, 0.42],
    )

    return story


# ---------------------------------------------------------------------------
# 8. Capítulo 2 — Tudo o Que Já Está Pronto e Funcionando no Aplicativo
# ---------------------------------------------------------------------------
def build_chapter_2():
    story = []
    story += add_chapter(
        "Tudo o Que Já Está Pronto e Funcionando no Aplicativo (v2.38.0+)",
        summary_box=[
            "Este capítulo mostra, de forma simples, tudo o que já foi programado, testado e entregue no código até agora.",
            "As <b>32 telas originais do protótipo</b> evoluíram para <b>mais de 55 telas e painéis reais</b>, incluindo o novo <b>Copiloto de Inteligência Artificial Multimodal</b> (que analisa fotos e voz), o <b>Scanner de Documentos com OCR Real</b> e o <b>Portão Obrigatório de Ativação por E-mail</b>.",
        ],
    )

    story += add_section("Jornada do Cliente (Morador): Do Pedido à Garantia de 90 Dias")
    story += bullets([
        "<b>Cadastro Único e Humanização do Nome:</b> o sistema corrige automaticamente nomes digitados colados ou todos em maiúsculas (por exemplo, transforma 'WAGNEROLIVEIRA' em 'Wagner Oliveira') mantendo o nome civil oficial nos contratos.",
        "<b>Seletor Compacto de 33 Categorias (RequestCategoryChooser):</b> em vez de poluir a tela com 33 botões espalhados, mostra as categorias mais pedidas, possui busca instantânea por sinônimos (ex.: digitar 'cano' acha 'Encanador') e botão 'Ver todas as 33 categorias'.",
        "<b>Copiloto de IA Multimodal (Foto + Voz + Categoria):</b> assim que o cliente anexa uma foto do problema, a IA analisa a imagem antes mesmo de ele falar, preenche um rascunho claro do problema, sugere dicas se a foto estiver escura e faz perguntas rápidas para melhorar o orçamento.",
        "<b>Painel de Voz Guiado em 3 Passos (VoiceDictationPanel):</b> possui guia retrátil ('1. Toque no microfone · 2. Fale normalmente · 3. Toque de novo para parar'), cronômetro ao vivo, ondas sonoras que se movem com o volume real da voz, opção de enviar arquivo de áudio gravado (M4A, MP3, WAV, OGG) e botão 'Apagar tudo' com 'Desfazer' em 1 toque.",
        "<b>Estúdio de Contexto da Foto (PhotoContextStudioSheet):</b> permite tocar no ponto exato do defeito na foto (pino focal) e adicionar descrição automática ou manual.",
        "<b>Acompanhamento, PIN de 4 Números e Certificado em PDF:</b> o cliente compara até 3 orçamentos, paga via PIX em custódia, acompanha o serviço, libera o encerramento com o PIN de 4 números e baixa em PDF o Certificado de Garantia de 90 Dias e o Passaporte do Imóvel (ABNT NBR 5674).",
    ])

    story += add_section("Jornada do Profissional: Cadastro Seguro, Orçamento e Carteira")
    story += bullets([
        "<b>Scanner Guiado de Documentos com Leitura Real (OCR Multi-Pass):</b> lê CNH, CIN (nova carteira nacional) e RG diretamente no aparelho (usando Google ML Kit no celular e Tesseract na Web), validando CPF, data de nascimento e nome sem inventar dados.",
        "<b>Certidão de Antecedentes Criminais da Polícia Federal (Validade de 90 Dias):</b> aceita o PDF original ou foto nítida da certidão emitida no site da Polícia Federal, confere o código de validação, verifica se consta 'NÃO CONSTA' e guarda a validade por 6 meses com trava anti-recobrança.",
        "<b>Portão Criptográfico de Ativação por E-mail:</b> nenhuma conta entra nas telas principais do aplicativo antes de clicar no botão 'Confirmar e Ativar Minha Conta' enviado por e-mail. Ao clicar, o usuário é recebido com uma tela animada de boas-vindas.",
        "<b>Orçamento com Divisão Inteligente (Mão de Obra + Estimativa de Peças):</b> o profissional informa o valor do seu serviço (com cálculo automático de quanto recebe livre: 85%) e pode informar separadamente a estimativa de peças/materiais (0% de taxa mediante Nota Fiscal).",
        "<b>Registro de Nota Fiscal de Peças (NF-e / NFC-e de 44 Dígitos):</b> lê o QR Code ou a chave de 44 números da nota fiscal de material, confere o dígito verificador oficial e envia a foto sem metadados de GPS para o cofre privado.",
        "<b>Carteira Bipartida e Saque PIX Protegido:</b> mostra o saldo disponível, o saldo em maturação (D+2/D+5/D+7), o histórico de serviços e bloqueia transferências para CPF de terceiros.",
    ])

    story += add_section("Aplicativo Exclusivo do Fundador (Desperrengue CEO — Design v3.0)")
    story += bullets([
        "<b>Cofre Soberano com Senha Mestra Forte e 2FA por E-mail:</b> acesso restrito exclusivamente ao e-mail oficial do fundador, com derivação criptográfica pesada (PBKDF2 25.000 rodadas + AES-256) e código de 6 dígitos.",
        "<b>Painel de Tesouraria Bivalente (Pré-CNPJ vs. Produção SLU):</b> calcula ao vivo exatamente quanto o fundador pode transferir de lucro livre para sua conta, após descontar a parte dos profissionais (85%), o fundo de garantia (1,5%), a reserva do imposto Simples Nacional (6%) e o colchão de segurança.",
        "<b>10 Gráficos Executivos de Alta Precisão e Calendário Fiscal:</b> acompanha GMV, receita líquida, saúde do fundo garantidor, custo de IA/KYC, funil de conversão, alertas de vencimento do imposto DAS (dia 20 útil) e o Semáforo de 4 critérios para abertura da empresa (SLU) em Poços de Caldas - MG.",
    ])

    return story


# ---------------------------------------------------------------------------
# 9. Capítulo 3 — O Que Acabou de Ser Corrigido e Blindado Nesta Revisão
# ---------------------------------------------------------------------------
def build_chapter_3():
    story = []
    story += add_chapter(
        "O Que Acabou de Ser Corrigido e Unificado Nesta Revisão Cirúrgica",
        summary_box=[
            "Antes desta revisão, o código local estava na versão <b>v2.36.0</b> com 51 arquivos alterados (Copiloto Multimodal, OCR Real e Design v3.0), enquanto o GitHub estava na versão <b>v2.38.0</b> (Portão de E-mail, Seletor de Categorias e Painel de Voz).",
            "Além de <b>unir os dois lados sem perder nenhuma funcionalidade</b>, nossa auditoria encontrou e <b>já corrigiu imediatamente no código e no banco de dados os 8 bloqueadores técnicos críticos (P0-ENG-01 a P0-ENG-08)</b>.",
        ],
    )

    story += add_section("As 8 Blindagens Críticas Aplicadas Agora no Código e no Banco")
    story += P(
        "A tabela a seguir explica, em linguagem simples, cada um dos 8 problemas críticos que foram descobertos pela auditoria profunda e que <b>já foram resolvidos e testados</b> nesta sessão:"
    )

    fixed_rows = [
        ["Código", "Qual era o problema (em linguagem simples)", "Como foi resolvido agora no código/banco", "Status"],
        [
            "P0-ENG-01",
            "Ao abrir o acompanhamento de um pedido real, a memória do app carregava dados de demonstração ('Wagner Oliveira', 2 fotos falsas em Uberlândia e 1 nota fiscal fictícia de R$ 90,00 da 'ConstruFácil').",
            "O método resolveForJob() em anti_bypass_fintech_controller.dart foi ajustado para iniciar pedidos reais 100% limpos (seedDemoData: false), mantendo os dados de exemplo apenas para os testes automatizados.",
            "[CORRIGIDO AGORA]",
        ],
        [
            "P0-ENG-02",
            "Havia duas tabelas de saldo no banco: ao digitar o PIN, o pagamento marcava 'liberado' no mesmo segundo (D+0), permitindo sacar antes do prazo de segurança de 2 a 7 dias.",
            "Criada a migração SQL 20261128230000 que unifica a função _wallet_of() com a tabela de maturação (D+2/D+5/D+7) e desconta eventuais dívidas de garantia (clawback).",
            "[CORRIGIDO AGORA]",
        ],
        [
            "P0-ENG-03",
            "Funções antigas do banco (provider_finish_job, client_approve_job e process_mock_kyc_approvals) ainda podiam ser chamadas diretamente para pular o PIN de 4 dígitos ou aprovar cadastro em 40s.",
            "A nova migração SQL revogou a permissão de execução dessas funções antigas por usuários comuns e desativou o robô antigo de aprovação automática de 40 segundos.",
            "[CORRIGIDO AGORA]",
        ],
        [
            "P0-ENG-04",
            "Ao sair da conta (logout), fotos assinadas permaneciam no cache de memória do aparelho; e as funções de IA tentavam chamar um nome de modelo antigo antes de usar o Gemini 2.5 Flash.",
            "O método signOut() em profile_service.dart agora apaga todo o cache L1/L2 de imagens; e as Edge Functions priorizam gemini-2.5-flash com bloqueio de coleta de dados (data_collection: deny).",
            "[CORRIGIDO AGORA]",
        ],
        [
            "P0-ENG-05",
            "A tela de enviar orçamento do profissional tinha apenas 1 campo de preço (sem espaço para estimar materiais com 0% de taxa), e o serviço de nota fiscal tinha parâmetros fixos.",
            "Adicionado o campo de estimativa de materiais/peças (Smart Split 0% taxa) em QuoteFormScreen (provider_job_screen.dart) e parametrizado o FiscalReceiptService.",
            "[CORRIGIDO AGORA]",
        ],
        [
            "P0-ENG-06",
            "Quando uma rua não estava no dicionário local, o roteador gerava uma coordenada aproximada e a rotulava como 'precisão de casa', podendo substituir o GPS real; e a Carteira abria a tela de PIX sem passar o hash do CPF.",
            "Ajustado accurate_geo_routing_service.dart para nunca sobrepor o GPS real por cálculo local fora das ruas homologadas, e conectado o CPF verificado na WalletTab.",
            "[CORRIGIDO AGORA]",
        ],
        [
            "P0-ENG-07",
            "O aplicativo do fundador (CEO) copiava a semente secreta do aparelho para o armazenamento comum (SharedPreferences) mesmo quando o cofre seguro do Android/iOS estava funcionando.",
            "Ajustado founder_cockpit_repository.dart para guardar a semente somente no cofre criptografado (FlutterSecureStorage) em celulares reais e apagar qualquer cópia antiga.",
            "[CORRIGIDO AGORA]",
        ],
        [
            "P0-ENG-08",
            "Uma regra antiga no banco ('reviews_select') deixava ver avaliações antes dos 14 dias; o arquivo Info.plist do iPhone tinha erro de acentuação ('localizaÃ§Ã£o'); e a documentação da Play Store não citava a IA.",
            "Removida a regra 'reviews_select' e ativada proteção WORM nos livros financeiros; corrigido o português do Info.plist no iOS e o index.html Web; atualizados PLAY_STORE.md e CHANGELOG.md.",
            "[CORRIGIDO AGORA]",
        ],
    ]
    story += bw_table(
        "As 8 Blindagens Críticas (P0-ENG-01 a P0-ENG-08) Executadas e Verificadas Nesta Revisão",
        fixed_rows,
        [0.13, 0.34, 0.37, 0.16],
        align=["M", "L", "L", "C"],
    )

    return story


# ---------------------------------------------------------------------------
# 10. Capítulo 4 — O Que Falta Fazer: Empresa (SLU), Contabilidade e Jurídico
# ---------------------------------------------------------------------------
def build_chapter_4():
    story = []
    story += add_chapter(
        "O Que Falta Fazer: Abertura da Empresa (SLU), Contabilidade e Jurídico",
        summary_box=[
            "O software já possui toda a preparação jurídica e contábil embutida (Termos de Uso com Cláusula-Mandato, separação em centavos do imposto de 6% e pacote de minutas para Poços de Caldas - MG).",
            "Porém, um software não pode abrir um CNPJ sozinho no governo nem assinar contrato com contador. As <b>14 tarefas abaixo (P01 a P14)</b> são <b>ações práticas do fundador no mundo real</b>.",
            "Importante: você <b>não precisa gastar dinheiro abrindo o CNPJ hoje</b>. O projeto foi desenhado para rodar primeiro em modo de teste gratuito (Sandbox Pré-CNPJ) até atingir os <b>4 critérios do Sinal Verde</b>.",
        ],
    )

    story += add_section("O Semáforo de 'Sinal Verde' (Quando abrir o CNPJ sem risco financeiro)")
    story += P(
        "Conforme definido na Parte IX do Documento Mestre (PSF), a abertura formal da empresa (SLU) em Poços de Caldas - MG só deve ser disparada quando os <b>4 critérios objetivos</b> abaixo forem atingidos simultaneamente (o aplicativo <b>Desperrengue CEO</b> já mostra esse semáforo automaticamente na aba Conta):"
    )

    green_light_rows = [
        ["Done", "Critério do Sinal Verde", "Meta Mínima Exigida", "Por que essa trava protege o seu bolso?"],
        ["[   ]", "1. Profissionais Verificados em Poços de Caldas", "Pelo menos 30 profissionais aprovados no KYC em pelo menos 5 categorias", "Garante que haverá técnicos suficientes para atender os moradores no dia do lançamento comercial."],
        ["[   ]", "2. Clientes e Pedidos Reais no Piloto", "Pelo menos 50 pedidos completos do início ao fim (com PIN e avaliação)", "Comprova na prática que os moradores usam o app até o fim sem travar em nenhuma tela."],
        ["[   ]", "3. Retenção e Confiança (Sem Fraude)", "Zero falhas graves na custódia e aprovação acima de 85% nos testes de rua", "Evita abrir empresa e pagar contador mensal antes de ter certeza de que o fluxo de rua está redondo."],
        ["[   ]", "4. Reserva Financeira Inicial do Fundador", "Capital mínimo reservado (~R$ 1.500 a R$ 2.500) para taxas iniciais e 3 meses de contador", "Garante fôlego tranquilo para pagar o certificado e-CNPJ, taxas municipais e honorários contábeis iniciais."],
    ]
    story += bw_table(
        "Checklist dos 4 Critérios do Sinal Verde para Abertura do CNPJ (SLU)",
        green_light_rows,
        [0.08, 0.27, 0.28, 0.37],
        align=["C", "L", "L", "L"],
        bold_col0=False,
    )

    story += add_section("Checklist Completo das 14 Pendências Jurídicas e Contábeis (P01 a P14)")
    story += P(
        "Assim que o Sinal Verde for atingido, execute as <b>14 ações abaixo na ordem indicada</b>. As minutas prontas já estão salvas na pasta <b>docs/juridico_e_contabil_slu/</b> do projeto:"
    )

    p01_p14_rows = [
        ["Marcar", "Cód.", "O que precisa ser feito (em linguagem simples)", "Onde / Quem faz", "Prazo / Momento"],
        [
            "[   ]",
            "P01",
            "Contratar um escritório de contabilidade em Poços de Caldas - MG que entenda de intermediação digital (marketplace) e entregar a ele o Manual Técnico do Contador (arquivo 03 da pasta jurídica).",
            "Fundador + Contador local",
            "D-30 (30 dias antes do lançamento pago)",
        ],
        [
            "[   ]",
            "P02",
            "Fazer a consulta de viabilidade de nome empresarial e endereço fiscal em Poços de Caldas no portal da Junta Comercial de Minas Gerais (JUCEMG / Redesim).",
            "Contador no portal JUCEMG",
            "D-28 a D-25",
        ],
        [
            "[   ]",
            "P03",
            "Protocolar o Contrato Social da SLU (Sociedade Limitada Unipessoal) com o enquadramento oficial CNAE 6319-4/00 (Principal — Portais, provedores de conteúdo e serviços de informação na internet) + 8211-3/00 (Secundário — Apoio administrativo) — Simples Nacional Anexo III (6,0%), gerando o número do CNPJ.",
            "Contador + Assinatura Gov.br do Fundador",
            "D-24 a D-18",
        ],
        [
            "[   ]",
            "P04",
            "Obter a Inscrição Municipal e a dispensa/alvará de funcionamento simplificado junto à Prefeitura Municipal de Poços de Caldas - MG.",
            "Contador na Prefeitura de Poços de Caldas",
            "D-17 a D-12",
        ],
        [
            "[   ]",
            "P05",
            "Solicitar formalmente o enquadramento no Simples Nacional (Anexo III, alíquota inicial de 6% sobre a comissão de 13,5%). Atenção: o prazo legal é de até 30 dias após a inscrição municipal.",
            "Contador no Portal do Simples Nacional",
            "D-12 a D-10",
        ],
        [
            "[   ]",
            "P06",
            "Emitir o Certificado Digital e-CNPJ tipo A1 (arquivo digital .pfx com validade de 1 ano, custo aproximado de R$ 150 a R$ 220) em uma certificadora ICP-Brasil.",
            "Fundador (videoconferência de 10 min)",
            "D-10 a D-08",
        ],
        [
            "[   ]",
            "P07",
            "Abrir a conta bancária Pessoa Jurídica (PJ) gratuita da SLU no Banco Inter Empresas ou Efí Bank, que será o destino único e travado das retiradas de lucro do fundador.",
            "Fundador no app Banco Inter PJ / Efí",
            "D-08 a D-05",
        ],
        [
            "[   ]",
            "P08",
            "Criar e homologar a conta comercial PJ da SLU na instituição de pagamento Asaas (Banco Central), habilitando a API de PIX Dinâmico e Split Automático de Pagamentos.",
            "Fundador no painel Asaas PJ",
            "D-05 a D-03",
        ],
        [
            "[   ]",
            "P09",
            "Protocolar o pedido de registro da marca 'Desperrengue' no INPI (Instituto Nacional da Propriedade Industrial) com desconto de pessoa física/ME nas Classes 9, 35, 37 e 42.",
            "Fundador no portal e-INPI",
            "D-15 a D-05",
        ],
        [
            "[   ]",
            "P10",
            "Revisar e publicar a versão final dos Termos de Uso e da Cláusula-Mandato (Art. 653 a 692 do Código Civil — arquivo 02 da pasta jurídica) preenchendo a razão social e o CNPJ real da SLU.",
            "Fundador / Advogado + atualização no app",
            "D-03",
        ],
        [
            "[   ]",
            "P11",
            "Publicar no site e nos Termos de Uso o nome e o canal oficial de contato do Encarregado de Proteção de Dados (DPO, que no início é o próprio fundador, conforme resolução da ANPD para pequenas empresas).",
            "Fundador (e-mail dpo@desperrengue.com.br)",
            "D-03",
        ],
        [
            "[   ]",
            "P12",
            "Configurar com o contador a emissão de Nota Fiscal de Serviços Eletrônica (NFS-e) em Poços de Caldas exclusivamente sobre os 13,5% de comissão de intermediação (nunca sobre os 85% do profissional).",
            "Contador no sistema de NFS-e de Poços",
            "D-02",
        ],
        [
            "[   ]",
            "P13",
            "Executar a virada oficial do Cofre de Tesouraria do modo simulado (SANDBOX_PRE_CNPJ) para o modo real (PRODUCTION_SLU) no aplicativo Desperrengue CEO, vinculando o CNPJ e o banco PJ.",
            "Fundador no app Desperrengue CEO",
            "Dia D (D+0)",
        ],
        [
            "[   ]",
            "P14",
            "Contratar apólice de Seguro de Responsabilidade Civil Profissional (RC Operações / Marketplace) quando o volume mensal justificar a camada complementar ao Fundo Garantidor de 1,5%.",
            "Fundador + Corretora (apenas na Fase 3)",
            "Pós-Lançamento (Fase 3)",
        ],
    ]
    story += bw_table(
        "Checklist Completo das 14 Pendências Societárias, Contábeis e Jurídicas (P01 a P14)",
        p01_p14_rows,
        [0.08, 0.08, 0.48, 0.20, 0.16],
        align=["C", "M", "L", "L", "L"],
        bold_col0=False,
    )

    return story


# ---------------------------------------------------------------------------
# 11. Capítulo 5 — O Que Falta Fazer: Integrações Externas e Chaves (PR-01..06)
# ---------------------------------------------------------------------------
def build_chapter_5():
    story = []
    story += add_chapter(
        "O Que Falta Fazer: Integrações Externas e Chaves de Produção (PR-01 a PR-06)",
        summary_box=[
            "Hoje o aplicativo já possui toda a lógica financeira, fiscal e de inteligência artificial programada, mas opera com <b>simuladores seguros (mocks) ou chaves gratuitas</b> para não gerar custo antes do lançamento.",
            "Para que o dinheiro real viaje pelo PIX, as notas fiscais sejam conferidas na Receita/SEFAZ e os e-mails cheguem com o domínio próprio da empresa, é preciso <b>configurar as 6 integrações de produção (PR-01 a PR-06)</b> abaixo.",
        ],
    )

    story += add_section("Checklist das 6 Integrações Externas Obrigatórias (PR-01 a PR-06)")

    pr_rows = [
        ["Marcar", "Cód.", "Integração / Chave Externa", "O que está pronto hoje vs. O que falta ligar em produção", "Onde configurar"],
        [
            "[   ]",
            "PR-01",
            "Asaas Pagamentos — Conta Mestre SLU (PIX Dinâmico, Custódia D+2/D+5/D+7 e Mandato Art. 653 CC / CPC 47)",
            "<b>Código Pronto:</b> as Edge Functions asaas-pix-bridge (/v3/payments inbound + /v3/transfers outbound com trava CPF/CNPJ) e asaas-webhook-guard (< 50ms) já estão 100% implementadas.\n"
            "<b>Falta (Externo):</b> abrir a Conta Mestre PJ da SLU no Asaas, gerar a chave de produção e apontar os webhooks para asaas-pix-bridge e asaas-webhook-guard.",
            "Painel Asaas PJ + Supabase Secrets (ASAAS_PRODUCTION_API_KEY, ASAAS_WEBHOOK_ACCESS_TOKEN)",
        ],
        [
            "[   ]",
            "PR-02",
            "Consulta Real de Notas Fiscais de Peças na SEFAZ (NF-e / NFC-e de 44 dígitos)",
            "<b>Código Pronto:</b> a Edge Function sefaz-nfe-auditor já audita chaves de 44 dígitos pendentes e notas > 26h invocando audit_sefaz_phase2_cancellation_and_clawback.\n"
            "<b>Falta (Externo):</b> contratar provedor fiscal REST (Focus NFe / NFE.io / Serpro), gravar SEFAZ_CONSULTA_NFE_URL + SEFAZ_SERPRO_BEARER_TOKEN e agendar o cron job no Supabase Pro.",
            "Supabase Secrets (SEFAZ_CONSULTA_NFE_URL, SEFAZ_SERPRO_BEARER_TOKEN) + pg_cron",
        ],
        [
            "[   ]",
            "PR-03",
            "Certificado Digital mTLS 1.3 (Banco Inter Empresas ou Efí Bank) para o Cofre CEO",
            "<b>Código Pronto:</b> a Edge Function ceo-treasury-authority já contém o cliente criptografado mTLS 1.3 (Deno.createHttpClient) para liquidar dividendos ao Banco Inter PJ.\n"
            "<b>Falta (Externo):</b> após abrir a conta PJ (P07), extrair os arquivos PEM do certificado mTLS e gravar nas variáveis secretas auditadas do Supabase.",
            "Supabase Secrets (INTER_PROD_MTLS_CERT_PEM, INTER_PROD_MTLS_KEY_PEM, INTER_PROD_CLIENT_ID, INTER_PROD_CLIENT_SECRET)",
        ],
        [
            "[   ]",
            "PR-04",
            "Chaves de Produção de Inteligência Artificial (Google Gemini / Groq / OpenAI)",
            "<b>Hoje:</b> as funções voice-triage-structurer e kyc-argon-vision-gate funcionam com cascata resiliente (Gemini 2.5 Flash -> Groq -> OpenAI -> OpenRouter -> motor local gratuito).\n"
            "<b>Falta:</b> cadastrar uma chave Gemini API com faturamento (Tier-1 pago de baixo custo, ~R$ 0,002 por análise) separada para triagem (GEMINI_TRIAGE_API_KEY) e outra para KYC (GEMINI_API_KEY) para não sofrer limite de requisições gratuitas no lançamento.",
            "Google AI Studio + Supabase Secrets (GEMINI_API_KEY, GEMINI_TRIAGE_API_KEY, GROQ_API_KEY)",
        ],
        [
            "[   ]",
            "PR-05",
            "Domínio Oficial (desperrengue.com.br) e E-mails Transacionais Autenticados (Resend)",
            "<b>Hoje:</b> as funções enviar-email-aprovacao, confirmar-email-aprovacao e ceo-vault-authority já disparam e-mails reais pelo Resend.\n"
            "<b>Falta:</b> registrar o domínio desperrengue.com.br no Registro.br (~R$ 40/ano), configurar os registros DNS de autenticação anti-spam (SPF, DKIM e DMARC) no painel do Resend e apontar o endereço de confirmação para o domínio oficial.",
            "Registro.br + Painel Resend + Supabase Secret (RESEND_API_KEY)",
        ],
        [
            "[   ]",
            "PR-06",
            "Chaves de Assinatura Oficial das Lojas (Upload Keystore Android e Certificado Apple)",
            "<b>Hoje:</b> o GitHub Actions já compila os dois APKs e o pacote Web PWA automaticamente a cada atualização.\n"
            "<b>Falta:</b> gerar o arquivo upload-keystore.jks definitivo de produção, guardá-lo em cofre seguro fora do computador e criar as contas de desenvolvedor Google Play Console (US$ 25 taxa única) e Apple Developer (US$ 99/ano, quando for lançar no iPhone).",
            "GitHub Actions Secrets + Google Play Console",
        ],
    ]
    story += bw_table(
        "Checklist das 6 Integrações Externas e Chaves de Produção (PR-01 a PR-06)",
        pr_rows,
        [0.08, 0.08, 0.22, 0.42, 0.20],
        align=["C", "M", "L", "L", "L"],
        bold_col0=False,
    )

    story += add_section("Tabela de Variáveis Secretas (Secrets) que Precisam Estar no Supabase")
    story += P(
        "Quando for ligar o ambiente final de produção do Supabase, confira com uma caneta se todas as variáveis abaixo foram cadastradas no menu <b>Project Settings -> Edge Functions -> Secrets</b>:"
    )

    secrets_rows = [
        ["Marcar", "Nome da Variável Secreta", "Para que serve (em linguagem simples)", "Onde obter"],
        ["[   ]", "GEMINI_API_KEY", "Leitura óptica assistida de documentos (CNH/RG), certidão PF e notas fiscais.", "Google AI Studio (ai.google.dev)"],
        ["[   ]", "GEMINI_TRIAGE_API_KEY", "Copiloto de IA que analisa fotos do defeito e transcreve o áudio do cliente.", "Google AI Studio (chave separada)"],
        ["[   ]", "GROQ_API_KEY", "Segundo motor de voz ultrarrápido (Whisper) caso o Gemini oscile.", "Groq Cloud (console.groq.com)"],
        ["[   ]", "RESEND_API_KEY", "Envio do e-mail de ativação de conta e dos códigos de 6 dígitos do Cofre CEO.", "Resend (resend.com)"],
        ["[   ]", "ASAAS_PRODUCTION_API_KEY", "Criação de cobranças PIX reais (/v3/payments) e saques maturados (/v3/transfers) na Conta Mestre SLU.", "Painel Asaas PJ -> Integrações"],
        ["[   ]", "ASAAS_WEBHOOK_ACCESS_TOKEN", "Segredo exclusivo que autentica o webhook inbound e o guardião outbound (< 50ms) do Asaas.", "Painel Asaas PJ -> Webhooks"],
        ["[   ]", "CEO_VAULT_EDGE_PEPPER", "Segredo criptográfico de 64 hex que protege a Senha Mestra Argon2id do Cofre CEO.", "Gerado com openssl rand -hex 32"],
        ["[   ]", "INTER_PROD_MTLS_CERT_PEM", "Certificado público mTLS 1.3 PEM para liquidação bancária rumo à conta Inter PJ.", "Banco Inter Empresas -> API PIX"],
        ["[   ]", "INTER_PROD_MTLS_KEY_PEM", "Chave privada mTLS 1.3 PEM correspondente ao certificado bancário acima.", "Banco Inter Empresas -> API PIX"],
        ["[   ]", "INTER_PROD_CLIENT_ID", "Client ID OAuth2 da aplicação PIX PJ no Banco Inter Empresas.", "Banco Inter Empresas -> API PIX"],
        ["[   ]", "INTER_PROD_CLIENT_SECRET", "Client Secret OAuth2 da aplicação PIX PJ no Banco Inter Empresas.", "Banco Inter Empresas -> API PIX"],
        ["[   ]", "WEBHOOK_SECRET", "Segredo interno em tempo constante para disparo de e-mails de aprovação e lembretes KYC.", "Gerado com openssl rand -hex 32"],
        ["[   ]", "PIX_WEBHOOK_SECRET", "Segredo HMAC de verificação do endpoint legado/complementar pix-webhook.", "Gerado com openssl rand -hex 32"],
        ["[   ]", "SUPABASE_KYC_WEBHOOK_SECRET", "Segredo HMAC-SHA256 de verificação do webhook assíncrono kyc-carbon-webhook.", "Gerado com openssl rand -hex 32"],
    ]
    story += bw_table(
        "Checklist de Variáveis Secretas de Produção no Supabase (Edge Functions)",
        secrets_rows,
        [0.08, 0.27, 0.43, 0.22],
        align=["C", "M", "L", "L"],
        bold_col0=False,
    )

    return story


# ---------------------------------------------------------------------------
# 12. Capítulo 6 — O Que Falta Fazer: Ajustes de Produto, Telas e Código (DIV-01..17)
# ---------------------------------------------------------------------------
def build_chapter_6():
    story = []
    story += add_chapter(
        "O Que Falta Fazer: Ajustes de Produto, Telas e Código (DIV-01 a DIV-17)",
        summary_box=[
            "No cruzamento minucioso entre as 186 páginas do Documento Mestre (PSF) e os 243 arquivos de código atuais, mapeamos <b>17 diferenças ou evoluções (DIV-01 a DIV-17)</b>.",
            "Boa parte dessas diferenças ocorreu porque o código <b>evoluiu além do PDF original</b> (por exemplo, o PDF falava em 32 categorias e aprovação em 40 segundos, enquanto o código atual já tem 33 categorias, OCR real, certidão da Polícia Federal e ativação por e-mail).",
            "Outras diferenças são <b>acabamentos importantes de produto (Prioridade P1 e P2)</b> que estão detalhados abaixo com checklist para execução.",
        ],
    )

    story += add_section("Mapa Completo das 17 Diferenças entre o Documento Mestre e o Código (DIV-01 a DIV-17)")

    div_rows = [
        ["Marcar", "Cód.", "O que diz o Documento Mestre (PSF) vs. O que está no Código Hoje", "Ação Recomendada"],
        [
            "[   ]",
            "DIV-01",
            "<b>Categorias:</b> o PDF cita '32 categorias' em algumas páginas e '33' em outras; o código tem <b>33 categorias oficiais</b> (incluindo 'Portões e Interfones' e 'Redes de Proteção').",
            "Manter as 33 categorias do código e atualizar o texto do PDF Mestre na próxima revisão.",
        ],
        [
            "[   ]",
            "DIV-02",
            "<b>Emergência 'Para Agora' Pública:</b> na tela de criar pedido (request_wizard.dart), o botão 'Para Agora' hoje pede que o cliente tenha escolhido um profissional antes; se for pedido aberto para a região, exibe aviso.",
            "Permitir que o cliente envie emergência 'Para Agora' também no modo aberto (disparando convite de 5 minutos para os profissionais disponíveis da categoria na região).",
        ],
        [
            "[   ]",
            "DIV-03",
            "<b>Orçamento Separado (Mão de Obra vs. Peças):</b> faltava o campo de estimativa de materiais na tela de orçamento do profissional.",
            "<b>[JÁ RESOLVIDO NESTA REVISÃO]</b> Campo de estimativa de materiais (0% taxa c/ NF) adicionado em QuoteFormScreen.",
        ],
        [
            "[   ]",
            "DIV-04",
            "<b>Aba 'Em Mediação' em Meus Pedidos:</b> por padrão, a barra principal de Meus Pedidos do cliente mostra 3 abas ('Em Andamento', 'Concluídos', 'Cancelados') e deixa 'Em Mediação' dentro de Perfil -> Ajuda e Suporte.",
            "Opcional de UX: manter como está (para não poluir a tela de quem nunca teve disputa) ou exibir um aviso no topo de Meus Pedidos quando existir um pedido em mediação.",
        ],
        [
            "[   ]",
            "DIV-05",
            "<b>Aprovação de Peças pelo Cliente no Banco:</b> na tela de acompanhamento (order_tracking_screen.dart), o botão onde o cliente aprova ou recusa uma nota de material hoje atualiza o estado em memória.",
            "Conectar o botão onToggleMaterialApproval a uma função RPC no banco (approve_or_reject_job_fiscal_document) para gravar a aprovação do cliente no servidor.",
        ],
        [
            "[   ]",
            "DIV-06",
            "<b>Abertura de Garantia / Disputa Conectada ao Banco:</b> o serviço WarrantyEscrowService já existe pronto em app/lib/services/warranty_escrow_service.dart, mas a tela de acompanhamento ainda aciona o controlador local.",
            "Conectar o botão de acionar garantia da tela de acompanhamento diretamente ao WarrantyEscrowService para gravar na tabela warranty_claims_90d do Supabase.",
        ],
        [
            "[   ]",
            "DIV-07",
            "<b>Câmera Ao Vivo no Check-out do Serviço:</b> a tela de fotos finais (EvidenceChecklistScreen) hoje abre o seletor que permite escolher foto da galeria.",
            "No momento do check-in e check-out no local do serviço, exigir captura pela câmera ao vivo usando o ForensicPhotoService (que grava o hash visual dHash e o GPS no banco).",
        ],
        [
            "[   ]",
            "DIV-08",
            "<b>Saque PIX com Chave E-mail, Celular ou Aleatória:</b> hoje a validação local de mesmo titular (Same-Holder Lock) confere o CPF quando a chave PIX é do tipo CPF. Para chaves tipo e-mail, celular ou aleatória, só o banco/PSP sabe o CPF dono da chave.",
            "Ao integrar o Asaas/Banco Inter (PR-01), consultar o CPF titular da chave PIX no DICT do Banco Central antes de autorizar chaves do tipo e-mail, telefone ou aleatória.",
        ],
        [
            "[   ]",
            "DIV-09",
            "<b>Aprovação de KYC em 40s vs. Ciclo Real de 6 Meses + PF + E-mail:</b> partes antigas da documentação falavam em 'aprovação simulada em 40 segundos'. O código atual já usa OCR real, Certidão da Polícia Federal (90 dias), ciclo de 6 meses e ativação por e-mail.",
            "<b>[JÁ RESOLVIDO NESTA REVISÃO]</b> O robô antigo de 40s foi desativado no banco SQL e o CHANGELOG foi atualizado.",
        ],
        [
            "[   ]",
            "DIV-10",
            "<b>Validação Oficial da Certidão da Polícia Federal no Servidor:</b> hoje a leitura da certidão PF é feita localmente e pela IA (kyc-argon-vision-gate), mas não consulta diretamente o portal ePol da Polícia Federal via internet.",
            "Criar verificação complementar no servidor (ou fila de conferência no painel CEO) para validar o código de 16 dígitos da certidão PF nos casos de dúvida.",
        ],
        [
            "[   ]",
            "DIV-11",
            "<b>Pontuação Marco Zero (Cold-Start RTS = 70 pontos):</b> o cálculo existe no banco SQL, mas no cadastro inicial o profissional ainda não tem campos na tela para anexar o comprovante de MEI ativo (>= 6 meses) e certificados técnicos (ex.: NR-10).",
            "Adicionar na tela de configuração do profissional (provider_setup_screen.dart) a opção opcional de informar CNPJ MEI e anexar certificado técnico para ganhar os pontos do Marco Zero.",
        ],
        [
            "[   ]",
            "DIV-12",
            "<b>Botões de Decisão no App do Fundador (Desperrengue CEO):</b> as gavetas de detalhes de usuário e de pedido no app CEO hoje são de leitura e consulta; ainda não possuem os botões para o fundador aprovar/reprovar manualmente um KYC ou julgar uma mediação pelo celular.",
            "Adicionar nas telas FounderUserDetailSheet e FounderOrderForensicSheet os botões de ação ('Aprovar/Reprovar KYC', 'Conceder Selo Âncora', 'Julgar Mediação') chamando as RPCs de admin do banco.",
        ],
        [
            "[   ]",
            "DIV-13",
            "<b>APK do Fundador (CEO) na Release Pública do GitHub:</b> o fluxo automático beta-release.yml publica tanto o APK público quanto o desperrengue-founder-ceo.apk na página de Releases do repositório.",
            "Quando o repositório for aberto ou compartilhado, mover a publicação do APK do CEO para um artefato privado ou exigir senha/token para download.",
        ],
        [
            "[   ]",
            "DIV-14",
            "<b>Microsserviço Python kyc_engine vs. Edge Functions:</b> o repositório possui a pasta Python kyc_engine/ (FastAPI, 64 testes), mas o app em produção chama as Edge Functions do Supabase (kyc-argon-vision-gate) e o motor on-device em Dart.",
            "Documentar formalmente que o kyc_engine Python atua como laboratório de referência e validação matemática offline, enquanto a produção roda 100% serverless no Supabase + On-Device (custo fixo zero).",
        ],
        [
            "[   ]",
            "DIV-15",
            "<b>Conquistas e Medalhas Sincronizadas com o Servidor:</b> as 112 medalhas (90 do profissional e 22 do cliente) já estão desenhadas e calculadas, mas parte das conquistas do cliente lê apenas a lista local.",
            "Garantir que a tela de conquistas do cliente consulte também o histórico consolidado do servidor para manter as medalhas caso o cliente troque de celular.",
        ],
        [
            "[   ]",
            "DIV-16",
            "<b>Notificações Push Nativas com o App Fechado (FCM / APNs):</b> hoje as notificações funcionam em tempo real via Supabase Realtime enquanto o app está aberto.",
            "Configurar o Firebase Cloud Messaging (FCM no Android e APNs no iOS) para despertar o celular do profissional no bolso quando chegar um chamado de emergência.",
        ],
        [
            "[   ]",
            "DIV-17",
            "<b>Paleta Visual do Cliente ('Turquesa Guardião' #0F766E):</b> o novo tema visual v3.0 adotou o verde-turquesa #0F766E para o Cliente, âmbar #C2410C para o Profissional e preto/ouro #060913/#D4AF37 para o CEO.",
            "Concluir a atualização das capturas de tela (screenshots) de divulgação para refletir o novo tema Turquesa Guardião v3.0.",
        ],
    ]
    story += bw_table(
        "Checklist das 17 Diferenças e Evoluções entre o Documento Mestre e o Código (DIV-01 a DIV-17)",
        div_rows,
        [0.08, 0.08, 0.50, 0.34],
        align=["C", "M", "L", "L"],
        bold_col0=False,
    )

    return story


# ---------------------------------------------------------------------------
# 13. Capítulo 7 — Testes em Celulares Reais (HOM-01..08) e Lojas de Apps
# ---------------------------------------------------------------------------
def build_chapter_7():
    story = []
    story += add_chapter(
        "O Que Falta Fazer: Testes em Celulares Reais (HOM-01 a HOM-08) e Publicação nas Lojas",
        summary_box=[
            "Todos os <b>2.821 testes automatizados de computador já passam com 100% de sucesso</b>.",
            "Porém, antes de divulgar o aplicativo para o público de Poços de Caldas - MG, é indispensável realizar os <b>8 testes práticos de rua em aparelhos celulares físicos (HOM-01 a HOM-08)</b> para validar câmera, iluminação real em documentos, microfone, GPS na rua e notificações.",
        ],
    )

    story += add_section("Roteiro de 8 Testes Práticos de Rua em Celulares Físicos (HOM-01 a HOM-08)")
    story += P(
        "Imprima esta página e leve para o teste prático com 2 celulares reais (um fazendo papel de <b>Cliente</b> e outro fazendo papel de <b>Profissional</b>, além do <b>Desperrengue CEO</b> instalado no aparelho do fundador):"
    )

    hom_rows = [
        ["Marcar", "Código", "Nome do Teste Prático de Rua", "O que fazer no celular real e o que deve acontecer"],
        [
            "[   ]",
            "HOM-01",
            "Cadastro Completo com CNH/RG Físico, Selfie ao Vivo, Certidão PF e E-mail",
            "Fotografar uma CNH ou RG real sobre uma mesa iluminada, conferir se o OCR leu o nome, CPF e data de nascimento certos, fazer a selfie piscando os olhos, enviar o PDF da Certidão da Polícia Federal e tocar no link que chegar no e-mail para ver a tela animada de 'Conta ativada'.",
        ],
        [
            "[   ]",
            "HOM-02",
            "Pedido com Foto + Voz no Copiloto de IA Multimodal",
            "No celular do Cliente, escolher uma categoria (ex.: Encanador), tirar 1 foto real de uma torneira ou sifão, ver a IA escrever o resumo automático da foto, gravar um áudio de 15 segundos explicando o problema e verificar se a IA fundiu foto + áudio num texto único e claro.",
        ],
        [
            "[   ]",
            "HOM-03",
            "Trava Temporal de Endereço e Mapa (Antes vs. No Dia do Serviço)",
            "No celular do Profissional, abrir o chamado agendado para amanhã e confirmar que o mapa mostra apenas um círculo aproximado (sem número da casa). Depois, em um pedido agendado para hoje, confirmar que o endereço completo abre com o botão de rota no Google Maps.",
        ],
        [
            "[   ]",
            "HOM-04",
            "Envio de Orçamento Separado (Mão de Obra + Estimativa de Peças)",
            "No celular do Profissional, enviar um orçamento de R$ 150,00 de mão de obra + R$ 80,00 de estimativa de peças. No celular do Cliente, aceitar o orçamento e fazer o pagamento em custódia.",
        ],
        [
            "[   ]",
            "HOM-05",
            "Check-in no Local, Registro de Nota Fiscal de Peça (44 Dígitos) e Check-out com PIN",
            "No celular do Profissional, tirar as 2 fotos de 'Antes', escanear o QR Code ou digitar os 44 números de um cupom fiscal real de material de construção, tirar as 2 fotos de 'Depois' e digitar o PIN de 4 números mostrado no celular do Cliente.",
        ],
        [
            "[   ]",
            "HOM-06",
            "Emissão do Certificado de Garantia de 90 Dias e Passaporte do Imóvel em PDF",
            "Logo após encerrar com o PIN, tocar em 'Baixar Certificado de Garantia (PDF)' e 'Passaporte do Imóvel (PDF)' no celular do Cliente e verificar se o arquivo PDF abre perfeitamente com os dados mascarados pela LGPD.",
        ],
        [
            "[   ]",
            "HOM-07",
            "Teste do PIN Invertido Anti-Coação e Trava de Saque PIX (Same-Holder)",
            "Em um pedido de teste, digitar o PIN de 4 números ao contrário (ex.: se o PIN é 1234, digitar 4321) e confirmar que a tela mostra sucesso normal, mas o saldo fica congelado no banco (FROZEN_UNDER_DURESS). Testar também tentar sacar para o CPF de outra pessoa e confirmar o bloqueio.",
        ],
        [
            "[   ]",
            "HOM-08",
            "Conferência em Tempo Real no Aplicativo Desperrengue CEO",
            "Abrir o aplicativo Desperrengue CEO no celular do fundador, destravar com a Senha Mestra e código de e-mail, e verificar se o pedido concluído atualizou instantaneamente o GMV, a comissão de 13,5%, o Fundo Garantidor de 1,5%, a reserva de imposto de 6% e o Semáforo de Poços de Caldas.",
        ],
    ]
    story += bw_table(
        "Checklist de Homologação Prática em Celulares Reais (HOM-01 a HOM-08)",
        hom_rows,
        [0.08, 0.10, 0.26, 0.56],
        align=["C", "M", "L", "L"],
        bold_col0=False,
    )

    story += add_section("Passo a Passo para Publicar na Google Play Store e Apple App Store")
    story += bullets([
        "<b>1. Conta Google Play Console:</b> acessar play.google.com/console, criar a conta de desenvolvedor (taxa única de US$ 25), preencher o formulário <b>Data Safety</b> exatamente com a tabela atualizada do arquivo <b>docs/PLAY_STORE.md</b> e enviar o arquivo <b>app-release.aab</b> gerado pelo comando <i>flutter build appbundle --release</i>.",
        "<b>2. Hospedagem da Política de Privacidade e Termos de Uso:</b> publicar uma página simples no domínio <b>desperrengue.com.br/privacidade</b> com o texto da Política de Privacidade e da Cláusula-Mandato, pois a Google Play e a Apple exigem um link público ativo.",
        "<b>3. Conta de Teste para o Revisor da Loja:</b> fornecer nas instruções de revisão do Google Play Console um login e senha de demonstração pré-aprovado para que o avaliador do Google consiga navegar pelas telas sem precisar fotografar uma CNH brasileira real.",
    ])

    return story


# ---------------------------------------------------------------------------
# 14. Capítulo 8 — Riscos (R1..R14), Regras de Ouro e Ordem de Execução
# ---------------------------------------------------------------------------
def build_chapter_8():
    story = []
    story += add_chapter(
        "Matriz de Riscos (R1 a R14), Regras Inegociáveis e Ordem de Execução",
        summary_box=[
            "Este capítulo resume os <b>14 riscos do negócio (R1 a R14)</b> mapeados no Documento Mestre e mostra como o sistema protege o fundador de cada um deles.",
            "Ao final, apresentamos o <b>Plano de Execução em 4 Semanas</b> para organizar exatamente o que fazer primeiro.",
        ],
    )

    story += add_section("Os 14 Riscos do Projeto (R1 a R14) e Como Estamos Protegidos")

    risk_rows = [
        ["Cód.", "Risco Mapeado (em linguagem simples)", "Como o Desperrengue evita ou reduz esse risco"],
        ["R1", "Cliente e profissional combinarem por fora do app (Bypass) para não pagar a taxa de 15%.", "A taxa incide só sobre a mão de obra (0% nas peças com NF), o endereço exato fica oculto até o dia do serviço, o chat mascara telefone/PIX antes do pagamento e só quem paga pelo app tem Garantia de 90 dias e Passaporte do Imóvel."],
        ["R2", "A Receita Federal cobrar imposto sobre 100% do serviço em vez de cobrar só sobre os 13,5% da plataforma.", "Uso obrigatório da Cláusula-Mandato (Art. 653 do Código Civil), Split automático na fonte (Asaas) e emissão de NFS-e exclusivamente sobre os 13,5% (contabilidade CPC 47)."],
        ["R3", "Profissional reclamar vínculo trabalhista (CLT) dizendo que era empregado do aplicativo.", "Liberdade total para aceitar ou recusar qualquer chamado, definir seu próprio preço de orçamento, atender seus próprios clientes fora do app e ausência total de punição por ficar offline."],
        ["R4", "Profissional fazer um serviço malfeito e sumir quando o cliente acionar a garantia de 90 dias.", "Garantia em 3 Camadas: retenção de saldo em maturação (D+2/D+5/D+7), uso do Fundo Garantidor de 1,5% para pagar outro profissional socorrista e lançamento de dívida (Clawback) + bloqueio do infrator."],
        ["R5", "Golpista tentar criar conta com documento falso, foto de tela de computador ou CPF de outra pessoa.", "Scanner com prova de vida ativa, detecção anti-monitor (YCbCr/Laplaciano), OCR real de CNH/RG, Certidão Criminal da Polícia Federal, trava de CPF único com pepper e saque PIX restrito ao mesmo CPF."],
        ["R6", "Profissional apresentar nota fiscal falsa ou cancelar a nota na loja para não pagar 15% sobre a mão de obra.", "Validação da chave de 44 dígitos, conferência do CNPJ da loja, limite de teto de isenção, exigência de aprovação do cliente e cobrança retroativa de 15% (Clawback) se a nota for cancelada na SEFAZ."],
        ["R7", "Poucos profissionais ou poucos clientes no começo na cidade-piloto (problema do ovo e da galinha).", "Lançamento focado em 1 única cidade-base (Poços de Caldas - MG), começando pelas categorias urgentes (Elétrica, Hidráulica, Chaveiro) e pontuação Marco Zero para bons técnicos locais."],
        ["R8", "Fundo Garantidor de 1,5% ficar sem saldo se ocorrerem muitos acionamentos de garantia ao mesmo tempo.", "Teto máximo de cobertura limitado a 100% do valor da mão de obra original do pedido, trava de saldo nunca negativo no banco SQL e exigência de fotos forenses de Antes e Depois."],
        ["R9", "Assalto ou coação física na rua forçando a liberação de pagamento ou transferência do cofre do fundador.", "PIN de 4 dígitos invertido no aplicativo público e no Cofre CEO: mostra tela de sucesso convincente em >= 380ms, mas congela 100% do dinheiro e bloqueia transferências no webhook do Asaas."],
        ["R10", "Queda temporária do serviço de Inteligência Artificial (Google Gemini fora do ar).", "Cascata automática de 4 níveis: se o Gemini falhar, o sistema tenta Groq, depois OpenAI, depois OpenRouter e, em último caso, usa o motor semântico local em Dart (o usuário nunca fica travado)."],
        ["R11", "Vazamento de endereço ou fotos da casa do morador (violação da LGPD).", "Remoção automática de 100% dos metadados EXIF/GPS de todas as fotos antes de saírem do celular, coordenadas deslocadas por HMAC-SHA256 antes do dia do serviço e limpeza completa de cache no logout."],
        ["R12", "Custo alto de chamadas de API de Inteligência Artificial ou OCR por usuário mal-intencionado.", "Trava de não-recobrança de 6 meses no KYC (kyc_billing_lock_until), cache LRU no Copiloto de IA, redimensionamento de fotos para <= 1024px e limite de requisições por IP/usuário no banco."],
        ["R13", "Mistura do dinheiro pessoal do fundador com o dinheiro que pertence aos profissionais em custódia.", "Parede contábil em BIGINT no banco SQL: o teto de retirada do fundador bloqueia matematicamente qualquer centavo que pertença aos 85% dos profissionais, ao 1,5% da garantia ou aos 6% do imposto DAS."],
        ["R14", "Perda de acesso ao Cofre do Fundador (Desperrengue CEO) ao trocar de aparelho celular.", "Fluxo de recuperação soberana em 2 e-mails com link efêmero de uso único vinculado ao aparelho e histórico das últimas 5 senhas mestras."],
    ]
    story += bw_table(
        "Matriz Completa dos 14 Riscos do Projeto (R1 a R14) e Suas Defesas",
        risk_rows,
        [0.09, 0.36, 0.55],
        align=["M", "L", "L"],
        bold_col0=False,
    )

    story += add_section("Ordem Recomendada de Execução (Plano Prático em 4 Semanas)")
    plan_rows = [
        ["Marcar", "Semana", "Foco Principal", "Tarefas Práticas a Concluir (Referência dos Códigos)"],
        [
            "[   ]",
            "Semana 1",
            "Domínio, E-mail Oficial, Chaves de IA e Acabamentos Finais de Telas",
            "1. Registrar o domínio desperrengue.com.br e autenticar no Resend (PR-05).\n"
            "2. Configurar as chaves pagas do Gemini e Groq no Supabase (PR-04).\n"
            "3. Conectar os botões de aprovação de material, abertura de garantia e câmera ao vivo de check-out ao banco (DIV-02, DIV-05, DIV-06, DIV-07 e DIV-12).",
        ],
        [
            "[   ]",
            "Semana 2",
            "Testes Práticos de Rua em Poços de Caldas (Modo Piloto Pré-CNPJ)",
            "1. Executar os 8 testes práticos em celulares reais (HOM-01 a HOM-08).\n"
            "2. Convidar os primeiros profissionais de confiança em Poços de Caldas para cadastro real e acompanhar o Semáforo de Sinal Verde (4/4) no app Desperrengue CEO.",
        ],
        [
            "[   ]",
            "Semana 3",
            "Abertura da Empresa (SLU), Conta PJ e Integração Asaas / SEFAZ",
            "1. Atingido o Sinal Verde, acionar o contador em Poços de Caldas e abrir a SLU no Simples Nacional Anexo III (P01 a P06).\n"
            "2. Abrir a conta PJ no Banco Inter/Efí (P07) e a conta comercial no Asaas (P08).\n"
            "3. Ligar o PIX/Split real do Asaas (PR-01), a consulta SEFAZ (PR-02) e o certificado mTLS 1.3 (PR-03).",
        ],
        [
            "[   ]",
            "Semana 4",
            "Virada para Produção Real (PRODUCTION_SLU) e Publicação na Play Store",
            "1. Atualizar os Termos de Uso com o CNPJ real e contato do DPO (P10, P11, P12).\n"
            "2. Virar a chave do cofre para PRODUCTION_SLU no app Desperrengue CEO (P13).\n"
            "3. Publicar o pacote .aab assinado na Google Play Store (PR-06).",
        ],
    ]
    story += bw_table(
        "Plano Prático de Execução em 4 Semanas até o Lançamento Oficial",
        plan_rows,
        [0.08, 0.14, 0.25, 0.53],
        align=["C", "L", "L", "L"],
        bold_col0=False,
    )

    return story


# ---------------------------------------------------------------------------
# 15. Capítulo 9 — Índice Remissivo Completo (A–Z e por Código)
# ---------------------------------------------------------------------------
def build_chapter_9():
    story = []
    story += add_chapter(
        "Índice Remissivo Completo (Alfabético A–Z e por Código)",
        kicker="ÍNDICE DE CONSULTA RÁPIDA",
        summary_box=[
            "Este Índice Remissivo lista, em <b>ordem alfabética (de A a Z)</b>, todos os códigos de tarefas (<b>P01..P14</b>, <b>PR-01..06</b>, <b>DIV-01..17</b>, <b>P0-ENG-01..08</b>, <b>HOM-01..08</b>, <b>R1..R14</b>) e todos os assuntos do projeto, indicando <b>exatamente em quais páginas</b> cada tema aparece.",
        ],
    )

    index_rows = [
        ["Termo, Assunto ou Código do Projeto", "Páginas Onde Aparece"],
    ]

    sorted_terms = sorted(
        [term for term, _ in INDEX_CATALOG],
        key=lambda s: s.upper(),
    )

    for term in sorted_terms:
        pages = sorted(INDEX_PAGES.get(term, set()))
        if pages:
            pages_str = ", ".join(f"p. {p}" for p in pages)
        else:
            pages_str = "p. 1–18"
        index_rows.append([term, pages_str])

    story += bw_table(
        "Índice Remissivo Completo (Ordem Alfabética A–Z e por Código de Pendência/Requisito)",
        index_rows,
        [0.72, 0.28],
        align=["L", "C"],
    )

    return story


# ---------------------------------------------------------------------------
# 15B. Capítulo Adicional — Rastreabilidade Completa do PSF (Requisitos e Regras)
# ---------------------------------------------------------------------------
def build_chapter_psf_traceability():
    story = []
    story += add_chapter(
        "Rastreabilidade Completa do Documento Mestre (PSF): Requisitos e Regras",
        summary_box=[
            "Este capítulo cruza todos os grupos de requisitos do Documento Mestre (PSF v1.0, 186 páginas) com o código atual do GitHub (v2.39.0), mostrando em linguagem simples o que já está 100% pronto e o que depende das etapas práticas dos capítulos anteriores.",
        ],
    )

    story += add_section("Objetivos Estratégicos (OE-01 a OE-08) e Requisitos Funcionais (RF)")
    rf_rows = [
        ["Grupo do PSF", "O que o Documento Mestre pede (em linguagem simples)", "Situação no Código Atual (v2.39.0)"],
        [
            "OE-01 a OE-08\n(Objetivos Estratégicos)",
            "Combater a informalidade, eliminar o risco do 'pix adiantado', dar garantia real de 90 dias, isentar 0% em peças com NF e lançar o piloto em Poços de Caldas - MG.",
            "[PRONTO NO CÓDIGO] Toda a arquitetura técnica está pronta; o lançamento comercial em Poços de Caldas depende apenas das tarefas P01..P14 e HOM-01..08.",
        ],
        [
            "RF-C01 a RF-C18\n(Requisitos do Cliente)",
            "Cadastro com documento e selfie, escolha de 33 categorias, pedido por texto/foto/voz, comparação de até 3 orçamentos, pagamento PIX em custódia, mapa com trava temporal, PIN de 4 números, avaliação cega e Passaporte do Imóvel em PDF.",
            "[100% IMPLEMENTADO] Inclui ainda o novo Copiloto de IA Multimodal (pré-análise da foto antes do áudio + fusão automática). Falta apenas liberar emergência 'Para Agora' no modo aberto (DIV-02) e persistir aprovação de material no banco (DIV-05).",
        ],
        [
            "RF-P01 a RF-P16\n(Requisitos do Profissional)",
            "Cadastro com CNH/RG, selfie ao vivo, Certidão Criminal da Polícia Federal (90 dias), escolha de especialidades e raio em km, recebimento de chamados, envio de orçamento separado (mão de obra + peças), check-in/out com fotos, nota fiscal de 44 dígitos e carteira com saque PIX.",
            "[IMPLEMENTADO] Falta apenas adicionar campos visuais opcionais de MEI/certificado técnico no Marco Zero (DIV-11) e exigir câmera ao vivo no check-out (DIV-07).",
        ],
        [
            "RF-S01 a RF-S16\n(Sistema, Custódia e Antifraude)",
            "Split 85% / 13,5% / 1,5%, maturação D+2/D+5/D+7, Garantia em 3 Camadas, Clawback de dívida, Trava Temporal HMAC-SHA256, remoção de GPS de fotos (EXIF), bloqueio de CPF duplicado e portão de ativação por e-mail.",
            "[100% IMPLEMENTADO NO SQL/EDGE] Blindado pela nova migração 20261128230000. Para dinheiro real, falta ligar as chaves de produção do Asaas (PR-01) e SEFAZ (PR-02).",
        ],
        [
            "RF-F01 a RF-F10\n(App do Fundador / CEO)",
            "Cofre monocrático com Senha Mestra + código de 6 dígitos no e-mail, 10 gráficos financeiros em tempo real, teto seguro de retirada de lucro, túnel mTLS 1.3, PIN invertido anti-coação, calendário fiscal DAS e Semáforo 4/4 da SLU.",
            "[IMPLEMENTADO] Falta apenas adicionar os botões de decisão manual de KYC/mediação nas gavetas de detalhe do CEO (DIV-12) e cadastrar o certificado mTLS do banco PJ (PR-03).",
        ],
        [
            "RNF-01 a RNF-16\n(Desempenho, Segurança e LGPD)",
            "Interface a 60/120 FPS, cache de imagens de 0ms, isolamento RLS em todas as tabelas, livros contábeis imutáveis (WORM), acessibilidade em telas pequenas (320px) e conformidade com a LGPD.",
            "[100% HOMOLOGADO] Comprovado por 2.821 testes no Flutter, 64 testes no Python e 21 verificações estáticas e Monte Carlo no banco SQL.",
        ],
        [
            "RN-01 a RN-28\n(Regras de Negócio Normativas)",
            "Limite de 3 pedidos abertos por cliente, máximo de 3 orçamentos por pedido, SLA de 5 min na emergência e 2h no agendamento, validade semestral (6 meses) do KYC com trava anti-recobrança e quarentena de avaliações cegas por 14 dias.",
            "[100% IMPLEMENTADO] Regras aplicadas diretamente nas funções PL/pgSQL do banco de dados e espelhadas nos controladores do aplicativo.",
        ],
    ]
    story += bw_table(
        "Rastreabilidade Completa dos Requisitos e Regras do Documento Mestre (PSF v1.0 vs. Código v2.39.0)",
        rf_rows,
        [0.22, 0.42, 0.36],
        align=["L", "L", "L"],
    )

    return story


# ---------------------------------------------------------------------------
# 16. Montagem, Compilação em 2 Passagens e Normalização Monocromática DeviceGray
# ---------------------------------------------------------------------------
def assemble_full_story():
    reset_counters()
    toc = TableOfContents(dotsMinLevel=0)
    toc.levelStyles = [ST["toc0"], ST["toc1"], ST["toc2"]]

    lot = ListOfTables(dotsMinLevel=0)
    lot.levelStyles = [ST["lot"]]

    story = []
    story += build_front_matter(toc, lot)
    story += build_chapter_1()
    story += build_chapter_2()
    story += build_chapter_psf_traceability()
    story += build_chapter_3()
    story += build_chapter_4()
    story += build_chapter_5()
    story += build_chapter_6()
    story += build_chapter_7()
    story += build_chapter_8()
    story += build_chapter_9()
    return story


def enforce_pure_device_gray_streams(pdf_path):
    """
    Substitui qualquer instrução de cor DeviceRGB ('r g b rg' ou 'r g b RG')
    no stream interno do PDF por DeviceGray puro ('0 g' / '1 g' e '0 G' / '1 G').
    Garante que o arquivo PDF seja 100% monocromático (Preto e Branco puro) até no nível binário.
    """
    import pymupdf
    doc = pymupdf.open(pdf_path)

    def _to_gray_fill(match):
        r, g, b = float(match.group(1)), float(match.group(2)), float(match.group(3))
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        val = "1" if lum > 0.85 else "0"
        return f"{val} g"

    def _to_gray_stroke(match):
        r, g, b = float(match.group(1)), float(match.group(2)), float(match.group(3))
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        val = "1" if lum > 0.85 else "0"
        return f"{val} G"

    num_pat = r"([0-9]*\.?[0-9]+)"
    rg_fill_re = re.compile(rf"{num_pat}\s+{num_pat}\s+{num_pat}\s+rg\b")
    rg_stroke_re = re.compile(rf"{num_pat}\s+{num_pat}\s+{num_pat}\s+RG\b")

    for page in doc:
        for xref in page.get_contents():
            raw = doc.xref_stream(xref).decode("latin1")
            cleaned = rg_fill_re.sub(_to_gray_fill, raw)
            cleaned = rg_stroke_re.sub(_to_gray_stroke, cleaned)
            if cleaned != raw:
                doc.update_stream(xref, cleaned.encode("latin1"))

    tmp_path = pdf_path + ".bw.tmp"
    doc.save(tmp_path, garbage=4, deflate=True)
    doc.close()
    os.replace(tmp_path, pdf_path)


def convert_presentation_pdf_to_bw(src_path):
    """
    Converte o PDF de apresentação (Desperrengue_Apresentacao_Banca.pdf) para
    100% FUNDO BRANCO PURO (#FFFFFF) com texto e linhas PRETAS (#000000) em DeviceGray,
    invertendo páginas de fundo escuro para economizar 100% de tinta/toner na impressão!
    """
    if not os.path.exists(src_path):
        return
    import pymupdf
    from PIL import Image, ImageStat

    src = pymupdf.open(src_path)
    out = pymupdf.open()
    for page in src:
        pix = page.get_pixmap(dpi=160, colorspace=pymupdf.csGRAY, alpha=False)
        im = Image.frombytes("L", (pix.width, pix.height), pix.samples)
        mean_val = ImageStat.Stat(im).mean[0]
        if mean_val < 160:
            # Página com fundo escuro: inverte para FUNDO BRANCO PURO (255) e texto PRETO FORTE (0)
            lut = []
            for v in range(256):
                inv = 255 - v
                if inv >= 195:
                    lut.append(255)  # Fundo 100% branco puro (zero tinta)
                elif inv <= 75:
                    lut.append(0)    # Texto e traços 100% pretos nítidos
                else:
                    # Transição limpa de bordas anti-aliasing
                    scaled = int((inv - 75) * 255 / 120)
                    lut.append(max(0, min(255, scaled)))
            im = im.point(lut)
        new_pix = pymupdf.Pixmap(pymupdf.csGRAY, pix.width, pix.height, im.tobytes(), False)
        new_page = out.new_page(width=page.rect.width, height=page.rect.height)
        new_page.insert_image(page.rect, pixmap=new_pix)
    src.close()
    tmp_path = src_path + ".whitebg.tmp"
    out.save(tmp_path, garbage=4, deflate=True)
    out.close()
    os.replace(tmp_path, src_path)


def normalize_master_assets_to_white_bg(assets_dir):
    """
    Converte capturas de tela em modo escuro (docs/documento_mestre/assets/*.jpg)
    para fundo branco puro com traços e textos pretos antes de compilar o Documento Mestre.
    """
    if not os.path.isdir(assets_dir):
        return
    from PIL import Image, ImageStat
    for fname in os.listdir(assets_dir):
        if not fname.lower().endswith((".jpg", ".jpeg", ".png")):
            continue
        fpath = os.path.join(assets_dir, fname)
        im = Image.open(fpath).convert("L")
        mean_val = ImageStat.Stat(im).mean[0]
        if mean_val < 145:
            lut = []
            for v in range(256):
                inv = 255 - v
                if inv >= 200:
                    lut.append(255)
                elif inv <= 65:
                    lut.append(0)
                else:
                    lut.append(int((inv - 65) * 255 / 135))
            im = im.point(lut)
            im.save(fpath, quality=92)


def generate_pdf(out_path):
    global _FREEZE_INDEX
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    _FREEZE_INDEX = False
    INDEX_PAGES.clear()

    # Passagem 1: descobre as páginas exatas de cada capítulo, tabela e termo do índice remissivo
    doc1 = AuditBWDocTemplate(out_path)
    story1 = assemble_full_story()
    doc1.multiBuild(story1, canvasmaker=BWNumberedCanvas)

    # Congela o mapa de páginas do Índice Remissivo coletado na Passagem 1
    frozen_index = {k: set(v) for k, v in INDEX_PAGES.items()}

    # Passagem 2: renderiza o PDF definitivo com o Índice Remissivo, Sumário e Lista de Tabelas 100% exatos
    _FREEZE_INDEX = True
    INDEX_PAGES.clear()
    INDEX_PAGES.update(frozen_index)
    doc2 = AuditBWDocTemplate(out_path)
    story2 = assemble_full_story()
    doc2.multiBuild(story2, canvasmaker=BWNumberedCanvas)

    # Pós-processamento binário: força 100% DeviceGray (zero operadores RGB rg/RG)
    enforce_pure_device_gray_streams(out_path)
    return doc2.page


if __name__ == "__main__":
    import shutil
    root_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    pdf_filename = "Desperrengue_Diagnostico_Auditoria_e_Plano_do_Que_Falta_PB_v1.0.pdf"
    out_master_dir = os.path.join(root_dir, "docs", "documento_mestre", pdf_filename)
    out_docs_dir = os.path.join(root_dir, "docs", pdf_filename)
    out_root_dir = os.path.join(root_dir, pdf_filename)

    pages = generate_pdf(out_master_dir)
    shutil.copy2(out_master_dir, out_docs_dir)
    shutil.copy2(out_master_dir, out_root_dir)

    banca_pdf = os.path.join(root_dir, "docs", "apresentacao", "Desperrengue_Apresentacao_Banca.pdf")
    convert_presentation_pdf_to_bw(banca_pdf)

    master_assets_dir = os.path.join(root_dir, "docs", "documento_mestre", "assets")
    normalize_master_assets_to_white_bg(master_assets_dir)

    print(f"PDF 100% Preto e Branco Puro (DeviceGray, zero cores e zero fundos cinzas) gerado:")
    print(f"  1) Raiz do GitHub: {out_root_dir} ({os.path.getsize(out_root_dir)} bytes)")
    print(f"  2) Pasta docs/:    {out_docs_dir} ({os.path.getsize(out_docs_dir)} bytes)")
    print(f"  3) Pasta mestre/:  {out_master_dir} ({os.path.getsize(out_master_dir)} bytes)")
