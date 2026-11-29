# -*- coding: utf-8 -*-
"""Partes X e XI — Gestão, guia do usuário, roadmap e conclusão."""
from datetime import date
from doc import *
from theme import _ps
from diagrams import *


def cap_gestao():
    out = chapter("gestao", [
        "A gestão do aplicativo tem duas frentes: o produto (qualidade, versões, suporte, rede de profissionais) e o negócio (caixa, impostos, riscos), esta última no app CEO.",
        "O cockpit CEO mostra o negócio em tempo real e controla a passagem de sandbox para produção por um semáforo de 4 critérios.",
        "Propõe-se uma rotina diária, semanal, mensal e trimestral, com responsáveis claros e indicadores do BSC.",
    ])
    out.append(sec("gestao", "O que é gerir o Desperrengue"))
    out.append(P("Depois de lançado, o aplicativo precisa ser <b>operado</b>: aprovar e monitorar profissionais, resolver disputas, acompanhar o dinheiro, pagar impostos, publicar versões e proteger dados. "
                 "O projeto separa isso em dois instrumentos: o <b>app público</b> (usado por clientes e profissionais) e o <b>app CEO</b> (usado só pelo sócio), conforme o diagrama do %s." % R("arquitetura")))
    out.append(sec("gestao", "O cockpit do CEO"))
    rows = [
        ["Ao vivo (sala de guerra)", "Eventos em tempo real: cadastros, pedidos, orçamentos, pagamentos, maturações, notas fiscais, mediações, avaliações e exclusões de conta; métricas sem movimento mostram exatamente zero (política Zero-Fake)."],
        ["Caixa / Financeiro", "DRE em padrão CPC 47 com valores em centavos inteiros; tesouraria bivalente; teto seguro de retirada de lucros; pacote mensal do contador."],
        ["Operações", "Radar geográfico escuro com profissionais e pedidos; inspeção forense de uma ordem (fotos, hashes, linha do tempo)."],
        ["Usuários", "Partição exata em 5 estados (por exemplo, cadastro iniciado, verificado, ativo) e diretório real de usuários."],
        ["Conta / Cofre", "Cofre monocrático (senha mestra e duplo fator), semáforo SLU de 4 critérios, calendário executivo e perfil do CEO."],
    ]
    out += table_with_caption("Áreas do app CEO e o que cada uma entrega", tbl([["Área", "O que mostra e permite"]] + rows, [0.24, 0.76], bold_first_col=True))
    out.append(sec("gestao", "Tesouraria bivalente: sandbox × produção"))
    rows = [
        ["Estado", "SANDBOX_PRE_CNPJ (hoje)", "PRODUCTION_SLU (após a virada)"],
        ["Dinheiro", "Simulador determinístico interno e contas de teste (Asaas Sandbox, Efí homologação).", "Contas PJ reais (Inter Empresas e Asaas) com split na fonte."],
        ["Custo fixo", "R$ 0,00", "Contador e custos bancários conforme o plano."],
        ["Notas fiscais", "Não emitidas.", "NFS-e sobre a comissão (13,5% da mão de obra)."],
        ["Saques e distribuição de lucros", "Simulados.", "Somente para o CPF titular travado no cofre; chaves PIX digitáveis são proibidas por restrição física no banco."],
        ["Segurança", "Webhooks de teste.", "mTLS 1.3 com o banco; resposta “isca” e congelamento sob coação."],
    ]
    out += table_with_caption("Os dois modos de operação da tesouraria", tbl(rows[:1] + rows[1:], [0.20, 0.38, 0.42], bold_first_col=True))
    out.append(callout("Teto seguro de retirada de lucros", "O app calcula, em centavos, quanto o sócio pode retirar sem comprometer terceiros: parte do caixa menos a custódia dos profissionais (85%), o fundo garantidor (1,5%), a provisão do DAS (6% sobre a comissão de 13,5%), "
                       "as despesas já programadas, as distribuições anteriores e um colchão mínimo de reserva. A distribuição fica registrada em livro imutável (WORM).", "formula"))
    out.append(sec("gestao", "Rotina de gestão proposta"))
    rows = [
        ["Diária", "Fila de mediações (SLA de 6 h/24 h); alertas antifraude; incidentes P0/P1; saúde dos serviços; aprovações de profissionais pendentes.", "Operação / Engenharia"],
        ["Semanal", "ICA do fundo; resolução na camada 1; liquidação por PIN; tempo de despacho; OS por profissional; novas categorias com baixa oferta; revisão de reputação (RTS).", "CEO / Operação"],
        ["Mensal", "Fechamento: pacote do contador (PDF + CSV SHA-256), DAS, pró-labore, distribuição de lucros, taxa efetiva, CAC e LTV/CAC.", "CEO / Contador"],
        ["Trimestral", "Revisão do BSC, do plano financeiro e dos riscos; revisão de termos e política de privacidade; teste de restauração e simulação de incidente.", "Fundadores / Jurídico"],
        ["A cada versão", "Quality gate, changelog, ADR (se houver decisão relevante) e publicação OTA com SHA-256.", "Engenharia"],
    ]
    out += table_with_caption("Cadência de gestão (proposta de operação)", tbl([["Frequência", "Atividades", "Responsável"]] + rows, [0.14, 0.62, 0.24], bold_first_col=True))
    out.append(sec("gestao", "Suporte e mediação"))
    out.append(bullets([
        "<b>Central de ajuda:</b> triagem do motivo (qualidade, comportamento do profissional, financeiro/pagamento), anexos de evidência e ticket com prazo de resposta (no protótipo, até 24 horas úteis).",
        "<b>Mediação em 3 camadas:</b> 1º profissional tem 6 h para aceitar e 24 h para reparar; se falhar, resgate cego por 2º especialista pago pelo fundo, com clawback ao infrator.",
        "<b>Protocolo anticoação:</b> PIN silencioso que retém a liquidação sem expor a vítima; encaminhamento para auditoria de segurança.",
        "<b>Prazo de decisão:</b> mediações decididas em até 24 h (meta de 100% no BSC).",
    ]))
    out.append(sec("gestao", "Gestão da rede de profissionais"))
    rows = [
        ["Credenciamento", "KYC, certidão da PF, registro profissional (CREA, CFT, CNPJ) e termos; aprovação em até 48 h (texto do protótipo)."],
        ["Reputação (RTS)", "Pontos por KYC, MEI, certificações e serviços; −50 por garantia abandonada; define liquidação e prioridade."],
        ["Âncoras", "Profissionais confiáveis do degrau 1 (liquidação D+2) que sustentam a cascata em cidades novas."],
        ["Renovação de segurança", "A cada 90 dias, com avisos em 15 e 5 dias; conta restrita se vencer."],
        ["Sanções", "Advertência, suspensão preventiva, compensação de prejuízos ou banimento com bloqueio do CPF; clawback em disputa."],
        ["Reconhecimento", "112 medalhas, avaliações cegas e vitrine de cases (portfólio)."],
    ]
    out += table_with_caption("Ciclo de vida do profissional na plataforma", tbl([["Tema", "Como é gerido"]] + rows, [0.22, 0.78], bold_first_col=True))
    out.append(sec("gestao", "Versões, atualizações e documentação"))
    out.append(bullets([
        "<b>Versionamento semântico</b> e <b>changelog</b> (Keep a Changelog) para cada mudança relevante.",
        "<b>Atualização OTA segura:</b> o app verifica a versão mínima e baixa o APK por HTTPS, conferindo o SHA-256 antes de instalar (no app CEO, instalação nativa sem navegador).",
        "<b>ADRs:</b> decisões relevantes são registradas com contexto, alternativas e consequências.",
        "<b>Documentação viva:</b> este documento mestre deve ser atualizado a cada marco (D-30, D-5, D+0 e fim do piloto).",
    ]))
    out.append(sec("gestao", "Papéis e responsabilidades (proposta)"))
    rows = [
        ["Liderança / CEO", "Estratégia, caixa, impostos, riscos, relacionamento com parceiros e contador; cofre e tesouraria.", "Wagner Oliveira (administrador previsto)"],
        ["Engenharia e segurança", "Produto, qualidade, infraestrutura, antifraude, KYC, releases e incidentes.", "A definir entre os fundadores"],
        ["Operação e mediação", "Credenciamento de profissionais, suporte, mediação e qualidade do serviço.", "A definir"],
        ["Growth e parcerias", "Condomínios, imobiliárias, SENAI/CREA/CFT, marketing e funil.", "A definir"],
        ["Jurídico, privacidade e contábil", "Termos, LGPD, DPO, enquadramento fiscal, NFS-e e DAS.", "Advogado, DPO e contador (a contratar)"],
    ]
    out += table_with_caption("Matriz de responsabilidades proposta (nomes a confirmar pela equipe)", tbl([["Papel", "Responsabilidades", "Quem"]] + rows, [0.22, 0.52, 0.26], bold_first_col=True))
    return out


def cap_guia():
    out = chapter("guia", [
        "Um passo a passo curto para o cliente (8 passos) e para o profissional (8 passos), com dicas práticas e respostas às dúvidas mais comuns.",
        "As regras de ouro: nunca pague fora do app, informe o PIN só depois de conferir o serviço e mantenha a verificação de segurança em dia.",
        "Todas as respostas refletem as regras do produto e os termos de uso.",
    ])
    out.append(sec("guia", "Guia rápido do cliente"))
    out.append(numbered([
        "<b>Crie sua conta</b> e escolha “Preciso de um serviço”; confirme o e-mail com o código de 6 dígitos.",
        "<b>Verifique sua identidade</b> em 4 etapas: dados e CPF, endereço, prova de vida (vire o rosto e pisque) e foto da frente e do verso do documento.",
        "<b>Peça o serviço:</b> toque na categoria, descreva falando ou digitando e tire fotos pela câmera. O app sugere perguntas simples (por exemplo, “é 127 V ou 220 V?”).",
        "<b>Siga o guia de emergência</b> se houver risco (por exemplo, desligar o disjuntor geral).",
        "<b>Escolha o profissional</b> no mapa (1º, 2º e 3º) e compare os orçamentos gratuitos.",
        "<b>Pague pelo app:</b> o valor fica retido; seu endereço exato só aparece ao profissional no dia do serviço.",
        "<b>Confira o serviço e informe o PIN de 4 dígitos</b> somente se estiver satisfeito; avalie o profissional.",
        "<b>Guarde o Passaporte do imóvel</b> e use a garantia de 90 dias se o defeito voltar.",
    ]))
    out.append(sec("guia", "Guia rápido do profissional"))
    out.append(numbered([
        "<b>Crie sua conta</b> e escolha “Quero trabalhar”; aceite os termos de parceria e a cláusula-mandato.",
        "<b>Envie sua documentação:</b> frente e verso do documento, selfie ao vivo e registro profissional (CREA, CFT ou CNPJ); certidões e certificados valem pontos.",
        "<b>Receba chamados</b> da sua especialidade e região; o endereço exato aparece só no dia do serviço.",
        "<b>Envie o orçamento (grátis)</b> separando a mão de obra das peças; para peças, informe a chave da nota fiscal de 44 dígitos.",
        "<b>Agende</b> e converse no chat; o serviço só começa com o pagamento em custódia.",
        "<b>Execute:</b> faça check-in no local, fotografe o antes e o depois com a câmera do app e conclua.",
        "<b>Peça o PIN</b> ao cliente; ao digitá-lo, o pagamento é liberado conforme seu nível (D+0 a D+7).",
        "<b>Cresça:</b> ganhe avaliações, medalhas e vitrine; mantenha a verificação de segurança em dia (90 dias).",
    ]))
    out.append(callout("Regras de ouro", [
        "Nunca combine pagamento por fora do app: você perde custódia, garantia e reputação.",
        "O PIN é pessoal e só deve ser informado depois de conferir o serviço.",
        "Fotografe de verdade: fotos repetidas ou tiradas de tela são bloqueadas.",
        "Em caso de ameaça, use o protocolo silencioso de proteção do app.",
    ], "resumo"))
    out.append(sec("guia", "Perguntas frequentes"))
    faq = [
        ("Por que preciso fazer prova de vida e enviar documento?", "Para proteger todos: cliente e profissional são verificados antes de se encontrar. O processamento da sua biometria acontece no seu celular."),
        ("Quanto custa orçar?", "Nada. O orçamento é 100% gratuito para o profissional e não há moedas nem mensalidade."),
        ("O cliente paga alguma taxa?", "O cliente paga o valor do serviço combinado (mão de obra e peças). A taxa de 15% incide sobre a mão de obra do profissional. Pode haver prêmio SOS em emergências e taxa de deslocamento em cancelamentos tardios, sempre informados antes."),
        ("O que é o PIN de 4 dígitos?", "É um código pessoal do cliente. O dinheiro só é liberado ao profissional quando você o informa depois de conferir o serviço (ou após 24 h sem contestação)."),
        ("E se o defeito voltar?", "Você tem 90 dias de garantia: o profissional original tem 6 h para aceitar e 24 h para consertar sem custo; se falhar, um 2º especialista é enviado e pago pelo Fundo."),
        ("Posso pagar por fora para ficar mais barato?", "Não. Pagar por fora encerra a custódia e a garantia, e o profissional pode ser sancionado. Dentro do app, você tem proteção completa."),
        ("Quem vê meu endereço?", "Durante o orçamento, o profissional vê só uma área aproximada. O endereço exato é liberado a partir de 00h00 do dia do serviço e volta a ficar oculto depois."),
        ("Como excluo minha conta e meus dados?", "Em Perfil → Excluir conta. Você pode excluir só o modo cliente, só o profissional ou tudo, e recebe um dossiê em PDF antes."),
        ("Por que o app pede a certidão de antecedentes da Polícia Federal?", "Para aumentar a segurança de quem recebe o serviço. A validação dura 90 dias; você é avisado 15 e 5 dias antes de vencer."),
        ("O que é o Passaporte do imóvel?", "É o histórico técnico da casa, em PDF com selo SHA-256 (ABNT NBR 5674). Serve para vistoria de imobiliária ou seguro."),
        ("Posso ser cliente e profissional com a mesma conta?", "Sim. A verificação é reaproveitada (sem novo envio) enquanto estiver válida, e você aceita apenas os termos do novo papel."),
        ("Como subo de nível como profissional?", "Concluindo serviços sem disputa, mantendo MEI ativo, enviando certificações e acumulando boas avaliações: isso aumenta o RTS e acelera o recebimento."),
        ("O que são as peças com nota fiscal e a taxa de 0%?", "Se você comprar peças para o serviço e registrar a chave da nota (44 dígitos), o valor é reembolsado integralmente, sem taxa. Nota cancelada ou fraudada leva a estorno e bloqueio."),
        ("O que acontece se eu for coagido(a) durante um atendimento?", "O app tem um protocolo silencioso: ele parece normal, mas retém preventivamente o valor em custódia e alerta a auditoria de segurança."),
    ]
    rows = [[q, a] for q, a in faq]
    out += table_with_caption("Perguntas e respostas", tbl([["Pergunta", "Resposta"]] + rows, [0.34, 0.66], bold_first_col=True, fs=9))
    return out


def cap_roadmap():
    out = chapter("roadmap", [
        "As fases 1 a 4 (fundação, UX e patrimônio, fintech e antifraude, biometria e visão 3D) estão 100% entregues e auditadas.",
        "A fase 5 (B2B e finanças abertas) está em andamento: API do Passaporte, pré-diagnóstico por NPU e Open Finance, até junho de 2027.",
        "A virada para produção depende do Sinal Verde; a visão de longo prazo é ser o padrão de manutenção residencial na América Latina.",
    ])
    out.append(sec("roadmap", "Cronograma de engenharia (2026–2027)"))
    rows = [
        ("Fase 1 — Fundação e core", None, None, "section"),
        ("Esquema unificado Supabase e RLS estrito", date(2026, 8, 1), date(2026, 9, 10), "done"),
        ("Identidade multimodo (cliente + prestador)", date(2026, 9, 5), date(2026, 9, 28), "done"),
        ("Design system Quiet Luxury Dark (480 px)", date(2026, 9, 20), date(2026, 10, 12), "done"),
        ("Fase 2 — UX e patrimônio", None, None, "section"),
        ("Catálogo de 33 categorias e voz", date(2026, 10, 10), date(2026, 10, 28), "done"),
        ("Mapa ordenado (1º, 2º, 3º) e triagem SOS", date(2026, 10, 25), date(2026, 11, 5), "done"),
        ("Passaporte do imóvel (ABNT NBR 5674 + SHA-256)", date(2026, 11, 4), date(2026, 11, 7), "done"),
        ("Fase 3 — Fintech e antifraude", None, None, "section"),
        ("Garantia 3 camadas (carve-out 1,5% + reserva)", date(2026, 11, 7), date(2026, 11, 8), "done"),
        ("Blindagem de 6 vetores (dHash, grafo, clawback)", date(2026, 11, 7), date(2026, 11, 8), "done"),
        ("Otimização Big-O (bounding box + O(1))", date(2026, 11, 8), date(2026, 11, 9), "done"),
        ("Fase 4 — Biometria e visão 3D", None, None, "section"),
        ("Câmera frontal ao vivo (3 desafios de liveness)", date(2026, 11, 8), date(2026, 11, 9), "done"),
        ("Scanner ISO ID-1, ROI dHash + MAD e OCR", date(2026, 11, 8), date(2026, 11, 9), "done"),
        ("Fase 5 — Expansão B2B (2027)", None, None, "section"),
        ("API Gateway B2B para imobiliárias e seguradoras", date(2026, 11, 15), date(2027, 2, 15), "active"),
        ("Diagnóstico preventivo assistido por visão (NPU)", date(2027, 1, 15), date(2027, 4, 30), "plan"),
        ("Liquidação Open Finance e split bancário direto", date(2027, 3, 1), date(2027, 6, 30), "plan"),
    ]
    out.append(figure(Gantt(rows, date(2026, 8, 1), date(2027, 6, 30), row_h=18, label_w=0.43), "Roadmap de engenharia e evolução tecnológica do Desperrengue (2026–2027)"))
    out.append(P("<b>Observações:</b> (1) as datas do cronograma vêm do roadmap do repositório; o primeiro commit foi em 19/09/2026 (a fase de concepção, em agosto, não tem commits); (2) a <b>virada para produção</b> (D-30 a D+0, %s) não tem data fixa: depende de o Sinal Verde 4/4 estar atingido." % R("societario")))
    out.append(sec("roadmap", "Marcos entregues"))
    rows = [
        ["Fase 1", "Unificação de perfis, RLS e container responsivo de 480 px", "Tabela única profiles, BootGate/UpdateGate, exclusão LGPD, design Quiet Luxury Dark", "Concluído"],
        ["Fase 2", "33 categorias, voz e Passaporte ABNT NBR 5674", "Ditado por voz, jornada educativa sem dados fictícios, PDF vetorial com SHA-256", "Concluído"],
        ["Fase 3", "Fundo de 3 camadas, Smart Split e baixa latência", "Carve-out de 1,5%, 0% em peças, reserva D+5/D+7, grafo zero-vínculo, circuit breaker, bounding box O(log N + K)", "Concluído"],
        ["Fase 4", "KYC bilateral, câmera frontal ao vivo e scanner ID-1", "Visor oval com 3 desafios, scanner 85,60 × 53,98 mm com rotação 0°–270°, dHash + MAD, face match 128-D e OCR visível", "Concluído"],
    ]
    out += table_with_caption("Fases de engenharia concluídas", tbl([["Fase", "Marco", "Entregas", "Status"]] + rows, [0.09, 0.30, 0.49, 0.12], bold_first_col=True))
    out.append(sec("roadmap", "Horizontes de pesquisa e desenvolvimento (fase 5)"))
    rows = [
        ["API B2B do Passaporte (Property Passport API)", "Endpoints REST/GraphQL autenticados por mTLS para imobiliárias e seguradoras verificarem o selo SHA-256 e o Score de Vistoria.", "Nova receita recorrente (SaaS)."],
        ["Pré-diagnóstico visual por NPU", "Classificar infiltrações, oxidação de barramentos e fissuras a partir das fotos do pedido e sugerir a lista de materiais antes do deslocamento.", "Menos viagens e orçamentos mais exatos."],
        ["Open Finance e split bancário direto", "Acoplar os ledgers às APIs de liquidação instantânea do Banco Central (PIX Automático) e executar split e clawback de forma automática.", "Menor custo e mais controle de liquidação."],
    ]
    out += table_with_caption("Pesquisa e desenvolvimento para 2027", tbl([["Iniciativa", "O que é", "Benefício"]] + rows, [0.26, 0.50, 0.24], bold_first_col=True))
    out.append(sec("roadmap", "Visão de longo prazo e metas dos próximos 12 meses"))
    out.append(P("A visão é consolidar o Desperrengue como a <b>infraestrutura padrão de manutenção residencial na América Latina</b>, com o Passaporte como documento aceito por imobiliárias e seguradoras. "
                 "Para os próximos 12 meses, sugere-se o conjunto de objetivos e resultados-chave (OKRs) a seguir (proposta deste documento, a ser validada pela equipe):"))
    rows = [
        ["O1. Abrir a operação com segurança", "KR1: Sinal Verde 4/4 atingido. KR2: SLU registrada e corrida real de R$ 10 conciliada (desvio zero). KR3: política de privacidade e termos revisados por advogado."],
        ["O2. Provar o modelo em Poços de Caldas", "KR1: ≥ 15 profissionais ativos (ideal 20). KR2: ≥ 40 OS/mês até o mês 3. KR3: ≥ 80% das OS liquidadas por PIN."],
        ["O3. Garantir que a conta fecha", "KR1: take efetivo sobre o GMV medido e dentro da faixa do plano. KR2: caixa nunca negativo. KR3: LTV/CAC medido ≥ 3×."],
        ["O4. Abrir o B2B", "KR1: 5 a 10 entrevistas com imobiliárias/seguradoras. KR2: 1 piloto com a API do Passaporte. KR3: preço B2B definido."],
        ["O5. Escalar com qualidade", "KR1: ICA ≥ 1,5×. KR2: resolução na camada 1 ≥ 75%. KR3: replicar o pacote em um 2º polo."],
    ]
    out += table_with_caption("OKRs sugeridos para os próximos 12 meses", tbl([["Objetivo", "Resultados-chave"]] + rows, [0.30, 0.70], bold_first_col=True))
    return out


def cap_conclusao():
    out = chapter("conclusao", [
        "O Desperrengue transforma três falhas do mercado de reparos — desconfiança, taxa que pune e desamparo — em um produto verificável, protegido e auditável.",
        "A engenharia está pronta e testada; a operação comercial depende de decisões regulatórias, societárias e de calibração financeira no piloto.",
        "O caminho está desenhado: Sinal Verde, virada D-30 a D+0, piloto em Poços de Caldas e expansão por polos.",
    ])
    out.append(sec("conclusao", "Síntese"))
    out.append(P("Este documento reuniu, em uma ordem lógica e sem repetições, o <b>porquê</b> (problema e pesquisa), o <b>para quem</b> (público e personas), o <b>quê</b> (solução, MVP e requisitos), o <b>como ganha dinheiro</b> (modelo, preço, tributos e projeção), "
                 "o <b>como é feito</b> (arquitetura, segurança e qualidade), as <b>regras</b> (jurídico e governança) e o <b>futuro</b> (roadmap). Em síntese:"))
    out.append(bullets([
        "O problema é real e foi medido: 96,4% de informalidade, 60,7% de medo de estranhos e 100% de rejeição às moedas entre os profissionais entrevistados.",
        "A solução ataca cada falha com um mecanismo concreto: KYC 3D, Smart Split, garantia em 3 camadas e Passaporte do Imóvel.",
        "O produto existe e é testado (762+ testes Flutter, 622+ asserções SQL, 64 testes Python), com 42 migrações e dois aplicativos.",
        "O modelo financeiro fecha no cenário conservador (ponto de equilíbrio no mês 3), mas é sensível a volume e à taxa efetiva — o piloto precisa calibrar isso.",
        "A estrutura jurídica (SLU, mandato, CPC 47) é coerente e documentada, e precisa de validação profissional antes da abertura.",
    ]))
    out.append(sec("conclusao", "O que está pronto e o que falta"))
    rows = [
        ["Problema, pesquisa e mercado", "Documentados (N = 46; TAM/SAM/SOM).", "Anexar roteiro e dados brutos; validar premissas de mercado com fontes primárias."],
        ["Produto e tecnologia", "MVP completo e testado; 4 fases entregues.", "Pagamentos reais, lojas e credenciais fiscais/identidade."],
        ["Validação", "Descoberta, protótipo, MVP e homologação.", "Smoke test, concierge/mágico de Oz e teste A/B no piloto."],
        ["Modelo e finanças", "Canvas, preço, unit economics e fluxo de 12 meses.", "Calibrar take efetivo, custos fixos do M7 em diante e preços B2B/SOS."],
        ["Jurídico e fiscal", "Minuta da SLU, termos e manual do contador.", "Parecer do contador e advogado; decisão societária (sócio único × quatro)."],
        ["Privacidade", "Minimização e autoatendimento de exclusão.", "Política pública, declaração de IA de terceiros e RIPD."],
        ["Gestão", "Cockpit CEO, tesouraria e semáforo SLU.", "Rotina operacional, equipe e papéis definidos."],
    ]
    out += table_with_caption("Situação por área", tbl([["Área", "Pronto", "Falta"]] + rows, [0.22, 0.38, 0.40], bold_first_col=True))
    out.append(sec("conclusao", "Dez próximos passos recomendados"))
    out.append(numbered([
        "Decidir o formato societário (SLU com um sócio ou LTDA com quatro) e formalizar acordos entre os fundadores.",
        "Contratar contador e advogado e obter parecer sobre CNAE, Simples Anexo III, CPC 47 e termos.",
        "Fechar os 4 critérios do Sinal Verde (estabilidade, P0/P1 zerados, 15–20 profissionais, reserva de R$ 1.000–1.300).",
        "Executar a virada D-30 a D+0 e a corrida real de R$ 10.",
        "Publicar política de privacidade, declarar o uso de IA de terceiros e elaborar o RIPD.",
        "Rodar o piloto em Poços de Caldas e medir funil, PIN, take efetivo, sinistralidade e recompra.",
        "Recalibrar o plano financeiro com dados reais e detalhar os custos fixos do mês 7 em diante.",
        "Definir preços de SOS, SaaS B2B e antecipação por meio de testes.",
        "Entrevistar imobiliárias e seguradoras e lançar o piloto da API do Passaporte.",
        "Documentar cada resultado neste documento mestre e revisá-lo a cada marco.",
    ]))
    out.append(callout("Mensagem final", "“Justiça econômica para quem trabalha. Segurança criptográfica e garantia real para quem abre a porta de casa.”", "resumo"))
    return out


def build_parts_x_xi(part_page):
    out = []
    out += part_page(9)
    for f in (cap_gestao, cap_guia):
        out += f()
    out += part_page(10)
    for f in (cap_roadmap, cap_conclusao):
        out += f()
    return out
