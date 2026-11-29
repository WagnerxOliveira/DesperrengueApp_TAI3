# -*- coding: utf-8 -*-
"""Partes VIII e IX — Financeiro; Jurídico e Governança."""
import io
import re
from doc import *
from theme import _ps
from diagrams import *
import fin


def brl(x, d=2):
    s = ("{:,.%df}" % d).format(x).replace(",", "X").replace(".", ",").replace("X", ".")
    return "R$ " + s


def num(x, d=0):
    return ("{:,.%df}" % d).format(x).replace(",", "X").replace(".", ",").replace("X", ".")


# ================================================================================================
# PARTE VIII — FINANCEIRO
# ================================================================================================
def cap_preco():
    out = chapter("preco", [
        "O preço é simples: orçar é grátis; a plataforma retém 15% da mão de obra (13,5% de receita + 1,5% para o Fundo de Garantia); peças com nota fiscal têm taxa 0%.",
        "A taxa só nasce quando o serviço é executado e aprovado, o que alinha o interesse da plataforma ao do cliente e do profissional.",
        "Receitas adicionais (prêmio SOS, SaaS B2B, antecipação e float) ainda precisam de preço definido em testes no piloto.",
    ])
    out.append(sec("preco", "Princípios de precificação"))
    out.append(bullets([
        "<b>Sem pedágio:</b> receber chamados, visitar o escopo e enviar orçamentos é 100% gratuito para o profissional.",
        "<b>Taxa sobre o valor criado:</b> a plataforma cobra sobre a mão de obra (o serviço técnico), nunca sobre o reembolso de peças.",
        "<b>Transparência:</b> o split é mostrado antes de aceitar e o contrato descreve cada percentual.",
        "<b>Incentivo certo:</b> permanecer no app deve valer mais do que sair (garantia, custódia, reputação, laudo). Isso torna o “acerto por fora” irracional.",
        "<b>Custo marginal baixo:</b> como o KYC custa R$ 0,00, a margem não é consumida por verificação.",
    ]))
    out.append(sec("preco", "As equações do Smart Split"))
    out.append(P("Seja <b>MO</b> o valor da mão de obra e <b>PÇ</b> o valor das peças com nota fiscal. A taxa de intermediação τ varia de 12% a 15% (padrão 15%: 13,5% de receita + 1,5% para o fundo), conforme a categoria e a urgência. As quatro fórmulas executadas pelo sistema, em centavos inteiros:"))
    out.append(callout("Fórmulas de liquidação", [
        "<b>GMV</b> (volume bruto) = MO + PÇ",
        "<b>Receita bruta da plataforma</b> = MO × τ    (0% sobre peças)",
        "<b>Reserva do Fundo de Garantia</b> = MO × 1,5%",
        "<b>Receita líquida da plataforma</b> = MO × (τ − 1,5%)    (com τ = 15%: MO × 13,5%)",
        "<b>Repasse ao profissional</b> = PÇ + MO × (1 − τ)",
    ], "formula"))
    out.append(sec("preco", "Exemplos numéricos (cálculo derivado das fórmulas, τ = 15%)"))
    cases = [("Serviço rápido, sem peças", 180, 0), ("Elétrica com disjuntor (manual do contador)", 200, 100), ("Elétrica com QDC (exemplo do projeto)", 300, 200), ("Manutenção técnica com peças maiores", 330, 220)]
    rows = []
    for name, mo, pc in cases:
        gmv = mo + pc
        prof = pc + mo * 0.85
        rev = mo * 0.135
        fund = mo * 0.015
        leg = gmv * 0.80
        rows.append([name, num(mo, 2), num(pc, 2), num(gmv, 2), num(prof, 2), num(rev, 2), num(fund, 2), num(leg, 2), "{:.0f}%".format(100 * prof / gmv)])
    out += table_with_caption("Quanto cada parte recebe em quatro ordens de serviço (valores em R$)", tbl([["Caso", "Mão de obra", "Peças", "GMV", "Profissional (Desperrengue)", "Receita líquida", "Fundo", "Profissional (legado 20%)", "% do GMV (Desp.)"]] + rows,
                                                                                      [0.19, 0.095, 0.075, 0.095, 0.115, 0.10, 0.07, 0.12, 0.08], align=["L", "R", "R", "R", "R", "R", "R", "R", "R"], fs=8.4))
    out.append(P("<b>Leitura:</b> quanto maior a proporção de peças, maior a vantagem para o profissional no Desperrengue; sem peças (primeira linha), o modelo legado e o Desperrengue ficam próximos (80%% × 85%%); "
                 "com muita peça, o legado confisca uma fatia crescente da mão de obra (veja o gráfico do %s)." % R("problema")))
    out.append(sec("preco", "Quem paga e o que cada um recebe"))
    rows = [
        ["Cliente", "Valor do serviço (mão de obra + peças); eventual prêmio SOS; taxa de deslocamento transparente em cancelamentos tardios.", "Serviço com garantia de 90 dias, custódia e laudo."],
        ["Profissional", "15% da mão de obra (13,5% + 1,5% ao fundo); 0% sobre peças com NF-e; sem mensalidade e sem moedas.", "85% da mão de obra + 100% das peças; liquidação por mérito."],
        ["Plataforma", "Custo do gateway (≈ 1,5% do GMV) e imposto (Simples de 6% sobre a comissão).", "13,5% da mão de obra como receita líquida."],
        ["Instituições (B2B)", "Licença do Passaporte e do Score de Vistoria (preço a definir).", "Laudos certificados e menos conflitos de vistoria."],
    ]
    out += table_with_caption("Fluxo econômico por ator", tbl([["Ator", "Paga", "Recebe"]] + rows, [0.16, 0.50, 0.34], bold_first_col=True))
    out.append(sec("preco", "Receitas complementares e pontos a definir"))
    rows = [
        ["Prêmio SOS (menos de 60 s)", "Adicional de conveniência para emergências (vazamento, pane elétrica, chaveiro 24 h).", "Valor ainda não definido: testar no piloto."],
        ["Taxa de visita / reserva", "No protótipo de emergência aparece uma reserva de garantia de R$ 30,00 (taxa de visita).", "Regra de produto a confirmar."],
        ["Cupom de primeira compra", "“PRIMEIRA15” (R$ 15 de desconto), visto no protótipo.", "Financiado pela plataforma; limitar a clientes novos."],
        ["SaaS B2B do Passaporte", "Assinatura para imobiliárias e seguradoras (verificação do selo e do score).", "Preço por laudo ou por imóvel a definir."],
        ["Antecipação de recebíveis", "D+5 → D+0 para profissionais de bom RTS, com spread reduzido.", "Spread a definir; exige análise regulatória."],
        ["Float da custódia", "Rendimento de 100% do CDI sobre o saldo em custódia.", "Depende do arranjo bancário e da regulação."],
    ]
    out += table_with_caption("Receitas e taxas além do take rate", tbl([["Item", "Como funciona", "Situação"]] + rows, [0.22, 0.48, 0.30], bold_first_col=True))
    out.append(callout("Como testar preço no piloto", ["Medir o <b>take efetivo sobre o GMV</b> nas primeiras 100 ordens (depende da proporção de peças).", "Testar o prêmio SOS em duas faixas e acompanhar a conversão.",
                                                    "Monitorar “acertos por fora” (sinais: recontratação sem passar pelo app) para validar a tese de que o bypass é irracional."], "premissa"))
    return out


def cap_tributos():
    out = chapter("tributos", [
        "A tese tributária: o Desperrengue é agente (CPC 47): tributa só a comissão de 13,5% da mão de obra; repasse do profissional e peças não são receita da plataforma.",
        "Isso reduz a base tributável em 91% numa ordem de R$ 500 e evita prejuízo (de −R$ 16,15 para +R$ 35,40 por ordem).",
        "A tese precisa de validação por contador e advogado; o capítulo lista exatamente os pontos a confirmar.",
    ])
    out.append(callout("Aviso", "Este capítulo documenta a tese adotada pela equipe com base nos documentos jurídicos e contábeis do projeto. Ele <b>não é parecer</b>. Antes de abrir a empresa, "
                       "o enquadramento (CNAE, Simples Nacional, tratamento como agente) deve ser validado por contador e advogado habilitados.", "atencao"))
    out.append(sec("tributos", "O risco fiscal e a solução (agente × principal)"))
    out.append(P("O maior risco fiscal de um marketplace é ser tributado sobre <b>todo o dinheiro que passa por ele</b>. Se a plataforma recebesse R$ 500 (mão de obra + peças) e tudo fosse considerado receita, "
                 "pagaria imposto sobre valores que pertencem ao profissional ou que são mero reembolso de materiais. A solução é operar como <b>agente</b> (intermediador), na forma do pronunciamento contábil <b>CPC 47 / NBC TG 47 / IFRS 15</b> (itens B34 a B38: <i>principal × agente</i>): "
                 "o profissional presta o serviço e define o preço; a plataforma só intermedeia e cobra uma comissão. O dinheiro de terceiros é segregado <b>na fonte</b> por divisão (split) no momento do pagamento."))
    out.append(sec("tributos", "Segregação do pagamento: o que é receita da plataforma"))
    rows = [
        ["Repasse líquido do profissional", "85,0% da mão de obra", "Ingresso transitório de terceiro, por mandato (passivo de repasse)", "Não (0%)", "2.1.04.01 — Valores a repassar a prestadores"],
        ["Reembolso de peças com NF-e de 44 dígitos", "100,0% das peças", "Reembolso de despesa comprovada por nota fiscal", "Não (0%)", "2.1.04.02 — Reembolsos de insumos por conta e ordem"],
        ["Fundo Garantidor Mútuo (90 dias)", "1,5% da mão de obra", "Retenção fiduciária vinculada à garantia legal (CDC, art. 26, II)", "Não", "2.1.05.01 — Provisão fiduciária de garantia técnica"],
        ["Comissão de intermediação Desperrengue", "13,5% da mão de obra", "<b>Receita bruta operacional própria</b>", "<b>Sim (100%)</b>", "3.1.01.01 — Receita de intermediação e portal digital"],
    ]
    out += table_with_caption("Natureza contábil e tributária de cada parcela (manual técnico do contador)", tbl([["Parcela do pagamento", "Percentual", "Natureza", "Entra no DAS?", "Conta contábil sugerida"]] + rows, [0.22, 0.14, 0.28, 0.12, 0.24], bold_first_col=True, fs=8.8))
    out.append(sec("tributos", "Simulação: tributar o GMV × tributar só a comissão"))
    out.append(P("Para uma ordem de <b>R$ 500</b> (R$ 300 de mão de obra e R$ 200 de peças) e comissão de 15% (R$ 45,00), compare as duas abordagens (alíquota de referência do Simples Anexo III de 11,33% para fins de teste; Lucro Presumido de 16,33%, que soma ISS 5%, PIS 0,65%, COFINS 3%, IRPJ 4,8% e CSLL 2,88%):"))
    rows = [
        ["Base de cálculo tributável da plataforma", "R$ 500,00 (100% do GMV)", "R$ 45,00 (15% da mão de obra)", "Redução de 91,0% na base"],
        ["Tributos pelo Simples Anexo III (11,33%)", "R$ 56,65", "R$ 5,10 (ou R$ 2,70 a 6%)", "Economia de R$ 51,55 por ordem"],
        ["Tributos pelo Lucro Presumido (16,33%)", "R$ 81,65", "R$ 7,35", "Economia de R$ 74,30 por ordem"],
        ["Resultado após impostos e fundo (1,5%)", "− R$ 16,15 (prejuízo)", "+ R$ 35,40 (78,6% da comissão)", "Viabiliza o negócio"],
    ]
    out += table_with_caption("Comparativo fiscal por ordem de serviço de R$ 500", tbl([["Métrica", "Abordagem ingênua (tributa o GMV)", "Smart Split + CPC 47 (tributa a comissão)", "Ganho"]] + rows, [0.28, 0.24, 0.26, 0.22], bold_first_col=True))
    out.append(callout("Como o −R$ 16,15 e o +R$ 35,40 são calculados (conferido)", "Ingênuo: receita da plataforma R$ 45,00 − tributos sobre o GMV (R$ 500 × 11,33% = R$ 56,65) − fundo R$ 4,50 = −R$ 16,15. Smart Split: R$ 45,00 − tributos sobre a comissão (R$ 45 × 11,33% = R$ 5,10) − fundo R$ 4,50 = +R$ 35,40.", "exemplo"))
    out.append(sec("tributos", "Enquadramento da empresa"))
    rows = [
        ["Natureza jurídica", "SLU — Sociedade Limitada Unipessoal (206-2), porte ME. Não usar MEI (CNAE vedado) nem Empresário Individual (responsabilidade ilimitada)."],
        ["CNAE principal", "6319-4/00 Portais, provedores de conteúdo e outros serviços de informação na internet — Anexo III do Simples (6,00% na 1ª faixa, até R$ 180 mil de receita em 12 meses)."],
        ["Capacidade da 1ª faixa", "R$ 180.000 de comissões equivalem a ≈ R$ 1,33 milhão de GMV por ano (180.000 ÷ 13,5%)."],
        ["Fator R", "Se a fiscalização aplicar o Fator R (folha ÷ receita ≥ 28%), um pró-labore de ≥ 28,5% da comissão mantém o Anexo III; para receita de comissão de até ≈ R$ 5,7 mil/mês, um salário mínimo de pró-labore bastaria."],
        ["ISSQN", "Item 10.05 da lista da LC nº 116/2003 (intermediação). NFS-e municipal (Poços de Caldas) emitida somente sobre a comissão."],
        ["Distribuição de lucros", "Lucros líquidos distribuídos ao sócio, isentos de IRPF, observado o art. 14 da LC 123/2006 e o “teto seguro de retirada” calculado no cockpit CEO."],
        ["CNAEs proibidos na empresa", "Execução de obras e instalações (4321-5/00, 4322-3/01), manutenção predial e CNAEs financeiros (64xx/66xx): quem presta o serviço é o profissional; a liquidação roda em instituição de pagamento autorizada."],
    ]
    out += table_with_caption("Enquadramento tributário planejado", tbl([["Tema", "Definição"]] + rows, [0.22, 0.78], bold_first_col=True))
    out.append(sec("tributos", "Exemplo numérico com o DAS (manual do contador)"))
    out.append(tbl([
        ["Etapa", "Valor", "Cálculo"],
        ["Pagamento do cliente (GMV)", "R$ 300,00", "R$ 200 de mão de obra + R$ 100 de disjuntor com NF-e"],
        ["Reembolso da peça (isento)", "R$ 100,00", "Repassado integralmente ao profissional"],
        ["Repasse líquido da mão de obra", "R$ 170,00", "85% × R$ 200"],
        ["Reserva do fundo (90 dias)", "R$ 3,00", "1,5% × R$ 200"],
        ["Receita bruta tributável", "R$ 27,00", "13,5% × R$ 200"],
        ["DAS (Simples Anexo III)", "R$ 1,62", "6% × R$ 27 (apenas 0,54% do valor movimentado)"],
    ], [0.40, 0.18, 0.42], align=["L", "R", "L"], bold_first_col=False))
    out.append(sp(6))
    out.append(sec("tributos", "Calendário contábil mensal (integrado ao app CEO)"))
    rows = [
        ["Dia 1º", "CEO → contador", "Exportar o pacote mensal do contador (PDF + CSV com hash SHA-256) e enviar com as NFS-e emitidas."],
        ["Até o dia 5", "CEO", "Transferir da conta PJ para a conta PF o pró-labore apurado na folha (eSocial)."],
        ["Até o 20º dia útil", "Contador → CEO", "Pagar o DAS do Simples e a guia do INSS de 11% sobre o pró-labore; dar baixa no calendário."],
        ["Após o dia 20", "CEO", "Consultar o teto seguro de retirada e distribuir lucros isentos ao CPF titular travado no cofre."],
    ]
    out += table_with_caption("Rotina fiscal mensal", tbl([["Quando", "Quem", "O que fazer"]] + rows, [0.16, 0.18, 0.66], bold_first_col=True))
    out.append(sec("tributos", "Pontos que exigem validação profissional"))
    out.append(numbered([
        "Se o CNAE 6319-4/00 permanece no Anexo III para uma atividade de intermediação com custódia, ou se haverá enquadramento em outro anexo (Fator R).",
        "Se a tese de <b>agente</b> (CPC 47) e a segregação por split na fonte são aceitas para fins de ISS, PIS/COFINS e Simples, e como evidenciá-las (contratos, extratos, conciliação).",
        "O tratamento da <b>retenção do fundo de 1,5%</b> (passivo fiduciário) e de eventual reversão.",
        "A regra de <b>reconhecimento por regime de caixa</b> e a base de cálculo do Fator R.",
        "A tributação do <b>float</b> (rendimento sobre saldo em custódia) e da antecipação de recebíveis, que podem exigir enquadramento regulatório próprio.",
        "A divergência interna do projeto sobre a alíquota do Lucro Presumido (14,25% × 16,33%); este documento adota 16,33% (soma dos componentes).",
    ]))
    return out


def cap_unit():
    out = chapter("unit", [
        "Na base madura: ticket de R$ 380, receita de R$ 35,10 por ordem, CAC de R$ 42 e LTV de R$ 405,40 — relação LTV/CAC de 9,65×.",
        "O resultado é sensível à frequência de recompra e ao tempo de vida do cliente; com premissas mais conservadoras a relação ainda supera 3×.",
        "O cenário Lean do ano 1 usa ticket menor (R$ 180) e por isso uma margem por ordem menor (≈ R$ 20).",
    ])
    out.append(sec("unit", "Premissas e resultado (base madura)"))
    rows = [
        ["Ticket médio bruto (GMV por ordem)", "R$ 380,00", "Média entre serviços rápidos (R$ 180) e manutenções técnicas (R$ 550)."],
        ["Mão de obra média", "R$ 260,00", "≈ 68,4% do GMV; materiais (R$ 120) isentos."],
        ["Receita líquida por ordem (ARPU)", "R$ 35,10", "13,5% × R$ 260 (já descontado o fundo de 1,5%)."],
        ["Custo marginal de KYC", "R$ 0,00", "Processamento no aparelho."],
        ["CAC", "R$ 42,00", "Aquisição orgânica com apoio do Passaporte."],
        ["Frequência de pedidos", "4,2 por ano", "Estimulada pelo Score de Vistoria e manutenções preventivas."],
        ["Tempo de vida do cliente", "3,5 anos", "Lock-in do histórico no Passaporte."],
        ["Margem líquida pós-impostos", "78,6%", "Sobre a comissão (conforme tributação)."],
        ["LTV (valor vitalício líquido)", "≈ R$ 405,40", "35,10 × 4,2 × 3,5 × 78,6%."],
        ["LTV ÷ CAC", "9,65×", "Referência de excelência de venture capital: 3×."],
        ["Payback do CAC", "1,2 ordem (≈ 3,4 meses)", "R$ 42 ÷ R$ 35,10 (antes de impostos; após a margem de 78,6%, ≈ 1,5 ordem)."],
    ]
    out += table_with_caption("Economia unitária — base madura", tbl([["Indicador", "Valor", "Origem / cálculo"]] + rows, [0.34, 0.20, 0.46], bold_first_col=True))
    out.append(sec("unit", "Sensibilidade do LTV/CAC (cálculo derivado)"))
    out.append(P("A tabela varia a frequência de recompra e o tempo de vida mantendo ARPU de R$ 35,10, margem de 78,6% e CAC de R$ 42. Cada célula mostra <b>LTV</b> e <b>LTV/CAC</b>."))
    freqs = [2.0, 3.0, 4.2]
    lifes = [1.0, 2.0, 3.5]
    rows = []
    for L in lifes:
        r = ["%s ano(s) de vida" % num(L, 1)]
        for f in freqs:
            ltv = 35.10 * f * L * 0.786
            r.append("%s  (%s×)" % (brl(ltv, 0), num(ltv / 42.0, 1)))
        rows.append(r)
    out += table_with_caption("LTV e LTV/CAC conforme frequência e tempo de vida", tbl([["Tempo de vida \\ Frequência (pedidos/ano)"] + ["%s por ano" % num(f, 1) for f in freqs]] + rows, [0.28, 0.24, 0.24, 0.24], align=["L", "C", "C", "C"], bold_first_col=True))
    out.append(callout("Leitura", "Mesmo com 2 pedidos por ano e 1 ano de vida, o LTV/CAC ficaria em ≈ 1,0× (no limite); com 3 pedidos e 2 anos, ≈ 3,7×. Portanto a tese resiste a cenários bem mais pessimistas que a base, "
                       "mas a <b>frequência de recompra</b> é a variável mais crítica a medir no piloto.", "resumo"))
    out.append(sec("unit", "Do ticket do cenário Lean ao da base madura"))
    rows = [
        ["Ticket médio (GMV/ordem)", "R$ 180,00", "R$ 380,00"],
        ["Receita bruta da plataforma por ordem", "R$ 24,44 (média do ano 1)", "R$ 51,30 (15% × R$ 260 + 0%)"],
        ["Margem de contribuição por ordem", "≈ R$ 20,27 (R$ 29.295,54 ÷ 1.445)", "≈ R$ 35,10 antes de impostos adicionais"],
        ["Take efetivo sobre o GMV", "12% (M1–M6) e 14% (M7–M12) — premissa da planilha", "≈ 13,5% a 15% da mão de obra → ≈ 10,3% do GMV"],
    ]
    out += table_with_caption("Comparação entre o cenário Lean (ano 1) e a base madura", tbl([["Indicador", "Cenário Lean (ano 1)", "Base madura"]] + rows, [0.30, 0.36, 0.34], bold_first_col=True))
    out.append(callout("Atenção — duas bases diferentes no projeto", "O ano 1 usa ticket de R$ 180 e take de 12%%–14%% <b>sobre o GMV</b>; a base madura usa ticket de R$ 380 e take de 15%% <b>sobre a mão de obra</b> (≈ 10,3%% do GMV). "
                       "A regra do produto (taxa só sobre mão de obra) tende a produzir um take efetivo sobre o GMV <b>menor</b> que o da planilha do ano 1. Isso é testado no %s." % R("projecao"), "atencao"))
    return out


def cap_projecao():
    out = chapter("projecao", [
        "Cenário conservador do ano 1: 1.445 serviços, GMV de R$ 260,1 mil, receita bruta de R$ 35,3 mil e caixa final de R$ 5.605,54 (ROI de +124,2% sobre o aporte de R$ 2.500).",
        "O plano é muito sensível: com volume 30% menor ou take efetivo de 10%, o caixa fica negativo; os custos fixos a partir do mês 7 são o ponto de pressão.",
        "A meta de 36 meses (SOM de R$ 45,6 mi) exige multiplicar o volume por cerca de 99× e abrir 25 polos.",
    ])
    base = fin.model()
    S0 = fin.summary(base)
    out.append(sec("projecao", "Premissas do cenário conservador (ano 1)"))
    rows = [
        ["Aporte inicial (seed)", "R$ 2.500,00", "Premissa"],
        ["Ticket médio", "R$ 180,00 por ordem", "Premissa conservadora de entrada"],
        ["Take efetivo sobre o GMV", "12% (M1–M6) e 14% (M7–M12)", "Premissa da planilha"],
        ["Gateway PIX", "1,5% do GMV", "Custo variável"],
        ["Simples Nacional (Anexo III)", "6% da receita bruta da plataforma", "Custo variável"],
        ["Custos fixos mensais", "R$ 1.290 (M1); R$ 600 (M2–M3); R$ 800 (M4–M6); R$ 3.150 a R$ 3.950 (M7–M12)", "Premissa; composição do salto no M7 não detalhada"],
        ["Volume de ordens (OS)", "15 → 250 por mês; 1.445 no ano", "Rampa de crescimento"],
    ]
    out += table_with_caption("Premissas do fluxo de caixa de 12 meses", tbl([["Premissa", "Valor", "Natureza"]] + rows, [0.30, 0.46, 0.24], bold_first_col=True))
    out.append(sec("projecao", "Demonstrativo de fluxo de caixa mensal"))
    data = [["Mês", "OS", "GMV", "Receita bruta", "Deduções", "Margem de contrib.", "Custos fixos", "Fluxo líquido", "Saldo acumulado"]]
    for r in base:
        data.append(["M%d" % r["m"], num(r["os"]), num(r["gmv"], 2), num(r["rev"], 2), "(%s)" % num(r["ded"], 2), num(r["mc"], 2), "(%s)" % num(r["fixed"], 2),
                     ("(%s)" % num(-r["net"], 2)) if r["net"] < 0 else num(r["net"], 2), num(r["bal"], 2)])
    tot_os = sum(r["os"] for r in base)
    data.append(["Ano 1", num(tot_os), num(S0["gmv"], 2), num(S0["rev"], 2), "(%s)" % num(sum(r["ded"] for r in base), 2), num(sum(r["mc"] for r in base), 2), "(%s)" % num(sum(r["fixed"] for r in base), 2), num(S0["net"], 2), num(S0["final"], 2)])
    t = tbl(data, [0.07, 0.07, 0.115, 0.115, 0.105, 0.125, 0.115, 0.125, 0.125], align=["L"] + ["R"] * 8, fs=8.2,
            extra=[("FONTNAME", (0, len(data) - 1), (-1, len(data) - 1), "Body-Bold"), ("BACKGROUND", (0, len(data) - 1), (-1, len(data) - 1), LIGHT)])
    out += table_with_caption("Fluxo de caixa projetado — ano 1 (valores em R$; conferido contra fluxo_de_caixa_12m.csv)", t)
    out.append(figure(CashChart([r["rev"] for r in base], [r["bal"] for r in base]), "Receita bruta mensal e saldo de caixa acumulado no ano 1"))
    out.append(sec("projecao", "Indicadores de viabilidade do ano 1"))
    out.append(tbl([
        ["Indicador", "Resultado", "Observação"],
        ["Ponto de equilíbrio operacional", "Mês 3 (40 OS/mês)", "Fluxo mensal positivo a partir do M3 (R$ 104,16)."],
        ["Menor saldo de caixa", "R$ 1.314,16 (mês 2)", "Positivo em todos os meses."],
        ["Retorno do aporte (payback)", "Mês 6 (R$ 2.979,22 > R$ 2.500)", "O saldo ultrapassa o capital investido."],
        ["Caixa final do ano 1", "R$ 5.605,54", "Resultado acumulado: R$ 3.105,54."],
        ["ROI sobre o aporte", "+124,2%", "R$ 3.105,54 ÷ R$ 2.500."],
        ["Meses com fluxo negativo", "M1, M2, M7 e M8", "M7–M8 sofrem com o salto de custos fixos."],
    ], [0.34, 0.30, 0.36], bold_first_col=True))
    out.append(sp(6))
    out.append(sec("projecao", "Demonstração do resultado simplificada do ano 1"))
    rev = S0["rev"]
    ded = sum(r["ded"] for r in base)
    fx = sum(r["fixed"] for r in base)
    out.append(tbl([
        ["Conta", "Valor (R$)", "% da receita bruta"],
        ["(+) Receita bruta da plataforma", num(rev, 2), "100,0%"],
        ["(−) Gateway PIX (1,5% do GMV) e Simples (6%)", "(%s)" % num(ded, 2), "%s%%" % num(100 * ded / rev, 1)],
        ["(=) Margem de contribuição", num(rev - ded, 2), "%s%%" % num(100 * (rev - ded) / rev, 1)],
        ["(−) Custos e despesas fixas", "(%s)" % num(fx, 2), "%s%%" % num(100 * fx / rev, 1)],
        ["(=) Resultado do ano 1 (fluxo líquido)", num(rev - ded - fx, 2), "%s%%" % num(100 * (rev - ded - fx) / rev, 1)],
    ], [0.56, 0.22, 0.22], align=["L", "R", "R"], bold_first_col=False))
    out.append(sp(6))
    out.append(sec("projecao", "Teste de estresse e sensibilidade (cálculo derivado deste documento)"))
    out.append(P("Para entender o quanto o plano depende de suas premissas, o modelo acima foi reproduzido (conferido ao centavo) e variado. As fórmulas são: <b>receita</b> = take × GMV; <b>deduções</b> = 1,5% × GMV + 6% × receita; "
                 "<b>fluxo</b> = receita − deduções − custos fixos (mantidos). A tabela mostra o resultado do ano 1 em cada cenário:"))
    sc = [("Base (planejado)", dict()), ("Volume −30%", dict(os_factor=0.7)), ("Volume +30%", dict(os_factor=1.3)), ("Take efetivo de 10% do GMV", dict(take_override=0.10)),
          ("Take efetivo de 9% do GMV", dict(take_override=0.09)), ("Ticket de R$ 120", dict(ticket=120.0)), ("Custos fixos +25%", dict(fixed_factor=1.25)),
          ("Volume −30% e take de 9%", dict(os_factor=0.7, take_override=0.09))]
    rows = []
    for name, kw in sc:
        s = fin.summary(fin.model(**kw))
        rows.append([name, num(s["os"]), brl(s["rev"], 0), brl(s["net"], 0), brl(s["final"], 0), brl(s["minbal"], 0) + " (M%d)" % s["minm"], "Sim" if s["minbal"] >= 0 else "Não"])
    out += table_with_caption("Resultado do ano 1 em diferentes cenários (aporte de R$ 2.500)", tbl([["Cenário", "OS no ano", "Receita bruta", "Resultado do ano", "Caixa final", "Menor saldo", "Caixa sempre ≥ 0?"]] + rows,
                                                                                             [0.25, 0.09, 0.13, 0.13, 0.13, 0.17, 0.10], align=["L", "R", "R", "R", "R", "R", "C"], bold_first_col=True, fs=8.6))

    # pontos de equilíbrio do estresse (bisseção)
    def bis(f, lo, hi, n=40):
        for _ in range(n):
            mid = (lo + hi) / 2
            if f(mid) >= 0:
                hi = mid
            else:
                lo = mid
        return hi
    vol_be = bis(lambda x: fin.summary(fin.model(os_factor=x))["final"], 0.5, 1.0)
    vol_nonneg = bis(lambda x: fin.summary(fin.model(os_factor=x))["minbal"], 0.5, 1.3)
    take_be = bis(lambda x: fin.summary(fin.model(take_override=x))["final"], 0.05, 0.14)
    m12_os = 3950 / (5247.0 / 250)
    out.append(callout("O que o teste de estresse mostra", [
        "Com os custos fixos planejados, o <b>caixa final</b> só é positivo se o volume anual ficar acima de ≈ <b>%s%%</b> do planejado; para que o <b>caixa nunca fique negativo</b> em nenhum mês, o volume precisa ficar acima de ≈ <b>%s%%</b> do planejado." % (num(vol_be * 100, 0), num(vol_nonneg * 100, 0)),
        "Se o take efetivo for único em todos os meses, o caixa final fecha positivo apenas com take ≥ ≈ <b>%s%%</b> do GMV (a planilha usa 12%% a 14%%)." % num(take_be * 100, 1),
        "Para cobrir os custos fixos de R$ 3.950/mês do M12 com a margem por ordem do próprio mês (≈ R$ %s), são necessárias ≈ <b>%s OS/mês</b>." % (num(5247 / 250.0, 2), num(m12_os, 0)),
        "Em uma ordem típica, o take sobre o GMV da regra do produto (15% só da mão de obra) fica em ≈ 9% a 10% — abaixo dos 12%–14% da planilha. <b>Esse é o principal ponto a calibrar no piloto.</b>",
    ], "atencao"))
    out.append(sec("projecao", "Mitigações recomendadas"))
    out.append(tbl([
        ["Risco financeiro", "Mitigação"],
        ["Volume abaixo do plano", "Escalonar contratações e custos fixos por gatilho de volume (por exemplo, só subir o custo fixo quando o fluxo líquido de 2 meses consecutivos for positivo)."],
        ["Take efetivo menor que o planejado", "Ajustar a faixa de take (12%–15%) por categoria, introduzir o prêmio SOS e priorizar categorias com maior proporção de mão de obra."],
        ["Ticket menor", "Mix de serviços com mais mão de obra, pacotes preventivos e serviços recorrentes (Passaporte e Score de Vistoria)."],
        ["Custos fixos do M7 em diante", "Detalhar a composição do salto de R$ 800 para R$ 3.150–3.950 e validar cada item contra receita; terceirizar o que for possível."],
        ["Capital de giro", "Aporte maior que R$ 2.500 ou reserva de decolagem de R$ 1.300 (Sinal Verde) como colchão; manter float e antecipação como alavancas futuras."],
    ], [0.30, 0.70], bold_first_col=True))
    out.append(sec("projecao", "Cenário ideal e meta de 36 meses"))
    rows = [
        ["Equipe e governança", "4 fundadores (sweat equity + IA), sem pró-labore inicial", "Squad completa (mobile, backend, CS/mediação, fraude, growth)"],
        ["Infraestrutura", "Supabase Pro + Resend (R$ 140/mês); pré-CNPJ R$ 0", "Supabase Enterprise / AWS alta disponibilidade e observabilidade 24/7"],
        ["KYC e antifraude", "100% no aparelho (R$ 0,00) + travas SQL", "Funil de 3 níveis: borda → Gemini Argon → SERPRO mTLS e VIO ICP-Brasil"],
        ["Pagamentos e split", "Sandbox → Asaas / Banco Inter PJ (sem mensalidade)", "Split bancário em tempo real e Open Finance / PIX Automático"],
        ["Custo fixo mensal", "R$ 400–800 (M1–M6) até R$ 3.950 (M12)", "R$ 50.000 a R$ 150.000+, custeado pelo volume"],
        ["Escala-alvo", "Poços de Caldas · 1.445 OS/ano · GMV de R$ 260,1 mil", "25 polos · 142.500 OS/ano · GMV de R$ 45,6 mi"],
    ]
    out += table_with_caption("Cenário Lean × cenário Ideal", tbl([["Dimensão", "Cenário Lean (ano 1)", "Cenário Ideal (36 meses)"]] + rows, [0.18, 0.38, 0.44], bold_first_col=True))
    g = (142500.0 / 1445.0)
    out.append(P("<b>Trajetória implícita (interpolação geométrica ilustrativa, não é projeção da equipe):</b> do ano 1 (1.445 OS) à meta de 142.500 OS/ano, o volume cresce ≈ %s× em dois anos, ou seja, ≈ %s× ao ano." % (num(g, 0), num(g ** 0.5, 1))))
    y1, y3 = 1445.0, 142500.0
    y2 = (y1 * y3) ** 0.5
    rows = [
        ["Ano 1", num(y1), brl(260100, 0), "Dado do plano (Lean)"],
        ["Ano 2 (interpolado)", num(y2), brl(y2 * 320, 0), "Ilustrativo (ticket de R$ 320)"],
        ["Ano 3 (meta SOM)", num(y3), brl(45.6e6, 0), "Meta do plano (R$ 4,23 mi de receita líquida ≈ 9,3%)"],
    ]
    out += table_with_caption("Trajetória de volume e GMV até a meta de 36 meses", tbl([["Período", "Ordens por ano", "GMV", "Natureza"]] + rows, [0.24, 0.20, 0.22, 0.34], align=["L", "R", "R", "L"], bold_first_col=True))
    out.append(callout("Leitura crítica", "Um salto de ≈ 99× em volume em dois anos exige abrir muitos polos e repetir o ciclo de densidade em cada um. A meta é plausível apenas se o primeiro polo provar o ganho de escala e se o modelo for replicável com baixo custo incremental. "
                       "Recomenda-se transformar o SOM em metas anuais por polo e revisar a cada piloto.", "atencao"))
    return out


def cap_bsc():
    out = chapter("bsc", [
        "O Balanced Scorecard organiza 16 indicadores em 4 perspectivas: financeira, cliente, processos internos e aprendizado/tecnologia.",
        "Cada indicador tem fórmula, meta e fonte (tabelas do banco), de modo que o cockpit CEO pode calculá-lo em tempo real.",
        "Os valores do painel de referência são demonstrativos (operação em sandbox) e servem para mostrar o formato de acompanhamento.",
    ])
    out.append(sec("bsc", "As quatro perspectivas e a cadeia de causa e efeito"))
    out.append(P("O <b>Balanced Scorecard</b> (Kaplan e Norton) traduz a estratégia em indicadores equilibrados. A lógica é de baixo para cima: boa tecnologia e aprendizado geram bons processos, que geram clientes confiantes, que geram resultado financeiro."))
    out.append(figure(BscMap(), "Mapa estratégico do Balanced Scorecard (causa → efeito, de baixo para cima)"))
    out.append(sec("bsc", "Indicadores, fórmulas e metas"))
    rows = [
        ["F1", "Financeira", "Índice de cobertura atuarial (ICA)", "(créditos do carve-out + recuperações de clawback) ÷ débitos de retrabalho da camada 3", "≥ 1,50×", "warranty_pool_ledger"],
        ["F2", "Financeira", "Perda líquida de garantia", "(débitos de retrabalho − clawback pago) ÷ GMV", "≤ 0,25%", "ledger + profiles"],
        ["F3", "Financeira", "Eficiência do Smart Split", "peças ÷ GMV (fração isenta que fica com o profissional)", "25% a 45%", "jobs"],
        ["F4", "Financeira", "LTV/CAC", "LTV líquido ÷ custo de aquisição", "≥ 9,0×", "Cap. unit"],
        ["F5", "Financeira", "Margem líquida da mão de obra", "receita líquida ÷ mão de obra (após fundo)", "13,5% da MO", "jobs"],
        ["F6", "Financeira", "Recuperação por clawback", "valor recuperado ÷ valor debitado ao infrator", "≥ 85%", "profiles + ledger"],
        ["C1", "Cliente", "Resolução na camada 1", "mediações resolvidas pelo 1º profissional ÷ total de mediações", "≥ 75%", "job_mediations"],
        ["C2", "Cliente", "Liquidação por PIN", "jobs liquidados via PIN ÷ jobs concluídos", "≥ 80%", "jobs"],
        ["C3", "Cliente", "Despacho SOS", "tempo até o primeiro profissional notificado", "< 60 s", "telemetria"],
        ["C4", "Cliente", "Adoção do Passaporte", "imóveis com Passaporte emitido ÷ clientes ativos", "A definir", "forensic_certificates"],
        ["P1", "Processos", "Bloqueio de mídia sintética ou duplicada", "1 − fotos falsas aprovadas ÷ tentativas com dHash ≤ 5 ou MAD < 4", "100%", "hamming_distance_64"],
        ["P2", "Processos", "SLA de mediação", "mediações decididas em até 24 h ÷ total", "100%", "RPC de filas"],
        ["P3", "Processos", "Latência da busca geoespacial", "p99 da consulta por caixa delimitadora", "< 12 ms", "pg_stat"],
        ["A1", "Aprendizado", "Custo unitário de KYC", "despesa com APIs externas de biometria ÷ submissões", "R$ 0,00", "kyc_submissions"],
        ["A2", "Aprendizado", "Parcela da rede em tiers de elite", "profissionais com degrau 1 a 3 ÷ ativos", "≥ 65%", "profiles"],
        ["A3", "Aprendizado", "Quadro de interface (120 Hz)", "tempo por quadro", "≤ 8,33 ms", "testes de desempenho"],
    ]
    out += table_with_caption("Matriz de indicadores do BSC (fonte: documento de BSC e apresentação v2.36.0)", tbl([["ID", "Perspectiva", "Indicador", "Como se calcula", "Meta", "Fonte"]] + rows,
                                                                                                          [0.06, 0.12, 0.20, 0.34, 0.10, 0.18], bold_first_col=True, fs=8.4))
    out.append(sec("bsc", "Painel executivo de referência"))
    rows = [
        ["Financeira e atuarial", "ICA do fundo: 2,14×  ·  Ponto de equilíbrio do carve-out: 66,7 serviços  ·  Disjuntor: fechado (0 disputas)  ·  Margem pós-fundo: 13,5% da MO"],
        ["Cliente e patrimônio", "SLA SOS (< 60 s): 98,4%  ·  Resolução na camada 1: 81,2%  ·  Liquidação por PIN: 86,5%  ·  Passaporte ABNT: ativo (SHA-256)"],
        ["Processos e forense", "Latência geoespacial (p99): 7,8 ms  ·  Bloqueio de mídia sintética: 100%  ·  Conluio detectado: 0 casos  ·  Deadlocks: 0"],
        ["Aprendizado e IA", "Custo de KYC: R$ 0,00  ·  Quadro de UI: ≤ 8,33 ms  ·  Testes Dart: 100% aprovados  ·  Asserções SQL: 100% aprovadas"],
    ]
    out += table_with_caption("Valores do painel de referência do BSC (demonstrativos; operação em sandbox)", tbl([["Perspectiva", "Indicadores"]] + rows, [0.22, 0.78], bold_first_col=True))
    out.append(sec("bsc", "Como usar o BSC na gestão"))
    out.append(bullets([
        "<b>Semanal:</b> acompanhar ICA, SLA de mediação, resolução na camada 1, liquidação por PIN e tempo de despacho no cockpit.",
        "<b>Mensal:</b> revisar margem líquida, take efetivo, CAC, LTV/CAC e gerar o pacote do contador.",
        "<b>A cada marco (D-30, D-5, D+0, fim do piloto):</b> reavaliar metas com dados reais e atualizar este documento.",
    ]))
    return out


# ================================================================================================
# PARTE IX — JURÍDICO E GOVERNANÇA
# ================================================================================================
def cap_societario():
    out = chapter("societario", [
        "A empresa será uma SLU (sociedade limitada unipessoal) em Poços de Caldas, para separar o patrimônio pessoal do empresarial; MEI e Empresário Individual não servem.",
        "A abertura só ocorre quando os 4 critérios do Sinal Verde estiverem verdes; o roteiro vai de D-30 a D+0 e começa com custo R$ 0.",
        "Há uma divergência a resolver: a minuta prevê sócio único, mas a equipe tem quatro fundadores.",
    ])
    out.append(sec("societario", "Por que SLU (e não MEI ou empresário individual)"))
    rows = [
        ["MEI", "Não pode: o CNAE 6319-4/00 é vedado ao MEI e o modelo exige ME com Simples imediato.", "Não adequado"],
        ["Empresário Individual (EI)", "Responde com o CPF (patrimônio pessoal) pelas dívidas da empresa.", "Evitar"],
        ["SLU (206-2) — porte ME", "Separação patrimonial (CC, arts. 49-A e 1.052); capital de R$ 2.000; Simples Nacional Anexo III.", "<b>Escolhida</b>"],
        ["LTDA com 2 ou mais sócios", "Mais adequada se os quatro fundadores forem sócios formais; exige contrato social e acordo de sócios.", "Alternativa a avaliar"],
    ]
    out += table_with_caption("Tipos societários avaliados", tbl([["Tipo", "Avaliação", "Decisão"]] + rows, [0.24, 0.56, 0.20], bold_first_col=True))
    out.append(sec("societario", "A minuta do contrato social (resumo)"))
    rows = [
        ["1ª — Denominação e sede", "DESPERRENGUE TECNOLOGIA E PORTAL DE CONTEÚDO LTDA.; nome fantasia “DESPERRENGUE”; sede em Poços de Caldas — MG."],
        ["2ª — Objeto", "Operação de portal digital, diretório de conexão entre demandantes e prestadores independentes e apoio administrativo/gestão documental por mandato. Não executa serviços técnicos."],
        ["3ª — Prazo", "Indeterminado, com início no arquivamento na JUCEMG."],
        ["4ª — Capital", "R$ 2.000,00 em 2.000 quotas de R$ 1,00, integralizadas pelo sócio único; responsabilidade limitada às quotas."],
        ["5ª — Administração", "Administrador único (sócio único); pró-labore conforme planejamento tributário."],
        ["6ª — Exercício e lucros", "Ano civil; escrituração por contabilista (CRC); distribuição de lucros por balancetes (art. 14 da LC 123/2006)."],
        ["7ª — Sucessão", "A morte ou incapacidade do sócio não dissolve a sociedade; quotas passam aos herdeiros."],
        ["8ª — Desimpedimento", "Declaração do administrador (art. 1.011, § 1º, CC)."],
        ["9ª — Microempresa", "Declaração de enquadramento como ME (art. 3º, I, LC 123/2006)."],
        ["10ª — Foro", "Comarca de Poços de Caldas — MG."],
    ]
    out += table_with_caption("Cláusulas da minuta de constituição da SLU (dados pessoais do sócio ficam em branco na minuta)", tbl([["Cláusula", "Conteúdo"]] + rows, [0.24, 0.76], bold_first_col=True))
    out.append(sec("societario", "Regras de atividade: o que pode e o que não pode no CNPJ"))
    out.append(tbl([
        ["Permitido", "Proibido"],
        ["6319-4/00 (principal): portais e provedores de conteúdo na internet. 8211-3/00 (secundário): serviços combinados de escritório e apoio administrativo.",
         "CNAEs de obras, instalações elétricas (4321-5/00) e hidráulicas (4322-3/01), manutenção predial ou limpeza — quem executa é o profissional. CNAEs financeiros ou de pagamento (64xx/66xx) — a liquidação roda em instituição de pagamento autorizada pelo Banco Central."],
    ], [0.45, 0.55]))
    out.append(sp(8))
    out.append(sec("societario", "Roteiro de virada: de sandbox a produção (D-30 a D+0)"))
    out.append(figure(Flow([("Fase 0 (hoje)", "Sandbox a R$ 0; prospectar 15–25 profissionais."), ("D-30", "4 sinais verdes; contador; protocolo na JUCEMG."), ("D-15", "CNPJ e inscrição municipal; e-CNPJ A1 (~R$ 150)."),
                                    ("D-12", "Inter Empresas e Asaas PJ de produção."), ("D-5", "Cerimônia de virada e 1 corrida real de R$ 10."), ("D+0", "Operação pública, sem mensalidade bancária.")], per_row=3, box_h=64, row_gap=24, numbered=False, size=8.8),
                      "Roteiro de virada de SANDBOX_PRE_CNPJ para PRODUCTION_SLU"))
    rows = [
        ["Fase 0 (hoje)", "Imediato", "Validar a tesouraria bivalente em sandbox; prospectar os primeiros 15–25 profissionais.", "R$ 0,00"],
        ["D-30", "4 sinais verdes", "Contratar contador; entregar a minuta e o manual CPC 47; protocolar na JUCEMG; opção imediata pelo Simples (Anexo III); inscrição municipal e NFS-e.", "Taxa JUCEMG + 1ª mensalidade"],
        ["D-15", "CNPJ e inscrição ativos", "Emitir o e-CNPJ tipo A1 (arquivo .pfx, 12 meses); não comprar token A3.", "≈ R$ 150"],
        ["D-12", ".pfx em cofre seguro", "Abrir conta PJ no Banco Inter Empresas e conta de produção no Asaas (split e liquidação).", "R$ 0,00"],
        ["D-5", "Contas PJ aprovadas", "Cerimônia técnica de virada e 1 corrida real de R$ 10 com conciliação tripla (desvio de 0 centavo).", "R$ 10 (volta à conta)"],
        ["D+0", "Corrida 100% conciliada", "Liberar a operação pública em Poços de Caldas com zero mensalidade fixa de API bancária.", "R$ 0,00 fixo"],
    ]
    out += table_with_caption("Marcos, gatilhos, ações e desembolso", tbl([["Marco", "Gatilho", "Ação", "Desembolso"]] + rows, [0.12, 0.18, 0.54, 0.16], bold_first_col=True))
    out.append(sec("societario", "A cerimônia técnica de virada (D-5)"))
    out.append(numbered([
        "Extrair, em máquina segura e fora do repositório, o certificado público e a chave privada PEM do e-CNPJ A1 (nunca versionar .pfx ou .pem).",
        "Gravar no cofre de segredos do Supabase o modo de operação (PRODUCTION_SLU), as chaves do Asaas, o token do webhook, o provedor mTLS (Inter) e as credenciais; apagar as cópias temporárias.",
        "Executar a migração única de destravamento da SLU, que valida matematicamente os dígitos verificadores do CNPJ e do CPF do sócio antes de aceitar a virada.",
    ]))
    out.append(callout("Contas gratuitas para ensaiar agora (sem CNPJ)", "Asaas Sandbox (chave de teste e webhook), Efí Bank em homologação (certificado .p12 de teste) e o portal de desenvolvedores do Banco Inter (credenciais definitivas só no marco D-12).", "premissa"))
    out.append(callout("Atenção — sócio único × quatro fundadores", "A minuta prevê Wagner Oliveira como sócio único e administrador. Se Alex, Gabriel Araújo e Washington Freitas terão participação societária, é preciso decidir <b>antes do protocolo</b>: "
                       "(a) LTDA com quatro sócios e acordo de sócios (cotas, vesting, saída, propriedade intelectual) ou (b) SLU com contratos de participação/prestação para os demais. A decisão afeta o contrato social, a PI do código e a distribuição de lucros.", "atencao"))
    return out


def _extract_clauses():
    p = r"c:\00_Desperrengue\app\lib\core\services\legal_mandate_service.dart"
    t = io.open(p, encoding="utf-8").read()

    def block(name):
        i = t.find(name)
        j = t.find("];", i)
        return t[i:j]

    def parse(b):
        items = []
        for m in re.finditer(r"LegalMandateClause\(\s*title:\s*'(.*?)',\s*body:\s*((?:\s*'(?:[^'\\]|\\.)*'\s*)+)\s*,?\s*\)", b, flags=re.S):
            title = m.group(1)
            parts = re.findall(r"'((?:[^'\\]|\\.)*)'", m.group(2))
            body = "".join(parts).replace("\\'", "'").replace("\\n", " ")
            items.append((title.replace("\\'", "'"), body))
        return items

    return parse(block("clientTermsClauses")), parse(block("providerTermsClauses"))


CLIENT_CLAUSES, PROVIDER_CLAUSES = _extract_clauses()


def cap_termos():
    out = chapter("termos", [
        "Há dois contratos de uso: Termos de Uso e Proteção do Cliente (12 cláusulas) e Termos de Parceria e Cláusula-Mandato do Profissional (13 cláusulas), ambos versão 2026.11-V3.",
        "A cláusula-mandato (arts. 653 a 692 do Código Civil) autoriza a plataforma a receber, custodiar e dividir o pagamento por conta do profissional.",
        "O aceite é eletrônico, com selo SHA-256 e carimbo de data/hora; o texto integral está nos Apêndices A e B.",
    ])
    out.append(sec("termos", "Estrutura e versões"))
    rows = [
        ["Termos de Uso e Proteção do Cliente", "2026.11-CLIENT-V3", "12", "Cliente residencial", "Apêndice A"],
        ["Termos de Parceria e Cláusula-Mandato do Profissional", "2026.11-PROVIDER-V3", "13", "Profissional autônomo/MEI", "Apêndice B"],
        ["Seção especial: Mandato mercantil, Smart Split e fundo garantidor", "Texto normativo (docs/juridico_e_contabil_slu)", "5 seções", "Integra os termos do profissional", "Cap. %d (adiante)" % CH_NUM["termos"]],
    ]
    out += table_with_caption("Documentos contratuais do produto", tbl([["Documento", "Versão", "Cláusulas", "Parte", "Onde ler"]] + rows, [0.34, 0.22, 0.10, 0.20, 0.14], bold_first_col=True))
    out.append(P("Cada documento é assinado eletronicamente: o texto integral gera um <b>selo SHA-256</b> exibido na própria tela de aceite e registrado no banco com data e hora. Isso dá validade jurídica e força probante (MP 2.200-2/2001 e Lei 14.063/2020). "
                 "Há tela pública de consulta com abas “Termos do Cliente” e “Termos do Profissional”."))
    simpl_c = {
        1: "O app é um intermediário digital seguro; o serviço é entre você e o profissional. Você precisa ser maior de 18 anos, ter CPF regular e dar dados verdadeiros.",
        2: "Para proteger todos, há verificação de documento, prova de vida e certidão de antecedentes da Polícia Federal. A validação vale 90 dias, com avisos antes de vencer.",
        3: "Depois da aprovação você recebe um e-mail oficial; o acesso pleno é liberado ao confirmá-lo.",
        4: "O valor fica retido em conta segregada até você conferir o serviço e informar seu PIN pessoal de 4 dígitos.",
        5: "Peças compradas pelo profissional têm taxa de 0% se houver nota fiscal eletrônica válida.",
        6: "Você pode cancelar ou reagendar sem custo antes de o profissional sair; se ele já estiver a caminho por sua culpa, pode haver uma taxa de deslocamento informada. Se ele faltar, o reembolso é total.",
        7: "Todo serviço pago no app tem garantia de 90 dias: retorno do profissional, mediação e, se preciso, o Fundo Garantidor.",
        8: "Mantenha um ambiente seguro e não pague por fora (isso encerra custódia e garantia). Em ameaça, há um protocolo silencioso que retém o dinheiro.",
        9: "Seu endereço exato fica protegido durante o orçamento. Dados sensíveis (rosto e documentos) são tratados para evitar fraude. Você pode pedir acesso, correção e exclusão (privacidade@desperrengue.com.br).",
        10: "A plataforma guarda registros de acesso e aceites pelo prazo legal; marca, código e algoritmos pertencem ao Desperrengue.",
        11: "A plataforma não responde por caso fortuito, falhas de internet ou de órgãos públicos, nem por acordos feitos fora do app; a execução técnica é do profissional.",
        12: "O aceite eletrônico tem validade jurídica (hash SHA-256); mudanças serão avisadas antes; vale a lei brasileira e o foro do domicílio do consumidor.",
    }
    out.append(sec("termos", "Termos do Cliente em linguagem simples (12 cláusulas)"))
    rows = [[title, simpl_c.get(i + 1, "")] for i, (title, body) in enumerate(CLIENT_CLAUSES)]
    out += table_with_caption("Resumo das 12 cláusulas dos Termos do Cliente", tbl([["Cláusula", "Em palavras simples"]] + rows, [0.46, 0.54], bold_first_col=False, fs=8.9))
    simpl_p = {
        1: "Você é autônomo e independente: define preço e agenda, pode recusar chamados sem penalidade e não tem vínculo empregatício (art. 442-B da CLT).",
        2: "É preciso comprovar identidade, prova de vida e antecedentes da PF; a validação vale 90 dias (aproveitada do modo cliente, sem custo extra).",
        3: "Após aprovação, você confirma o e-mail oficial para receber chamados e repasses.",
        4: "Você autoriza a plataforma a receber, reter, dividir e repassar o pagamento: 13,5% de taxa e 1,5% ao fundo sobre a mão de obra; 85% é seu, após a maturação.",
        5: "Peças com nota fiscal de 44 dígitos são reembolsadas integralmente (0% de taxa); nota cancelada ou fraudada permite estorno e bloqueio.",
        6: "Você é responsável pelos seus impostos e pela nota fiscal ou recibo ao cliente (MEI, autônomo ou PJ).",
        7: "Execute com rigor técnico e segurança (NR-10, NR-35), registre fotos e encerre com o PIN do cliente; garantia de 90 dias sobre sua mão de obra.",
        8: "É proibido cobrar por fora, repassar sua conta ou levar pessoa não verificada à casa do cliente; infrações levam a advertência, suspensão ou banimento.",
        9: "Existe um protocolo silencioso de proteção física que congela a liquidação sem expor ninguém.",
        10: "Endereços e dados do cliente só podem ser usados para o serviço; é proibido copiar ou divulgar.",
        11: "A plataforma guarda logs de acesso, aceites e PINs; software e marca são protegidos por lei.",
        12: "Você responde por danos causados por dolo, imperícia ou negligência; valores podem ser retidos durante uma disputa formal.",
        13: "Contrato por prazo indeterminado, rescindível com aviso; saldos e garantias em andamento permanecem; aceite eletrônico com validade jurídica; mediação eletrônica antes da via judicial.",
    }
    out.append(sec("termos", "Termos do Profissional em linguagem simples (13 cláusulas)"))
    rows = [[title, simpl_p.get(i + 1, "")] for i, (title, body) in enumerate(PROVIDER_CLAUSES)]
    out += table_with_caption("Resumo das 13 cláusulas dos Termos do Profissional", tbl([["Cláusula", "Em palavras simples"]] + rows, [0.46, 0.54], bold_first_col=False, fs=8.9))
    out.append(sec("termos", "A Cláusula-Mandato Mercantil (seção especial)"))
    out.append(P("Esta seção dá base jurídica ao Smart Split. Em resumo:"))
    rows = [
        ["1. Natureza", "O Desperrengue atua só como plataforma e <b>agente</b> (CPC 47); o profissional é o <b>principal</b> do serviço. Não há vínculo empregatício, subordinação ou exclusividade (CLT, arts. 3º e 442-B)."],
        ["2. Outorga de mandato", "O profissional autoriza a plataforma a: (a) receber os valores por PIX; (b) mantê-los em conta transitória de custódia; (c) executar o split na liquidação; (d) reter a cota do fundo garantidor de 90 dias; (e) reembolsar peças com nota fiscal."],
        ["3. Regra de repartição", "Sobre a mão de obra: 85,0% ao profissional (nunca receita da plataforma); 13,5% à plataforma (única receita bruta, com NFS-e e Simples); 1,5% ao fundo fiduciário (garantia legal do CDC, art. 26, II)."],
        ["4. Peças com NF-e", "0,0% de taxa e 100% de reembolso, mediante a chave de 44 dígitos válida na SEFAZ. Se a nota for cancelada ou inidônea depois, a plataforma compensa a comissão e a reserva no saldo futuro (clawback; CC, art. 664)."],
        ["5. Maturação e prevenção", "Os créditos obedecem a janelas escalonadas; a transferência pode ser suspensa em mediação ou em alerta de coação, para proteger as partes contra fraudes e estornos (MED PIX)."],
    ]
    out += table_with_caption("Mandato mercantil, Smart Split e fundo garantidor — resumo", tbl([["Seção", "Conteúdo"]] + rows, [0.22, 0.78], bold_first_col=True))
    out.append(sec("termos", "Como funciona o aceite"))
    out.append(bullets([
        "<b>No cadastro:</b> o usuário lê e aceita os termos do papel escolhido; o app registra versão, selo SHA-256 e carimbo de data/hora (RPC <font name='Mono'>record_legal_mandate_acceptance</font>).",
        "<b>Fast-track entre papéis:</b> quem já tem KYC válido (90 dias) aceita só os termos do novo papel e não reenvia documentos nem paga novamente.",
        "<b>Atualizações:</b> mudanças relevantes são comunicadas por e-mail e notificação antes de entrarem em vigor.",
        "<b>Consulta pública:</b> tela “Termos e Mandato Legal” com abas para cliente e profissional, acessível a qualquer momento.",
    ]))
    out.append(callout("Atenção — revisão jurídica", "Os termos foram redigidos pela equipe com base em legislação brasileira (CC, CDC, LGPD, Marco Civil, CLT). Antes do lançamento comercial, recomenda-se revisão por advogado, em especial: "
                       "a irrevogabilidade do mandato, a limitação de responsabilidade, a certidão de antecedentes (dado sensível) e o regime de proteção do consumidor.", "atencao"))
    return out


def cap_lgpd():
    out = chapter("lgpd", [
        "O Desperrengue trata dados sensíveis (biometria facial, documentos e antecedentes) e aplica minimização: biometria só no aparelho e CPF só em hash.",
        "O titular tem autoatendimento para exclusão e um encarregado (DPO) de contato: privacidade@desperrengue.com.br.",
        "Pontos a fechar antes do lançamento: política de privacidade pública, declaração do uso de IA de terceiros e relatório de impacto (RIPD).",
    ])
    out.append(sec("lgpd", "Quais dados são tratados e como são protegidos"))
    rows = [
        ["Biometria facial (prova de vida e face match)", "Processamento efêmero no aparelho; só o resultado e hashes são enviados", "Prevenção à fraude (LGPD, art. 11, II, g)", "Não é vendida nem enviada a bureaus externos."],
        ["Documento (CNH, RG, CIN) e CPF", "CPF em hash irreversível (SHA-256 + pepper); imagens de auditoria em bucket privado com RLS", "Prevenção à fraude e cumprimento de obrigação", "Bureaus pagos não são usados na camada 0."],
        ["Certidão de antecedentes criminais (PF)", "Exigida para ativar a conta; validade de 90 dias", "Segurança do titular e da comunidade", "Dado sensível; reforçar finalidade e retenção."],
        ["Localização (GPS)", "Despacho geoespacial e check-in no imóvel; endereço exato protegido até o dia", "Execução do contrato", "Geo-lock com HMAC-SHA256."],
        ["Fotos de evidência e do pedido", "Metadados EXIF/GPS removidos; vinculadas ao laudo e ao Passaporte", "Execução do contrato e garantia", "Hash perceptual (dHash) para auditoria."],
        ["Áudio e texto do pedido", "Mascaramento de dados pessoais antes de enviar à IA; cache local", "Execução do contrato (triagem)", "Passam por provedores de IA (declarar)."],
        ["Dados de pagamento e PIX", "Titularidade do PIX igual ao CPF; valores em ledger imutável", "Execução do contrato e obrigação legal", "Instituições de pagamento autorizadas."],
    ]
    out += table_with_caption("Categorias de dados, tratamento e base legal", tbl([["Dado", "Como é tratado", "Finalidade / base", "Observação"]] + rows, [0.20, 0.34, 0.22, 0.24], bold_first_col=True, fs=8.8))
    out.append(sec("lgpd", "Direitos do titular e como exercê-los"))
    rows = [
        ["Acesso, correção e portabilidade", "Configurações do app ou pedido ao DPO.", "Dossiê em PDF antes da exclusão."],
        ["Eliminação de dados / exclusão de conta", "Botão “Perfil → Excluir conta” (RPC delete_own_account_scoped).", "Exclusão seletiva: cliente, profissional ou total; trava financeira quando há saldo ou disputa."],
        ["Revogação do consentimento", "Configurações e DPO.", "Pode impedir o uso de funções que dependam do dado."],
        ["Informação sobre compartilhamento", "Política de privacidade (a publicar) e termos (cláusula 9).", "Declarar IA de terceiros e instituições de pagamento."],
        ["Revisão de decisões automatizadas (art. 20)", "Explicabilidade (SHAP) no motor KYC.", "Contestação via suporte."],
    ]
    out += table_with_caption("Direitos do titular (LGPD, art. 18) e mecanismos", tbl([["Direito", "Como exercer", "Observação"]] + rows, [0.28, 0.38, 0.34], bold_first_col=True))
    out.append(sec("lgpd", "Medidas técnicas e organizacionais"))
    out.append(bullets([
        "<b>Minimização:</b> guardar só o necessário; biometria no aparelho; tabelas segregadas e views (ADR-0007).",
        "<b>Criptografia:</b> CPF em hash com pepper; dossiês do motor KYC cifrados em repouso (AES-256-GCM, WORM); TLS 1.3 em trânsito.",
        "<b>Controle de acesso:</b> RLS forçado; funções SECURITY DEFINER; cofres privados para segredos.",
        "<b>Privacidade temporal e espacial:</b> endereço exato só no dia; EXIF removido; dados prediais ocultos após o encerramento.",
        "<b>Retenção:</b> validação de segurança por 90 dias com renovação; logs de acesso e aceites pelo prazo legal (Marco Civil).",
        "<b>Governança:</b> encarregado (DPO) com e-mail público; registros de auditoria imutáveis; dossiê de exclusão.",
    ]))
    out.append(callout("Atenção — a fechar antes da publicação nas lojas", [
        "<b>Política de privacidade pública</b> e formulário de segurança de dados (Google Play) / privacidade do app (Apple) alinhados à realidade.",
        "<b>IA de terceiros:</b> declarar que fotos, áudio e texto (após mascaramento) são processados por provedores externos (Gemini, Groq, OpenAI, OpenRouter) e a finalidade.",
        "<b>Relatório de impacto (RIPD):</b> elaborar para o tratamento de biometria e de antecedentes criminais.",
        "<b>Consentimento específico</b> para dados sensíveis, com texto claro e registro.",
    ], "atencao"))
    return out


def risk_heatmap(placements):
    """placements: dict (prob, imp) -> [ids]; prob/imp em 1..3"""
    labels_p = {3: "Alta", 2: "Média", 1: "Baixa"}
    labels_i = {1: "Baixo", 2: "Médio", 3: "Alto"}
    shades = {(3, 3): DARK, (3, 2): MID, (2, 3): MID, (3, 1): SOFT, (2, 2): SOFT, (1, 3): SOFT, (2, 1): LIGHT, (1, 2): LIGHT, (1, 1): PALE}
    rows = []
    for p in (3, 2, 1):
        r = [Paragraph("<b>%s</b>" % labels_p[p], _ps("hm1", fontSize=9, leading=11, spaceAfter=0))]
        for i in (1, 2, 3):
            ids = placements.get((p, i), [])
            tc = WHITE if shades[(p, i)] in (DARK, MID) else BLACK
            r.append(Paragraph("<b>%s</b>" % (", ".join(ids) if ids else "—"), _ps("hm2", fontName="Body-Bold", fontSize=9.5, leading=12, alignment=TA_CENTER, textColor=tc, spaceAfter=0)))
        rows.append(r)
    rows.append([Paragraph("<b>Probabilidade ↑ / Impacto →</b>", _ps("hm3", fontSize=8, leading=10, spaceAfter=0))] + [Paragraph("<b>%s</b>" % labels_i[i], _ps("hm4", fontSize=9, leading=11, alignment=TA_CENTER, spaceAfter=0)) for i in (1, 2, 3)])
    t = Table(rows, colWidths=[3.6 * cm, 4.4 * cm, 4.4 * cm, 4.4 * cm], rowHeights=[1.35 * cm] * 3 + [0.8 * cm])
    cmds = [("BOX", (0, 0), (-1, -1), 1, DARK), ("INNERGRID", (0, 0), (-1, 2), 0.6, WHITE), ("VALIGN", (0, 0), (-1, -1), "MIDDLE")]
    for ri, p in enumerate((3, 2, 1)):
        for ci, i in enumerate((1, 2, 3)):
            cmds.append(("BACKGROUND", (ci + 1, ri), (ci + 1, ri), shades[(p, i)]))
    t.setStyle(TableStyle(cmds))
    return t


def cap_riscos():
    out = chapter("riscos", [
        "Catorze riscos foram mapeados; os mais críticos são financeiro (volume e take efetivo), cold start, tributário e dependência de fundador.",
        "Cada risco tem dono, mitigação e indicador; o mapa de calor mostra probabilidade × impacto.",
        "A conformidade cobre LGPD, CDC, Marco Civil, CLT, LC 123/116, CPC 47, ABNT NBR 5674 e a regulação de pagamentos.",
    ])
    out.append(sec("riscos", "Registro de riscos"))
    risks = [
        ("R1", "Financeiro", "Volume e take efetivo abaixo do plano (caixa negativo)", 2, 3, "CEO", "Gatilhos de custo por volume; prêmio SOS; recalibrar take no piloto.", "Take efetivo; OS/mês"),
        ("R2", "Mercado", "Cold start: poucos profissionais para responder em 60 s", 2, 3, "CEO / Growth", "Âncoras antes da demanda; cascata; condomínios; Sinal Verde 3/4.", "Profissionais ativos; SLA"),
        ("R3", "Operacional", "Desintermediação (acerto por fora)", 2, 2, "Produto", "Smart Split, garantia, PIX D+0 e Passaporte; monitorar recontratação.", "Perda por bypass"),
        ("R4", "Segurança", "Fraude e conluio contra o fundo", 1, 3, "Segurança", "14 travas, grafo zero-vínculo, clawback, circuit breaker.", "ICA; bloqueios"),
        ("R5", "Tributário", "Enquadramento fiscal (Anexo III, Fator R, CPC 47) contestado", 2, 3, "Contador", "Parecer prévio; documentação do split; pró-labore para Fator R.", "Notificações fiscais"),
        ("R6", "Jurídico", "Vínculo trabalhista com profissionais", 1, 3, "Jurídico", "Autonomia (CLT 442-B): preço, agenda e recusa livres; sem exclusividade.", "Reclamações"),
        ("R7", "Privacidade", "Incidente ou tratamento irregular de dados sensíveis (biometria, antecedentes)", 1, 3, "DPO", "Minimização, criptografia, RIPD, política pública, resposta a incidentes.", "Incidentes; pedidos de titulares"),
        ("R8", "Tecnologia", "Dependência de terceiros (Supabase, gateways, IA)", 2, 2, "Engenharia", "Cascata de IA; fallback offline; contratos e monitoramento; plano de migração.", "Disponibilidade"),
        ("R9", "Pessoas", "Dependência de fundador-chave e sócio único × quatro fundadores", 2, 3, "Fundadores", "Acordo de sócios; documentação; cofre e sucessão; decisão societária antes do CNPJ.", "Concentração de acessos"),
        ("R10", "Reputação", "Incidente de segurança física em um imóvel", 1, 3, "Operação", "KYC, antecedentes, geo-lock, PIN, protocolo anticoação, canal de suporte 24 h.", "Ocorrências"),
        ("R11", "Financeiro", "Sinistralidade do fundo acima de 1,5%", 1, 2, "Operação", "Filtro RTS, maturação, clawback; monitorar ICA.", "ICA; λ de sinistro"),
        ("R12", "Pagamentos", "Estornos (MED PIX) e fraude de pagamento", 2, 2, "Financeiro", "Custódia, maturação, titularidade igual do PIX, janelas escalonadas.", "Estornos"),
        ("R13", "Regulatório", "Enquadramento como instituição de pagamento ou arranjo regulado", 1, 3, "Jurídico", "Operar sobre IP autorizada; parecer sobre float e antecipação.", "Pareceres"),
        ("R14", "Dados", "KYC vencido (90 dias) causando perda de usuários", 2, 1, "Produto", "Avisos em 15 e 5 dias; renovação simples e fast-track.", "% renovado"),
    ]
    data = [["ID", "Categoria", "Risco", "Prob.", "Imp.", "Dono", "Mitigação", "Indicador"]]
    pm = {1: "Baixa", 2: "Média", 3: "Alta"}
    im = {1: "Baixo", 2: "Médio", 3: "Alto"}
    for r in risks:
        data.append([r[0], r[1], r[2], pm[r[3]], im[r[4]], r[5], r[6], r[7]])
    out += table_with_caption("Registro de riscos do projeto (avaliação qualitativa da equipe)", tbl(data, [0.05, 0.10, 0.20, 0.07, 0.07, 0.09, 0.28, 0.14], fs=8.2, bold_first_col=True))
    out.append(sec("riscos", "Mapa de calor"))
    placements = {}
    for r in risks:
        placements.setdefault((r[3], r[4]), []).append(r[0])
    out.append(figure(risk_heatmap(placements), "Mapa de calor: probabilidade × impacto (os cinzas mais escuros indicam os riscos mais críticos)"))
    out.append(sec("riscos", "Plano de contingência"))
    rows = [
        ["Caixa abaixo do mínimo (R1)", "Congelar contratações e gastos de mídia; priorizar categorias de maior mão de obra; ativar prêmio SOS; buscar aporte-ponte.", "CEO"],
        ["Incidente de segurança de dados (R7)", "Isolar o componente; revogar chaves; comunicar a ANPD e os titulares nos prazos legais; auditar logs WORM; publicar relatório.", "DPO / Engenharia"],
        ["Fraude detectada (R4)", "Acionar circuit breaker; bloquear contas (is_blocked); inscrever clawback; revisar travas e publicar correção.", "Segurança"],
        ["Queda de provedor crítico (R8)", "Fallback offline de IA; troca de provedor; comunicação in-app; fila de liquidação preservada.", "Engenharia"],
        ["Incidente físico em imóvel (R10)", "Suporte imediato, preservação de evidências, suspensão do profissional, contato com autoridades e seguro.", "Operação"],
        ["Notificação fiscal (R5)", "Dossiê do split, contratos, extratos e pacote mensal SHA-256; apoio do contador e do advogado.", "Contador / Jurídico"],
    ]
    out += table_with_caption("Ações de contingência por evento", tbl([["Evento", "Ações imediatas", "Responsável"]] + rows, [0.26, 0.60, 0.14], bold_first_col=True))
    out.append(sec("riscos", "Conformidade legal e normativa"))
    rows = [
        ["LGPD (Lei 13.709/2018)", "Dados biométricos (art. 11), direitos do titular (art. 18), decisões automatizadas (art. 20).", "Cap. %d; exclusão escopada; DPO." % CH_NUM["lgpd"]],
        ["Código de Defesa do Consumidor (Lei 8.078/1990)", "Garantia de 90 dias (art. 26, II); direito de arrependimento (art. 49); foro do consumidor (art. 101, I).", "Termos do Cliente."],
        ["Marco Civil da Internet (Lei 12.965/2014)", "Guarda de registros de acesso e aceites.", "Logs e aceites assinados."],
        ["Código Civil", "Mandato (arts. 653–692), SLU (art. 1.052 e 49-A), caso fortuito (art. 393).", "Cláusula-mandato e contrato social."],
        ["CLT (art. 442-B) e autonomia", "Ausência de vínculo com o profissional.", "Termos do Profissional."],
        ["Lei do Inquilinato (Lei 8.245/1991) e ABNT NBR 5674", "Vistorias e manutenção predial.", "Passaporte do imóvel."],
        ["LC 123/2006 e LC 116/2003", "Simples Nacional (Anexo III) e ISSQN (item 10.05).", "Cap. %d." % CH_NUM["tributos"]],
        ["CPC 47 / NBC TG 47 / IFRS 15", "Receita: agente × principal.", "Segregação contábil."],
        ["Regulação de pagamentos (Banco Central)", "Operar sobre instituição de pagamento autorizada; sem CNAE financeiro.", "Asaas / Efí / Inter."],
        ["MP 2.200-2/2001 e Lei 14.063/2020", "Validade da assinatura eletrônica.", "Selo SHA-256 e carimbo de tempo."],
    ]
    out += table_with_caption("Mapa de conformidade", tbl([["Norma", "Pontos relevantes", "Como o projeto atende"]] + rows, [0.30, 0.44, 0.26], bold_first_col=True))
    return out


def build_parts_viii_ix(part_page):
    out = []
    out += part_page(7)
    for f in (cap_preco, cap_tributos, cap_unit, cap_projecao, cap_bsc):
        out += f()
    out += part_page(8)
    for f in (cap_societario, cap_termos, cap_lgpd, cap_riscos):
        out += f()
    return out
