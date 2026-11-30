# -*- coding: utf-8 -*-
"""Partes III e IV — Solução, Proposta de Valor e Modelo de Negócio."""
from doc import *
from theme import _ps
from diagrams import *


def land(flows):
    return [NextPageTemplate("land"), PageBreak()] + flows + [NextPageTemplate("main"), PageBreak()]


def vp_canvas(title_left, title_right, left, right, width=CONTENT_W):
    """left/right: listas (ganhos, produtos/tarefas, dores) -> cada item lista de bullets"""
    def cell(t, items):
        return [Paragraph("<b>%s</b>" % t, _ps("vt", fontName="Body-Bold", fontSize=9.3, leading=12, textColor=MID, spaceAfter=3)),
                bullets(items, style="tc", left=10)]
    rows = [
        [Paragraph("<b>%s</b>" % title_left, _ps("vh", fontName="Body-Bold", fontSize=10.5, leading=13, textColor=BLACK, alignment=TA_CENTER, spaceAfter=0)),
         Paragraph("<b>%s</b>" % title_right, _ps("vh2", fontName="Body-Bold", fontSize=10.5, leading=13, textColor=BLACK, alignment=TA_CENTER, spaceAfter=0))],
        [cell(*left[0]), cell(*right[0])],
        [cell(*left[1]), cell(*right[1])],
        [cell(*left[2]), cell(*right[2])],
    ]
    t = Table(rows, colWidths=[width / 2 - 6, width / 2 - 6], hAlign="LEFT")
    t.setStyle(TableStyle([("BACKGROUND", (0, 0), (-1, 0), WHITE), ("LINEBELOW", (0, 0), (-1, 0), 1.3, BLACK), ("BOX", (0, 0), (-1, -1), 1.1, DARK), ("INNERGRID", (0, 1), (-1, -1), 0.6, RULE),
                           ("LINEAFTER", (0, 0), (0, -1), 1.4, BLACK), ("VALIGN", (0, 0), (-1, -1), "TOP"),
                           ("BACKGROUND", (0, 1), (0, 1), PALE), ("BACKGROUND", (0, 3), (0, 3), PALE),
                           ("BACKGROUND", (1, 2), (1, 2), ZEBRA),
                           ("LEFTPADDING", (0, 0), (-1, -1), 8), ("RIGHTPADDING", (0, 0), (-1, -1), 6),
                           ("TOPPADDING", (0, 0), (-1, -1), 6), ("BOTTOMPADDING", (0, 0), (-1, -1), 6)]))
    return t


def cap_vp():
    out = chapter("vp", [
        "O Canvas de Proposta de Valor liga o que o cliente faz, sente e deseja (perfil) ao que o Desperrengue oferece (mapa de valor).",
        "Há dois canvases, porque a plataforma tem dois clientes: o morador (Mariana) e o profissional (Carlos Eduardo).",
        "Cada dor tem um aliviador concreto e cada ganho, um criador de ganho — com função e regra de negócio correspondentes.",
    ])
    out.append(sec("vp", "Como ler o canvas"))
    out.append(P("O <b>Canvas de Proposta de Valor</b> (Alexander Osterwalder) tem dois lados. No <b>perfil do cliente</b> descrevemos as <b>tarefas</b> que ele quer realizar, as <b>dores</b> que o atrapalham e os <b>ganhos</b> que deseja. "
                 "No <b>mapa de valor</b> descrevemos os <b>produtos e serviços</b> oferecidos, os <b>aliviadores de dores</b> e os <b>criadores de ganho</b>. Quando cada dor encontra um aliviador e cada ganho um criador, temos o <i>fit</i> (encaixe)."))
    out.append(CondPageBreak(360))
    out.append(sec("vp", "Canvas 1 — Cliente: o morador (Mariana)"))
    out.append(vp_canvas("MAPA DE VALOR (o que oferecemos)", "PERFIL DO CLIENTE — MORADOR",
        [("PRODUTOS E SERVIÇOS", ["Aplicativo com pedido por voz e foto e 33 categorias.", "Mapa com profissionais ordenados (1º, 2º, 3º).", "Orçamentos gratuitos e comparáveis.", "Pagamento em custódia com PIN de 4 dígitos.", "Garantia de 90 dias em 3 camadas e mediação.", "Passaporte do imóvel em PDF (ABNT NBR 5674)."]),
         ("CRIADORES DE GANHO", ["Selo de identidade verificada e reputação (RTS) visíveis.", "Atendimento SOS em menos de 60 segundos.", "Pagamento liberado só quando o morador informa o PIN.", "Score de Vistoria e histórico do imóvel.", "Avaliações cegas e conquistas que guiam a escolha."]),
         ("ALIVIADORES DE DORES", ["KYC bilateral: biometria + documento do profissional.", "Valor 100% retido até a aprovação.", "Endereço oculto até 00h00 do dia do serviço.", "Retrabalho gratuito e 2º especialista sorteado se falhar.", "IA que traduz o relato leigo e guia de contenção imediata.", "Protocolo silencioso anticoação."])],
        [("GANHOS", ["Profissional verificado, pontual e competente.", "Preço transparente e comparável.", "Tranquilidade: garantia e responsável.", "Histórico documentado para vistoria e seguro.", "Economia de tempo."]),
         ("TAREFAS (o que quer realizar)", ["Resolver rápido um reparo urgente ou preventivo.", "Encontrar alguém competente e confiável.", "Pagar com segurança.", "Comprovar a manutenção à imobiliária ou ao seguro.", "Proteger o patrimônio e a família."]),
         ("DORES", ["Medo de abrir a porta a desconhecidos (60,7%).", "Insegurança em pagar adiantado por Pix.", "Defeito que volta sem responsável.", "Falta de laudo técnico para vistoria.", "Não sabe nomear peças; perde tempo em grupos de WhatsApp."])]))
    out.append(CondPageBreak(360))
    out.append(sec("vp", "Canvas 2 — Cliente: o profissional (Carlos Eduardo)"))
    out.append(vp_canvas("MAPA DE VALOR (o que oferecemos)", "PERFIL DO CLIENTE — PROFISSIONAL",
        [("PRODUTOS E SERVIÇOS", ["Radar de chamados qualificados na cascata de 5 degraus.", "Orçamento gratuito que separa mão de obra e peças.", "Agenda protegida, chat e check-in por GPS.", "Carteira bipartida e saque por PIX.", "Portfólio, cofre de certificados e 112 medalhas."]),
         ("CRIADORES DE GANHO", ["0% de taxa sobre peças com NF-e.", "PIX D+0/D+2 por mérito (RTS ≥ 85).", "Prioridade na cascata e na camada 3 conforme o nível.", "+30 pontos de reputação ao aproveitar o KYC do modo cliente.", "Vitrine pública de cases e reputação."]),
         ("ALIVIADORES DE DORES", ["Orçamento 100% grátis, sem moedas.", "Serviço só começa com 100% do valor custodiado.", "Split transparente: 85% da mão de obra + 100% das peças.", "Fotos e GPS como prova a favor do profissional.", "Direito de sanar o defeito antes do resgate.", "Antifraude protege os honestos de conluio."])],
        [("GANHOS", ["Fechar mais serviços.", "Preservar a margem.", "Receber rápido e com certeza.", "Ser reconhecido pela qualidade.", "Agenda organizada e menos retrabalho."]),
         ("TAREFAS (o que quer realizar)", ["Encontrar clientes qualificados.", "Orçar, negociar e agendar.", "Deslocar-se e executar com qualidade.", "Comprar peças e emitir comprovantes.", "Receber e manter-se regular (MEI)."]),
         ("DORES", ["Comprar moedas sem retorno (100% rejeitam).", "Taxa de 20%–30% sobre peças.", "Deslocar-se sem garantia de pagamento.", "Demora para receber; calote.", "Concorrência sem qualificação."])]))
    out.append(sec("vp", "O encaixe (fit): dor → alívio → função → regra"))
    rows = [
        ["Medo de estranhos", "KYC bilateral e endereço protegido", "Onboarding em 4 etapas; geo-lock HMAC 500–800 m", "RN-KYC-01..06; RN-GEO-01..04"],
        ["Insegurança no pagamento", "Custódia 100% e PIN presencial", "Smart Escrow; liberação por PIN ou 24 h", "RN-CAM-01"],
        ["Defeito que volta", "Garantia de 90 dias em 3 camadas", "Aba “Em Mediação”; resgate cego; fundo de 1,5%", "RN-CAM-02..03"],
        ["Falta de laudo", "Passaporte ABNT NBR 5674", "PDF vetorial com selo SHA-256 (DSP-PASS)", "RF-29"],
        ["Moedas e taxa sobre peças", "Orçamento grátis e 0% em peças", "Smart Split com NF-e de 44 dígitos", "RN-AF-11; RF-17..20"],
        ["Calote e demora", "Escrow antes de iniciar; maturação por mérito", "Carteira bipartida; PIX D+0 para RTS ≥ 85", "RN-CAM-01; RN-MZ-02"],
        ["Falta de reconhecimento", "Reputação e conquistas", "RTS, 112 medalhas, avaliações cegas, vitrine", "ADR-0011, 0012, 0016"],
    ]
    out += table_with_caption("Quadro de encaixe problema–solução", tbl([["Dor", "Aliviador", "Função no produto", "Regra / requisito"]] + rows, [0.20, 0.26, 0.34, 0.20], bold_first_col=True))
    return out


def cap_solucao():
    out = chapter("solucao", [
        "A solução tem três pilares integrados: Smart Split assimétrico, garantia em 3 camadas e KYC 3D com Passaporte do Imóvel.",
        "O fluxo completo tem 10 passos, do cadastro verificado ao laudo do imóvel.",
        "O diferencial não é um recurso isolado, e sim a combinação — custódia + identidade + garantia + histórico — que a concorrência não oferece junta.",
    ])
    out.append(sec("solucao", "Os três pilares"))
    out.append(tbl([
        ["Pilar", "Em uma frase", "Como funciona", "Resolve a patologia"],
        ["1. Smart Split assimétrico", "Taxa só sobre o trabalho, nunca sobre as peças.", "Cada ordem é dividida em mão de obra (15%: 13,5% receita + 1,5% fundo) e peças com NF-e (0%). Orçamento grátis.", "Evasão por bitributação"],
        ["2. Garantia em 3 camadas", "Dinheiro retido e defeito com responsável.", "Custódia com PIN ou 24 h; retorno do 1º profissional em 6 h/24 h; resgate por 2º especialista pago pelo fundo; clawback.", "Risco moral pós-serviço"],
        ["3. KYC 3D e Passaporte", "Quem entra em casa é verificado e o histórico fica registrado.", "Prova de vida em 3 desafios, scanner de documento ISO ID-1, face match e OCR no aparelho; laudo PDF com selo SHA-256.", "Seleção adversa e apagão técnico"],
    ], [0.20, 0.24, 0.38, 0.18], bold_first_col=True))
    out.append(sec("solucao", "Como funciona em 10 passos"))
    out.append(figure(Flow([
        ("Cadastro e KYC", "Dados, CPF (módulo 11), prova de vida e documento ID-1 com OCR."),
        ("Pedido", "Voz ou texto, fotos, uma das 33 categorias; IA estrutura o relato."),
        ("Radar e match", "Busca geoespacial em O(log N + K); profissionais em 1º, 2º e 3º."),
        ("Orçamento grátis", "Profissional separa mão de obra e peças (NF-e de 44 dígitos)."),
        ("Pagamento em custódia", "Cliente paga por Pix; 100% fica retido até a aprovação."),
        ("Execução com prova", "Check-in por GPS (≤ 150 m); fotos antes e depois na câmera traseira."),
        ("Aprovação por PIN", "Cliente informa o PIN de 4 dígitos (ou liberação automática em 24 h)."),
        ("Liquidação", "Split 85% / 13,5% / 1,5% e peças a 100%; maturação D+2, D+5 ou D+7."),
        ("Garantia de 90 dias", "Defeito? Mediação em 3 camadas com retrabalho gratuito."),
        ("Passaporte do imóvel", "Registro do serviço no prontuário e laudo PDF com selo SHA-256."),
    ], per_row=3, box_h=76, row_gap=30, size=8.6), "Fluxo ponta a ponta da solução em 10 passos"))
    out.append(sec("solucao", "Diferenciais e por que são difíceis de copiar"))
    rows = [
        ["KYC no aparelho a R$ 0,00", "Prova de vida, scanner de documento, face match e OCR rodam no celular (ML Kit + isolates).", "Economiza R$ 2,50–6,80 por cadastro e viabiliza verificar 100% dos usuários.", "Exige engenharia de visão computacional e testes adversariais."],
        ["Smart Split sem taxa em peças", "Taxa de 15% só sobre mão de obra; peças com NF-e a 0%.", "Profissional recebe 91% do total em uma OS de R$ 500 (legado: 80%).", "Depende de integração fiscal (SEFAZ) e de arranjo contábil (CPC 47)."],
        ["Fundo de Garantia autossustentável", "1,5% da mão de obra financia retrabalho; equilíbrio em 67 serviços.", "Garantia real sem capital externo.", "Requer ledger atuarial e antifraude para evitar conluio."],
        ["Antifraude em 14 travas", "dHash O(1), grafo zero-vínculo, clawback, circuit breaker, geolocalização.", "Valor esperado de qualquer fraude é negativo.", "Combinação de banco, app e regras difícil de replicar."],
        ["Passaporte do Imóvel", "Histórico imutável com selo criptográfico e Score de Vistoria.", "<i>Lock-in</i> patrimonial: cada serviço aumenta o custo de sair.", "Efeito de rede com imobiliárias e seguradoras."],
        ["Privacidade temporal do endereço", "Raio de 500–800 m até 00h00 do dia agendado (HMAC-SHA256).", "Reduz risco físico e vazamento de dados.", "Regra no servidor, não contornável pelo cliente."],
    ]
    out += table_with_caption("Diferenciais competitivos", tbl([["Diferencial", "Como funciona", "Benefício", "Por que é difícil copiar"]] + rows, [0.18, 0.31, 0.27, 0.24], bold_first_col=True))
    out.append(sec("solucao", "Comparativo com as alternativas"))
    rows = [
        ["Custo para enviar orçamento", "R$ 0,00", "Pago por lead, sem garantia", "Grátis, sem demanda ativa", "Embutido no seguro/contrato"],
        ["Taxa sobre peças", "0% com NF-e", "20%–30% sobre o total", "0%, sem custódia", "Preço fechado pela empresa"],
        ["Verificação de identidade", "Biometria 3D + documento + OCR", "Cadastro simples", "Nenhuma", "Parcial (empresa)"],
        ["Pagamento protegido (custódia)", "Sim, liberado por PIN", "Não", "Não", "Parcial"],
        ["Garantia pós-serviço", "90 dias em 3 camadas", "Inexistente após o contato", "Nenhuma proteção", "Sim, em sinistros"],
        ["Laudo e histórico do imóvel", "Passaporte ABNT (SHA-256)", "Não", "Não", "Parcial"],
        ["Privacidade do endereço", "Oculto até o dia do serviço", "Exibido", "Exposto no grupo", "Controlado pela empresa"],
        ["Velocidade (urgência)", "Despacho em menos de 60 s", "Depende do lead", "Depende de resposta no grupo", "Horas ou dias"],
    ]
    out += table_with_caption("Desperrengue frente a apps de moedas, WhatsApp/indicação e seguradoras/empreiteiras", tbl([["Critério", "Desperrengue", "Apps de moedas", "WhatsApp / indicação", "Seguradoras / empreiteiras"]] + rows, [0.20, 0.22, 0.20, 0.19, 0.19], bold_first_col=True))
    out.append(sec("solucao", "Posicionamento competitivo"))
    out.append(figure(Quadrant([("Desperrengue", 0.92, 0.91, True, "l"), ("Apps de classificados / venda de leads", 0.18, 0.25, False, "r"), ("Indicação informal / WhatsApp", 0.12, 0.58, False, "r"),
                                ("Seguradoras (assistência 24 h)", 0.74, 0.22, False, "t"), ("Empreiteiras / reformas", 0.68, 0.15, False, "b")]),
                      "Mapa de posicionamento competitivo (avaliação qualitativa da equipe)"))
    out.append(sec("solucao", "A inteligência artificial na triagem do pedido"))
    out.append(P("A triagem multimodal combina <b>foto, voz e categoria</b> em um relato limpo. Ela é pensada para dois leitores ao mesmo tempo (o cliente leigo e o profissional) e obedece a quatro eixos: "
                 "comunicação clara, separação rigorosa entre <b>fato visível</b> e <b>hipótese</b>, conhecimento prático das 33 categorias e <b>anti-alucinação</b> (a IA nunca inventa voltagem, marca ou causa invisível: pergunta). "
                 "O guia de contenção de emergência é determinístico e nunca gerado por IA. Detalhes de segurança e privacidade no %s." % R("seguranca")))
    return out


def cap_ambientes():
    out = chapter("ambientes", [
        "PESTEL: seis fatores externos já tratados na arquitetura (tributos, juros, segurança urbana, fraudes digitais, patrimônio e LGPD/CDC).",
        "Cinco Forças: barreiras algorítmicas e lock-in patrimonial reduzem entrantes, substitutos e bypass.",
        "SWOT: fortes em tecnologia e segurança; fracos em densidade geográfica inicial e dependência de smartphone com câmera.",
    ])
    out.append(sec("ambientes", "Análise macroambiental (PESTEL)"))
    rows = [
        ["Político-tributário", "Complexidade tributária municipal (ISSQN, LC 116/2003) e risco de bitributação sobre repasses a autônomos.", "Smart Split: segregação na fonte entre peças (0%), custódia de terceiros e receita própria (12%–15%)."],
        ["Econômico", "Alta sensibilidade do profissional à margem e necessidade de liquidez com juros elevados.", "Liquidação por mérito (PIX D+0 para RTS ≥ 85) e peças isentas."],
        ["Sociocultural", "Insegurança urbana e receio de permitir estranhos no ambiente doméstico.", "KYC bilateral, prova de vida, PIN presencial e endereço protegido."],
        ["Tecnológico", "Fraudes digitais: deepfakes, foto de tela (replay), GPS falso.", "Motor forense no aparelho: câmera traseira obrigatória, dHash + MAD, liveness por desafios."],
        ["Ecológico / patrimonial", "Depreciação de imóveis por falta de manutenção documentada.", "Passaporte ABNT NBR 5674 com selo SHA-256."],
        ["Legal-regulatório", "LGPD (dados biométricos sensíveis, Art. 11) e CDC (garantia de serviços).", "Biometria efêmera no aparelho, CPF em hash, garantia de 90 dias e SLA de mediação."],
    ]
    out += table_with_caption("PESTEL aplicado ao Desperrengue", tbl([["Dimensão", "Fator", "Resposta no produto"]] + rows, [0.18, 0.40, 0.42], bold_first_col=True))
    out.append(sec("ambientes", "Cinco Forças de Porter"))
    out.append(figure(Porter(dict(
        novos="<b>NOVOS ENTRANTES — BAIXA</b>\nBarreira algorítmica: KYC e liveness no aparelho a R$ 0,00 e motor antifraude com 14 travas e grafo zero-vínculo.",
        subst="<b>SUBSTITUTOS / BYPASS — BAIXA</b>\nO “acerto por fora” elimina proteção contra calote, o Fundo de Garantia e o selo SHA-256.",
        forn="<b>PODER DOS PRESTADORES — MÉDIO</b>\nMitigado pelo Smart Split e pelo RTS: sair da plataforma é perder PIX D+0 e prioridade.",
        cli="<b>PODER DOS CLIENTES — MODERADO</b>\nLock-in patrimonial: histórico do Passaporte e garantia só existem dentro do app.",
        riv="<b>RIVALIDADE NO SETOR — ALTA</b>\nMuitos apps de anúncios, grupos e indicação disputam o mesmo morador.")), "Cinco Forças de Porter aplicadas ao Desperrengue"))
    out.append(sec("ambientes", "Matriz SWOT (FOFA)"))
    out.append(swot_table())
    out.append(sec("ambientes", "Estratégias cruzadas (TOWS)"))
    rows = [
        ["Ofensiva — captura da oferta qualificada (S1 + S2 + O2)", "Usar o custo zero de KYC e a ausência de moedas para atrair os melhores técnicos, com +30 pontos de RTS após a aprovação biométrica."],
        ["Ofensiva institucional (S5 + O1 + O3)", "Posicionar o Passaporte ABNT NBR 5674 como documento de vistoria de saída e credencial em portarias de condomínio."],
        ["Defensiva antifraude (S3 + T1 + T2)", "Combinar Smart Split (bypass irracional) com as 14 travas forenses para que o valor esperado de qualquer ataque seja negativo."],
        ["Conversão regional (W1 + S4 + O3)", "Mitigar o <i>cold-start</i> concentrando o lançamento em áreas de alta densidade condominial, com raio de 5 km desde a primeira semana."],
    ]
    out += table_with_caption("Matriz TOWS: estratégias que cruzam forças, fraquezas, oportunidades e ameaças", tbl([["Estratégia", "Diretriz executiva"]] + rows, [0.34, 0.66], bold_first_col=True))
    return out


def swot_table():
    def cell(title, items):
        return [Paragraph("<b>%s</b>" % title, _ps("sw", fontName="Body-Bold", fontSize=10, leading=13, spaceAfter=4)), bullets(items, style="tc", left=10)]
    S_ = cell("FORÇAS (internas)", ["<b>S1.</b> KYC e prova de vida no aparelho a R$ 0,00 por validação.", "<b>S2.</b> Fundo de Garantia autossustentável (1,5%; equilíbrio em 67 serviços).",
                                    "<b>S3.</b> Blindagem contra 6 vetores de fraude (14 travas).", "<b>S4.</b> Busca geoespacial O(log N + K) e check-out percebido em menos de 50 ms.", "<b>S5.</b> Passaporte ABNT NBR 5674 com selo SHA-256."])
    W_ = cell("FRAQUEZAS (internas)", ["<b>W1.</b> Precisa de densidade mínima de profissionais verificados para sustentar o SLA de 60 s em cada cidade (<i>cold-start</i>).", "<b>W2.</b> Exige smartphone com câmera funcional para biometria e fotos.",
                                       "<b>W3 (acrescentada).</b> Equipe pequena e dependência de fundador-chave; operação ainda em sandbox."])
    O_ = cell("OPORTUNIDADES (externas)", ["<b>O1.</b> Digitalização de vistorias (Lei do Inquilinato) e seguros residenciais.", "<b>O2.</b> Insatisfação dos autônomos com plataformas de moedas.", "<b>O3.</b> Expansão de condomínios que exigem prestadores pré-auditados."])
    T_ = cell("AMEAÇAS (externas)", ["<b>T1.</b> Desintermediação cultural (“acerto por fora”).", "<b>T2.</b> Evolução de fraudes biométricas e conluio organizado.", "<b>T3.</b> Volatilidade macroeconômica sobre reformas não emergenciais."])
    t = Table([[S_, W_], [O_, T_]], colWidths=[CONTENT_W / 2] * 2)
    t.setStyle(TableStyle([("BOX", (0, 0), (-1, -1), 1.1, DARK), ("INNERGRID", (0, 0), (-1, -1), 0.8, DARK), ("VALIGN", (0, 0), (-1, -1), "TOP"),
                           ("BACKGROUND", (0, 0), (0, 0), PALE), ("BACKGROUND", (1, 1), (1, 1), PALE),
                           ("LEFTPADDING", (0, 0), (-1, -1), 8), ("RIGHTPADDING", (0, 0), (-1, -1), 6), ("TOPPADDING", (0, 0), (-1, -1), 7), ("BOTTOMPADDING", (0, 0), (-1, -1), 7)]))
    return t


# ------------------------------------------------------------------------------------------------
# CANVAS (paisagem)
# ------------------------------------------------------------------------------------------------
def canvas_cell(title, items, size=8.9):
    st = _ps("cc", fontSize=size, leading=size + 2.5, spaceAfter=0)
    head = Paragraph("<b>%s</b>" % title.upper(), _ps("cch", fontName="Body-Bold", fontSize=9.2, leading=11.5, textColor=DARK, spaceAfter=3))
    lis = [ListItem(Paragraph(t, st), leftIndent=9) for t in items]
    return [head, ListFlowable(lis, bulletType="bullet", start="•", leftIndent=9, bulletFontSize=8, spaceAfter=0)]


def build_canvas(cells, heights, w=LCONTENT_W, extra_title=None):
    """cells: dict com chaves: A (parcerias/problema), B (atividades/solução), C (recursos/métricas), D (proposta), E (relacionamento/vantagem), F (canais), G (segmentos), H (custos), I (receitas)"""
    cw = w / 5
    rows = [[cells["A"], cells["B"], cells["D"], cells["E"], cells["G"]],
            ["", cells["C"], "", cells["F"], ""],
            [cells["H"], "", "", cells["I"], ""]]
    t = Table(rows, colWidths=[cw] * 5, rowHeights=heights)
    t.setStyle(TableStyle([("SPAN", (0, 0), (0, 1)), ("SPAN", (2, 0), (2, 1)), ("SPAN", (4, 0), (4, 1)), ("SPAN", (0, 2), (2, 2)), ("SPAN", (3, 2), (4, 2)),
                           ("BOX", (0, 0), (-1, -1), 1.4, BLACK), ("INNERGRID", (0, 0), (-1, -1), 0.9, DARK), ("VALIGN", (0, 0), (-1, -1), "TOP"),
                           ("BACKGROUND", (2, 0), (2, 1), PALE), ("BACKGROUND", (0, 2), (2, 2), ZEBRA), ("BACKGROUND", (3, 2), (4, 2), ZEBRA),
                           ("LEFTPADDING", (0, 0), (-1, -1), 6), ("RIGHTPADDING", (0, 0), (-1, -1), 5), ("TOPPADDING", (0, 0), (-1, -1), 5), ("BOTTOMPADDING", (0, 0), (-1, -1), 4)]))
    return t


def cap_bmc():
    out = chapter("bmc", [
        "O Business Model Canvas descreve, em 9 blocos, como o Desperrengue cria, entrega e captura valor.",
        "O lado direito (segmentos, canais, relacionamento) responde “o que e para quem”; o esquerdo (parcerias, atividades, recursos), “como”; a base, “quanto custa e quanto rende”.",
        "É o canvas principal deste documento; o Lean Canvas aparece resumido no Cap. %d." % CH_NUM["lean"],
    ])
    out.append(sec("bmc", "Por que o BMC é o canvas principal"))
    out.append(P("O <b>Business Model Canvas</b> (Alexander Osterwalder e Yves Pigneur) cobre todos os elementos de um modelo de negócio, inclusive <b>parcerias-chave</b>, <b>atividades</b>, <b>recursos</b> e <b>relacionamento com clientes</b>, "
                 "que o Lean Canvas não detalha. Por isso ele é a visão principal; a página seguinte traz o quadro completo, e as tabelas depois dela explicam cada bloco."))
    out.append(Paragraph("<font size=9.5><i>Veja o quadro completo na próxima página (formato paisagem).</i></font>", S["small"]))
    cells = dict(
        A=canvas_cell("Parcerias-chave", ["Asaas, Efí Bank e Banco Inter: PIX, split e custódia.", "SEFAZ: validação de NF-e/NFC-e (44 dígitos).", "SERPRO (Datavalid) e VIO ICP-Brasil: identidade.", "Supabase: backend; Google ML Kit e Gemini: visão e IA.", "OpenStreetMap/OSRM e ViaCEP: mapas e endereços.", "SENAI, CREA e CFT: certificação técnica.", "Condomínios, síndicos e imobiliárias.", "Contador (CRC) e Resend (e-mail)."]),
        B=canvas_cell("Atividades-chave", ["Desenvolver e operar o app.", "Verificar identidade (KYC) e operar o antifraude.", "Operar custódia, split e fundo.", "Mediar disputas (SLA de 6 h/24 h).", "Credenciar profissionais âncora.", "Emitir o Passaporte do imóvel.", "Gestão fiscal e contábil (CPC 47)."]),
        C=canvas_cell("Recursos-chave", ["Plataforma de software: app público, app CEO e motor KYC.", "Banco com ledgers imutáveis.", "Algoritmos de antifraude e Passaporte (propriedade intelectual).", "Base de profissionais verificados e reputação (RTS).", "Equipe fundadora; marca; termos e mandato."]),
        D=canvas_cell("Proposta de valor", ["<b>Morador:</b> especialista verificado na porta em menos de 60 s, pagamento protegido por PIN, garantia de 90 dias em 3 camadas e Passaporte ABNT NBR 5674.", "<b>Profissional:</b> orçamento grátis, 0% de taxa sobre peças, pagamento garantido em custódia e PIX D+0 por mérito.", "<b>Conceito:</b> fintech de custódia + certificadora predial para manutenção residencial."], size=8.8),
        E=canvas_cell("Relacionamento com clientes", ["Autoatendimento no app, com IA na triagem.", "Mediação com SLA e protocolo anticoação.", "Gamificação: RTS e 112 medalhas.", "Lock-in pelo histórico do imóvel.", "Suporte por ticket com prazo definido."]),
        F=canvas_cell("Canais", ["Google Play, App Store e PWA.", "Loop viral do Passaporte em PDF.", "Condomínios e imobiliárias.", "Anúncios por CEP e indicação.", "E-mail transacional."]),
        G=canvas_cell("Segmentos de clientes", ["<b>B2C demanda:</b> moradores e síndicos urbanos.", "<b>B2C oferta:</b> profissionais MEI de 33 categorias.", "<b>B2B:</b> imobiliárias, condomínios e seguradoras.", "<b>Early adopters:</b> técnicos certificados e condomínios."]),
        H=canvas_cell("Estrutura de custos", ["KYC/biometria: R$ 0,00 por usuário (no aparelho). Supabase + Resend: ≈ R$ 140/mês. Contabilidade: ≈ R$ 160/mês. Anúncios: R$ 300–500/mês. Lojas: R$ 690 no mês 1.", "Variáveis: gateway PIX ≈ 1,5% do GMV; Simples Anexo III de 6% sobre a comissão; CAC de R$ 42.", "Custos fixos de R$ 400–800/mês (M1–M6), chegando a R$ 3.950/mês no M12."]),
        I=canvas_cell("Fontes de receita", ["<b>1. Take rate de 12%–15% só sobre mão de obra</b> (13,5% receita + 1,5% fundo); 0% sobre peças.", "<b>2. Prêmio de conveniência SOS</b> (menos de 60 s).", "<b>3. SaaS B2B</b> do Passaporte (imobiliárias e seguradoras).", "<b>4. Float</b> da custódia (100% do CDI) e antecipação opcional de recebíveis."]),
    )
    out += land([Paragraph("<b>Business Model Canvas — Desperrengue</b>", _ps("bt", fontName="Body-Bold", fontSize=13, leading=16, spaceAfter=6)),
                 build_canvas(cells, [172, 146, 104]),
                 Spacer(1, 4), Caption("Business Model Canvas do Desperrengue (9 blocos)", "fig")])
    out.append(sec("bmc", "Os nove blocos explicados"))
    rows = [
        ["Segmentos de clientes", "Para quem criamos valor.", "Três segmentos (moradores, profissionais, instituições); começo em Poços de Caldas.", "%s" % R("publico")],
        ["Proposta de valor", "O que entregamos e por que importa.", "Segurança verificada, justiça econômica e memória técnica.", "%s · %s" % (R("vp"), R("solucao"))],
        ["Canais", "Como chegamos aos clientes.", "Lojas de apps, PWA, parcerias locais, loop viral do Passaporte, anúncios por CEP.", "%s · %s" % (R("funil"), R("mktdigital"))],
        ["Relacionamento", "Como os mantemos.", "Autoatendimento + mediação + reputação + histórico do imóvel (lock-in).", R("gestao")],
        ["Fontes de receita", "Como ganhamos.", "Take rate assimétrico, SOS, SaaS B2B e float.", "%s" % R("custos_receitas")],
        ["Recursos-chave", "O que precisamos ter.", "Software, dados, propriedade intelectual, reputação e equipe.", R("arquitetura")],
        ["Atividades-chave", "O que precisamos fazer.", "Operar KYC, custódia, mediação, credenciamento e gestão fiscal.", R("gestao")],
        ["Parcerias-chave", "Com quem contamos.", "Instituições de pagamento, SEFAZ/SERPRO, Supabase, SENAI/CREA/CFT, condomínios.", R("dados")],
        ["Estrutura de custos", "Quanto custa.", "Custo marginal de KYC zero; infraestrutura enxuta; custos fixos crescentes.", "%s · %s" % (R("custos_receitas"), R("projecao"))],
    ]
    out += table_with_caption("Resumo dos 9 blocos e onde aprofundar", tbl([["Bloco", "Pergunta que responde", "No Desperrengue", "Onde ver"]] + rows, [0.17, 0.22, 0.43, 0.18], bold_first_col=True))
    return out


def cap_custos_receitas():
    out = chapter("custos_receitas", [
        "Três motores de receita: transacional B2C (take rate + SOS), SaaS B2B do Passaporte e finanças embutidas (float e antecipação).",
        "O custo marginal de verificar identidade é zero; os custos relevantes são infraestrutura enxuta, gateway de PIX, impostos sobre a comissão e aquisição (CAC de R$ 42).",
        "Em uma ordem de R$ 500, a plataforma fica com R$ 40,50 de receita líquida e R$ 4,50 vão ao fundo — o profissional recebe R$ 455,00.",
    ])
    out.append(sec("custos_receitas", "Fontes de receita"))
    out.append(P("A empresa só ganha quando o serviço é executado e aprovado. Os três motores se complementam e elevam o valor do cliente ao longo do tempo:"))
    out.append(tbl([
        ["Motor", "O que gera receita", "Como funciona", "Estágio"],
        ["1. Transacional B2C", "Take rate de 12%–15% sobre a mão de obra (padrão: 13,5% + 1,5% ao fundo) e prêmio de conveniência SOS (menos de 60 s).", "Cobrado na liquidação; 0% sobre peças com NF-e; taxa parametrizada por categoria e urgência.", "Implementado (sandbox)"],
        ["2. SaaS B2B patrimonial", "Licença do Passaporte e do Score de Vistoria para imobiliárias e seguradoras.", "Homologação de vistorias; convênios para reduzir sinistralidade.", "Planejado (API em 2027)"],
        ["3. Finanças embutidas", "Rendimento (100% do CDI) sobre o saldo em custódia e reserva D+5/D+7; antecipação opcional de recebíveis.", "Float em títulos públicos de liquidez diária; spread reduzido para quem tem bom RTS.", "Planejado"],
    ], [0.17, 0.33, 0.33, 0.17], bold_first_col=True))
    out.append(callout("Pendência", "Os valores do prêmio SOS, da licença B2B e do spread de antecipação ainda <b>não estão definidos</b> no repositório. Recomenda-se estabelecê-los com testes de preço no piloto (Apêndice E).", "premissa"))
    out.append(sec("custos_receitas", "Para onde vai cada real de uma ordem de serviço"))
    out.append(figure(MoneyFlow(), "Fluxo do dinheiro de uma ordem de R$ 500,00 (R$ 300 de mão de obra e R$ 200 de peças)"))
    out.append(figure(SplitBars(), "Comparação da divisão de uma ordem de R$ 500,00: aplicativos legados × Desperrengue"))
    out.append(sec("custos_receitas", "Estrutura de custos"))
    rows = [
        ["KYC, biometria e OCR", "Variável", "R$ 0,00 por usuário", "Processado no aparelho (economiza R$ 2,50–6,80 por cadastro frente a bureaus)."],
        ["Supabase + Resend (e-mail)", "Fixo", "≈ R$ 140/mês", "Banco, autenticação, tempo real, armazenamento e e-mail transacional."],
        ["Contabilidade", "Fixo", "≈ R$ 160/mês", "Após a abertura da SLU (honorários do contador)."],
        ["Anúncios (mídia paga)", "Fixo/variável", "R$ 300–500/mês", "Mídia local por CEP; complementa canais orgânicos."],
        ["Lojas de aplicativos", "Único (M1)", "R$ 690", "Taxas de publicação (Google Play e Apple)."],
        ["Gateway PIX / liquidação", "Variável", "≈ 1,5% do GMV", "Cobrado apenas quando há transação (Asaas / Banco Inter, sem mensalidade)."],
        ["Simples Nacional — Anexo III", "Variável", "6% da comissão", "Incide só sobre a receita própria (13,5% da mão de obra)."],
        ["CAC (custo de aquisição)", "Variável", "R$ 42 por cliente", "Aquisição orgânica alavancada pelo Passaporte e por parcerias."],
        ["Custos fixos totais (ano 1)", "Fixo", "R$ 400–800/mês (M1–M6) até R$ 3.950/mês (M12)", "Composição do salto no M7 a detalhar (Apêndice E)."],
    ]
    out += table_with_caption("Estrutura de custos do cenário Lean", tbl([["Custo", "Tipo", "Valor", "Observação"]] + rows, [0.22, 0.12, 0.24, 0.42], bold_first_col=True))
    out.append(sec("custos_receitas", "Margem e economia por ordem"))
    out.append(tbl([
        ["Rubrica (ordem de R$ 500: R$ 300 MO + R$ 200 peças)", "Valor", "% do GMV", "% da mão de obra"],
        ["Volume bruto (GMV)", "R$ 500,00", "100,0%", "—"],
        ["Reembolso de peças (taxa 0%)", "R$ 200,00", "40,0%", "—"],
        ["Mão de obra líquida do profissional (85%)", "R$ 255,00", "51,0%", "85,0%"],
        ["Repasse total ao profissional", "R$ 455,00", "91,0%", "—"],
        ["Comissão bruta da plataforma (15%)", "R$ 45,00", "9,0%", "15,0%"],
        ["Carve-out ao Fundo de Garantia (1,5%)", "R$ 4,50", "0,9%", "1,5%"],
        ["Receita líquida operacional (13,5%)", "R$ 40,50", "8,1%", "13,5%"],
    ], [0.52, 0.16, 0.16, 0.16], align=["L", "R", "R", "R"], bold_first_col=False))
    out.append(callout("Invariante contábil", "Repasse ao profissional + receita líquida + fundo = GMV: R$ 45.500 + R$ 4.050 + R$ 450 = R$ 50.000 (em centavos). Todo o sistema usa inteiros em centavos (BIGINT), sem erro de arredondamento.", "formula"))
    return out


def cap_lean():
    out = chapter("lean", [
        "O Lean Canvas, de Ash Maurya, é a versão enxuta do modelo: foca em problema, solução, métricas e vantagem injusta.",
        "É útil para testar hipóteses rapidamente; o BMC (Cap. %d) é a referência detalhada." % CH_NUM["bmc"],
        "As premissas mais arriscadas e os experimentos para testá-las estão no fim do capítulo.",
    ])
    out.append(sec("lean", "O Lean Canvas em uma página"))
    out.append(P("O Lean Canvas troca blocos do BMC (parcerias, atividades, recursos) por <b>problema</b>, <b>solução</b>, <b>métricas-chave</b> e <b>vantagem injusta</b>. Veja o quadro na página seguinte."))
    cells = dict(
        A=canvas_cell("1. Problema", ["Venda de moedas sem garantia de fechamento.", "Insegurança domiciliar sem KYC 3D.", "Taxa de 20%–30% sobre peças força o bypass.", "Sem garantia em vícios ocultos nem laudo ABNT.", "<b>Alternativas:</b> apps de moedas, grupos de WhatsApp, indicação verbal."]),
        B=canvas_cell("4. Solução", ["Despacho em cascata O(log N + K) em menos de 60 s.", "KYC bilateral 3D: liveness, scanner ID-1 e OCR.", "Smart Escrow com PIN de 4 dígitos.", "Passaporte PDF com selo SHA-256."]),
        C=canvas_cell("8. Métricas-chave", ["GMV (mão de obra × peças).", "Índice de cobertura do fundo ≥ 1,5×.", "SLA SOS menor que 60 s; camada 1 ≥ 75%.", "LTV/CAC 9,65×; payback de 1,2 ordem."]),
        D=canvas_cell("3. Proposta única de valor", ["<b>Cliente:</b> especialista auditado em 3D, em menos de 60 s, com pagamento por PIN, garantia de 3 camadas e Passaporte ABNT.", "<b>Profissional:</b> orçamento grátis, 0% em peças e PIX garantido.", "<b>Conceito de alto nível:</b> fintech de Smart Escrow + certificadora predial."], size=8.8),
        E=canvas_cell("9. Vantagem injusta", ["KYC/OCR a R$ 0,00 no aparelho.", "Fundo de 1,5% autossustentável.", "14 travas e dHash O(1).", "Lock-in do histórico do imóvel."]),
        F=canvas_cell("5. Canais", ["Loop viral do Passaporte PDF.", "Condomínios, síndicos e imobiliárias.", "Play Store, App Store, PWA e anúncios por CEP."]),
        G=canvas_cell("2. Segmentos de clientes", ["B2C demanda: moradores e síndicos urbanos.", "B2C oferta: técnicos MEI (33 categorias).", "B2B: imobiliárias e seguradoras.", "<b>Early adopters:</b> técnicos NR-10/SENAI e condomínios."]),
        H=canvas_cell("7. Estrutura de custos", ["KYC R$ 0,00; Supabase + Resend ≈ R$ 140/mês; gateway PIX ≈ 1,5% do GMV; CAC R$ 42; Simples de 6% sobre a comissão; ponto de equilíbrio no mês 3 (40 OS/mês)."]),
        I=canvas_cell("6. Fontes de receita", ["Take rate de 12%–15% só sobre mão de obra; 0% em peças.", "Prêmio SOS (menos de 60 s).", "SaaS B2B do Passaporte e float de 100% do CDI."]),
    )
    out += land([Paragraph("<b>Lean Canvas — Desperrengue</b>", _ps("bt2", fontName="Body-Bold", fontSize=13, leading=16, spaceAfter=6)),
                 build_canvas(cells, [168, 150, 104]), Spacer(1, 4), Caption("Lean Canvas do Desperrengue (9 blocos)", "fig")])
    out.append(sec("lean", "BMC × Lean Canvas: quando usar cada um"))
    out.append(tbl([
        ["Aspecto", "Business Model Canvas", "Lean Canvas"],
        ["Foco", "Visão completa do modelo e da operação.", "Hipóteses de risco e validação rápida."],
        ["Blocos exclusivos", "Parcerias-chave, atividades-chave, recursos-chave, relacionamento.", "Problema, solução, métricas-chave, vantagem injusta."],
        ["Melhor uso", "Apresentar o negócio a investidores, bancas e parceiros.", "Planejar experimentos e pivôs na fase de validação."],
        ["No Desperrengue", "Quadro principal do %s." % R("bmc"), "Resumo de 1 página, com as hipóteses a testar."],
    ], [0.20, 0.40, 0.40], bold_first_col=True))
    out.append(sec("lean", "Premissas mais arriscadas e experimentos"))
    rows = [
        ["Profissionais verificam identidade e ficam no app", "Piloto com 15–25 âncoras em Poços de Caldas", "≥ 15 profissionais ativos (mínimo do Sinal Verde)", "Em preparação"],
        ["Morador paga em custódia e usa o PIN", "Concierge com condomínios: pedidos acompanhados manualmente", "≥ 80% das OS liquidadas por PIN", "Planejado"],
        ["Taxa de 15% só sobre mão de obra fecha a conta", "Medir take efetivo sobre o GMV nas primeiras 100 OS", "Take efetivo compatível com a projeção (Cap. %d)" % CH_NUM["projecao"], "A medir"],
        ["Bypass é irracional para as partes", "Monitorar OS “fora do app” e recontratações por fora", "Perda por bypass abaixo de 5% (meta a definir)", "A medir"],
        ["Garantia de 3 camadas é autossustentável", "Acompanhar índice de cobertura do fundo", "ICA ≥ 1,5× e sinistralidade ≤ 1,5%", "A medir"],
    ]
    out += table_with_caption("Premissas críticas, experimento e critério de sucesso", tbl([["Premissa", "Experimento", "Critério de sucesso", "Status"]] + rows, [0.28, 0.30, 0.28, 0.14], bold_first_col=True))
    return out
