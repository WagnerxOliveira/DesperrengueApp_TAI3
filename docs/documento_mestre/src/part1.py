# -*- coding: utf-8 -*-
"""Pré-textuais + Parte I (O Projeto)."""
from doc import *
from theme import _ps
from diagrams import *


# ------------------------------------------------------------------------------------------------
# CAPA
# ------------------------------------------------------------------------------------------------
class CoverMark(Diagram):
    def __init__(self, size=96):
        super().__init__(size, size)

    def paint(self, c):
        s = self.width
        c.setStrokeColor(BLACK)
        c.setFillColor(WHITE)
        c.setLineWidth(3)
        c.roundRect(2, 2, s - 4, s - 4, 14, stroke=1, fill=1)
        # casa
        p = c.beginPath()
        p.moveTo(s * 0.18, s * 0.50)
        p.lineTo(s * 0.50, s * 0.80)
        p.lineTo(s * 0.82, s * 0.50)
        c.setLineWidth(4)
        c.drawPath(p, stroke=1, fill=0)
        c.setLineWidth(3.2)
        c.line(s * 0.26, s * 0.47, s * 0.26, s * 0.20)
        c.line(s * 0.74, s * 0.47, s * 0.74, s * 0.20)
        c.line(s * 0.26, s * 0.20, s * 0.74, s * 0.20)
        # D
        c.setFont("Body-Bold", s * 0.34)
        c.setFillColor(BLACK)
        c.drawCentredString(s * 0.46, s * 0.27, "D")
        # check
        c.setLineWidth(3.6)
        q = c.beginPath()
        q.moveTo(s * 0.58, s * 0.36)
        q.lineTo(s * 0.64, s * 0.29)
        q.lineTo(s * 0.74, s * 0.46)
        c.drawPath(q, stroke=1, fill=0)


def cover():
    out = []
    out.append(Spacer(1, 1.2 * cm))
    out.append(CoverMark(92))
    out.append(Spacer(1, 22))
    out.append(Paragraph("DOCUMENTO MESTRE DO PROJETO", _ps("cv0", fontName="Body-Bold", fontSize=12, leading=16, textColor=MID)))
    out.append(Spacer(1, 6))
    out.append(Paragraph("DESPERRENGUE", S["coverT"]))
    out.append(Rule(width=6.5 * cm, thickness=4, space=4))
    out.append(Spacer(1, 12))
    out.append(Paragraph("Negócio, produto, tecnologia, jurídico, finanças e gestão de um ecossistema de serviços residenciais com custódia, garantia e identidade verificada", S["coverS"]))
    out.append(Spacer(1, 2.2 * cm))
    data = [
        ["Versão do documento", "1.0  ·  novembro de 2026"],
        ["Versão do aplicativo documentada", "2.36.0 (build 239921100)"],
        ["Cidade-base", "Poços de Caldas — MG"],
        ["Estágio", "MVP funcional em homologação (SANDBOX_PRE_CNPJ), pronto para piloto"],
        ["Equipe fundadora", "Alex  ·  Gabriel Araújo  ·  Wagner Oliveira  ·  Washington Freitas"],
    ]
    t = Table([[Paragraph("<b>%s</b>" % a, _ps("cvk", fontSize=10, leading=13, textColor=MID, spaceAfter=0)),
                Paragraph(b, _ps("cvv", fontSize=11.5, leading=15, spaceAfter=0))] for a, b in data],
              colWidths=[5.8 * cm, CONTENT_W - 5.8 * cm - 0.4 * cm])
    t.setStyle(TableStyle([("VALIGN", (0, 0), (-1, -1), "TOP"), ("LINEBELOW", (0, 0), (-1, -1), 0.5, RULE),
                           ("TOPPADDING", (0, 0), (-1, -1), 7), ("BOTTOMPADDING", (0, 0), (-1, -1), 7),
                           ("LEFTPADDING", (0, 0), (-1, -1), 0), ("LINEABOVE", (0, 0), (-1, 0), 1.2, BLACK)]))
    out.append(t)
    out.append(Spacer(1, 2.0 * cm))
    out.append(Paragraph("Documento preparado para leitura em tela e impressão em preto e branco. "
                         "Reúne e organiza, sem repetições, tudo o que o projeto produziu: plano de negócios, pesquisa, requisitos, "
                         "arquitetura, finanças, aspectos jurídicos e gestão do aplicativo.",
                         _ps("cvn", fontSize=10, leading=14, textColor=MID)))
    return out


# ------------------------------------------------------------------------------------------------
# FICHA E GUIA DE LEITURA
# ------------------------------------------------------------------------------------------------
def ficha():
    out = front_head("Ficha do documento", "front_ficha")
    rows = [
        ["Título", "Desperrengue — Documento Mestre do Projeto"],
        ["Projeto", "Desperrengue: ecossistema multimodo (Cliente ↔ Profissional) de serviços residenciais sob demanda e de urgência, com custódia financeira em 3 camadas, antifraude e identidade verificada (KYC)."],
        ["Versão / data", "Documento 1.0 · 28 de novembro de 2026 · refere-se ao aplicativo v2.36.0."],
        ["Equipe fundadora", "Alex, Gabriel Araújo, Wagner Oliveira e Washington Freitas (quatro fundadores, em regime de <i>sweat equity</i>)."],
        ["Natureza do documento", "Consolidação organizada de toda a documentação do repositório do projeto (negócio, produto, engenharia, jurídico, finanças e gestão), com análise crítica, quadros de rastreabilidade e lista de pendências."],
        ["Fontes principais", "Pasta <font name='Mono'>docs/</font> do repositório (Especificação, Contexto, SWOT, BSC, Fluxo de Caixa, Planos de Negócio e Tributação, ADRs, pacote jurídico da SLU, protótipos), código-fonte, histórico Git e a apresentação acadêmica v2.36.0. Dados públicos foram conferidos em pesquisa na web (IBGE)."],
        ["Como tratamos números", "<b>Dado</b> = medido ou registrado. <b>Premissa</b> = suposição declarada do projeto. <b>Cálculo derivado</b> = conta feita neste documento a partir de premissas do projeto. Cada caso aparece identificado no texto."],
        ["Aviso importante", "Os capítulos jurídico e tributário documentam a tese adotada pela equipe. Eles <b>não substituem</b> parecer de advogado e de contador habilitados, que devem validar o enquadramento antes da abertura da empresa."],
    ]
    out.append(tbl([["Item", "Descrição"]] + rows, [0.24, 0.76], bold_first_col=True))
    out.append(sp(10))
    out.append(h3("Convenções de leitura"))
    out.append(tbl([
        ["Elemento", "Como aparece", "Significado"],
        ["Em resumo", "Caixa cinza com barra preta, no início de cada capítulo", "Os 3 ou 4 pontos que importam, para quem tem pressa."],
        ["Premissa / a validar", "Caixa com borda tracejada", "Suposição do projeto que ainda precisa de confirmação com dados reais."],
        ["Atenção", "Caixa com borda grossa", "Risco, divergência ou ponto crítico."],
        ["Códigos", "<font name='Mono'>RF-</font>, <font name='Mono'>RNF-</font>, <font name='Mono'>RN-</font>, <font name='Mono'>US-</font>, <font name='Mono'>UC-</font>, <font name='Mono'>OE-</font>, <font name='Mono'>HOM-</font>", "Requisito funcional, não funcional, regra de negócio, história de usuário, caso de uso, objetivo específico e homologação em campo."],
        ["Referências cruzadas", "“Cap. 12”", "Cada assunto tem um único lugar; os demais capítulos apenas apontam para ele."],
    ], [0.20, 0.38, 0.42], bold_first_col=True))
    return out


def guia_leitura():
    out = front_head("Como ler este documento", "front_guia")
    out.append(P("O documento segue a lógica <b>por quê → para quem → o quê → como ganha dinheiro → como é feito → regras → futuro</b>. "
                 "Você pode lê-lo do começo ao fim ou ir direto ao que precisa, conforme o seu perfil:", "lead"))
    rows = [
        ["Banca / avaliador", "Elementos da empresa, startup, problema, pesquisa, personas, mapa de empatia, mercado, canvas, marketing, protótipo e validação.",
         "%s · %s · %s · %s · %s · %s · %s · %s · %s" % (R("empresa"), R("startup"), R("problema"), R("pesquisa_result"), R("empatia"), R("vp"), R("bmc"), R("funil"), R("validacao"))],
        ["Investidor / parceiro", "Mercado, modelo de negócio, economia unitária, projeção, riscos e roadmap.",
         "%s · %s · %s · %s · %s · %s" % (R("mercado"), R("bmc"), R("unit"), R("projecao"), R("riscos"), R("roadmap"))],
        ["Jurídico e contábil", "Estrutura societária, termos de uso, cláusula-mandato, tributos, LGPD e riscos.",
         "%s · %s · %s · %s · %s" % (R("societario"), R("termos"), R("tributos"), R("lgpd"), R("riscos"))],
        ["Engenharia", "Requisitos, regras de negócio, arquitetura, dados, segurança e testes.",
         "%s · %s · %s · %s · %s · %s · %s" % (R("rf"), R("rnf"), R("regras"), R("arquitetura"), R("dados"), R("seguranca"), R("qualidade"))],
        ["Operação e gestão", "Cockpit do CEO, rotina de gestão, suporte e guia do usuário.",
         "%s · %s · %s" % (R("gestao"), R("guia"), R("bsc"))],
    ]
    out.append(tbl([["Perfil do leitor", "O que procurar", "Onde"]] + rows, [0.18, 0.46, 0.36], bold_first_col=True))
    out.append(sp(8))
    out.append(callout("Mapa de ordem do documento", [
        "<b>Partes I e II</b> — o projeto, a dor real, a pesquisa e o mercado.",
        "<b>Partes III e IV</b> — a solução, a proposta de valor e o modelo de negócio (BMC e Lean Canvas).",
        "<b>Parte V</b> — o produto: MVP, protótipo, validação, requisitos, regras, histórias e casos de uso.",
        "<b>Parte VI</b> — arquitetura, dados, segurança e qualidade.",
        "<b>Partes VII e VIII</b> — marketing, preço, tributos, economia unitária e projeção financeira.",
        "<b>Partes IX, X e XI</b> — jurídico, gestão do aplicativo, guia do usuário, roadmap e conclusão.",
        "<b>Apêndices</b> — termos de uso na íntegra, glossário, matriz de rastreabilidade com as rubricas, pendências e fontes.",
    ], "resumo"))
    out.append(callout("Nota sobre repetições", "Cada tema foi escrito uma única vez. Por exemplo: as dores do mercado estão só no %s; o cálculo do <i>Smart Split</i> está só no %s; "
                       "os termos de uso, só na Parte IX e nos Apêndices A e B." % (R("problema"), R("preco")), "premissa"))
    return out


# ------------------------------------------------------------------------------------------------
# RESUMO EXECUTIVO
# ------------------------------------------------------------------------------------------------
def resumo_executivo():
    out = front_head("Resumo executivo", "front_resumo")
    out.append(P("O Desperrengue é um aplicativo que conecta moradores a profissionais autônomos de reparos e manutenção residencial "
                 "(33 categorias, de eletricista a chaveiro) de forma <b>segura para os dois lados</b>. Ele nasceu para resolver três falhas de um "
                 "mercado informal de demanda constante: a <b>desconfiança</b> antes de contratar, a <b>taxa que pune o profissional</b> durante o serviço e o "
                 "<b>desamparo</b> depois que o técnico vai embora.", "lead"))
    out.append(tbl([
        ["Pergunta", "Resposta em uma linha"],
        ["Qual é o problema?", "Moradores contratam na informalidade por medo (96,4% usam indicação ou WhatsApp); profissionais rejeitam pagar “moedas” por contatos sem garantia (100% dos 18 entrevistados)."],
        ["Qual é a solução?", "Identidade verificada por biometria (KYC bilateral), pagamento em custódia liberado por PIN de 4 dígitos, taxa só sobre a mão de obra (0% sobre peças), garantia de 90 dias em 3 camadas e laudo do imóvel (Passaporte ABNT NBR 5674)."],
        ["Quem paga e quanto?", "O cliente paga o serviço; a plataforma retém 15% da <b>mão de obra</b> (13,5% de receita + 1,5% para o Fundo de Garantia); peças com nota fiscal têm taxa 0%. Orçar é grátis."],
        ["Qual o tamanho da oportunidade?", "TAM de R$ 142,8 bi/ano; SAM de R$ 38,4 bi/ano; meta (SOM) de R$ 45,6 mi/ano em 36 meses. Brasil tem 72,4 mi de domicílios (IBGE, Censo 2022)."],
        ["O negócio fecha a conta?", "No cenário conservador: ponto de equilíbrio no mês 3 (40 serviços/mês), retorno do aporte de R$ 2.500 no mês 6 e caixa de R$ 5.605,54 ao fim do ano 1. O teste de estresse deste documento mostra alta sensibilidade a volume e à taxa efetiva (Cap. %d)." % CH_NUM["projecao"]],
        ["O produto existe?", "Sim: aplicativo Flutter (Android, iOS, web), 42 migrações SQL, 11 funções de borda, microsserviço de KYC, 762+ testes Flutter, 64 testes Python e 622+ asserções SQL; protótipos de alta fidelidade e homologação em campo (HOM-01 a HOM-07)."],
        ["Qual o estágio?", "MVP em homologação com pagamentos simulados (sandbox, sem CNPJ). Plano de virada em 30 dias (D-30 a D+0) para abrir a SLU em Poços de Caldas e iniciar o piloto com 15 a 25 profissionais âncora."],
    ], [0.24, 0.76], bold_first_col=True))
    out.append(sp(8))
    out.append(h3("Números-chave"))
    nums = [["96,4%", "informalidade (n=28)"], ["100%", "rejeitam moedas (n=18)"], ["91,3%", "adesão projetada (N=46)"],
            ["0%", "taxa sobre peças com NF-e"], ["3", "camadas de garantia (90 dias)"], ["9,65×", "LTV/CAC (base madura)"],
            ["Mês 3", "ponto de equilíbrio"], ["+124,2%", "ROI do ano 1 (conservador)"]]
    cells = []
    for i in range(0, 8, 4):
        row = []
        for a, b in nums[i:i + 4]:
            row.append([Paragraph("<b>%s</b>" % a, _ps("nk", fontName="Body-Bold", fontSize=17, leading=20, alignment=TA_CENTER, spaceAfter=0)),
                        Paragraph(b, _ps("nk2", fontSize=8.8, leading=11, alignment=TA_CENTER, textColor=MID, spaceAfter=0))])
        cells.append(row)
    t = Table(cells, colWidths=[CONTENT_W / 4] * 4)
    t.setStyle(TableStyle([("BOX", (0, 0), (-1, -1), 0.8, DARK), ("INNERGRID", (0, 0), (-1, -1), 0.5, RULE),
                           ("BACKGROUND", (0, 0), (-1, -1), PALE), ("TOPPADDING", (0, 0), (-1, -1), 8),
                           ("BOTTOMPADDING", (0, 0), (-1, -1), 8), ("VALIGN", (0, 0), (-1, -1), "MIDDLE")]))
    out.append(t)
    out.append(sp(8))
    st_ = _ps("sa", fontSize=9.6, leading=13, spaceAfter=0)
    fort = [Paragraph("<b>PONTOS FORTES</b>", _ps("sah", fontName="Body-Bold", fontSize=9.3, leading=12, textColor=MID, spaceAfter=3)),
            bullets(["Problema confirmado em campo por 46 entrevistas.", "Produto real e testado, não apenas protótipo.", "Modelo que protege os dois lados e desestimula o acerto por fora.",
                     "Custo marginal de KYC igual a zero e infraestrutura enxuta.", "Documentação, rastreabilidade e decisões registradas (23 ADRs)."], style="tc", left=10)]
    aten = [Paragraph("<b>PONTOS DE ATENÇÃO</b>", _ps("sah2", fontName="Body-Bold", fontSize=9.3, leading=12, textColor=MID, spaceAfter=3)),
            bullets(["Plano financeiro muito sensível a volume e à taxa efetiva sobre o GMV (Cap. %d)." % CH_NUM["projecao"],
                     "Pagamentos ainda em sandbox; empresa ainda não constituída.", "Sócio único na minuta, mas quatro fundadores na equipe.",
                     "Fotos e áudios passam por provedores de IA de terceiros: exige transparência na política de privacidade.",
                     "Enquadramento fiscal (Anexo III, CPC 47) precisa de parecer profissional."], style="tc", left=10)]
    sat = Table([[fort, aten]], colWidths=[CONTENT_W / 2] * 2)
    sat.setStyle(TableStyle([("BOX", (0, 0), (-1, -1), 0.9, DARK), ("LINEAFTER", (0, 0), (0, 0), 0.6, RULE), ("VALIGN", (0, 0), (-1, -1), "TOP"),
                             ("BACKGROUND", (0, 0), (0, 0), PALE), ("LEFTPADDING", (0, 0), (-1, -1), 8), ("TOPPADDING", (0, 0), (-1, -1), 6), ("BOTTOMPADDING", (0, 0), (-1, -1), 6)]))
    out.append(sat)
    out.append(sp(8))
    out.append(callout("Próximos passos", [
        "Fechar os 4 critérios do “Sinal Verde” (estabilidade, incidentes críticos zerados, 15–20 profissionais ativos em Poços de Caldas e reserva de decolagem de R$ 1.000–1.300).",
        "Validar com contador e advogado o enquadramento da SLU (CNAE 6319-4/00, Simples Anexo III, CPC 47).",
        "Executar o piloto, medir conversões do funil e recalibrar a taxa efetiva e os custos fixos do plano financeiro.",
        "Entregar a API B2B do Passaporte (imobiliárias e seguradoras) em 2027.",
    ], "atencao"))
    return out


# ------------------------------------------------------------------------------------------------
# PARTE I
# ------------------------------------------------------------------------------------------------
def cap_intro():
    out = chapter("intro", [
        "O setor de manutenção residencial tem demanda constante, mas opera na informalidade e na desconfiança.",
        "A pesquisa de campo (N = 46) mostrou o tamanho da dor: 96,4% dos moradores contratam por indicação ou WhatsApp e 100% dos profissionais rejeitam pagar por contatos.",
        "O objetivo é criar uma plataforma segura, financeiramente justa e capaz de se sustentar sozinha, medida por 5 objetivos específicos.",
    ])
    out.append(sec("intro", "O contexto: um mercado grande, essencial e informal"))
    out.append(P("Todo domicílio, cedo ou tarde, precisa de um reparo: um vazamento, um chuveiro que queima, uma fechadura travada, um ar-condicionado que goteja. "
                 "Segundo o Censo 2022 do IBGE, o Brasil tem <b>72,4 milhões de domicílios particulares permanentes ocupados</b>. Essa é uma demanda que não desaparece em crises "
                 "— os economistas chamam isso de <b>demanda inelástica</b>: a pessoa precisa do serviço, mesmo quando o orçamento está apertado."))
    out.append(P("Do outro lado, existe um grande contingente de profissionais autônomos e microempreendedores (MEIs) vivendo desse ofício. O encontro entre os dois lados, porém, ainda acontece "
                 "principalmente por <b>indicação de vizinhos</b>, <b>grupos de WhatsApp</b> e <b>aplicativos de anúncios</b> que vendem contatos. Nenhum desses canais oferece, ao mesmo tempo, "
                 "verificação de identidade, pagamento protegido e garantia depois do serviço."))
    out.append(sec("intro", "A motivação: o que a pesquisa de campo revelou"))
    out.append(P("A motivação do projeto não é uma opinião: foi medida. A equipe realizou uma pesquisa de descoberta de clientes com <b>46 pessoas</b> (28 moradores e 18 profissionais MEI), "
                 "usando o método <i>The Mom Test</i> (detalhes no %s e resultados no %s). Três achados resumem a motivação:" % (R("pesquisa_plano"), R("pesquisa_result"))))
    out.append(bullets([
        "<b>Informalidade por medo.</b> 27 dos 28 moradores (96,4%) contratam apenas por indicação ou WhatsApp; 60,7% temem receber estranhos em casa sem nenhuma triagem.",
        "<b>Rejeição ao modelo de moedas.</b> Os 18 profissionais (100%) rejeitam pagar antecipadamente por contatos frios, e 55,6% dependem do ofício como renda principal da família.",
        "<b>Disposição para mudar.</b> 42 dos 46 entrevistados (91,3%) afirmaram que aderiram imediatamente a uma solução com biometria prévia, custódia por PIN e taxa de 0% sobre peças.",
    ]))
    out.append(callout("A teoria por trás do problema", "O economista George Akerlof (Nobel de 2001) mostrou, em 1970, que quando um comprador não consegue distinguir antecipadamente um produto bom de um ruim "
                       "— o “mercado dos limões” —, os preços caem para a média e os melhores fornecedores abandonam o mercado. No mercado de reparos é o mesmo: sem como comprovar quem é "
                       "competente e honesto, o morador desconfia e o bom profissional é tratado como qualquer outro. Verificar identidade e formar reputação é o antídoto.", "exemplo"))
    out.append(sec("intro", "Objetivo geral"))
    out.append(callout("Objetivo geral", "Desenvolver e validar uma plataforma digital multimodo, segura, financeiramente justa e atuarialmente autossustentável para a intermediação de "
                       "serviços residenciais e emergenciais, erradicando a venda de <i>leads</i>, a evasão por bitributação de peças e o risco moral pós-serviço.", "resumo"))
    out.append(sec("intro", "Objetivos específicos"))
    out.append(P("Os cinco objetivos específicos traduzem o objetivo geral em metas verificáveis. Cada um tem uma entrega real no produto e um indicador de acompanhamento."))
    rows = [
        ["OE-01", "KYC bilateral a custo zero", "Validar CPF (módulo 11), prova de vida em 3 desafios e leitura do documento (OCR, padrão ISO ID-1) no próprio aparelho, para clientes e profissionais.", "Custo por validação R$ 0,00 (contra R$ 2,50–6,80 em bureaus)."],
        ["OE-02", "Smart Split antibypass", "Separar mão de obra (taxa de 12%–15%) de peças fiscais (0%), tornando mais vantajoso permanecer no app do que sair.", "Profissional recebe 91% do total em uma OS de R$ 500."],
        ["OE-03", "Garantia em 3 camadas", "Custodiar pagamentos com PIN de 4 dígitos, maturação D+2/D+5/D+7 e Fundo de 1,5% com clawback e SLA de 6 h/24 h.", "Resolução na camada 1 ≥ 75%; índice de cobertura do fundo ≥ 1,5×."],
        ["OE-04", "Privacidade zero-trust", "Ocultar o endereço exato (raio de 500–800 m) até 00h00 do dia do serviço e eliminar EXIF/GPS das fotos.", "100% das fotos sem metadados; endereço liberado só no dia."],
        ["OE-05", "Passaporte e governança", "Emitir laudos PDF com selo SHA-256 (ABNT NBR 5674) e isolar a gestão fiscal CPC 47 em um aplicativo CEO dedicado.", "Passaporte emitido por serviço; DRE CPC 47 no cockpit."],
    ]
    out += table_with_caption("Objetivos específicos, entrega e indicador", tbl([["Código", "Objetivo", "O que significa", "Indicador"]] + rows, [0.09, 0.19, 0.46, 0.26], bold_first_col=True))
    out.append(sec("intro", "Escopo e método deste documento"))
    out.append(P("Este documento reúne, em ordem lógica e sem repetições, todo o material do projeto. Ele foi elaborado a partir do repositório (documentação, código, testes e histórico Git), "
                 "da apresentação acadêmica v2.36.0 e de consultas a fontes públicas. Quando uma informação <b>não existe</b> no material do projeto — por exemplo, o roteiro "
                 "completo da pesquisa ou preços B2B —, ela é marcada como <b>pendência</b> (Apêndice E), e nunca preenchida com números inventados."))
    return out


def cap_historia():
    out = chapter("historia", [
        "O repositório começou em 19/09/2026; em 68 dias foram feitos 390 commits e 23 decisões arquiteturais registradas.",
        "O produto saiu de uma documentação inicial e um protótipo em React Native para um ecossistema Flutter + Supabase com dois aplicativos.",
        "Cada marco respondeu a uma dor identificada: identidade, custódia, antifraude, privacidade e governança.",
    ])
    out.append(sec("historia", "Como o projeto surgiu"))
    out.append(P("O nome <b>Desperrengue</b> é uma gíria brasileira para aquela confusão, aquele problema inesperado do dia a dia. "
                 "O primeiro cartaz do protótipo resume a ideia: <i>“Resolva seu primeiro desperrengue!”</i> — o vazamento, o curto-circuito, a porta trancada que o morador não sabe resolver sozinho."))
    out.append(P("A ideia surgiu da observação de três situações que se repetem: moradores que têm medo de abrir a porta para desconhecidos; profissionais que pagam por contatos que não viram serviço "
                 "e veem sua margem confiscada por taxas sobre peças; e serviços que dão defeito horas depois, sem ninguém responsável. O projeto foi desenvolvido no contexto de uma disciplina de "
                 "empreendedorismo e startups, e possui uma apresentação de defesa acadêmica preparada (24 slides), mas evoluiu para um produto de engenharia completo."))
    out.append(callout("Equipe", "Quatro fundadores — <b>Alex, Gabriel Araújo, Wagner Oliveira e Washington Freitas</b> — trabalham em regime de <i>sweat equity</i> (participação em troca de trabalho), sem pró-labore inicial, "
                       "apoiados por ferramentas de inteligência artificial no desenvolvimento. Wagner Oliveira é o futuro sócio único e administrador da SLU (Cap. %d) e titular do cofre do aplicativo CEO." % CH_NUM["societario"], "resumo"))
    out.append(sec("historia", "Linha do tempo"))
    rows = [
        ["Ago/2026", "Concepção e planejamento", "Início da Fase 1 do roadmap: esquema unificado e regras de segurança."],
        ["19/09", "Primeiro commit", "Documentação inicial (etapa 1), protótipo em React Native, integração com Supabase e esquema SQL, telas de login e cadastro. ADR-0001 (Supabase como backend)."],
        ["23/09", "Protótipos de alta fidelidade", "Telas de verificação do profissional, demanda e chat seguro; depois, todos os módulos."],
        ["27/09", "Migração para Flutter", "Mudança arquitetural para um único cliente multiplataforma (Android, iOS e web/PWA) — ADR-0002."],
        ["09–19/10", "Regras no banco, multimodo e custódia", "Regras de negócio em RPCs e RLS, perfil unificado, modelo multimodo por flags, pagamento em custódia com PIN e privacidade por minimização (ADRs 3 a 10)."],
        ["23–29/10", "Reputação, LGPD e beta", "Avaliações cegas e selos, conquistas, exclusão de conta escopada (LGPD) com dossiê em PDF, design tokens, carteira com livro-razão, APK beta e PWA (ADRs 11 a 18)."],
        ["05–09/11", "Passaporte, garantia e KYC", "Agendamento com geofence, Passaporte ABNT NBR 5674, garantia de 3 camadas, motor antifraude (14 travas) e KYC biométrico com OCR (ADRs 19 e 20)."],
        ["12/11", "Zero-trust e geo-privacidade", "KYC híbrido Argon + Carbon (VIO/ICP-Brasil), trava temporal de privacidade geográfica (HMAC-SHA256) e CI com Flutter 3.47 (ADRs 21 e 22)."],
        ["14–17/11", "Cockpit CEO, tesouraria e SLU", "App CEO isolado (Dual-APK), cofre monocrático, tesouraria bivalente e pacote jurídico/contábil da SLU de Poços de Caldas (v2.19.0)."],
        ["19–20/11", "Design System v2.28", "Migração de todas as telas para um sistema de design único, com ondas 1 a 5 e travas de regressão."],
        ["28/11", "v2.36.0 e este documento", "Estado atual: produto em homologação e documentação mestre consolidada."],
    ]
    out += table_with_caption("Marcos da trajetória do projeto (datas do histórico Git, ADRs e changelog)", tbl([["Quando", "Marco", "O que mudou"]] + rows, [0.13, 0.25, 0.62], bold_first_col=True))
    out.append(sec("historia", "As decisões que moldaram o produto"))
    out.append(P("Das 23 decisões arquiteturais registradas (ADRs, resumidas no %s), seis explicam grande parte do que o produto é hoje:" % R("arquitetura")))
    out.append(tbl([
        ["Decisão", "Por que foi tomada", "Efeito no produto"],
        ["Supabase como backend único (ADR-0001)", "Reduzir custo e tempo: banco, autenticação, tempo real e armazenamento em uma plataforma.", "Custo fixo inicial de ~R$ 140/mês."],
        ["Flutter como único cliente (ADR-0002)", "Um código para Android, iOS e web, com desempenho alto (120 FPS).", "Equipe pequena entrega nas três plataformas."],
        ["Regras de negócio no banco (ADR-0003)", "Dinheiro e garantia exigem atomicidade: tudo ou nada.", "Operações financeiras em uma única transação (RPC)."],
        ["Modelo multimodo por flags (ADR-0005)", "Uma pessoa pode ser cliente e profissional.", "Uma conta, dois papéis; KYC reaproveitado (+30 pts de reputação)."],
        ["Pagamento em custódia com PIN (ADR-0006)", "Proteger os dois lados e criar o momento da aprovação.", "Liberação por PIN de 4 dígitos ou após 24 h."],
        ["Privacidade por minimização (ADR-0007, 0022)", "Menos dados, menos risco (LGPD).", "Endereço oculto até o dia; biometria só no aparelho."],
    ], [0.30, 0.38, 0.32], bold_first_col=True))
    out.append(sec("historia", "O estado atual em números"))
    nums = [
        ["Commits no repositório", "390 (19/09 a 26/11/2026)"], ["Arquivos Dart (app)", "243"], ["Migrações SQL", "42"], ["Edge Functions (Deno)", "11"],
        ["Decisões arquiteturais (ADRs)", "23"], ["Categorias de serviço", "33"], ["Regras de negócio normativas", "32"], ["Requisitos funcionais / não funcionais", "42 / 25"],
        ["Testes Flutter / Python", "762+ / 64"], ["Asserções SQL", "622+"], ["Medalhas de gamificação", "112"], ["Aplicativos", "2 (público e CEO)"],
    ]
    half = len(nums) // 2
    rows = [[a, b, c, d] for (a, b), (c, d) in zip(nums[:half], nums[half:])]
    out += table_with_caption("O repositório e o produto em números (v2.36.0)", tbl([["Indicador", "Valor", "Indicador", "Valor"]] + rows, [0.30, 0.20, 0.30, 0.20]))
    out.append(callout("Uma história real do produto: a IA que entende o morador", [
        Paragraph("Dona Marina vê água pingando sob a pia e chama o “cano torto” de sifão. Ela tira uma foto, grava um áudio cheio de pausas e erros de ditado (“disjutor”) e esquece de dizer a voltagem do chuveiro. "
                  "A IA multimodal do Desperrengue funde foto, voz e categoria em um relato limpo, separa o que está <b>visível</b> na foto do que é <b>hipótese</b>, pergunta “É 127 V ou 220 V?” em vez de chutar "
                  "e entrega ao profissional um texto direto, com materiais prováveis. Já o guia de segurança imediata (“desligue o disjuntor geral antes de tocar no quadro”) é <b>fixo e nunca gerado por IA</b>, "
                  "para que nenhuma variação estatística enfraqueça uma instrução que protege vidas.", S["body"]),
    ], "exemplo"))
    return out


def cap_identidade():
    out = chapter("identidade", [
        "Missão: proteger o patrimônio das famílias e dignificar o trabalhador autônomo.",
        "Visão: ser a infraestrutura padrão de manutenção residencial na América Latina.",
        "Os quatro valores não são slogans: cada um virou regra de banco de dados ou de interface.",
    ])
    out.append(sec("identidade", "Missão"))
    out.append(callout("Missão", "“Proteger o patrimônio das famílias e dignificar o trabalhador autônomo.” — Democratizar e blindar a contratação de serviços residenciais no Brasil por meio de custódia financeira, "
                       "biometria ativa e certificação técnica ABNT NBR 5674, com relações econômicas justas, sem venda de <i>leads</i> nem taxa sobre insumos.", "resumo"))
    out.append(sec("identidade", "Visão"))
    out.append(callout("Visão de futuro", "“Infraestrutura padrão de manutenção residencial na América Latina.” — Consolidar-se como o padrão tecnológico e financeiro do setor, reconhecido pela erradicação do modelo predatório de moedas, "
                       "pela solvência da Garantia em 3 Camadas e pela validade do Passaporte do Imóvel perante imobiliárias e seguradoras.", "resumo"))
    out.append(sec("identidade", "Valores"))
    rows = [
        ["1. Justiça econômica", "O trabalhador jamais paga para tentar trabalhar. A plataforma só ganha quando o serviço é executado e nunca confisca o reembolso de peças.", "Orçamento grátis; taxa de 0% sobre peças com NF-e; pagamento garantido em custódia."],
        ["2. Segurança em primeiro lugar", "Nenhum agente opera sem validação civil bilateral e comprovação óptica imutável.", "KYC 3D (prova de vida, scanner ID-1, face match), geo-lock HMAC, protocolo anticoação."],
        ["3. Solvência e transparência", "Toda movimentação de custódia é auditável, em livro-razão que só recebe novos registros.", "Valores em centavos inteiros (BIGINT); fundo de 1,5%; invariantes contábeis testadas."],
        ["4. Memória e fluidez", "O histórico técnico do imóvel é um patrimônio; a experiência deve ser rápida e acessível.", "Passaporte ABNT NBR 5674; interface a 120 FPS; abertura de pedido por voz."],
    ]
    out += table_with_caption("Valores institucionais e como viraram sistema", tbl([["Valor", "O que significa", "Onde aparece no produto"]] + rows, [0.20, 0.42, 0.38], bold_first_col=True))
    out.append(sec("identidade", "Alinhamento com os Objetivos de Desenvolvimento Sustentável (ONU)"))
    rows = [
        ["ODS 8", "Trabalho decente e crescimento econômico", "Valorização do autônomo: zero moedas, 0% sobre peças e pagamento garantido."],
        ["ODS 9", "Indústria, inovação e infraestrutura", "Verificação biométrica no próprio aparelho e motor antifraude de baixo custo."],
        ["ODS 11", "Cidades e comunidades sustentáveis", "Preservação do patrimônio edificado por meio do Passaporte de manutenção."],
        ["ODS 16", "Paz, justiça e instituições eficazes", "Identidade legal verificada e prevenção à fraude; proteção anticoação no lar."],
    ]
    out += table_with_caption("Contribuição para os ODS da Agenda 2030", tbl([["ODS", "Tema", "Contribuição do Desperrengue"]] + rows, [0.12, 0.31, 0.57], bold_first_col=True))
    return out


def cap_empresa():
    out = chapter("empresa", [
        "A empresa a ser constituída é uma SLU em Poços de Caldas (MG), enquadrada como portal e intermediadora — não executa serviços.",
        "Os produtos são o aplicativo marketplace, a custódia com garantia, o Passaporte do Imóvel e o app de gestão (CEO).",
        "O mercado atendido tem três polos: moradores, profissionais (33 categorias) e instituições (imobiliárias, condomínios e seguradoras).",
    ])
    out.append(sec("empresa", "Ficha da empresa"))
    rows = [
        ["Nome / marca", "Desperrengue"],
        ["Razão social sugerida", "DESPERRENGUE TECNOLOGIA E PORTAL DE CONTEÚDO LTDA."],
        ["Natureza jurídica", "Sociedade Limitada Unipessoal — SLU (código 206-2), porte ME, optante pelo Simples Nacional (Anexo III)."],
        ["Capital social", "R$ 2.000,00 (2.000 quotas de R$ 1,00), integralizado pelo sócio único."],
        ["Atividade (CNAE)", "6319-4/00 Portais, provedores de conteúdo e outros serviços de informação na internet (principal) e 8211-3/00 Serviços combinados de escritório e apoio administrativo (secundário)."],
        ["Sede e foro", "Poços de Caldas — MG (Junta Comercial: JUCEMG)."],
        ["Estágio", "Pré-CNPJ: operação em homologação (SANDBOX_PRE_CNPJ) com custo fixo R$ 0,00; abertura condicionada ao “Sinal Verde” (Cap. %d)." % CH_NUM["societario"]],
        ["Papel perante o cliente e o profissional", "Agente digital e mandatário de cobrança (CPC 47 / NBC TG 47). O profissional é o único responsável (Principal) pelo serviço técnico."],
    ]
    out += table_with_caption("Ficha cadastral planejada da empresa", tbl([["Item", "Informação"]] + rows, [0.26, 0.74], bold_first_col=True))
    out.append(sec("empresa", "Produtos e serviços"))
    rows = [
        ["Aplicativo Desperrengue (marketplace)", "Cliente descreve o problema (voz, fotos, 33 categorias), recebe orçamentos gratuitos, escolhe o profissional e paga em custódia. Profissional recebe chamados qualificados, orça, executa e recebe.", "Moradores e profissionais"],
        ["Custódia e Garantia em 3 camadas", "Pagamento retido até a aprovação por PIN (ou 24 h); garantia de 90 dias com retrabalho e Fundo de 1,5%.", "Ambos os lados"],
        ["Passaporte Oficial de Manutenção do Imóvel", "Laudo PDF com selo SHA-256 (ABNT NBR 5674) que acumula o histórico técnico de cada imóvel, com Score de Vistoria de 0 a 100.", "Moradores; futuramente imobiliárias e seguradoras (B2B)"],
        ["Desperrengue CEO (uso interno)", "Aplicativo separado com sala de guerra em tempo real, tesouraria bivalente, DRE CPC 47 e pacote mensal para o contador.", "Gestão da empresa"],
        ["API B2B do Passaporte (2027)", "Interface para imobiliárias e seguradoras verificarem o selo e o score de um imóvel.", "Instituições (planejado)"],
    ]
    out += table_with_caption("Portfólio de produtos e serviços", tbl([["Produto / serviço", "O que entrega", "Para quem"]] + rows, [0.27, 0.51, 0.22], bold_first_col=True))
    out.append(h3("As 33 categorias de serviço"))
    cats = ["Elétrica", "Encanador", "Limpeza", "Montagem", "Pintura", "Chaveiro", "Pedreiro", "Gesso", "Marcenaria", "Ar-condicionado", "Pequenos Reparos",
            "Jardinagem", "Dedetização", "Vidraceiro", "Serralheria", "Telhados e Calhas", "Impermeabilização", "Desentupidora", "Piscina", "Eletrodomésticos",
            "TV e Antenas", "Câmeras e Alarmes", "Portões e Interfones", "Energia Solar", "Gás e Aquecedores", "Pisos e Revestimentos", "Cortinas e Persianas",
            "Estofados e Tapetes", "Mudanças e Fretes", "Informática e Redes", "Cuidador de Idosos", "Babá", "Pet Care"]
    rows = []
    for i in range(0, 33, 3):
        rows.append(cats[i:i + 3] + [""] * (3 - len(cats[i:i + 3])))
    out += table_with_caption("Catálogo oficial de categorias (paridade 33/33 entre app e servidor)", tbl(rows, [1 / 3] * 3, header=False, zebra=True))
    out.append(sec("empresa", "Fundadores e equipe"))
    out.append(P("A equipe fundadora é formada por quatro pessoas. Em fase de validação, o modelo é <b>enxuto</b>: sem pró-labore, com apoio de IA e custo fixo mínimo. "
                 "Em um cenário de escala, a proposta é formar uma squad multidisciplinar (mobile, backend, sucesso do cliente e mediação, fraude e segurança, e crescimento B2C/B2B)."))
    out.append(tbl([
        ["Fundador", "Papel documentado", "Observação"],
        ["Wagner Oliveira", "Sócio único e administrador previsto na minuta da SLU; titular do cofre do app CEO; no roteiro de defesa, responde por arquitetura, qualidade, roadmap e demonstração ao vivo.", "Centraliza governança e assinatura societária."],
        ["Alex", "No roteiro de defesa: abertura, pesquisa de campo (N = 46), objetivos, público-alvo e missão/visão/valores.", "Sobrenome e papel formal a registrar (Apêndice E)."],
        ["Gabriel Araújo", "No roteiro de defesa: proposta de valor, Lean Canvas, economia unitária, fluxo de caixa, precificação e tributação.", "Papel formal a registrar."],
        ["Washington Freitas", "No roteiro de defesa: especificação, personas, histórias de usuário, requisitos e casos de uso.", "Papel formal a registrar."],
    ], [0.20, 0.54, 0.26], bold_first_col=True))
    out.append(callout("Atenção — risco de pessoa-chave", "A minuta societária prevê <b>sócio único</b>, enquanto a equipe tem quatro fundadores. Se os demais fundadores terão participação, será necessário "
                       "reavaliar o tipo societário (LTDA com quatro sócios) e os acordos de sócios. Isso é tratado nos riscos do %s." % R("riscos"), "atencao"))
    out.append(sec("empresa", "O mercado que a empresa atende"))
    out.append(figure(TwoSided(), "O Desperrengue como plataforma de dois lados: fluxos de pedido, dinheiro, garantia e laudo entre cliente, profissional e instituições"))
    out.append(P("Esse é um <b>mercado de dois lados</b>: o valor para o morador cresce com o número de bons profissionais disponíveis e vice-versa. O segmento inicial é o de moradores urbanos de "
                 "Poços de Caldas e região; o detalhamento do público e o dimensionamento do mercado estão no %s e no %s." % (R("publico"), R("mercado"))))
    return out


def cap_startup():
    out = chapter("startup", [
        "Uma startup é um grupo que busca um modelo de negócio repetível e escalável sob condições de extrema incerteza.",
        "O Desperrengue atende os traços essenciais: necessidade real validada, tecnologia como núcleo da solução e potencial de crescimento em software.",
        "O ciclo construir–medir–aprender já foi percorrido: descoberta (N = 46), MVP, homologação em campo e plano de piloto.",
    ])
    out.append(sec("startup", "Os traços essenciais de uma startup"))
    out.append(P("Autores como Steve Blank e Eric Ries definem startup como uma organização temporária em busca de um modelo de negócio <b>repetível e escalável</b>, cuja maior dificuldade é a incerteza. "
                 "Os três traços que costumam ser avaliados são: <b>crescimento</b>, <b>necessidade que atende</b> e <b>papel da tecnologia</b> na solução do problema."))
    rows = [
        ["Crescimento", "Software multiplataforma com custo marginal baixo (KYC a R$ 0,00 por usuário; ~R$ 0,034 de servidor por ordem). Rampa de 15 para 250 serviços/mês no ano 1 e meta de 25 polos urbanos em 36 meses (SOM de R$ 45,6 mi/ano).",
         "Plano financeiro (Cap. %d); mercado (Cap. %d)" % (CH_NUM["projecao"], CH_NUM["mercado"])],
        ["Necessidade que atende", "Segurança na contratação, justiça econômica ao autônomo e memória técnica do imóvel — dores confirmadas por 46 entrevistas.",
         "Problema (Cap. %d); resultados (Cap. %d)" % (CH_NUM["problema"], CH_NUM["pesquisa_result"])],
        ["Como a tecnologia resolve", "Visão computacional no aparelho (prova de vida, OCR, hash perceptual), banco com regras transacionais (custódia, split, garantia), busca geoespacial O(log N + K), IA multimodal na triagem e PDF vetorial com selo criptográfico.",
         "Solução (Cap. %d); arquitetura (Cap. %d)" % (CH_NUM["solucao"], CH_NUM["arquitetura"])],
        ["Escalabilidade e repetibilidade", "Modelo replicável por polo urbano (cidades com mais de 150 mil habitantes); o mesmo software, os mesmos contratos e o mesmo motor antifraude servem a todos os polos.",
         "Go-to-market (Cap. %d); roadmap (Cap. %d)" % (CH_NUM["gtm"], CH_NUM["roadmap"])],
        ["Inovação e defensabilidade", "Combinação rara: KYC local a custo zero + Smart Split + garantia autossustentável + Passaporte que cria <i>lock-in</i> patrimonial (histórico que só existe dentro do app).",
         "Diferenciais (Cap. %d)" % CH_NUM["solucao"]],
        ["Incerteza e aprendizado", "Hipóteses declaradas, testadas em campo (HOM-01 a HOM-07) e com plano de experimentos (smoke test, concierge) antes de gastar capital.",
         "Validação (Cap. %d)" % CH_NUM["validacao"]],
    ]
    out += table_with_caption("Características de startup e as evidências do projeto", tbl([["Traço", "Como o Desperrengue o demonstra", "Onde ver"]] + rows, [0.18, 0.60, 0.22], bold_first_col=True))
    out.append(sec("startup", "O ciclo construir–medir–aprender"))
    out.append(figure(Flow([
        ("Descobrir", "Pesquisa de campo bilateral (N = 46) para confirmar o problema antes de construir."),
        ("Construir o MVP", "Aplicativo Flutter + Supabase com as funções essenciais, em iterações curtas."),
        ("Medir", "Homologação em aparelhos reais (HOM-01 a 07) e 826+ testes automatizados."),
        ("Aprender", "Correções de campo (OTP, CPF, telefone obrigatório) e novas regras (geo-lock, KYC híbrido)."),
        ("Pilotar", "Poços de Caldas: 15–25 profissionais âncora, virada D-30 a D+0."),
        ("Escalar", "Replicar por polos urbanos; API B2B do Passaporte em 2027."),
    ], per_row=3, box_h=78), "Ciclo de aprendizado do Desperrengue, do problema à escala"))
    out.append(sec("startup", "Em que estágio está"))
    out.append(P("O Desperrengue está entre o <b>MVP validado tecnicamente</b> e o <b>piloto comercial</b>. A engenharia (fases 1 a 4 do roadmap) está 100% entregue; a operação comercial depende de "
                 "quatro sinais verdes, do registro da empresa e da integração dos meios de pagamento reais (hoje em sandbox). Esse estágio é típico de uma startup em fase de "
                 "<i>problem–solution fit</i> avançado, caminhando para o <i>product–market fit</i>."))
    return out
