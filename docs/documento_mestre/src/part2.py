# -*- coding: utf-8 -*-
"""Parte II — Problema, Pesquisa e Mercado."""
import math
from doc import *
from theme import _ps
from diagrams import *


def wilson(k, n, z=1.96):
    p = k / n
    d = 1 + z * z / n
    c = p + z * z / (2 * n)
    a = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n))
    return (c - a) / d, (c + a) / d


def pct(x, d=1):
    return ("%." + str(d) + "f%%") % (x * 100) if False else (("%." + str(d) + "f") % (x * 100)).replace(".", ",") + "%"


def cap_problema():
    out = chapter("problema", [
        "Três falhas ocorrem em cada etapa da contratação: antes (seleção adversa), durante (evasão por bitributação de peças) e depois (risco moral e apagão técnico).",
        "Aplicativos de primeira geração vendem “moedas” e cobram 20%–30% sobre o total, confiscando até 50% da mão de obra de um serviço com peças.",
        "As alternativas atuais — indicação, WhatsApp, assistência de seguradora, empreiteira — não oferecem verificação, custódia e garantia ao mesmo tempo.",
    ])
    out.append(sec("problema", "O problema em uma frase"))
    out.append(callout("Declaração do problema", "Moradores não têm como saber quem está entrando em suas casas nem como se proteger se o serviço falhar; profissionais autônomos não têm como provar sua qualidade "
                       "e ainda são penalizados por plataformas que cobram por contatos e taxam as peças; e ninguém registra o que foi feito no imóvel.", "resumo"))
    out.append(sec("problema", "As três patologias do mercado"))
    out.append(P("A análise do fluxo completo de contratação mostra que o problema não é um só, mas três, e cada um acontece em um momento diferente:"))
    out.append(figure(PainSolutionMap([
        ("<b>1. Pré-contrato — Seleção adversa.</b> Sem verificação de identidade e de qualificação, bons especialistas e oportunistas parecem iguais.", "Ausência de biometria e de checagem documental bilateral; venda de moedas pune quem trabalha.", "<b>KYC 3D bilateral</b> (prova de vida, ID-1, face match) e score de reputação (RTS)."),
        ("<b>2. Transação — Evasão por bitributação.</b> Taxas de 20%–30% sobre o total confiscam a margem do técnico e empurram as partes para fora do app.", "Comissão linear incide também sobre peças compradas pelo técnico.", "<b>Smart Split</b>: taxa só sobre mão de obra; 0% em peças com NF-e; orçamento grátis."),
        ("<b>3. Pós-serviço — Risco moral e apagão técnico.</b> Vício oculto depois que o técnico sai e nenhum registro padronizado do que foi feito.", "Pagamento direto sem custódia; ausência de laudo conforme a ABNT NBR 5674.", "<b>Custódia + garantia de 3 camadas</b> e <b>Passaporte do Imóvel</b> com selo SHA-256."),
    ], height=330), "Mapa das três patologias do mercado e a resposta correspondente do Desperrengue"))
    out.append(sec("problema", "Quatro falhas dos aplicativos de primeira geração"))
    rows = [
        ["Venda de leads (“moedas”)", "O profissional compra pacotes antecipados só para desbloquear o contato de um cliente, sem garantia de fechar serviço.", "Mais de 65% dos leads pagos não convertem (estimativa do projeto, a confirmar)."],
        ["Insegurança domiciliar", "Sem prova de vida 3D e validação documental, qualquer pessoa pode entrar em um lar ou recriar perfil após um serviço mal feito.", "60,7% dos moradores entrevistados temem estranhos sem triagem."],
        ["Comissão linear sobre peças", "Cobrar 20%–30% do valor total, inclusive materiais, confisca a margem da mão de obra e induz o “acerto por fora”.", "Confisco efetivo de 35% a 50% da mão de obra (Figura 3)."],
        ["Desamparo pós-serviço", "Pagamento direto não deixa nada retido; vícios aparecem horas depois e não há laudo padronizado para vistoria ou seguro.", "Zero memória técnica predial."],
    ]
    out += table_with_caption("Falhas estruturais dos marketplaces de primeira geração", tbl([["Falha", "Como acontece", "Efeito medido ou estimado"]] + rows, [0.22, 0.46, 0.32], bold_first_col=True))
    out.append(sec("problema", "Quanto custa o problema: a matemática da taxa linear"))
    out.append(P("Considere um reparo elétrico com <b>R$ 200,00 de mão de obra</b> e <b>R$ 300,00 de peças</b> (total de R$ 500,00). Em um aplicativo que cobra 20% sobre o total, a plataforma retém R$ 100,00 — "
                 "ou seja, <b>50% de tudo o que o técnico ganhou com seu trabalho</b> (R$ 100 ÷ R$ 200). Quanto maior o valor das peças, pior o resultado para o profissional, como mostra o gráfico:"))
    out.append(figure(LineChart(["R$ 0", "R$ 100", "R$ 200", "R$ 300", "R$ 400", "R$ 500", "R$ 600"],
                                [("Desperrengue (0% em peças): R$ 170 fixos", [170] * 7, None, 2.2),
                                 ("App legado (20% sobre o total)", [160, 140, 120, 100, 80, 60, 40], (4, 3), 1.6)],
                                ymax=200, ytitle="Ganho líquido da mão de obra (R$)", xtitle="Valor das peças na ordem de serviço (mão de obra fixa em R$ 200)", yfmt="R$ %d", xfmt=str, height=250),
                      "Ganho líquido do profissional conforme o valor das peças (mão de obra de R$ 200)"))
    out.append(sec("problema", "As dores de cada ator"))
    rows = [
        ["Morador / cliente", "Medo de abrir a porta a desconhecidos; insegurança em pagar adiantado; desamparo se o defeito voltar; falta de laudo para imobiliária e seguro.", "Receber um profissional verificado, pagar com proteção e ter garantia e histórico."],
        ["Profissional / MEI", "Comprar moedas sem retorno; taxa sobre peças; deslocar sem saber se o cliente paga; falta de reconhecimento da qualidade.", "Orçar de graça, receber com certeza e construir reputação."],
        ["Imobiliária / condomínio / seguradora", "Conflitos de vistoria de saída; falta de comprovação de manutenção; portarias sem controle de prestadores.", "Laudos certificados e prestadores pré-auditados."],
        ["Plataforma (a própria empresa)", "Fraude e conluio contra o fundo; custo de verificação por bureau (R$ 2,50–6,80); risco fiscal de ser tributada sobre o valor bruto (GMV).", "Antifraude determinístico, KYC local e segregação contábil na fonte."],
    ]
    out += table_with_caption("Dores e necessidades por ator", tbl([["Ator", "Dor principal", "Necessidade"]] + rows, [0.22, 0.48, 0.30], bold_first_col=True))
    out.append(sec("problema", "As alternativas que existem hoje"))
    rows = [
        ["Indicação de vizinhos", "Confiança pessoal, sem custo.", "Sem garantia financeira nem técnica; depende da rede de cada um.", "78,6% dos moradores contratam assim."],
        ["Grupos de WhatsApp", "Rápido e familiar.", "Sem verificação, sem custódia, sem registro.", "17,9% dos moradores."],
        ["Apps de moedas e classificados", "Alcance e variedade.", "Cobram por lead, taxam peças, não garantem o serviço.", "Apenas 3,6% dos moradores os usam."],
        ["Assistência de seguradora", "Cobertura 24 h para sinistros.", "Escopo restrito, burocrático; serve a quem tem apólice.", "Seguro, porém lento."],
        ["Empreiteiras e reformas", "Garantia contratual em obras maiores.", "Caras e inadequadas para reparos pequenos e urgentes.", "Escopo e preço incompatíveis."],
    ]
    out += table_with_caption("Alternativas atuais e por que não resolvem", tbl([["Alternativa", "Ponto forte", "Limitação", "Evidência"]] + rows, [0.20, 0.22, 0.38, 0.20], bold_first_col=True))
    return out


def cap_pesquisa_plano():
    out = chapter("pesquisa_plano", [
        "Objetivo: confirmar, antes de construir, se o problema existe, quão forte é e se as duas pontas adeririam à solução.",
        "Método: descoberta de clientes no formato The Mom Test, com dois estratos — 28 moradores e 18 profissionais MEI (N = 46).",
        "A pesquisa serve para descobrir problemas (não para estimar proporções da população); limitações e pendências estão declaradas.",
    ])
    out.append(sec("pesquisa_plano", "Objetivo e questão central"))
    out.append(P("<b>Objetivo da pesquisa:</b> validar com evidência de campo as três hipóteses que sustentam o negócio — (a) moradores contratam na informalidade por insegurança, (b) profissionais rejeitam o modelo de moedas e "
                 "taxas sobre peças e (c) ambos adeririam a uma plataforma com identidade verificada, custódia e taxa sobre a mão de obra apenas."))
    out.append(P("<b>Questão central:</b> <i>as dores descritas nas três patologias (Cap. %d) são reais, frequentes e fortes o bastante para levar moradores e profissionais a mudar de comportamento?</i>" % CH_NUM["problema"]))
    out.append(sec("pesquisa_plano", "Problemática e hipóteses"))
    rows = [
        ["H1", "A maioria dos moradores contrata reparos na informalidade (indicação ou WhatsApp) e quase não usa aplicativos.", "Moradores"],
        ["H2", "Um grupo expressivo de moradores teme receber desconhecidos em casa sem triagem.", "Moradores"],
        ["H3", "Os profissionais rejeitam pagar antecipadamente por contatos sem garantia de fechamento.", "Profissionais"],
        ["H4", "Para boa parte dos profissionais, o ofício é a renda principal da família (a margem importa muito).", "Profissionais"],
        ["H5", "Se houver biometria prévia, custódia por PIN e taxa de 0% sobre peças, ambos os lados aderem.", "Ambos"],
    ]
    out += table_with_caption("Hipóteses testadas", tbl([["Código", "Hipótese", "Estrato"]] + rows, [0.10, 0.70, 0.20], bold_first_col=True))
    out.append(sec("pesquisa_plano", "Público-alvo e amostra"))
    out.append(tbl([
        ["Estrato", "Quem", "Amostra", "Papel na pesquisa"],
        ["A — Demanda", "Moradores urbanos (proprietários e locatários) que contratam reparos domésticos", "n1 = 28", "Medir hábito de contratação, medo e uso de apps."],
        ["B — Oferta", "Prestadores autônomos / MEIs de reparos e manutenção", "n2 = 18", "Medir rejeição a moedas, dependência de renda e margem."],
        ["Total", "Estratificada, bilateral", "N = 46", "Medir a adesão projetada à solução (H5)."],
    ], [0.17, 0.43, 0.12, 0.28], bold_first_col=True))
    out.append(sec("pesquisa_plano", "Método de levantamento de dados"))
    out.append(P("A pesquisa seguiu a lógica de <b>Customer Discovery</b> (descoberta de clientes, de Steve Blank) com entrevistas conduzidas segundo <b>The Mom Test</b> (Rob Fitzpatrick). "
                 "A ideia central do Mom Test é perguntar sobre o <b>comportamento passado</b> do entrevistado — “como você resolveu o último problema?” — e não pedir opiniões sobre a ideia, "
                 "evitando respostas educadas, porém falsas. Por isso as perguntas buscam fatos: onde procurou, quanto pagou, o que deu errado."))
    out.append(sec("pesquisa_plano", "Dimensões investigadas e perguntas-guia"))
    out.append(P("O repositório registra os <b>indicadores</b> obtidos; as perguntas abaixo são as <b>perguntas-guia correspondentes a cada indicador</b>, no estilo Mom Test. "
                 "O roteiro literal original deve ser anexado (Apêndice E)."))
    rows = [
        ["Canal de contratação", "Da última vez que precisou de um reparo em casa, como encontrou o profissional?", "Hábito informal: indicação / WhatsApp / aplicativo", "H1"],
        ["Confiança e segurança", "Alguma vez já hesitou em deixar um profissional entrar ou deixou de contratar por receio?", "Medo de desconhecidos sem triagem", "H2"],
        ["Modelo de moedas", "Já pagou (ou pagaria) para ter acesso ao contato de um cliente sem saber se fecharia o serviço?", "Rejeição a moedas / leads", "H3"],
        ["Dependência de renda", "O ofício é a principal fonte de renda da sua família?", "Renda principal", "H4"],
        ["Adesão à solução", "Com verificação prévia, pagamento só liberado por PIN e taxa de 0% em peças, você usaria?", "Adesão projetada", "H5"],
    ]
    out += table_with_caption("Do indicador à pergunta-guia", tbl([["Dimensão", "Pergunta-guia (estilo Mom Test)", "Indicador medido", "Hipótese"]] + rows, [0.17, 0.43, 0.28, 0.12], bold_first_col=True))
    out.append(sec("pesquisa_plano", "Procedimento e análise"))
    out.append(bullets([
        "Aplicação por estrato (moradores e profissionais), com registro de respostas por indicador.",
        "Análise por contagem simples e proporções dentro de cada estrato (k/n); a adesão é calculada sobre o total (N = 46).",
        "Neste documento acrescentamos o <b>intervalo de confiança de 95% (método de Wilson)</b> a cada proporção — cálculo derivado — para deixar explícita a incerteza de amostras pequenas.",
    ]))
    out.append(sec("pesquisa_plano", "Limitações e cuidados éticos"))
    out.append(callout("Atenção — o que a pesquisa pode e não pode afirmar", [
        "Com N = 46, a pesquisa é adequada para <b>descobrir e priorizar problemas</b>; não permite generalizar percentuais para toda a população brasileira.",
        "O repositório não registra o critério de seleção da amostra (conveniência, bola de neve etc.), o local e o período de aplicação — recomenda-se documentá-los.",
        "A taxa de “adesão projetada” (91,3%) é uma <b>intenção declarada</b>; a conversão real só será conhecida no piloto.",
        "Recomenda-se anexar o termo de consentimento (LGPD) e o roteiro de entrevistas.",
    ], "atencao"))
    return out


def cap_pesquisa_result():
    out = chapter("pesquisa_result", [
        "Seis indicadores confirmam as hipóteses: 96,4% de informalidade, 60,7% de medo, 100% de rejeição às moedas, 55,6% de dependência de renda e 91,3% de adesão projetada.",
        "Somente 3,6% dos moradores usam aplicativos de classificados: o mercado está aberto, mas ninguém o conquistou.",
        "Cada resultado já virou funcionalidade: KYC bilateral, orçamento grátis, taxa só sobre mão de obra, custódia e Passaporte.",
    ])
    out.append(sec("pesquisa_result", "Resultados em um gráfico"))
    out.append(figure(HBar([
        ("Prestadores que rejeitam pagar moedas ou leads antecipados (n2 = 18)", 100.0, "(18/18)", 3),
        ("Moradores que contratam na informalidade, por indicação ou WhatsApp (n1 = 28)", 96.4, "(27/28)", 4),
        ("Adesão validada com biometria e garantia real (N = 46)", 91.3, "(42/46)", 5),
        ("Moradores com medo de receber desconhecidos sem triagem (n1 = 28)", 60.7, "(17/28)", 4),
        ("Prestadores com o ofício como renda principal da família (n2 = 18)", 55.6, "(10/18)", 5),
        ("Moradores que usam aplicativos tradicionais de classificados (n1 = 28)", 3.6, "(1/28)", 1),
    ], label_w=0.47, bar_h=18, gap=30), "Resultados da pesquisa de campo bilateral (N = 46)"))
    out.append(sec("pesquisa_result", "Tabela de resultados com margem de incerteza"))
    data = [("Informalidade (moradores)", 27, 28, "H1"), ("Medo de desconhecidos (moradores)", 17, 28, "H2"), ("Rejeição a moedas (profissionais)", 18, 18, "H3"),
            ("Ofício como renda principal (profissionais)", 10, 18, "H4"), ("Adesão projetada (total)", 42, 46, "H5"), ("Uso de apps de classificados (moradores)", 1, 28, "—")]
    rows = []
    for name, k, n, h in data:
        lo, hi = wilson(k, n)
        rows.append([name, "%d / %d" % (k, n), pct(k / n), "%s a %s" % (pct(lo), pct(hi)), h])
    out += table_with_caption("Indicadores, proporções e intervalo de confiança de 95% (Wilson; cálculo derivado)", tbl([["Indicador", "k / n", "Proporção", "IC 95%", "Hipótese"]] + rows, [0.38, 0.12, 0.14, 0.24, 0.12], align=["L", "C", "C", "C", "C"], bold_first_col=True))
    out.append(P("<b>Como ler:</b> mesmo no pior caso do intervalo, os resultados sustentam as hipóteses — por exemplo, a informalidade entre os moradores seria de pelo menos 82% e a rejeição às moedas entre os profissionais, de pelo menos 82%. "
                 "O medo de desconhecidos (60,7%) é o indicador mais incerto, com faixa entre 41% e 77%."))
    out.append(sec("pesquisa_result", "Perfil dos respondentes e como contratam hoje"))
    out.append(tbl([
        ["Canal usado pelos moradores", "Moradores (n1 = 28)", "Proporção"],
        ["Indicação de conhecidos", "22", "78,6%"],
        ["Grupos de WhatsApp", "5", "17,9%"],
        ["Aplicativos tradicionais de classificados", "1", "3,6%"],
        ["Total", "28", "100,0%"],
    ], [0.55, 0.25, 0.20], align=["L", "C", "C"], bold_first_col=True))
    out.append(sp(6))
    out.append(sec("pesquisa_result", "Leitura dos resultados: o que cada achado significa"))
    rows = [
        ["H1 confirmada", "O mercado é quase todo informal: o aplicativo precisa competir com a confiança pessoal, não com outros apps.", "Confiança verificável (KYC, reputação, laudo)."],
        ["H2 confirmada (parcial)", "O medo existe em mais da metade dos moradores. É a principal barreira a vencer no lado da demanda.", "KYC bilateral, endereço protegido, PIN presencial."],
        ["H3 confirmada", "Unanimidade contra moedas: o modelo atual dos concorrentes afasta o profissional.", "Orçamento 100% gratuito."],
        ["H4 confirmada", "Mais da metade vive do ofício: cada ponto percentual de taxa pesa na renda da família.", "Taxa só sobre mão de obra; 0% sobre peças."],
        ["H5 confirmada (intenção)", "Alta intenção de adesão com os atributos do Desperrengue — a conversão real será medida no piloto.", "Piloto de 90 dias e experimentos de validação."],
        ["Achado extra", "Apenas 3,6% usam apps: nenhum concorrente conquistou a confiança do morador.", "Oportunidade de posicionamento (Cap. %d)." % CH_NUM["solucao"]],
    ]
    out += table_with_caption("Resultados, interpretação e consequência para o produto", tbl([["Resultado", "O que significa", "Resposta no produto"]] + rows, [0.20, 0.52, 0.28], bold_first_col=True))
    out.append(callout("Limitação", "Os números acima vêm da apresentação acadêmica v2.36.0 do projeto. As respostas individuais não estão no repositório; ao anexá-las, será possível detalhar o perfil de idade, ocupação e tempo de ofício dos respondentes.", "premissa"))
    return out


def cap_publico():
    out = chapter("publico", [
        "Três públicos: moradores urbanos (demanda), profissionais de 33 categorias (oferta) e instituições (imobiliárias, condomínios e seguradoras).",
        "Os early adopters são técnicos certificados avessos às moedas e condomínios que querem prestadores pré-auditados.",
        "Três personas guiam o produto: Mariana (cliente), Carlos Eduardo (profissional) e o motor autônomo + CEO (governança).",
    ])
    out.append(sec("publico", "Os três segmentos"))
    rows = [
        ["1. Demanda B2C — Contratantes", "Proprietários e locatários urbanos de 25 a 55 anos, síndicos e famílias com alta bancarização Pix, que buscam reparos urgentes (menos de 60 s para abrir o pedido) ou preventivos com garantia real.", "Medo de estranhos, falta de garantia, necessidade de laudo."],
        ["2. Oferta B2C — Especialistas", "Eletricistas NR-10, encanadores, técnicos de ar-condicionado, chaveiros, serralheiros, montadores e demais 33 categorias, MEI ou autônomos (o Brasil tem ~15,7 milhões de MEIs ativos).", "Saturação de moedas, taxa sobre peças, calote."],
        ["3. Institucional B2B — Expansão", "Imobiliárias (laudos de vistoria, Lei nº 8.245/91), administradoras de condomínios (portaria biométrica) e seguradoras residenciais.", "Conflitos de vistoria, comprovação de manutenção, sinistros."],
    ]
    out += table_with_caption("Segmentos de clientes", tbl([["Segmento", "Quem são", "Principais dores"]] + rows, [0.22, 0.52, 0.26], bold_first_col=True))
    out.append(sec("publico", "Early adopters e critérios de priorização"))
    out.append(bullets([
        "<b>Técnicos certificados</b> (NR-10, SENAI, CREA, CFT) que rejeitam pagar moedas — ganham +20 pontos de reputação por certificação e prioridade na cascata de chamados.",
        "<b>Condomínios residenciais</b> horizontais e verticais que desejam cadastro pré-auditado de prestadores e controle de acesso.",
        "<b>Moradores de cidades médias</b> (acima de 150 mil habitantes) com alto uso de Pix, a começar por Poços de Caldas — MG.",
    ]))
    out.append(P("<b>Por que começar por condomínios e por Poços de Caldas?</b> Densidade. Para responder em menos de 60 segundos é preciso ter profissionais perto; condomínios concentram muitos "
                 "moradores em pequenas áreas e síndicos funcionam como porta de entrada confiável (estratégia de conversão regional do SWOT, Cap. %d)." % CH_NUM["ambientes"]))
    out.append(CondPageBreak(200))
    out.append(sec("publico", "Persona P-01 — Mariana, a moradora que precisa de segurança"))
    out.append(persona_card("P-01 · CLIENTE / MORADORA", "Mariana, 34 anos", "Analista sênior, trabalho híbrido, mora em apartamento urbano (proprietária ou locatária). Rotina intensa; resolve tudo pelo celular e paga por Pix.",
                            ["Resolver um problema doméstico rápido, sem expor a família a riscos.", "Ter um responsável se o defeito voltar.", "Comprovar manutenções para a imobiliária ou a seguradora."],
                            ["Medo de abrir a porta a desconhecidos sem verificação real.", "Desamparo se o defeito voltar depois do pagamento por Pix.", "Falta de laudos técnicos para vistoria imobiliária (Lei 8.245/91)."],
                            ["Abertura do pedido por voz em menos de 60 s.", "Profissional verificado e endereço protegido até o dia do serviço.", "Pagamento liberado por PIN de 4 dígitos; garantia de 90 dias; Passaporte ABNT."]))
    out.append(CondPageBreak(200))
    out.append(sec("publico", "Persona P-02 — Carlos Eduardo, o profissional que quer trabalhar sem ser penalizado"))
    out.append(persona_card("P-02 · PROFISSIONAL TÉCNICO", "Carlos Eduardo, 38 anos", "Eletricista NR-10 e técnico de ar-condicionado, 12 anos de experiência, MEI regularizado. O ofício sustenta a família.",
                            ["Fechar mais serviços, sem pagar para orçar.", "Receber com certeza e sem esperar muito.", "Ser reconhecido pela qualidade do trabalho."],
                            ["Comprar “moedas” sem saber se o cliente responderá.", "Pagar 20%–30% de taxa sobre peças que apenas repassa.", "Deslocar-se sem garantia de que o cliente tem saldo para pagar."],
                            ["Orçamento de R$ 0; 0% de taxa sobre peças com NF-e.", "Escrow de 100% antes de iniciar o serviço (zero calote).", "PIX D+0 por mérito (reputação RTS ≥ 85) e prioridade na cascata."]))
    out.append(CondPageBreak(200))
    out.append(sec("publico", "Persona P-03 — O motor autônomo e o CEO (governança)"))
    out.append(persona_card("P-03 · GOVERNANÇA E CEO", "Motor autônomo + Cockpit do CEO", "Subsistema de auditoria zero-trust (KYC, escrow, mediação assíncrona) e cockpit soberano do sócio único em aplicativo isolado.",
                            ["Escalar a verificação de identidade sem custo por cadastro.", "Evitar erro contábil entre GMV e receita tributável.", "Gerir o negócio em tempo real sem expor área administrativa."],
                            ["Custo de R$ 2,50–6,80 por cadastro em bureaus.", "Conluio triplo, foto reciclada e GPS falso.", "Risco de tributar o volume bruto em vez da comissão."],
                            ["KYC no aparelho a R$ 0,00; hash perceptual O(1); grafo zero-vínculo.", "Fila com SKIP LOCKED sem deadlocks.", "Pacote mensal assinado (SHA-256) para o contador."]))
    out.append(sec("publico", "Cenário de uso ilustrativo"))
    out.append(callout("Cenário (ilustrativo, elaborado para este documento)", "Sexta, 19h: o chuveiro de Mariana solta faíscas. Ela abre o app, toca em Elétrica e dita o problema em 20 segundos; a IA pergunta a voltagem e mostra o guia “desligue o disjuntor geral”. "
                       "O mapa mostra três eletricistas verificados (1º, 2º, 3º). Ela escolhe Carlos Eduardo, que já enviou um orçamento gratuito separando R$ 150 de mão de obra e R$ 90 de disjuntor com nota fiscal. "
                       "Mariana paga por Pix: o dinheiro fica retido. No sábado, Carlos chega (check-in por GPS), fotografa antes e depois e Mariana, satisfeita, informa o PIN de 4 dígitos. "
                       "Em segundos o pagamento é liberado conforme o nível dele; a garantia de 90 dias começa a contar e o Passaporte da casa ganha mais um registro.", "exemplo"))
    return out


def persona_card(code, name, ctx, tasks, pains, gains):
    st_h = _ps("ph", fontName="Body-Bold", fontSize=9, leading=11, textColor=BLACK, spaceAfter=0)
    st_n = _ps("pn", fontName="Body-Bold", fontSize=13, leading=16, spaceAfter=2)
    head = Table([[Paragraph(code, st_h)]], colWidths=[CONTENT_W])
    head.setStyle(TableStyle([("BACKGROUND", (0, 0), (-1, -1), WHITE), ("BOX", (0, 0), (-1, -1), 1.1, BLACK), ("TOPPADDING", (0, 0), (-1, -1), 4), ("BOTTOMPADDING", (0, 0), (-1, -1), 4), ("LEFTPADDING", (0, 0), (-1, -1), 8)]))
    ident = [Paragraph(name, st_n), Paragraph(ctx, S["tc"])]
    def col(title, items):
        return [Paragraph("<b>%s</b>" % title, _ps("pt", fontName="Body-Bold", fontSize=9.3, leading=12, textColor=MID, spaceAfter=3)),
                bullets(items, style="tc", left=10)]
    body = Table([[ident, "", ""], [col("OBJETIVOS / TAREFAS", tasks), col("DORES", pains), col("GANHOS NO APP", gains)]],
                 colWidths=[CONTENT_W / 3] * 3)
    body.setStyle(TableStyle([("SPAN", (0, 0), (-1, 0)), ("BOX", (0, 0), (-1, -1), 0.9, DARK), ("VALIGN", (0, 0), (-1, -1), "TOP"),
                              ("LINEBELOW", (0, 0), (-1, 0), 0.5, RULE), ("LINEAFTER", (0, 1), (1, 1), 0.4, RULE),
                              ("BACKGROUND", (0, 0), (-1, 0), PALE), ("LEFTPADDING", (0, 0), (-1, -1), 8), ("RIGHTPADDING", (0, 0), (-1, -1), 6),
                              ("TOPPADDING", (0, 0), (-1, -1), 6), ("BOTTOMPADDING", (0, 0), (-1, -1), 6)]))
    return KeepTogether([head, body, Spacer(1, 10)])


def empathy_map(name, sub, quads):
    """quads: dict com chaves pensa, ve, ouve, faz, dores, ganhos -> listas"""
    def cell(title, items, dark=False):
        col = [Paragraph("<b>%s</b>" % title, _ps("et", fontName="Body-Bold", fontSize=9.3, leading=12, textColor=MID, spaceAfter=3)),
               bullets(items, style="tc", left=10)]
        return col
    head = [Paragraph("<b>%s</b>  ·  %s" % (name, sub), _ps("eh", fontName="Body-Bold", fontSize=11, leading=14, textColor=BLACK, alignment=TA_CENTER, spaceAfter=0)), ""]
    rows = [head,
            [cell("O QUE PENSA E SENTE", quads["pensa"]), cell("O QUE VÊ", quads["ve"])],
            [cell("O QUE OUVE", quads["ouve"]), cell("O QUE FALA E FAZ", quads["faz"])],
            [cell("DORES", quads["dores"]), cell("GANHOS (necessidades e desejos)", quads["ganhos"])]]
    t = Table(rows, colWidths=[CONTENT_W / 2] * 2)
    t.setStyle(TableStyle([("SPAN", (0, 0), (-1, 0)), ("BACKGROUND", (0, 0), (-1, 0), WHITE), ("LINEBELOW", (0, 0), (-1, 0), 1.2, BLACK), ("BOX", (0, 0), (-1, -1), 1, DARK),
                           ("INNERGRID", (0, 1), (-1, -1), 0.6, RULE), ("VALIGN", (0, 0), (-1, -1), "TOP"),
                           ("BACKGROUND", (0, 3), (0, 3), PALE), ("BACKGROUND", (1, 3), (1, 3), ZEBRA),
                           ("LEFTPADDING", (0, 0), (-1, -1), 8), ("RIGHTPADDING", (0, 0), (-1, -1), 6),
                           ("TOPPADDING", (0, 0), (-1, -1), 6), ("BOTTOMPADDING", (0, 0), (-1, -1), 6)]))
    return t


def cap_empatia():
    out = chapter("empatia", [
        "O mapa de empatia organiza o que cada persona pensa e sente, vê, ouve, fala e faz, além de suas dores e ganhos.",
        "Para Mariana, o centro é a segurança; para Carlos Eduardo, é a justiça econômica.",
        "Os quadrantes “vê” e “ouve” são inferências a partir dos hábitos medidos e devem ser aprofundados em entrevistas.",
    ])
    out.append(sec("empatia", "Como ler o mapa de empatia"))
    out.append(P("O mapa de empatia é uma ferramenta para <b>entrar na pele</b> do usuário. Ele tem seis campos: o que a pessoa <b>pensa e sente</b> (preocupações e aspirações), o que <b>vê</b> (ambiente e concorrentes), "
                 "o que <b>ouve</b> (amigos, mídia, influências), o que <b>fala e faz</b> (atitudes), suas <b>dores</b> (medos, frustrações, obstáculos) e seus <b>ganhos</b> (desejos e necessidades). "
                 "Os mapas abaixo foram construídos sobre as personas do %s e sobre os indicadores da pesquisa (%s)." % (R("publico"), R("pesquisa_result"))))
    out.append(sec("empatia", "Mapa de empatia — Mariana (cliente)"))
    out.append(KeepTogether(empathy_map("Mariana, 34 anos", "moradora urbana", dict(
        pensa=["“E se essa pessoa for alguém perigoso dentro da minha casa?”", "“Se estragar de novo, quem resolve depois que eu pagar?”", "Preocupação com o patrimônio e com a segurança de quem mora com ela."],
        ve=["Recomendações em grupos de WhatsApp do condomínio.", "Técnicos desconhecidos na portaria.", "Imobiliária exigindo laudo na vistoria de saída."],
        ouve=["“Chama o fulano que já fez no meu prédio” (78,6% contratam por indicação).", "Histórias de golpes e serviços mal feitos.", "Vizinhos reclamando de taxas dos apps."],
        faz=["Pergunta no grupo antes de contratar.", "Hesita em abrir a porta; acompanha o serviço.", "Paga por Pix e guarda o comprovante."],
        dores=["Medo de estranhos sem triagem (60,7%).", "Desamparo pós-serviço e pagamento sem proteção.", "Não sabe o nome técnico das peças; falta de laudo."],
        ganhos=["Profissional verificado na porta; endereço protegido.", "Pagamento só liberado com o PIN dela; garantia de 90 dias.", "Pedido por voz em menos de 60 s e Passaporte do imóvel."]))))
    out.append(sp(10))
    out.append(CondPageBreak(330))
    out.append(sec("empatia", "Mapa de empatia — Carlos Eduardo (profissional)"))
    out.append(KeepTogether(empathy_map("Carlos Eduardo, 38 anos", "eletricista e técnico de ar-condicionado, MEI", dict(
        pensa=["“Pagar para orçar sem saber se fecho é prejuízo.”", "Orgulho do ofício; medo de calote.", "O sustento da família depende do trabalho (55,6%)."],
        ve=["Colegas comprando moedas e perdendo dinheiro.", "Clientes que somem depois do orçamento.", "Margem consumida pela taxa sobre as peças."],
        ouve=["“Fecha por fora que sai mais barato.”", "Clientes pedindo desconto; colegas reclamando de taxas.", "Indicações de quem confia no trabalho dele."],
        faz=["Negocia por WhatsApp e orça de graça quando pode.", "Compra peças e repassa ao cliente.", "Desloca-se sem garantia de pagamento; emite recibo MEI."],
        dores=["Moedas sem garantia (100% rejeitam).", "20%–30% de taxa sobre peças que só repassa.", "Calote e demora para receber."],
        ganhos=["Orçamento de R$ 0 e 0% sobre peças com NF-e.", "100% do valor retido antes de começar; PIX D+0 por mérito.", "Reputação visível: RTS, medalhas e portfólio."]))))
    out.append(sp(10))
    out.append(sec("empatia", "Insights que o mapa trouxe ao produto"))
    out.append(tbl([
        ["Insight", "Decisão de produto"],
        ["A confiança vem de fatos verificáveis, não de promessas.", "Selo de identidade verificada, histórico RTS visível e laudo assinado."],
        ["O morador quer controlar o momento do pagamento.", "PIN presencial de 4 dígitos entregue por ele após conferir o serviço."],
        ["O profissional vê a taxa sobre peças como injustiça.", "Taxa de 0% sobre peças com nota fiscal."],
        ["O “acerto por fora” nasce de incentivo econômico.", "Tornar permanecer no app mais vantajoso (garantia, escrow, reputação)."],
        ["Linguagem técnica afasta o morador.", "Triagem por voz e foto com IA e perguntas em linguagem simples."],
    ], [0.52, 0.48], bold_first_col=True))
    return out


def cap_mercado():
    out = chapter("mercado", [
        "TAM de R$ 142,8 bi/ano, SAM de R$ 38,4 bi/ano e SOM de R$ 45,6 mi/ano em 36 meses (0,12% do SAM).",
        "O Brasil tem 72,4 milhões de domicílios (IBGE); só Poços de Caldas tem cerca de 63 mil domicílios ocupados.",
        "A meta exige 25 polos urbanos e cerca de 475 serviços/mês por polo, quase o dobro do volume do mês 12 do piloto.",
    ])
    out.append(sec("mercado", "O dimensionamento: TAM, SAM e SOM"))
    out.append(P("<b>TAM</b> (<i>Total Addressable Market</i>) é o mercado total; <b>SAM</b> (<i>Serviceable Available Market</i>) é a parte que o produto consegue atender; <b>SOM</b> (<i>Serviceable Obtainable Market</i>) é a fatia que "
                 "a empresa pode realisticamente conquistar em determinado prazo."))
    out.append(figure(TamSamSom(), "Dimensionamento do mercado do Desperrengue (TAM, SAM e SOM)"))
    rows = [
        ["TAM — Brasil", "42,0 mi de domicílios × R$ 3.400/ano", "R$ 142,8 bi/ano", "Receita potencial da plataforma: R$ 13,26 bi"],
        ["SAM — Digital Pix", "19,2 mi de domicílios (cidades acima de 150 mil hab. e Pix) × R$ 320 × 6,25 serviços/ano (= R$ 2.000/ano)", "R$ 38,4 bi/ano", "Receita potencial: R$ 3,56 bi"],
        ["SOM — 36 meses", "25 polos urbanos × ~5.700 serviços/ano × ticket R$ 320 (142,5 mil OS/ano)", "R$ 45,6 mi/ano (≈ 0,12% do SAM)", "Receita líquida: R$ 4,23 mi/ano"],
    ]
    out += table_with_caption("Premissas e resultados do dimensionamento (fonte: apresentação v2.36.0; conferido aritmeticamente)", tbl([["Camada", "Cálculo", "Resultado", "Observação"]] + rows, [0.15, 0.40, 0.21, 0.24], bold_first_col=True))
    out.append(callout("Premissa a validar", "O gasto médio de R$ 3.400/ano por domicílio, o ticket de R$ 320 e a frequência de 6,25 serviços/ano são premissas do projeto (atribuídas a IBGE, ANAMACO e SEBRAE). "
                       "Só o número de domicílios foi confirmado em fonte pública neste documento (72,4 milhões, IBGE). Recomenda-se citar a fonte primária de cada premissa antes de usá-las em apresentações a investidores.", "premissa"))
    out.append(sec("mercado", "Oportunidade de mercado: por que agora"))
    out.append(bullets([
        "<b>Demanda inelástica e crescente:</b> o número de domicílios ocupados cresceu 26% entre 2010 e 2022 (57,3 mi → 72,4 mi), mais rápido que a população (6,5%) — mais casas, mais manutenção.",
        "<b>Mercado vazio de confiança:</b> apenas 3,6% dos moradores entrevistados usam aplicativos; 96,4% estão na informalidade.",
        "<b>Insatisfação do lado da oferta:</b> 100% dos profissionais entrevistados rejeitam o modelo de moedas.",
        "<b>Digitalização de vistorias e seguros:</b> laudos certificados (Lei do Inquilinato e seguros residenciais) abrem receita B2B recorrente.",
        "<b>Infraestrutura de pagamentos:</b> o Pix tornou viável custódia, split e liquidação instantânea a baixo custo.",
    ]))
    out.append(sec("mercado", "Potencial de crescimento: do polo ao país"))
    out.append(P("A estratégia de expansão é em <b>ondas hiperlocais</b>: um polo por vez, começando pela cidade-base. Cada polo adicional reaproveita o mesmo software, contratos e motor antifraude."))
    rows = [
        ["Ano 1 (cenário Lean)", "Poços de Caldas (MG)", "1.445 serviços · GMV de R$ 260,1 mil", "Validar o modelo e fechar o equilíbrio."],
        ["Ano 2–3 (cenário Ideal)", "25 polos urbanos", "142.500 serviços/ano · GMV de R$ 45,6 mi", "Escala B2C + B2B; Open Finance e SERPRO."],
        ["Longo prazo (visão)", "América Latina", "Padrão de manutenção residencial", "Passaporte como padrão em imobiliárias e seguradoras."],
    ]
    out += table_with_caption("Trajetória de crescimento prevista", tbl([["Horizonte", "Alcance", "Escala", "Marco"]] + rows, [0.22, 0.22, 0.30, 0.26], bold_first_col=True))
    out.append(sec("mercado", "Mercado local: Poços de Caldas (cálculo derivado)"))
    out.append(P("Dados do Censo 2022 (IBGE): Poços de Caldas tem <b>163.742 habitantes</b> e cerca de <b>63,1 mil domicílios particulares ocupados</b>, com média de 2,6 moradores por domicílio. "
                 "Aplicando a premissa de gasto do projeto (R$ 3.400/ano), o potencial anual de gasto com reparos e manutenção na cidade seria de ≈ <b>R$ 214,6 milhões</b> (63.132 × R$ 3.400)."))
    out.append(tbl([
        ["Indicador (cálculo derivado)", "Valor"],
        ["Potencial de gasto local por ano (63.132 domicílios × R$ 3.400)", "≈ R$ 214,6 milhões"],
        ["GMV do ano 1 (cenário Lean)", "R$ 260,1 mil"],
        ["Participação do ano 1 sobre o potencial local", "≈ 0,12%"],
        ["Meta de GMV por polo no SOM (R$ 45,6 mi ÷ 25)", "≈ R$ 1,82 milhão/ano"],
        ["Meta por polo sobre o potencial de uma cidade do porte de Poços", "≈ 0,85%"],
        ["Serviços por polo no SOM (142.500 ÷ 25)", "5.700/ano ≈ 475/mês"],
        ["Volume do mês 12 do piloto", "250 serviços/mês (≈ 53% da meta por polo)"],
    ], [0.68, 0.32], bold_first_col=True))
    out.append(callout("Leitura crítica", "O ano 1 exige apenas ≈ 0,12% do potencial da cidade-base — o plano é modesto em participação. Já a meta de 36 meses pede que cada polo chegue a ~475 serviços/mês, "
                       "quase o dobro do volume do mês 12 do piloto. A expansão, portanto, depende de que o primeiro polo prove o ganho de escala antes de abrir os demais.", "atencao"))
    out.append(sec("mercado", "Fontes e nível de confiança dos dados de mercado"))
    rows = [
        ["72,4 mi de domicílios particulares permanentes ocupados", "IBGE — Censo Demográfico 2022", "Alto (confirmado em pesquisa)"],
        ["Poços de Caldas: 163.742 hab.; ~63,1 mil domicílios", "IBGE — Censo 2022 (via fontes secundárias)", "Médio-alto (conferir tabela primária SIDRA)"],
        ["~15,7 mi de MEIs ativos", "Receita Federal / Sebrae (valor varia por mês)", "Médio (ordem de grandeza)"],
        ["Gasto médio de R$ 3.400/ano; ticket R$ 320; 6,25 serviços/ano", "Premissas do projeto (atribuídas a ANAMACO / SEBRAE)", "Baixo-médio (validar)"],
        ["19,2 mi de domicílios no SAM", "Premissa do projeto (cidades acima de 150 mil hab. + Pix)", "Médio (replicar filtro com dados do IBGE)"],
    ]
    out += table_with_caption("Origem e confiabilidade dos dados de mercado", tbl([["Dado", "Fonte", "Confiança"]] + rows, [0.46, 0.34, 0.20], bold_first_col=True))
    return out
