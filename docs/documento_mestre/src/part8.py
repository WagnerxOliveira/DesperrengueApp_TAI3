# -*- coding: utf-8 -*-
"""Apêndices A a F."""
import io
import re
from doc import *
from theme import _ps
from diagrams import *
from part6 import CLIENT_CLAUSES, PROVIDER_CLAUSES


def app_head(letter, title, key):
    out = [newpage()]
    out.append(Paragraph("APÊNDICE %s" % letter, S["h1label"]))
    out.append(Head(title, 0, key, plain="Apêndice %s — %s" % (letter, title), style="h1", label="Apêndice %s · %s" % (letter, title)))
    out.append(Rule(thickness=1.6, space=3))
    out.append(Spacer(1, 6))
    return out


def app_divider():
    out = [NextPageTemplate("part"), newpage(), Spacer(1, 5.2 * cm)]
    out.append(Paragraph("APÊNDICES", _ps("pl2", fontName="Body-Bold", fontSize=16, leading=20, textColor=MID)))
    out.append(Head("Apêndices", 0, "part_APP", plain="APÊNDICES", style=_ps("pt2", fontName="Body-Bold", fontSize=34, leading=39, spaceAfter=14), label="Apêndices"))
    out.append(Rule(width=5 * cm, thickness=3, space=2))
    out.append(Spacer(1, 10))
    out.append(Paragraph("Textos integrais, glossário, rastreabilidade com as rubricas de avaliação, pendências e fontes.", _ps("pd2", fontSize=14, leading=20, textColor=DARK, spaceAfter=18)))
    for t in ("A.  Termos de Uso e Proteção do Cliente (texto integral)", "B.  Termos de Parceria do Profissional e Cláusula-Mandato (texto integral)", "C.  Glossário",
              "D.  Matriz de rastreabilidade com as rubricas de avaliação", "E.  Pendências, premissas e divergências", "F.  Fontes e referências"):
        out.append(Paragraph(t, _ps("pc2", fontSize=11.5, leading=16, spaceAfter=2)))
    out.append(NextPageTemplate("main"))
    return out


def _clauses(clauses, version):
    out = []
    out.append(P("Versão vigente: <b>%s</b>. Texto extraído integralmente do serviço de mandato legal do aplicativo (<font name='Mono'>legal_mandate_service.dart</font>); o selo SHA-256 é gerado a partir deste texto no aplicativo." % version, "small"))
    out.append(sp(4))
    st_t = _ps("ct", fontName="Body-Bold", fontSize=10.5, leading=14, spaceBefore=6, spaceAfter=2)
    st_b = _ps("cb", fontSize=10, leading=14.2, spaceAfter=6, alignment=4)
    for title, body in clauses:
        out.append(KeepTogether([Paragraph(title, st_t), Paragraph(body, st_b)]))
    return out


def _md_to_flow(path):
    t = io.open(path, encoding="utf-8").read()
    out = []
    st_h = _ps("mh", fontName="Body-Bold", fontSize=11, leading=14.5, spaceBefore=8, spaceAfter=3)
    st_p = _ps("mp", fontSize=10, leading=14.2, spaceAfter=5, alignment=4)
    started = False
    for ln in t.splitlines():
        s = ln.strip()
        if s.startswith("## Texto Normativo"):
            started = True
            continue
        if not started or not s or s.startswith("---"):
            continue
        s = s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
        s = re.sub(r"\*\*(.+?)\*\*", r"<b>\1</b>", s)
        s = re.sub(r"\*(.+?)\*", r"<i>\1</i>", s)
        s = re.sub(r"`(.+?)`", r"<font name='Mono'>\1</font>", s)
        s = s.replace("\\$", "$")
        if s.startswith("####") or s.startswith("###"):
            out.append(Paragraph(re.sub(r"^#+\s*", "", s), st_h))
        elif s.startswith("- "):
            out.append(Paragraph("• " + s[2:], _ps("mb", fontSize=10, leading=14, leftIndent=14, firstLineIndent=-8, spaceAfter=3, alignment=4)))
        else:
            out.append(Paragraph(s, st_p))
    return out


def apendice_a():
    out = app_head("A", "Termos de Uso e Proteção do Cliente Desperrengue", "app_A")
    out += _clauses(CLIENT_CLAUSES, "2026.11-CLIENT-V3 (12 cláusulas)")
    return out


def apendice_b():
    out = app_head("B", "Termos de Parceria do Profissional e Cláusula-Mandato", "app_B")
    out.append(h3("B.1  Termos de Parceria e Cláusula-Mandato do Profissional"))
    out += _clauses(PROVIDER_CLAUSES, "2026.11-PROVIDER-V3 (13 cláusulas)")
    out.append(h3("B.2  Seção especial — Mandato mercantil de liquidação, Smart Split, fundo garantidor e reembolso de insumos"))
    out.append(P("Texto normativo integrado aos Termos de Uso (arquivo <font name='Mono'>docs/juridico_e_contabil_slu/02_CLAUSULA_MANDATO_TERMOS_DE_USO_ART_653_CC.md</font>).", "small"))
    out += _md_to_flow(r"c:\00_Desperrengue\docs\juridico_e_contabil_slu\02_CLAUSULA_MANDATO_TERMOS_DE_USO_ART_653_CC.md")
    return out


def apendice_c():
    out = app_head("C", "Glossário", "app_C")
    terms = [
        ("ABNT NBR 5674", "Norma brasileira de manutenção de edificações; base do Passaporte do imóvel."),
        ("ADR", "Architecture Decision Record: registro de uma decisão de arquitetura com contexto, alternativas e consequências."),
        ("Agente (CPC 47)", "Quem intermedeia sem controlar o serviço nem o preço; só a comissão é sua receita. O oposto é o “principal”."),
        ("Anexo III do Simples", "Tabela do Simples Nacional aplicável a certos serviços; alíquota inicial de 6% até R$ 180 mil de receita em 12 meses."),
        ("AAB / APK", "Formatos de pacote de aplicativo Android (Google Play / instalação direta)."),
        ("BIGINT (centavos)", "Número inteiro grande; o dinheiro é guardado em centavos para evitar erros de arredondamento."),
        ("BMC", "Business Model Canvas: quadro de 9 blocos que descreve um modelo de negócio."),
        ("BSC", "Balanced Scorecard: painel com indicadores em 4 perspectivas (financeira, cliente, processos, aprendizado)."),
        ("CAC", "Custo de aquisição de cliente."),
        ("Carve-out", "Parcela separada automaticamente (1,5% da mão de obra) para o Fundo de Garantia."),
        ("Clawback", "Recuperação do valor de um infrator, descontando de saldos atuais ou futuros."),
        ("CNAE", "Classificação Nacional de Atividades Econômicas."),
        ("Concierge", "Técnica de validação em que o serviço é entregue manualmente para aprender antes de automatizar."),
        ("CPC 47 / NBC TG 47", "Norma contábil de receita de contrato com cliente (equivale ao IFRS 15)."),
        ("Custódia (escrow)", "Retenção do pagamento em conta segregada até a aprovação do serviço."),
        ("D+N", "Prazo em dias para liberar o dinheiro (D+0 imediato; D+2, D+5, D+7 conforme a reputação)."),
        ("DAS", "Documento de Arrecadação do Simples Nacional."),
        ("dHash", "Hash perceptual de 64 bits que identifica fotos parecidas; usado para barrar fotos repetidas."),
        ("DPO", "Encarregado de proteção de dados (LGPD)."),
        ("Dual-APK", "Dois aplicativos separados: o público e o do CEO, isolados fisicamente."),
        ("EXIF", "Metadados de uma foto (local, data, aparelho); removidos antes do envio."),
        ("Face match", "Comparação entre a selfie e a foto do documento."),
        ("Fator R", "Relação entre folha de pagamento e receita que pode mudar o anexo do Simples."),
        ("Geo-lock", "Trava que oculta o endereço exato até o dia do serviço."),
        ("GMV", "Volume bruto transacionado (mão de obra + peças)."),
        ("HMAC-SHA256", "Técnica criptográfica usada para deslocar o ponto do endereço de forma segura."),
        ("Isolate", "Fio de execução do Flutter que roda tarefas pesadas sem travar a tela."),
        ("KYC", "Know Your Customer: verificação de identidade."),
        ("Lean Canvas", "Quadro de 9 blocos focado em problema, solução e métricas."),
        ("Liveness (prova de vida)", "Teste que confirma que há uma pessoa real diante da câmera."),
        ("LTV", "Valor vitalício líquido de um cliente."),
        ("Mágico de Oz", "Técnica de validação em que o usuário acredita que o sistema é automático, mas há pessoas por trás."),
        ("MEI", "Microempreendedor Individual."),
        ("Mom Test", "Método de entrevista que pergunta sobre fatos passados em vez de opiniões."),
        ("MVP", "Produto mínimo viável."),
        ("NF-e / NFC-e", "Notas fiscais eletrônicas; a chave de 44 dígitos permite validação na SEFAZ."),
        ("OCR", "Leitura de texto em imagens (nome e CPF do documento)."),
        ("OTA", "Atualização do aplicativo pelo ar (over-the-air)."),
        ("PIN", "Código de 4 dígitos do cliente para liberar o pagamento."),
        ("PIX", "Sistema de pagamentos instantâneos do Banco Central."),
        ("PWA", "Aplicativo web instalável."),
        ("RLS", "Row Level Security: regras que limitam quais linhas cada usuário enxerga no banco."),
        ("RPC", "Função do banco chamada pelo aplicativo, executada em uma transação."),
        ("RTS", "Relative Trust Score: nota de reputação de 0 a 100 do profissional."),
        ("Sandbox", "Ambiente de teste, com dinheiro simulado."),
        ("SHA-256", "Função de hash que gera uma “impressão digital” do texto ou arquivo."),
        ("SLU", "Sociedade Limitada Unipessoal."),
        ("Smart Split", "Divisão do pagamento: taxa só sobre a mão de obra e 0% sobre peças com nota fiscal."),
        ("Smoke test", "Teste de fumaça: anunciar o produto e medir o interesse antes de construí-lo."),
        ("SOM / SAM / TAM", "Mercado obtível / endereçável / total."),
        ("SWOT / FOFA", "Análise de forças, fraquezas, oportunidades e ameaças."),
        ("WORM", "Write once, read many: registros que não podem ser alterados."),
        ("Zero-trust", "Princípio de não confiar por padrão: tudo é verificado."),
    ]
    rows = [[a, b] for a, b in terms]
    out.append(tbl([["Termo", "Significado"]] + rows, [0.24, 0.76], bold_first_col=True, fs=9.2))
    return out


def apendice_d():
    out = app_head("D", "Matriz de rastreabilidade com as rubricas de avaliação", "app_D")
    out.append(P("A tabela relaciona cada critério das rubricas de avaliação (disciplina de empreendedorismo e startups) ao capítulo em que ele é atendido, com uma autoavaliação honesta da situação. "
                 "<b>Atendido</b> = conteúdo completo no documento; <b>Parcial</b> = conteúdo presente, mas depende de resultados ainda não documentados; <b>N/A</b> = fora do escopo deste PDF."))
    R_ = [
        ("Canvas — O quê e para quem (proposta de valor, segmentos, canais, relacionamento)", "3", ["bmc", "vp", "publico"], "BMC com 9 blocos, 2 canvases de proposta de valor e segmentos detalhados.", "Atendido"),
        ("Canvas — Como (atividades e recursos-chave, parcerias)", "3", ["bmc"], "Blocos de parcerias, atividades e recursos com conteúdo específico do projeto.", "Atendido"),
        ("Canvas — Estrutura de custos e fontes de receita", "3", ["bmc", "custos_receitas"], "Custos fixos e variáveis, 3 motores de receita e exemplo numérico.", "Atendido"),
        ("Ferramentas de marketing digital (funil de vendas e jornada do cliente)", "3", ["funil", "mktdigital", "gtm"], "Funil AARRR do cliente e do profissional, jornada de marketing, canais, ferramentas, orçamento e calendário.", "Atendido"),
        ("Fundamentação (modelo com ferramentas adequadas, dados e pesquisas)", "2", ["pesquisa_plano", "pesquisa_result", "mercado", "bmc"], "Pesquisa N = 46, TAM/SAM/SOM, dados do IBGE e BMC/Lean Canvas.", "Atendido"),
        ("Participação na apresentação", "1", [], "Fora do escopo do PDF; roteiro e slides em docs/apresentacao.", "N/A"),
        ("Criação de modelo ou protótipo", "3", ["mvp", "prototipo"], "MVP funcional (v2.36.0) e 4 conjuntos de telas de alta fidelidade.", "Atendido"),
        ("Utilização de ferramentas de prototipagem (Mágico de Oz, Fumaça, A/B, Concierge)", "5", ["validacao"], "Quadro com as 4 técnicas e status; concierge/mágico de Oz e smoke test planejados; A/B ainda não adotado.", "Parcial"),
        ("Validação da proposta de valor (ferramentas no protótipo, modelo, site, app)", "—", ["validacao"], "Hipóteses de valor, homologação HOM-01 a 07 e plano do piloto.", "Parcial"),
        ("Interação com o público", "4", ["validacao", "pesquisa_result"], "Entrevistas (N = 46), testadores, avaliações cegas, suporte, mediação e telemetria.", "Atendido"),
        ("Perfil do cliente — Tarefas", "1,5", ["vp", "publico"], "Tarefas nos dois canvases e nas personas.", "Atendido"),
        ("Perfil do cliente — Dores", "1,5", ["vp", "empatia", "problema"], "Dores medidas (60,7% de medo; 100% de rejeição) e mapa de empatia.", "Atendido"),
        ("Perfil do cliente — Ganhos", "1,5", ["vp", "empatia"], "Ganhos nos canvases e no mapa de empatia.", "Atendido"),
        ("Proposta de valor — Produtos e serviços", "1,5", ["vp", "solucao"], "Mapa de valor e portfólio de produtos.", "Atendido"),
        ("Proposta de valor — Criadores de ganho", "1,5", ["vp"], "Criadores de ganho por segmento.", "Atendido"),
        ("Proposta de valor — Aliviadores de dores", "1,5", ["vp"], "Aliviadores e quadro de encaixe dor → alívio → função → regra.", "Atendido"),
        ("Análise da oportunidade de mercado", "3", ["mercado", "problema"], "Dados do IBGE, crescimento de domicílios e vazio de confiança.", "Atendido"),
        ("Análise do potencial de mercado", "3", ["mercado"], "TAM/SAM/SOM, mercado local e leitura crítica; premissas a validar.", "Atendido"),
        ("Planejamento da pesquisa (público, problemática, perguntas, amostra, método)", "5", ["pesquisa_plano"], "Hipóteses, estratos, Mom Test, perguntas-guia e limitações (roteiro original a anexar).", "Atendido"),
        ("Apresentação dos resultados da pesquisa", "5", ["pesquisa_result"], "6 indicadores, gráfico, intervalos de confiança e leitura.", "Atendido"),
        ("Apresentação do mapa de empatia", "5", ["empatia"], "Dois mapas completos com os 6 campos.", "Atendido"),
        ("Elementos essenciais de uma empresa (produtos/serviços, fundadores, mercado)", "3", ["empresa"], "Ficha, portfólio, 33 categorias, equipe e mercado (papéis dos fundadores a registrar).", "Atendido"),
        ("Características essenciais de startup (crescimento, necessidade, tecnologia)", "4", ["startup"], "Quadro de traços com evidências e ciclo construir–medir–aprender.", "Atendido"),
        ("Problemas e necessidades que atende", "3", ["problema"], "3 patologias, 4 falhas, dores por ator e alternativas.", "Atendido"),
    ]
    rows = []
    for crit, pts, ids, ev, sit in R_:
        where = pageof(*ids) if ids else Paragraph("—", S["tc"])
        rows.append([crit, pts, where, ev, sit])
    out += table_with_caption("Critérios das rubricas × onde são atendidos", tbl([["Critério da rubrica", "Pts", "Onde (capítulo e página)", "Evidência no documento", "Situação"]] + rows,
                                                                                [0.30, 0.05, 0.19, 0.34, 0.12], align=["L", "C", "L", "L", "C"], fs=8.4))
    out.append(callout("Como usar esta matriz", "Para a banca: cada linha aponta o capítulo e a página. Para a equipe: as linhas “Parcial” indicam o que ainda precisa de evidência (resultados de smoke test, concierge/mágico de Oz e teste A/B).", "resumo"))
    return out


def apendice_e():
    out = app_head("E", "Pendências, premissas e divergências", "app_E")
    out.append(P("Este apêndice registra, com transparência, o que <b>não está</b> no material do projeto, o que é <b>premissa</b> e onde a documentação <b>diverge</b>. Nada disso foi preenchido com números inventados."))
    out.append(h3("E.1  Pendências (informações a fornecer ou decidir)"))
    rows = [
        ["P1", "Roteiro literal da pesquisa, termo de consentimento, critério de seleção da amostra, local e período das entrevistas; respostas brutas.", "Pesquisa", "Cap. %d e %d" % (CH_NUM["pesquisa_plano"], CH_NUM["pesquisa_result"])],
        ["P2", "Sobrenome de Alex e papéis formais dos quatro fundadores; decisão societária (sócio único × LTDA com quatro).", "Equipe e jurídico", "Cap. %d e %d" % (CH_NUM["empresa"], CH_NUM["societario"])],
        ["P3", "Resultados (data, participantes, métricas) de smoke test, concierge, mágico de Oz e teste A/B, se executados.", "Validação", "Cap. %d" % CH_NUM["validacao"]],
        ["P4", "Preços do prêmio SOS, da licença B2B do Passaporte e do spread de antecipação.", "Precificação", "Cap. %d" % CH_NUM["preco"]],
        ["P5", "Composição dos custos fixos a partir do mês 7 (R$ 3.150–3.950/mês).", "Finanças", "Cap. %d" % CH_NUM["projecao"]],
        ["P6", "Parecer de contador e advogado sobre CNAE 6319-4/00, Anexo III, Fator R, CPC 47, float e termos de uso.", "Jurídico e fiscal", "Cap. %d e %d" % (CH_NUM["tributos"], CH_NUM["termos"])],
        ["P7", "Fontes primárias das premissas de mercado (gasto de R$ 3.400/ano, ticket R$ 320, 6,25 OS/ano, 19,2 mi de domicílios no SAM).", "Mercado", "Cap. %d" % CH_NUM["mercado"]],
        ["P8", "Política de privacidade pública; declaração do uso de IA de terceiros nas lojas; RIPD para biometria e antecedentes.", "Privacidade", "Cap. %d" % CH_NUM["lgpd"]],
        ["P9", "Metas de conversão do funil (KYC, pedido, recompra) após os primeiros 100 cadastros do piloto.", "Marketing", "Cap. %d" % CH_NUM["funil"]],
        ["P10", "Consolidar em uma tabela única os critérios de liquidação (D+0, D+2, D+5, D+7) por degrau de RTS.", "Produto", "Cap. %d" % CH_NUM["jornadas"]],
    ]
    out += table_with_caption("Pendências", tbl([["ID", "Pendência", "Área", "Onde aparece"]] + rows, [0.07, 0.58, 0.16, 0.19], bold_first_col=True))
    out.append(h3("E.2  Premissas declaradas do projeto"))
    rows = [
        ["Ticket, take efetivo e custos fixos do ano 1", "R$ 180; 12%–14% do GMV; R$ 400–3.950 por mês.", "Cap. %d" % CH_NUM["projecao"]],
        ["Ticket, frequência e vida do cliente na base madura", "R$ 380; 4,2 pedidos/ano; 3,5 anos.", "Cap. %d" % CH_NUM["unit"]],
        ["TAM/SAM/SOM", "R$ 142,8 bi; R$ 38,4 bi; R$ 45,6 mi.", "Cap. %d" % CH_NUM["mercado"]],
        ["CAC", "R$ 42,00.", "Cap. %d" % CH_NUM["unit"]],
        ["Aporte inicial", "R$ 2.500,00.", "Cap. %d" % CH_NUM["projecao"]],
        ["Adesão projetada", "91,3% (intenção declarada).", "Cap. %d" % CH_NUM["pesquisa_result"]],
    ]
    out += table_with_caption("Premissas principais", tbl([["Premissa", "Valor", "Onde"]] + rows, [0.42, 0.38, 0.20], bold_first_col=True))
    out.append(h3("E.3  Divergências encontradas na documentação do repositório"))
    rows = [
        ["Alíquota do Lucro Presumido", "Texto: 14,25%; tabela comparativa: 16,33%.", "Adotado 16,33% (soma de ISS 5% + PIS 0,65% + COFINS 3% + IRPJ 4,8% + CSLL 2,88%)."],
        ["Contagem de testes", "529, 559, 762+ e 826+ conforme a versão do documento.", "Adotados os valores da apresentação v2.36.0 (762+ Flutter, 64 Python; 622+ asserções SQL)."],
        ["Ticket e take do ano 1 × base madura", "R$ 180 e 12–14% do GMV × R$ 380 e 15% da mão de obra (≈ 10,3% do GMV).", "Ambos apresentados, com alerta (Cap. %d)." % CH_NUM["unit"]],
        ["Teto de retrabalho da camada 3", "Até 100% da mão de obra (regras) × até 1,2× da mão de obra (finanças).", "Registrado como pendência de consolidação."],
        ["Limiar do face match", "78% (regras KYC) × 68% (testes e homologação).", "Descrito como “68%–78%, conforme versão”."],
        ["Faixas de RTS e liquidação", "PIX D+0 para RTS ≥ 85 × degraus com RTS ≥ 90 e D+2 para âncora.", "Descrito qualitativamente; consolidar (P10)."],
        ["Validade do KYC", "Comentários de código citam 6 meses; termos e serviços usam 90 dias.", "Adotado 90 dias (termos vigentes)."],
        ["Início do projeto", "Roadmap: 01/08/2026; primeiro commit: 19/09/2026.", "Citado: concepção em agosto e primeiro commit em 19/09."],
        ["Aplicativos no protótipo × produto", "Protótipos com identidade laranja/azul; produto com Quiet Luxury Dark.", "Protótipos tratados como modelo da solução."],
        ["Cobertura de compartilhamento de dados", "Documento de lojas: fotos com 0% de compartilhamento × uso de IA de terceiros.", "Registrado como ponto de atenção (Cap. %d)." % CH_NUM["lgpd"]],
    ]
    out += table_with_caption("Divergências e decisão adotada neste documento", tbl([["Tema", "O que foi encontrado", "Decisão neste documento"]] + rows, [0.24, 0.40, 0.36], bold_first_col=True, fs=8.8))
    return out


def apendice_f():
    out = app_head("F", "Fontes e referências", "app_F")
    out.append(h3("F.1  Documentos do repositório utilizados"))
    rows = [
        ["Documento de Contexto, Fundamentação Econômica e Lean Canvas", "Cap. 1, 3, 6, 15–17"],
        ["Especificação do Projeto (RF, RNF, regras, personas, histórias)", "Cap. 9, 21–25"],
        ["Planos de Negócio e Tributação; Fluxo de Caixa", "Cap. 16, 34–39"],
        ["Análise de Ambientes e SWOT; Balanced Scorecard", "Cap. 14, 40"],
        ["Arquitetura do Sistema; ARCHITECTURE; ADRs 0001–0023; TESTING", "Cap. 27–31"],
        ["Projeto de Interface; specs de telas; protótipos de alta fidelidade", "Cap. 18, 19"],
        ["GAMIFICACAO; onboarding_profissional; HISTORIA_IA_MULTIMODAL; PLAY_STORE; TESTE_COM_AMIGOS", "Cap. 2, 20, 24, 26, 29, 43"],
        ["Pacote jurídico e contábil da SLU (minuta, mandato, manual do contador, runbook)", "Cap. 35, 37, 38, 39"],
        ["Apresentação acadêmica v2.36.0 (HTML, PDF, PPTX) e roteiro de banca", "Cap. 7, 8, 11, 12, 18"],
        ["ROADMAP; CHANGELOG; histórico Git; código-fonte (legal_mandate_service.dart e outros)", "Cap. 2, 20, 39, 44"],
    ]
    out.append(tbl([["Documento", "Usado em"]] + rows, [0.70, 0.30], bold_first_col=False))
    out.append(h3("F.2  Fontes externas e frameworks"))
    ext = [
        "IBGE — Censo Demográfico 2022: 72,4 milhões de domicílios particulares permanentes ocupados; Poços de Caldas (MG): 163.742 habitantes e cerca de 63,1 mil domicílios ocupados (valores conferidos em consulta pública; recomenda-se citar a tabela primária no SIDRA).",
        "Receita Federal e Sebrae — número de MEIs ativos (≈ 15,7 milhões; valor varia mensalmente).",
        "Akerlof, G. (1970). <i>The Market for “Lemons”: Quality Uncertainty and the Market Mechanism</i>. Quarterly Journal of Economics.",
        "Osterwalder, A.; Pigneur, Y. (2010). <i>Business Model Generation</i> (Business Model Canvas); Osterwalder et al. (2014). <i>Value Proposition Design</i>.",
        "Maurya, A. (2012). <i>Running Lean</i> (Lean Canvas).",
        "Fitzpatrick, R. (2013). <i>The Mom Test</i>; Blank, S. <i>The Four Steps to the Epiphany</i> (Customer Development); Ries, E. (2011). <i>The Lean Startup</i>.",
        "Kaplan, R.; Norton, D. (1996). <i>The Balanced Scorecard</i>. Porter, M. (1979). “How Competitive Forces Shape Strategy”.",
        "ISO/IEC 25010 (qualidade de produto de software); ISO/IEC/IEEE 29148 (engenharia de requisitos); UML 2.5.",
        "Legislação: Lei 13.709/2018 (LGPD); Lei 8.078/1990 (CDC); Lei 12.965/2014 (Marco Civil); Lei 10.406/2002 (Código Civil); Lei 8.245/1991 (Inquilinato); LC 123/2006 (Simples Nacional); LC 116/2003 (ISSQN); MP 2.200-2/2001 e Lei 14.063/2020 (assinatura eletrônica); CLT, art. 442-B.",
        "Pronunciamento Técnico CPC 47 / NBC TG 47 (IFRS 15): receita de contrato com cliente, itens B34 a B38 (principal × agente).",
    ]
    out.append(bullets(ext))
    out.append(callout("Nota de versão", "Documento Mestre 1.0, novembro de 2026, refere-se ao aplicativo v2.36.0. Atualize este documento a cada marco do projeto e registre as mudanças no changelog.", "resumo"))
    return out


def build_appendices():
    out = []
    out += app_divider()
    out += apendice_a()
    out += apendice_b()
    out += apendice_c()
    out += apendice_d()
    out += apendice_e()
    out += apendice_f()
    return out
