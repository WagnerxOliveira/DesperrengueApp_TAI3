# -*- coding: utf-8 -*-
"""Parte V — Produto: MVP, Protótipo e Validação (capítulos 18 a 26)."""
import os
from doc import *
from theme import _ps
from diagrams import *
from part3 import land

ASSETS = os.path.join(os.path.dirname(__file__), "..", "assets")


def asset(n):
    return os.path.join(ASSETS, n)


def cap_mvp():
    out = chapter("mvp", [
        "O MVP do Desperrengue é um ecossistema completo e testado — não um protótipo de tela — com 9 módulos entregues em 4 fases de engenharia.",
        "Ficam fora do MVP: API B2B, pré-diagnóstico por NPU e Open Finance, planejados para 2027.",
        "Para operar de verdade faltam sobretudo itens regulatórios e de pagamento (CNPJ, contas PJ, certificados), não de produto.",
    ])
    out.append(sec("mvp", "O que é um MVP e por que o do Desperrengue é mais amplo"))
    out.append(P("<b>MVP</b> (<i>Minimum Viable Product</i>, produto mínimo viável) é a menor versão do produto capaz de testar a proposta de valor com usuários reais. "
                 "No Desperrengue, o “mínimo” precisa incluir segurança e dinheiro: um app que coloca estranhos em casas e movimenta pagamentos não pode ser testado sem identidade verificada, custódia e garantia. "
                 "Por isso o MVP é amplo em segurança e enxuto em recursos secundários."))
    out.append(sec("mvp", "Escopo entregue: os 9 módulos"))
    rows = [
        ["1. Identidade e acesso", "Login com PKCE e OTP por e-mail; perfil dual-mode; termos por papel; exclusão de conta escopada (LGPD) com dossiê.", "Entregue", "RF-01 a 05"],
        ["2. KYC bilateral", "CPF módulo 11, prova de vida em 3 desafios, scanner ISO ID-1, OCR, face match 128-D, antecedentes (PF).", "Entregue", "RF-29 a 38"],
        ["3. Jornada do cliente", "Pedido por voz/SOS, 33 categorias, fotos sem EXIF, triagem por IA, mapa em tela cheia com rota, comparação de orçamentos.", "Entregue", "RF-06 a 11"],
        ["4. Jornada do profissional", "Radar de chamados em cascata de 5 degraus, orçamento grátis, agenda protegida, carteira bipartida e vitrine de reputação.", "Entregue", "RF-12 a 16"],
        ["5. Smart Split e nota fiscal", "Separação mão de obra × peças; leitura da NF-e de 44 dígitos com anti-replay, re-checagem em 26 h, teto de recibo MEI de R$ 150.", "Entregue (SEFAZ em produção depende de credenciais)", "RF-17 a 20"],
        ["6. Smart Escrow e PIN", "Retenção de 100% antes da execução, check-in/out por GPS (≤ 150 m), PIN de 4 dígitos, auto-release em 24 h e maturação D+2/5/7.", "Entregue (PIX em sandbox)", "RF-21 a 24"],
        ["7. Mediação em 3 camadas", "4ª aba “Em Mediação”, comparador antes/depois/defeito, SLA de 6 h/24 h, 2º especialista cego e clawback.", "Entregue", "RF-25 a 28"],
        ["8. Patrimônio e privacidade", "Passaporte ABNT NBR 5674 em PDF SHA-256, geo-lock HMAC até 00h00, protocolo silencioso anticoação.", "Entregue", "RF-29 a 38"],
        ["9. Gamificação, OTA e CEO", "RTS, 112 medalhas, avaliações duplo-cegas em 48 h, atualização OTA segura, cockpit CEO e pacote contábil.", "Entregue", "RF-39 a 42"],
    ]
    out += table_with_caption("Módulos do MVP, situação e requisitos", tbl([["Módulo", "O que contém", "Situação", "Requisitos"]] + rows, [0.20, 0.50, 0.18, 0.12], bold_first_col=True))
    out.append(sec("mvp", "Priorização do escopo (MoSCoW)"))
    rows = [
        ["Must (essencial)", "KYC bilateral; Smart Split; custódia + PIN; garantia em 3 camadas; antifraude; privacidade do endereço; LGPD.", "Entregue"],
        ["Should (importante)", "Passaporte ABNT NBR 5674; IA de triagem; gamificação; cockpit CEO; OTA.", "Entregue"],
        ["Could (desejável)", "Pré-diagnóstico visual por NPU; antecipação de recebíveis; Open Finance / PIX Automático.", "Planejado (2027)"],
        ["Won’t (agora)", "Marketplace de produtos; vínculo empregatício; mensalidade do profissional; operação fora de cidades-piloto.", "Fora do escopo"],
    ]
    out += table_with_caption("Priorização MoSCoW do produto", tbl([["Classe", "Itens", "Situação"]] + rows, [0.20, 0.62, 0.18], bold_first_col=True))
    out.append(sec("mvp", "Mapa de navegação do aplicativo"))
    out.append(figure(NavMap(height=330), "Mapa de navegação: entrada comum e as duas jornadas (cliente e profissional)"))
    out.append(sec("mvp", "O que falta para operar de verdade"))
    rows = [
        ["Constituir a SLU e obter CNPJ", "JUCEMG, inscrição municipal, NFS-e, Simples Nacional", "Depende dos 4 sinais verdes (D-30)"],
        ["Contas PJ de produção", "Banco Inter Empresas e Asaas (split/liquidação)", "Marco D-12"],
        ["Certificado digital e-CNPJ A1", "Cofre de segredos; tunel mTLS 1.3 para o banco", "Marco D-15"],
        ["Credenciais fiscais e de identidade", "SEFAZ (NF-e), SERPRO Datavalid e VIO", "Antes do piloto"],
        ["Política de privacidade pública", "Texto para lojas e para o app, com declaração do uso de IA de terceiros", "Antes da publicação"],
        ["Publicação nas lojas", "Google Play (.aab) e App Store (.ipa); PWA já disponível", "Após CNPJ"],
        ["Base inicial de profissionais", "15 a 20 profissionais ativos em Poços de Caldas (mínimo e ideal)", "Sinal Verde 3/4"],
    ]
    out += table_with_caption("Pré-requisitos de produção", tbl([["Item", "Detalhe", "Quando"]] + rows, [0.30, 0.46, 0.24], bold_first_col=True))
    return out


def cap_prototipo():
    out = chapter("prototipo", [
        "Os protótipos de alta fidelidade cobrem todas as jornadas: cadastro e KYC, pedido, orçamento, pagamento, execução, garantia e reputação.",
        "As imagens deste capítulo estão em tons de cinza para impressão em preto e branco.",
        "O produto atual (v2.36.0) evoluiu a partir desses protótipos: mantém o fluxo, mas acrescenta KYC em 4 etapas, geo-lock, mediação e Passaporte.",
    ])
    out.append(sec("prototipo", "Do protótipo ao produto"))
    out.append(P("O projeto produziu um conjunto de <b>protótipos de alta fidelidade</b> (telas realistas, já com conteúdo e identidade visual) para testar o fluxo antes e durante o desenvolvimento. "
                 "Depois, o aplicativo foi construído em Flutter com um sistema de design próprio (<i>Quiet Luxury Dark</i>, tokens semânticos e modo claro/escuro, contraste WCAG AA/AAA, container de 480 px). "
                 "Os protótipos continuam úteis como <b>modelo da solução</b>: mostram a lógica de cada tela; o produto atual a implementa com as regras de segurança descritas na Parte VI."))
    out.append(callout("Nota sobre os protótipos", "Os protótipos mostram valores e nomes ilustrativos (por exemplo, “Roberto Silva” e “Marcos Silva”) e foram desenhados antes de algumas regras do produto atual. "
                       "Eles servem como modelo da solução e da experiência, não como especificação final.", "premissa"))
    out.append(CondPageBreak(570))
    out.append(sec("prototipo", "Cadastro, verificação e termos"))
    caps = ["Escolha do perfil: contratar ou trabalhar", "Cadastro da conta", "Confirmação por e-mail (OTP de 6 dígitos)", "Verificação: frente do documento", "Verificação: selfie", "Registro profissional (CREA, CFT, CNPJ)", "Termos de prestação de serviços", "Perfil aprovado"]
    out.append(figure(ProtoGrid([asset("kyc_%d.jpg" % i) for i in range(1, 9)], caps), "Protótipo — fluxo de cadastro, verificação do profissional e termos"))
    out.append(P("<b>O que mostra:</b> o usuário escolhe entre <i>“Preciso de um serviço”</i> e <i>“Quero trabalhar”</i>, cria a conta, confirma o e-mail e, se for profissional, envia frente e verso do documento, selfie e registro "
                 "profissional (CREA, CFT ou CNPJ) para análise. Antes disso, aceita os termos (Cap. %d)." % CH_NUM["termos"]))
    out.append(CondPageBreak(570))
    out.append(sec("prototipo", "Jornada do cliente"))
    caps = ["Início, endereço e categorias", "Resultados da busca de profissionais", "Descrição do problema (passo 1 de 3)", "Agendamento (passo 2 de 3)", "Orçamento recebido", "Forma de pagamento", "Acompanhamento do pedido", "Avaliação do serviço"]
    out.append(figure(ProtoGrid([asset("cliente_%d.jpg" % i) for i in range(1, 9)], caps), "Protótipo — jornada do cliente, da busca à avaliação"))
    out.append(P("<b>O que mostra:</b> busca por categoria, descrição guiada em 3 passos, comparação de profissionais (nota, distância e taxa de visita), orçamento recebido, escolha da forma de pagamento (saldo, Pix ou cartão), "
                 "acompanhamento em tempo real e avaliação com gorjeta opcional."))
    out.append(CondPageBreak(570))
    out.append(sec("prototipo", "Jornada do profissional"))
    caps = ["Radar de chamados no mapa", "Detalhes do chamado e evidências", "Orçamento enviado e aguardando", "Fotos obrigatórias de evidência", "Liberar pagamento com PIN de 4 dígitos", "Serviço finalizado e pago", "Carteira e desempenho", "Garantia e portfólio"]
    out.append(figure(ProtoGrid([asset("prof_%d.jpg" % i) for i in range(1, 9)], caps), "Protótipo — jornada do profissional, do chamado ao pagamento"))
    out.append(P("<b>O que mostra:</b> radar com áreas de alta demanda, chamado com fotos e relato do cliente, orçamento em um campo, exigência de 4 fotos de evidência, validação do PIN do cliente, "
                 "saldo e histórico da carteira e vitrine de portfólio e garantia."))
    out.append(CondPageBreak(570))
    out.append(sec("prototipo", "Garantia, mediação e reputação"))
    caps = ["Resumo do agendamento com pagamento protegido", "Pagamento seguro por Pix copia-e-cola", "Garantia e segurança: dinheiro 100% protegido", "Mediação em andamento", "Central de ajuda: triagem do motivo", "Solicitação enviada e prazo de resposta", "Painel de conquistas", "Conquista desbloqueada"]
    out.append(figure(ProtoGrid([asset("garantia_%d.jpg" % i) for i in range(1, 9)], caps), "Protótipo — pagamento protegido, mediação, suporte e conquistas"))
    out.append(P("<b>O que mostra:</b> o aviso de que o valor fica retido até o aceite do cliente; a mediação quando o serviço não agrada (pagamento retido, equipe analisa); o suporte com upload de evidências "
                 "e prazo de resposta; e a gamificação com conquistas para o profissional."))
    out.append(sec("prototipo", "Sistema de design do produto"))
    rows = [
        ["Quiet Luxury Dark", "Estética sóbria, fundo profundo e contraste alto; reduz fadiga visual e destaca a câmera no KYC.", "ADR-0014"],
        ["Tokens semânticos", "Cores com função (ação, sucesso, alerta, perigo); modo claro, escuro e automático.", "ADR-0014"],
        ["Container de 480 px", "Geometria mobile idêntica em Android, iOS e navegador (PWA).", "main.dart"],
        ["Acessibilidade", "Contraste mínimo de 4,5:1 (texto AAA em 15,6:1); zero overflow de 320 a 480 px; ditado por voz.", "RNF-01 a 05"],
        ["Movimento", "Animações a 120 FPS com respeito à preferência de “reduzir movimento”.", "RNF-06"],
    ]
    out += table_with_caption("Princípios do sistema de design", tbl([["Princípio", "Descrição", "Referência"]] + rows, [0.22, 0.58, 0.20], bold_first_col=True))
    return out


def cap_validacao():
    out = chapter("validacao", [
        "Validar é testar as hipóteses de maior risco com o menor custo possível, antes de escalar.",
        "Já realizados: descoberta com N = 46, MVP funcional e homologação em campo (HOM-01 a HOM-07). Planejados: smoke test, concierge e mágico de Oz em condomínios; teste A/B ainda não foi adotado.",
        "As interações com o público geram aprendizados reais, já incorporados ao produto (OTP, CPF, telefone, foto de tela, ícone adaptativo).",
    ])
    out.append(sec("validacao", "As técnicas de validação e o que já foi feito"))
    out.append(P("Antes de investir pesado, uma startup usa técnicas que simulam o produto para medir o interesse real. As quatro mais conhecidas são: <b>Mágico de Oz</b> (o cliente acha que o sistema é automático, mas há pessoas por trás), "
                 "<b>Teste de fumaça</b> (<i>smoke test</i>: anunciar o produto, por exemplo em uma página, e medir cadastros antes de construí-lo), <b>Teste A/B</b> (comparar duas versões com públicos diferentes) e "
                 "<b>Concierge</b> (entregar o serviço manualmente para aprender). A tabela mostra como cada uma se aplica ao Desperrengue e qual o status honesto."))
    rows = [
        ["Descoberta de clientes (Mom Test)", "Entrevistas sobre comportamento passado.", "Pesquisa bilateral com 46 pessoas.", "<b>Realizado</b>", "Cap. %d e %d" % (CH_NUM["pesquisa_plano"], CH_NUM["pesquisa_result"])],
        ["Protótipo de alta fidelidade", "Telas realistas para testar o fluxo.", "Mais de 80 imagens de telas, organizadas por jornada.", "<b>Realizado</b>", "Cap. %d" % CH_NUM["prototipo"]],
        ["MVP funcional em produção (beta)", "Produto real, ainda pequeno.", "App Flutter + Supabase + kyc_engine; APK beta e PWA; 826+ testes.", "<b>Realizado</b>", "Cap. %d e %d" % (CH_NUM["mvp"], CH_NUM["qualidade"])],
        ["Homologação em campo", "Ensaios em celulares reais, 4G/5G/Wi-Fi.", "Checklist HOM-01 a HOM-07 aprovado.", "<b>Realizado</b>", "Tabela abaixo"],
        ["Concierge / Mágico de Oz", "Serviço entregue com apoio manual por trás do app.", "Captação em condomínios de Poços de Caldas com verificação assistida de profissionais e pedidos.", "<b>Planejado</b> (Cenário Lean)", "Registrar resultados"],
        ["Teste de fumaça (smoke test)", "Anúncio e lista de espera antes de investir.", "Página/landing por condomínio e CEP com botão “quero ser avisado”; medir conversão.", "<b>Planejado</b>", "Meta de cadastros a definir"],
        ["Teste A/B", "Duas versões, dois grupos.", "Textos do onboarding de KYC, botão “orçar grátis”, prêmio SOS.", "<b>Ainda não adotado</b>", "Previsto no piloto"],
    ]
    out += table_with_caption("Técnicas de prototipagem e validação: aplicação e status", tbl([["Técnica", "Ideia", "No Desperrengue", "Status", "Evidência"]] + rows, [0.18, 0.20, 0.31, 0.15, 0.16], bold_first_col=True))
    out.append(callout("Atenção — honestidade da validação", "As técnicas “Planejado” e “Ainda não adotado” não têm resultados no repositório. Se a equipe já executou algum desses experimentos, é preciso registrar data, "
                       "número de participantes e resultado (Apêndice E). Este documento não afirma resultados que não foram documentados.", "atencao"))
    out.append(sec("validacao", "Homologação empírica em campo"))
    out.append(P("O <b>Protocolo de Homologação Empírica em Campo</b> (Android e iOS) valida o que testes automáticos não alcançam: câmeras reais, microfone, GPS, luz do ambiente e rede móvel. "
                 "Cada ensaio tem um critério de aceite objetivo e todos os sete estão aprovados no checklist do repositório."))
    rows = [
        ["HOM-01", "Ícone adaptativo (safe-zone de 66%)", "Android / iOS", "Geometria nítida, sem corte nas máscaras do launcher."],
        ["HOM-02", "CPF módulo 11 e telefone obrigatório", "Cliente", "Rejeita CPF inválido; exige telefone com DDD."],
        ["HOM-03", "Câmera frontal ao vivo + 3 desafios", "Cliente / Profissional", "Visor oval no app; rejeita tela de computador; valida 3 movimentos."],
        ["HOM-04", "Scanner ISO ID-1 + OCR (horizontal e vertical)", "Cliente / Profissional", "Gira de 0° a 270°; bloqueia cartão liso; mostra OCR na tela."],
        ["HOM-05", "Mapa geoespacial ordenado (1º, 2º, 3º)", "Cliente", "Marcadores numerados em tempo real pela cascata."],
        ["HOM-06", "Guarda forense dHash + PIN de 4 dígitos", "Ambos", "Bloqueia foto repetida; liquida por PIN ou abre a 4ª aba."],
        ["HOM-07", "Passaporte do imóvel (ABNT NBR 5674)", "Cliente", "Estado vazio sem dados falsos; exporta PDF com SHA-256."],
    ]
    out += table_with_caption("Matriz de homologação em campo (todos os itens aprovados)", tbl([["Código", "Ensaio", "Quem executa", "Critério de aceite"]] + rows, [0.10, 0.31, 0.17, 0.42], bold_first_col=True))
    out.append(sec("validacao", "Validação da proposta de valor"))
    rows = [
        ["Moradores confiam mais em profissionais verificados.", "Taxa de conclusão do KYC; avaliação do selo.", "Sem dado ainda do piloto; 91,3% de adesão projetada.", "Medir no piloto: % de pedidos de quem tem selo."],
        ["Profissionais preferem orçar de graça e sem taxa sobre peças.", "Rejeição às moedas; adesão ao app.", "100% rejeitam moedas (18/18).", "Medir cadastro e ativação de profissionais em Poços."],
        ["Pagamento por PIN e custódia reduzem o medo de pagar adiantado.", "% de OS liquidadas por PIN (meta ≥ 80%).", "Fluxo validado em HOM-06; métrica ainda não medida em volume.", "Acompanhar no cockpit CEO e no BSC."],
        ["Garantia de 3 camadas reduz o desamparo.", "Resolução na camada 1 ≥ 75%; ICA ≥ 1,5×.", "Regras e testes adversariais aprovados; dados reais pendentes.", "Medir sinistralidade do fundo."],
        ["O Passaporte gera valor para imobiliárias e seguradoras.", "Interesse B2B (cartas de intenção, pilotos).", "Sem validação B2B ainda.", "Entrevistas com 5 a 10 imobiliárias; pré-piloto da API."],
    ]
    out += table_with_caption("Hipóteses de valor, métrica, evidência atual e próximo passo", tbl([["Proposta a validar", "Métrica", "Evidência atual", "Próximo passo"]] + rows, [0.28, 0.22, 0.28, 0.22], bold_first_col=True))
    out.append(sec("validacao", "Interação com o público"))
    out.append(P("O Desperrengue interage com o público em <b>três momentos</b>: antes de construir (entrevistas), durante o desenvolvimento (testadores em aparelhos reais) e durante o uso (avaliações, suporte, mediação e telemetria). "
                 "Cada mecanismo produz informação para decidir:"))
    rows = [
        ["Entrevistas de descoberta (N = 46)", "Antes de construir", "Confirmou dores e adesão; definiu o escopo (Cap. %d)." % CH_NUM["pesquisa_result"]],
        ["Testadores em aparelhos reais (APK beta e PWA)", "Desenvolvimento", "Protocolo de homologação em campo; defeitos de câmera, luz e rede."],
        ["Avaliações cegas bidirecionais (48 h)", "Uso", "Reputação sem retaliação; ranqueamento bayesiano e selos (ADR-0011)."],
        ["Central de ajuda e tíquetes com SLA", "Uso", "Triagem do motivo, upload de evidências e prazo de resposta."],
        ["Mediação em 3 camadas", "Uso", "Registra defeitos reais e alimenta o índice de cobertura do fundo."],
        ["Telemetria em tempo real (cockpit CEO)", "Uso", "Eventos ao vivo de cadastro, pedidos, pagamentos e disputas."],
        ["Atualização OTA e avisos no app", "Uso", "Comunicação de versões e de renovação de segurança (15 e 5 dias)."],
    ]
    out += table_with_caption("Mecanismos de interação com o público e informação gerada", tbl([["Mecanismo", "Quando", "O que se aprende"]] + rows, [0.34, 0.16, 0.50], bold_first_col=True))
    out.append(sec("validacao", "Aprendizados de campo já incorporados ao produto"))
    rows = [
        ["Telefone opcional no cadastro", "Cliente podia concluir sem contato válido.", "Telefone com DDD tornou-se obrigatório (HOM-02)."],
        ["CPFs inválidos passavam por erro de digitação", "Falha na etapa 1 do KYC.", "Validação módulo 11 em tempo real e unicidade por hash."],
        ["Foto de monitor ou parede na prova de vida", "Risco de fraude por replay.", "Filtro de pele (YCbCr) e razão de azul de tela; rejeição imediata."],
        ["Foto de mesa de madeira ou cartão liso no scanner", "Falsos positivos do detector.", "Recorte do núcleo (12%) e diferença absoluta média."],
        ["Código OTP quebrado no Gmail Android", "Usuário não conseguia digitar o código.", "Código em linha única, referência #XXXX e janela de 2 desafios (v2.14.1)."],
        ["Telas com dados fictícios", "Perda de confiança e risco de erro.", "Política Zero-Fake: estados vazios educativos e métricas reais."],
        ["Ícone cortado em alguns launchers", "Marca ilegível.", "Ícone adaptativo com safe-zone de 66%."],
        ["Limite de tentativas de cadastro", "Usuário travado sem entender.", "Tratamento de ERR_SIGNUP_GUARD_RATE_LIMITED e limpeza de senhas antes do OTP."],
    ]
    out += table_with_caption("Aprendizados registrados no changelog e no protocolo de campo", tbl([["Situação observada", "Problema", "Mudança no produto"]] + rows, [0.32, 0.28, 0.40], bold_first_col=True))
    out.append(sec("validacao", "Plano de validação para o piloto"))
    rows = [
        ["Ativação de profissionais", "≥ 15 profissionais ativos em Poços de Caldas (ideal 20)", "Semana 1 a 4", "Sinal Verde 3/4"],
        ["Conversão do KYC", "% de cadastros que concluem a verificação", "Contínuo", "A definir após os primeiros 100 cadastros"],
        ["Liquidação por PIN", "≥ 80% das OS", "Primeiras 100 OS", "Meta do BSC"],
        ["Take efetivo sobre o GMV", "Receita ÷ GMV por mês", "Primeiras 100 OS", "Compatível com a projeção (Cap. %d)" % CH_NUM["projecao"]],
        ["Tempo de despacho", "SLA SOS inferior a 60 s", "Contínuo", "98,4% (meta de referência)"],
        ["Teste A/B de copy do KYC", "Taxa de conclusão da etapa 3", "Semana 2 a 6", "Aumento relativo significativo"],
    ]
    out += table_with_caption("Experimentos do piloto e critérios de sucesso", tbl([["Experimento", "Métrica", "Janela", "Critério"]] + rows, [0.26, 0.34, 0.16, 0.24], bold_first_col=True))
    return out


def cap_rf():
    out = chapter("rf", [
        "O sistema tem 42 requisitos funcionais (RF-01 a RF-42), organizados em 8 domínios, segundo a norma ISO/IEC/IEEE 29148.",
        "Cada domínio traz a faixa de requisitos, as capacidades entregues, o ator e as regras que o sustentam.",
        "A rastreabilidade liga cada regra a uma migração SQL, um arquivo Dart e uma suíte de testes.",
    ])
    out.append(sec("rf", "Visão geral dos 8 domínios"))
    out.append(P("Um <b>requisito funcional</b> descreve <i>o que o sistema faz</i>. Eles foram agrupados em oito domínios que seguem a jornada do usuário, da identidade à gestão:"))
    rows = [
        ["1. Identidade e LGPD", "RF-01 a 05", "Cliente e profissional", ["Autenticação PKCE com OTP por e-mail.", "Perfil dual-mode com herança do KYC (+30 pts de RTS).", "Termos por papel, aceite assinado (SHA-256) e fast-track.", "Exclusão seletiva (cliente, profissional ou total) com dossiê PDF.", "Renovação de segurança a cada 90 dias, com avisos em 15 e 5 dias."]],
        ["2. Jornada do cliente", "RF-06 a 11", "Cliente", ["Abertura por voz ou SOS em menos de 60 s.", "33 categorias com ícones duotone.", "Remoção de EXIF/GPS das fotos antes do envio.", "Triagem por IA multimodal e guia de contenção imediata.", "Comparação de orçamentos; mapa em tela cheia com rota (OSRM)."]],
        ["3. Jornada do profissional", "RF-12 a 16", "Profissional", ["Radar por especialidade na cascata de 5 degraus.", "Orçamento gratuito.", "Agenda protegida e chat.", "Carteira bipartida com saque por PIX.", "Vitrine de portfólio e reputação (RTS)."]],
        ["4. Smart Split e SEFAZ", "RF-17 a 20", "Profissional", ["Segregação mão de obra × peças (taxa 0% nas peças).", "Leitura da chave de NF-e de 44 dígitos (módulo 11) com anti-replay.", "Re-checagem fiscal em 26 h.", "Teto de R$ 150 para recibo MEI."]],
        ["5. Smart Escrow e PIN", "RF-21 a 24", "Ambos", ["Retenção de 100% antes da execução.", "Check-in e check-out por GPS (≤ 150 m).", "PIN presencial de 4 dígitos; auto-release em 24 h (SKIP LOCKED).", "Maturação D+2, D+5 ou D+7 por reputação."]],
        ["6. Mediação em 3 camadas", "RF-25 a 28", "Ambos", ["4ª aba “Em Mediação” com cronômetro.", "Comparador antes/depois/defeito.", "SLA de 6 h (aceite) e 24 h (reparo) do 1º profissional.", "Despacho cego de 2º especialista e clawback."]],
        ["7. Patrimônio, KYC e geo", "RF-29 a 38", "Ambos", ["Passaporte ABNT NBR 5674 em PDF SHA-256.", "Prova de vida oval e scanner ISO ID-1 com OCR e face match.", "VIO PKCS#7 (ICP-Brasil) e anti-swap de 180 s.", "PIN silencioso anticoação.", "Geo-lock HMAC até 00h00 do dia do serviço."]],
        ["8. Gamificação, OTA e CEO", "RF-39 a 42", "Ambos e CEO", ["112 medalhas e conquistas.", "Avaliações duplo-cegas (48 h).", "Atualização OTA segura por releases HTTPS.", "Cockpit CEO (Dual-APK) e pacote contábil mensal."]],
    ]
    data = [["Domínio", "Faixa", "Ator", "Capacidades"]]
    for a, b, c_, items in rows:
        data.append([a, b, c_, bullets(items, style="tc", left=9)])
    out += table_with_caption("Requisitos funcionais por domínio", tbl(data, [0.18, 0.10, 0.14, 0.58], bold_first_col=True, align=["L", "C", "L", "L"]))
    out.append(sec("rf", "Rastreabilidade: da regra ao teste"))
    out.append(P("Cada regra normativa do sistema é implementada em SQL, consumida no aplicativo e coberta por testes. A matriz abaixo mostra os principais elos (os nomes de arquivos são os do repositório):"))
    rows = [
        ["RN-CAM-01 a 03 (custódia e garantia)", "<font name='Mono'>20261108110000_high_perf_warranty_antifraud_engine.sql</font>: complete_job_and_schedule_escrow, settle_escrow_with_carveout_and_maturation, open_warranty_mediation, trigger_layer3_rework", "<font name='Mono'>warranty_escrow_service.dart</font>, <font name='Mono'>fintech_warranty_widgets.dart</font>", "<font name='Mono'>fintech_warranty_security_test.dart</font>, <font name='Mono'>security_smoke.sql</font>"],
        ["RN-AF-01 a 14 (antifraude)", "Mesma migração: hamming_distance_64, invariantes de cobertura e de disjunção de identidade", "<font name='Mono'>perceptual_hash_guard.dart</font>, <font name='Mono'>anti_bypass_fintech_controller.dart</font>", "<font name='Mono'>red_team_warranty_and_kyc_forensics_test.dart</font>"],
        ["RN-MZ-01 a 05 (marco zero)", "calculate_relative_trust_score; gatilho trg_sync_profile_trust_and_rank", "<font name='Mono'>fintech_warranty_models.dart</font>", "Suítes de segurança e red team"],
        ["RN-KYC-01 a 06", "<font name='Mono'>20261108120000_client_kyc_biometrics_and_ocr.sql</font>: is_valid_cpf, submit_client_kyc", "<font name='Mono'>client_setup_screen.dart</font>, <font name='Mono'>document_ocr_and_liveness_service.dart</font>", "Red team e <font name='Mono'>security_smoke.sql</font>"],
        ["Passaporte ABNT NBR 5674", "<font name='Mono'>20261106120000_category_match_orders_dossier.sql</font>", "<font name='Mono'>desperrengue_official_pdf_service.dart</font>", "<font name='Mono'>dossier_test.dart</font>"],
        ["Exclusão LGPD escopada", "<font name='Mono'>20261107100000_scoped_account_deletion.sql</font>: delete_own_account_scoped", "<font name='Mono'>delete_account_screen.dart</font>", "<font name='Mono'>account_screens_test.dart</font>"],
        ["Geo-privacidade temporal (ADR-0022)", "Funções _geo_fuzzy_center (HMAC-SHA256) e get_job_location_for_viewer", "<font name='Mono'>geo_privacy_policy_engine.dart</font>", "<font name='Mono'>geo_privacy_policy_engine_test.dart</font>"],
    ]
    out += table_with_caption("Matriz de rastreabilidade (regra × SQL × Dart × teste)", tbl([["Regra / função", "SQL e RPC", "Aplicativo (Dart)", "Teste automatizado"]] + rows, [0.18, 0.34, 0.26, 0.22], bold_first_col=True, fs=8.8))
    return out


def cap_rnf():
    out = chapter("rnf", [
        "Os 25 requisitos não funcionais (RNF-01 a RNF-25) seguem a norma ISO/IEC 25010 e estão quantificados em 5 famílias.",
        "Metas centrais: 120 FPS (≤ 8,33 ms por quadro), busca em O(log N + K) em menos de 12 ms, zero deadlocks e valores em centavos inteiros.",
        "Cada requisito tem um método de verificação automatizado (análise estática, testes e guardas estáticas no CI).",
    ])
    out.append(sec("rnf", "O que são requisitos não funcionais"))
    out.append(P("Um <b>requisito não funcional</b> descreve <i>como</i> o sistema deve se comportar: rapidez, segurança, facilidade de uso, estabilidade e manutenção. "
                 "Eles foram escritos de forma <b>mensurável</b>, para que possam ser testados, e agrupados nas características da ISO/IEC 25010."))
    rows = [
        ["Usabilidade (WCAG AA/AAA)", "RNF-01 a 05", ["Contraste ≥ 4,5:1 (texto AAA em 15,6:1).", "Zero overflow de 320 px (com fonte 1,4×) a 480 px.", "Abertura de pedido por voz em menos de 60 s.", "Zero jargão técnico no KYC."], "Testes de widget e de guardas do design system"],
        ["Desempenho (120 FPS)", "RNF-06 a 10", ["Quadro ≤ 8,33 ms; trabalho pesado em Isolate.run.", "Cache de imagens em RAM L1 com 0 ms (96 MiB).", "Busca por caixa delimitadora em O(log N + K), menos de 12 ms.", "Hamming de dHash e badges em O(1)."], "Testes de unidade, benchmarks e revisão de complexidade"],
        ["Confiabilidade (zero deadlocks)", "RNF-11 a 15", ["Ordem global de bloqueios R1 &lt; R2 &lt; R3 &lt; R4 (grafo acíclico).", "Moeda em BIGINT (centavos): erro de ponto flutuante igual a zero.", "Idempotência com UUID v4 em operações PIX.", "Rota curva offline como fallback do roteamento."], "SQL smoke tests, ~4.400 combinações de centavos no Smart Split"],
        ["Segurança (zero-trust)", "RNF-16 a 20", ["RLS forçado e funções SECURITY DEFINER.", "Geo-lock com HMAC-SHA256 (raio 500–800 m).", "Remoção de 100% do EXIF; AES-256-GCM no motor KYC.", "VIO PKCS#7 (ICP-Brasil) e mTLS com SERPRO."], "Red team (SEC-01 a 09), testes Python e SQL"],
        ["Manutenibilidade (clean 4L)", "RNF-21 a 25", ["4 camadas estritamente desacopladas.", "Zero warnings no flutter analyze.", "Dual-APK: app público com 0 byte de código administrativo.", "Atualização OTA somente via releases HTTPS."], "Guardas estáticas (eng_static_guards_test) e CI"],
    ]
    data = [["Família (ISO 25010)", "Faixa", "Requisitos quantificados", "Como é verificado"]]
    for a, b, items, v in rows:
        data.append([a, b, bullets(items, style="tc", left=9), v])
    out += table_with_caption("Requisitos não funcionais quantificados", tbl(data, [0.19, 0.10, 0.45, 0.26], bold_first_col=True, align=["L", "C", "L", "L"]))
    out.append(callout("Eficiência econômica", "A indexação B-Tree e o processamento em isolates mantêm o custo de servidor em cerca de <b>R$ 0,034 por ordem de serviço</b>, o que sustenta a margem do modelo de negócio (Cap. %d)." % CH_NUM["unit"], "resumo"))
    return out


def cap_regras():
    out = chapter("regras", [
        "O sistema obedece a 32 regras de negócio normativas, agrupadas em 5 famílias: CAM, AF, MZ, KYC e GEO.",
        "As regras são executadas no banco de dados em transações atômicas, e não apenas na interface; por isso não podem ser burladas pelo aplicativo.",
        "Cada regra tem um código estável (por exemplo RN-CAM-01) usado em requisitos, testes e documentos.",
    ])
    out.append(sec("regras", "As cinco famílias de regras"))
    rows = [
        ["RN-CAM", "01 a 03", "Custódia e garantia em 3 camadas", "Como o dinheiro é retido, liberado e protegido."],
        ["RN-AF", "01 a 14", "Antifraude (6 vetores)", "Travas contra conluio, fraude de evidência, bypass e contas falsas."],
        ["RN-MZ", "01 a 05", "Marco zero (cold start)", "Como começar em uma cidade nova sem fundo nem histórico."],
        ["RN-KYC", "01 a 06", "Verificação biométrica e OCR", "Como saber que a pessoa é quem diz ser."],
        ["RN-GEO", "01 a 04", "Privacidade geográfica", "Quando o endereço pode ser exibido."],
    ]
    out += table_with_caption("Famílias de regras (32 no total)", tbl([["Família", "Códigos", "Tema", "Pergunta que responde"]] + rows, [0.14, 0.12, 0.30, 0.44], bold_first_col=True))
    out.append(sec("regras", "Custódia e garantia (RN-CAM)"))
    rows = [
        ["RN-CAM-01", "Custódia condicional e maturação escalonada", "100% do valor fica retido (LOCKED_100). Após o PIN ou 24 h sem disputa, o repasse líquido entra em maturação por D+7 (iniciante), D+5 (padrão) ou D+2 (âncora verificada)."],
        ["RN-CAM-02", "Retorno técnico prioritário e fundo de 1,5%", "De cada serviço, 1,5% da mão de obra vai ao fundo (equilíbrio em 66,67 serviços). Se houver falha em até 90 dias, o 1º profissional tem 6 h para aceitar e 24 h para consertar sem custo."],
        ["RN-CAM-03", "Despacho cego do 2º especialista e clawback first", "Se o SLA estoura, o servidor sorteia um 2º especialista sem vínculo com as partes; o custo é descontado primeiro da retenção do infrator (clawback) e depois do fundo."],
    ]
    out += table_with_caption("Regras de custódia e garantia", tbl([["Código", "Nome", "Regra"]] + rows, [0.13, 0.29, 0.58], bold_first_col=True))
    out.append(sec("regras", "Antifraude: 14 travas contra 6 vetores (RN-AF)"))
    rows = [
        ["V1. Conluio triplo (cash-out)", "RN-AF-01 a 04", "Proibição de estorno em espécie; sorteio cego no servidor; disjunção de dispositivo, CPF, face e grafo; clawback first e penalidade de −50 pontos no RTS."],
        ["V2. Sequestro de escrow / sabotagem pós-serviço", "RN-AF-05 a 07", "Check-in e check-out por GPS ≤ 150 m; PIN presencial; auto-release em 24 h sem disputa."],
        ["V3. Falso defeito / reciclagem de fotos", "RN-AF-08 a 10", "Câmera física obrigatória; bloqueio de GPS falso (isMocked); distância de Hamming ≥ 5 bits entre fotos (O(1))."],
        ["V4. Evasão por inflação de materiais / retrabalho", "RN-AF-11 a 12", "Smart Split (0% em peças com NF-e); teto de cobertura da camada 3 limitado ao valor da mão de obra."],
        ["V5. Quebra atuarial no cold start e monopólio de resgate", "RN-AF-13", "Reserva D+7 para iniciantes e quarentena (cooldown) de 24 h entre acionamentos da camada 3."],
        ["V6. Ataque Sybil e contas laranja", "RN-AF-14", "UNIQUE em cpf_hash e face_hash; trava de titularidade igual do PIX (same-holder)."],
    ]
    out += table_with_caption("Matriz de defesa: vetores de ataque × travas", tbl([["Vetor de ataque", "Regras", "Travas"]] + rows, [0.30, 0.14, 0.56], bold_first_col=True))
    out.append(sec("regras", "Marco zero e reputação (RN-MZ)"))
    rows = [
        ["RN-MZ-01", "Maturação escalonada D+7 / D+5 / D+2", "Inverte a fonte pagadora nos primeiros serviços de contas iniciantes: a retenção do próprio profissional financia um eventual retrabalho."],
        ["RN-MZ-02", "RTS calculado em O(1)", "Soma +30 (KYC e biometria), +20 (MEI com 6 meses ou mais), +20 (certificação técnica), +6 por serviço concluído (até 30) e −50 por garantia abandonada."],
        ["RN-MZ-03", "Cascata de 5 degraus", "Permite despacho imediato mesmo quando os degraus 1 e 2 estão vazios em uma cidade nova, usando com segurança os degraus 3 e 4."],
        ["RN-MZ-04", "Reserva semente e circuit breaker", "Aporte inicial do fundo (cold start) e congelamento preventivo quando há disputa aberta."],
        ["RN-MZ-05", "Profissionais âncora e quarentena de 24 h", "Flag de âncora confiável combinada com espera de 24 h entre acionamentos da camada 3."],
    ]
    out += table_with_caption("Regras do marco zero", tbl([["Código", "Nome", "Regra"]] + rows, [0.12, 0.28, 0.60], bold_first_col=True))
    out.append(sec("regras", "Verificação biométrica e OCR (RN-KYC)"))
    rows = [
        ["RN-KYC-01", "CPF módulo 11 e unicidade", "Valida os dois dígitos verificadores e indexa o CPF por hash SHA-256 salgado (único)."],
        ["RN-KYC-02", "Prova de vida na moldura oval", "Câmera frontal; fração de pele entre 22% e 82%; rejeição de monitores; piscada nos dois olhos; rotação da cabeça de pelo menos 18°."],
        ["RN-KYC-03", "Scanner guiado ISO/IEC 7810 ID-1", "Moldura 1,586:1 para frente e verso de CNH, RG ou CIN; nitidez (variância Laplaciana ≥ 110) e reflexo ≤ 8,5%."],
        ["RN-KYC-04", "Recorte do núcleo (12%) e anti-duplicidade", "Descarta 12% das bordas antes do dHash de 64 bits e da diferença absoluta média; bloqueia frente e verso idênticos (Hamming &lt; 5)."],
        ["RN-KYC-05", "Face match 1:1 em 4 orientações", "Compara a selfie ao recorte 3×4 do documento em 0°, 90°, 180° e 270°; exige similaridade mínima definida em código (68%–78%, conforme versão)."],
        ["RN-KYC-06", "OCR e compatibilidade de nome", "Exibe os dados extraídos e exige compatibilidade de pelo menos 80% do nome civil com o informado na etapa 1."],
    ]
    out += table_with_caption("Regras do KYC biométrico", tbl([["Código", "Nome", "Regra"]] + rows, [0.12, 0.28, 0.60], bold_first_col=True))
    out.append(sec("regras", "Privacidade geográfica (RN-GEO)"))
    rows = [
        ["RN-GEO-01", "Fase de cotação (openQuoting)", "O profissional vê só um círculo de 500–800 m centrado em ponto deslocado por HMAC-SHA256, com bairro, cidade e UF."],
        ["RN-GEO-02", "Agendado para o futuro (confirmedFuture)", "Mantém o círculo; aviso “Endereço completo liberado no dia do atendimento”; sem pino exato, rota ou botões de navegação."],
        ["RN-GEO-03", "Dia do serviço (a partir de 00h00, horário de Brasília)", "Libera logradouro, número, complemento, referência e mapa exato com rota."],
        ["RN-GEO-04", "Encerrado (concluído, cancelado ou em disputa)", "Dados prediais e rota voltam a ficar permanentemente ocultos (LGPD, Art. 6º, III). Fotos têm o EXIF removido."],
    ]
    out += table_with_caption("As 4 fases temporais da privacidade do endereço", tbl([["Código", "Fase", "Regra"]] + rows, [0.12, 0.30, 0.58], bold_first_col=True))
    return out


def cap_us():
    out = chapter("us", [
        "Sete histórias de usuário (US-01 a US-07) cobrem a jornada do cliente, do profissional e do gestor, cada uma ligada a regras e requisitos.",
        "Cada história recebe critérios de aceite no formato Dado–Quando–Então, derivados das regras.",
        "O backlog é priorizado por MoSCoW e WSJF; as fases 1 a 4 estão concluídas e a fase 5 (B2B) está em andamento.",
    ])
    out.append(sec("us", "Catálogo de histórias de usuário"))
    out.append(P("Uma <b>história de usuário</b> descreve uma necessidade no formato: <i>“Como [persona], eu quero [ação], para que [valor]”</i>. Elas conectam as personas aos requisitos."))
    rows = [
        ["US-01", "Usuário unificado", "Fazer onboarding com CPF módulo 11, prova de vida e scanner ID-1 e alternar entre Cliente e Profissional.", "Contratar ou trabalhar em uma única conta, com selo verificado e sem refazer o KYC.", "RN-KYC-01..06"],
        ["US-02", "Cliente", "Abrir um chamado por voz (menos de 60 s), com remoção automática de EXIF/GPS e máscara espacial.", "Receber socorro rápido sem expor o endereço exato antes do dia agendado.", "RF-06 · RN-GEO"],
        ["US-03", "Profissional", "Enviar orçamentos gratuitos separando mão de obra de peças fiscais (0% de comissão).", "Não perder dinheiro com moedas nem ter a margem confiscada sobre materiais.", "RF-13 · RF-17"],
        ["US-04", "Profissional", "Registrar fotos antes e depois pela câmera traseira, com validação imediata de GPS e dHash.", "Provar a execução no local e acelerar a liberação do pagamento.", "RN-AF-03/04"],
        ["US-05", "Cliente", "Aprovar com PIN de 4 dígitos (ou abrir a aba Mediação em 24 h / 90 dias de garantia).", "Liberar a custódia com segurança ou obter reparo prioritário ou 2º especialista grátis.", "RN-CAM-01..03"],
        ["US-06", "Cliente", "Exportar o Passaporte ABNT NBR 5674 em PDF SHA-256 ou solicitar exclusão granular (LGPD).", "Comprovar o histórico técnico do imóvel ou exercer controle sobre os dados.", "RF-04 · RF-29"],
        ["US-07", "CEO / Administrador", "Auditar DRE CPC 47, tesouraria bivalente e alertas antifraude em app isolado.", "Gerir o negócio em tempo real sem expor área administrativa no APK público.", "ADR-0023 · RF-35"],
    ]
    out += table_with_caption("Histórias de usuário", tbl([["ID", "Persona", "Eu quero...", "Para que...", "Regra"]] + rows, [0.08, 0.12, 0.32, 0.32, 0.16], bold_first_col=True, fs=8.8))
    out.append(sec("us", "Critérios de aceite (Dado–Quando–Então)"))
    out.append(P("Os critérios abaixo foram <b>derivados</b> das regras de negócio para tornar cada história testável; eles correspondem aos cenários cobertos pelos testes automatizados descritos no %s." % R("qualidade")))
    rows = [
        ["US-01", "<b>Dado</b> um CPF com dígito verificador inválido, <b>quando</b> o usuário avança na etapa 1, <b>então</b> o sistema bloqueia e informa o erro. <b>Dado</b> um monitor na frente da câmera, <b>quando</b> tenta a prova de vida, <b>então</b> a captura é rejeitada."],
        ["US-02", "<b>Dado</b> um pedido em cotação, <b>quando</b> o profissional abre o chamado, <b>então</b> vê apenas um círculo de 500–800 m e o aviso de liberação do endereço no dia."],
        ["US-03", "<b>Dado</b> um orçamento com R$ 150 de mão de obra e R$ 90 de peças com NF-e, <b>quando</b> o serviço é liquidado, <b>então</b> a taxa incide só sobre R$ 150 e as peças são reembolsadas integralmente."],
        ["US-04", "<b>Dado</b> uma foto “depois” idêntica à “antes”, <b>quando</b> o profissional tenta finalizar, <b>então</b> o envio é bloqueado (distância de Hamming ≤ 5)."],
        ["US-05", "<b>Dado</b> o PIN correto informado pelo cliente, <b>quando</b> o profissional o digita, <b>então</b> a liquidação ocorre no ato. <b>Dado</b> uma contestação em até 24 h, <b>então</b> a aba Mediação é aberta e a maturação é congelada."],
        ["US-06", "<b>Dado</b> uma conta sem serviços, <b>quando</b> o cliente abre o Passaporte, <b>então</b> vê a jornada educativa sem dados falsos; <b>após</b> um serviço, <b>então</b> pode exportar o PDF com selo SHA-256."],
        ["US-07", "<b>Dado</b> o modo SANDBOX_PRE_CNPJ, <b>quando</b> o CEO abre o semáforo SLU, <b>então</b> vê quais dos 4 critérios estão verdes e qual o teto seguro de retirada de lucros."],
    ]
    out += table_with_caption("Critérios de aceite das histórias de usuário (derivados das regras)", tbl([["História", "Critério de aceite"]] + rows, [0.12, 0.88], bold_first_col=True))
    out.append(sec("us", "Backlog priorizado"))
    out.append(P("O backlog foi construído com <b>MoSCoW</b> (essencial, importante, desejável, não agora) e <b>WSJF</b> (<i>Weighted Shortest Job First</i>: valor ÷ tamanho). Os épicos abaixo resumem o estado atual:"))
    rows = [
        ["E1. Identidade, KYC e LGPD", "Must", "Entregue", "Base de confiança."],
        ["E2. Pedido, triagem e mapa", "Must", "Entregue", "Reduz fricção e tempo de despacho."],
        ["E3. Orçamento, Smart Split e NF-e", "Must", "Entregue", "Resolve a evasão por bitributação."],
        ["E4. Escrow, PIN e maturação", "Must", "Entregue (sandbox)", "Protege os dois lados."],
        ["E5. Mediação e fundo de garantia", "Must", "Entregue", "Garantia real autossustentável."],
        ["E6. Passaporte, gamificação e privacidade", "Should", "Entregue", "Lock-in patrimonial e retenção."],
        ["E7. Cockpit CEO e governança fiscal", "Should", "Entregue", "Operação segura e contabilidade correta."],
        ["E8. Virada SLU e pagamentos reais", "Must", "Planejado (D-30 a D+0)", "Habilita receita."],
        ["E9. API B2B do Passaporte", "Should", "Em andamento (nov/26–fev/27)", "Nova receita recorrente."],
        ["E10. Pré-diagnóstico visual por NPU", "Could", "Planejado (jan–abr/27)", "Menos deslocamentos e materiais mais exatos."],
        ["E11. Open Finance e split bancário", "Could", "Planejado (mar–jun/27)", "Menor custo de liquidação."],
    ]
    out += table_with_caption("Épicos do backlog, prioridade e situação", tbl([["Épico", "MoSCoW", "Situação", "Valor"]] + rows, [0.38, 0.12, 0.26, 0.24], bold_first_col=True))
    out.append(callout("Definição de pronto (DoD)", ["Análise estática sem avisos (flutter analyze).", "Testes de unidade, widget e SQL aprovados; regra com teste adversarial quando envolve dinheiro ou identidade.", "Migração versionada e, se houver decisão relevante, um ADR.", "Documentação e rastreabilidade atualizadas."], "resumo"))
    return out


def cap_uc():
    out = chapter("uc", [
        "O diagrama de casos de uso (UML 2.5) mostra 12 casos de uso, 3 atores humanos e 3 atores externos dentro da fronteira do ecossistema.",
        "O ator “Usuário unificado” é generalização de Cliente e Profissional (herança dual-role).",
        "Relações «include» (obrigatórias) e «extend» (opcionais) mostram dependências, como a auditoria de NF-e e a mediação.",
    ])
    out.append(sec("uc", "Diagrama de casos de uso"))
    out.append(P("Na próxima página, o diagrama completo em formato paisagem. Os atores à esquerda são humanos; à direita, sistemas externos e o CEO."))
    out += land([Paragraph("<b>Diagrama de casos de uso — Ecossistema Desperrengue (UML 2.5)</b>", _ps("uct", fontName="Body-Bold", fontSize=12, leading=15, spaceAfter=4)),
                 UseCase(height=400), Caption("Diagrama de casos de uso do Desperrengue", "fig")])
    out.append(sec("uc", "Descrição dos casos de uso"))
    rows = [
        ["UC01", "Onboarding e KYC 3D", "Usuário unificado; Governo/fiscal", "Cadastro, CPF, prova de vida, ID-1 e OCR; valida VIO PKCS#7 quando aplicável.", "RN-KYC-01..06"],
        ["UC02", "Abrir OS (voz / SOS)", "Cliente", "Descreve o problema por voz e fotos; EXIF removido; categoria e urgência.", "RF-06..11"],
        ["UC03", "Contratar e custodiar", "Cliente; Gateway PIX", "Escolhe o orçamento e paga por Pix; 100% retido.", "RN-CAM-01"],
        ["UC04", "Validar PIN de 4 dígitos", "Cliente; Profissional", "Cliente informa o PIN; profissional digita; liquida; ou aciona PIN silencioso anticoação.", "RF-21..24"],
        ["UC05", "Enviar orçamento grátis", "Profissional", "Separa mão de obra e peças; anexa NF-e de 44 dígitos.", "RF-13, 17..20"],
        ["UC06", "Check-in / check-out forense", "Profissional", "GPS ≤ 150 m e fotos antes/depois com dHash de 64 bits.", "RN-AF-03..10"],
        ["UC07", "Auditar VIO / NF-e", "Governo/fiscal", "Valida assinatura digital e a chave da nota na SEFAZ; anti-swap de 180 s.", "RF-17..20, 33"],
        ["UC08", "Geo-Privacy Lock", "Sistema", "Mostra círculo de 500–800 m até 00h00 do dia do serviço.", "RN-GEO-01..04"],
        ["UC09", "Passaporte ABNT NBR 5674", "Cliente", "Gera PDF vetorial com selo SHA-256 e Score de Vistoria.", "RF-29"],
        ["UC10", "Mediação em 3 camadas", "Cliente; Profissional", "Abre disputa, compara evidências, SLA de 6 h/24 h, resgate cego e clawback (extensão do UC03).", "RN-CAM-02..03"],
        ["UC11", "Maturação D+N e saque PIX", "Profissional; Gateway PIX", "Libera por D+2/5/7 e permite saque para PIX de mesma titularidade.", "RN-CAM-01"],
        ["UC12", "Cockpit CEO e DRE CPC 47", "CEO", "Painel em tempo real, tesouraria bivalente e pacote contábil.", "ADR-0023"],
    ]
    out += table_with_caption("Casos de uso: atores, descrição e regras", tbl([["Código", "Caso de uso", "Atores", "Descrição resumida", "Regras / requisitos"]] + rows, [0.07, 0.19, 0.18, 0.40, 0.16], bold_first_col=True, fs=8.8))
    out.append(callout("Relacionamentos", ["«include»: UC01 → UC07 (verificação de assinatura), UC05 → UC07 (NF-e), UC02 → UC08 (geo-lock), UC04 → UC11 (maturação após o PIN).", "«extend»: UC10 → UC03 (a mediação estende a contratação com custódia quando há defeito)."], "resumo"))
    out.append(sec("uc", "Matriz ator × caso de uso"))
    out.append(P("Para evitar ambiguidade nas linhas do diagrama, a matriz abaixo registra exatamente quais atores participam de cada caso de uso (● = participa)."))
    ucs = ["UC01", "UC02", "UC03", "UC04", "UC05", "UC06", "UC07", "UC08", "UC09", "UC10", "UC11", "UC12"]
    acts = {"Usuário unificado": ["UC01"], "Cliente / Morador": ["UC02", "UC03", "UC04", "UC09", "UC10"], "Profissional MEI": ["UC04", "UC05", "UC06", "UC11"],
            "Gateway PIX": ["UC03", "UC11"], "Governo e fiscal": ["UC01", "UC07"], "CEO soberano": ["UC12"]}
    data = [["Ator"] + [u[2:] for u in ucs]]
    for a, lst in acts.items():
        data.append([a] + ["●" if u in lst else "" for u in ucs])
    out += table_with_caption("Participação dos atores nos casos de uso (UC01 a UC12)", tbl(data, [0.24] + [0.0633] * 12, align=["L"] + ["C"] * 12, bold_first_col=True))
    return out


def cap_jornadas():
    out = chapter("jornadas", [
        "O ciclo de vida de uma ordem de serviço tem 8 estados e é controlado por funções do banco, não pelo aplicativo.",
        "A jornada do cliente e a do profissional são descritas em oito etapas, com o que o usuário faz, o que o sistema faz e a emoção esperada.",
        "A reputação (RTS) transforma bom comportamento em dinheiro mais rápido e prioridade nos chamados.",
    ])
    out.append(sec("jornadas", "Ciclo de vida de uma ordem de serviço"))
    out.append(figure(Flow([
        ("open", "Pedido publicado; recebe orçamentos gratuitos."),
        ("awaiting_payment", "Orçamento aceito; aguardando pagamento em custódia."),
        ("scheduled", "Pago e com data marcada; o serviço ainda não começou."),
        ("in_progress", "Check-in válido (janela de horário + geofence): serviço em execução."),
        ("awaiting_approval", "Profissional concluiu; aguarda PIN ou 24 h."),
        ("completed", "Aprovado e liquidado; garantia de 90 dias em vigor."),
    ], per_row=3, box_h=66, row_gap=26, numbered=True), "Estados principais de uma ordem de serviço (também existem canceled e disputed)"))
    out.append(P("A transição de <i>scheduled</i> para <i>in_progress</i> só acontece pela função <font name='Mono'>start_job</font> no servidor (janela de horário e distância), nunca no aplicativo. "
                 "Os estados <font name='Mono'>canceled</font> e <font name='Mono'>disputed</font> podem ocorrer antes ou depois da conclusão, conforme a regra."))
    out.append(sec("jornadas", "Jornada do cliente (Mariana)"))
    rows = [
        ["1. Descobrir e cadastrar", "Baixa o app, escolhe “Preciso de um serviço”, cria conta e confirma o e-mail.", "Autenticação com OTP; termos e aceite assinado.", "Curiosa, um pouco cautelosa.", "Taxa de conclusão do cadastro."],
        ["2. Verificar identidade", "Informa CPF, endereço, faz prova de vida e fotografa o documento.", "KYC no aparelho; selo de identidade.", "Aceita porque é por segurança de todos.", "Conclusão do KYC (em %)."],
        ["3. Pedir", "Dita o problema, adiciona fotos e escolhe a categoria.", "IA estrutura o relato; guia de contenção; EXIF removido.", "Aliviada: “não preciso explicar o nome da peça”.", "Tempo até publicar (meta: menos de 60 s)."],
        ["4. Escolher", "Vê profissionais 1º, 2º e 3º e compara orçamentos.", "Cascata por reputação; orçamentos gratuitos.", "Confiante pelos selos e notas.", "Orçamentos por pedido."],
        ["5. Pagar", "Paga por Pix; vê o aviso de custódia.", "Retém 100%; split calculado; data confirmada.", "Segura: “o dinheiro só sai com o meu PIN”.", "Conversão orçamento → pagamento."],
        ["6. Acompanhar", "Vê o profissional chegar; endereço exato só no dia.", "Geo-lock; check-in por GPS; chat.", "Tranquila.", "No-show do profissional."],
        ["7. Aprovar e avaliar", "Confere o serviço, informa o PIN e avalia (cega).", "Liquidação por PIN; avaliação bidirecional em 48 h.", "Satisfeita; sente-se no controle.", "% liquidado por PIN (≥ 80%)."],
        ["8. Garantia e memória", "Se o defeito voltar, abre mediação; recebe o Passaporte.", "Camadas 1–3; PDF com selo SHA-256.", "Protegida; vê valor patrimonial.", "Resolução na camada 1 (≥ 75%); passaportes emitidos."],
    ]
    out += table_with_caption("Mapa da jornada do cliente", tbl([["Etapa", "O que ela faz", "O que o sistema faz", "Emoção", "Métrica"]] + rows, [0.14, 0.26, 0.24, 0.18, 0.18], bold_first_col=True, fs=8.8))
    out.append(sec("jornadas", "Jornada do profissional (Carlos Eduardo)"))
    rows = [
        ["1. Cadastrar e verificar", "Aproveita o KYC do modo cliente (ou envia documento, selfie e registro profissional).", "+30 pts de RTS; certificações valem +20; termos e mandato.", "Aliviado: não paga por isso.", "Tempo até a aprovação."],
        ["2. Receber chamados", "Vê chamados da sua especialidade e região na cascata.", "Radar com busca O(log N + K); endereço protegido.", "Esperançoso: sem moedas.", "Chamados por profissional."],
        ["3. Orçar", "Envia um orçamento grátis separando mão de obra e peças.", "Smart Split; leitura da NF-e de 44 dígitos.", "Justiça: peças a 0%.", "% de orçamentos aceitos."],
        ["4. Agendar", "Combina data e horário; conversa no chat.", "Agenda protegida; pagamento em custódia confirma.", "Seguro: o dinheiro já está retido.", "Cancelamentos."],
        ["5. Executar", "Faz check-in por GPS e fotografa o antes.", "Geofence ≤ 150 m; câmera traseira obrigatória.", "Profissional: a prova está a seu favor.", "Fraudes bloqueadas."],
        ["6. Concluir", "Fotografa o depois; cliente informa o PIN.", "Guarda dHash; liquidação imediata ou em 24 h.", "Satisfeito.", "Tempo de conclusão."],
        ["7. Receber", "Vê o saldo disponível e o em maturação; saca por PIX.", "D+0/D+2 para RTS alto; D+5/D+7 para iniciantes.", "Quer subir de nível.", "Liquidez por tier."],
        ["8. Crescer", "Ganha medalhas, avaliações e vitrine de cases.", "RTS atualizado em O(1); 112 medalhas.", "Orgulho; reconhecimento.", "RTS médio da rede (≥ 78)."],
    ]
    out += table_with_caption("Mapa da jornada do profissional", tbl([["Etapa", "O que ele faz", "O que o sistema faz", "Emoção", "Métrica"]] + rows, [0.14, 0.26, 0.24, 0.18, 0.18], bold_first_col=True, fs=8.8))
    out.append(sec("jornadas", "Reputação: como o RTS vira dinheiro e prioridade"))
    out.append(P("O <b>RTS</b> (<i>Relative Trust Score</i>, de 0 a 100) combina sinais de credenciamento (+30 KYC e biometria, +20 MEI com 6 meses ou mais, +20 certificação técnica) com o histórico "
                 "(+6 por serviço concluído, até +30; −50 por garantia abandonada). Ele define a velocidade de liquidação e a posição na fila dos chamados."))
    out.append(figure(Stairs([
        ("Iniciante / restrito", "RTS abaixo de 70 ou com disputa", "D+7 · inelegível à camada 3", 1),
        ("Bronze qualificado", "RTS ≥ 70 · 0 serviços", "D+7 · 4º da fila", 0),
        ("Prata", "1 a 4 serviços sem disputa", "D+5 · 3º da fila", 4),
        ("Ouro", "5 ou mais serviços e 0 abandonos", "D+5 / rápida · 2º da fila", 2),
        ("Diamante / âncora", "RTS ≥ 90 ou âncora", "D+2 · 1º da fila", 3),
    ]), "Degraus de reputação: nível, condição e privilégio econômico"))
    out.append(callout("Atenção — critérios de liquidação", "Os documentos do projeto descrevem o PIX imediato (D+0) para RTS ≥ 85 e a maturação D+2 para âncoras; as faixas exatas de cada degrau variam entre a documentação de gamificação e a de finanças. "
                       "Recomenda-se consolidar uma tabela única no código e na documentação (Apêndice E).", "atencao"))
    return out


def build_part_v(part_page):
    out = []
    out += part_page(4)
    for f in (cap_mvp, cap_prototipo, cap_validacao, cap_rf, cap_rnf, cap_regras, cap_us, cap_uc, cap_jornadas):
        out += f()
    return out
