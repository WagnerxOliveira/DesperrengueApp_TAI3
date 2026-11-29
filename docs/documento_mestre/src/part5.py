# -*- coding: utf-8 -*-
"""Partes VI e VII — Arquitetura e Técnica; Marketing e Go-to-Market."""
from doc import *
from theme import _ps
from diagrams import *
from part3 import land


def cap_arquitetura():
    out = chapter("arquitetura", [
        "A arquitetura tem 4 camadas desacopladas: apresentação (Flutter), aplicação e isolates, serverless/microsserviço e dados com ledger imutável (PostgreSQL 17).",
        "Dois aplicativos compartilham o mesmo backend: o app público (dual-role) e o app CEO, isolado fisicamente (Dual-APK).",
        "23 decisões arquiteturais (ADRs) registram o porquê de cada escolha; a regra de ouro é colocar dinheiro e garantia no banco, em transações atômicas.",
    ])
    out.append(sec("arquitetura", "Visão geral em 4 camadas"))
    out.append(P("A arquitetura segue a <b>Regra da Dependência</b> (Clean Architecture): as camadas internas — modelos de domínio e algoritmos forenses — não conhecem as de fora (interface). "
                 "Isso permite testar as regras sem tela e trocar peças sem reescrever o sistema."))
    out.append(figure(Layers([
        ("CAMADA 1 — APRESENTAÇÃO  ·  Flutter 3.47 e Dart 3.13  ·  Android, iOS e Web PWA  ·  120 FPS", [
            ("App público dual-role", "main.dart · ClientShell e ProviderShell (480 px)"), ("APK CEO isolado", "main_founder.dart · zero-footprint, ofuscado, FLAG_SECURE"),
            ("Visão e mapas no app", "Liveness oval, scanner ID-1, FlutterMap em tela cheia"), ("Estado e navegação", "Riverpod, GoRouter, RepaintBoundary")]),
        ("CAMADAS 2 e 3 — APLICAÇÃO, ESTADO ESPECULATIVO E WORKER ISOLATES", [
            ("Pipeline especulativo", "GPS warm-up, cache RAM L1 (96 MiB), badges O(1)"), ("Guardas forenses", "dHash 64 bits + MAD, strip EXIF, Laplaciano (Isolate.run)"),
            ("KYC no aparelho (R$ 0,00)", "ML Kit (rosto, OCR, código), face match 128-D"), ("Motor PDF e finanças", "Passaporte ABNT, 5 programações dinâmicas, Monte Carlo")]),
        ("CAMADA 3B — 11 EDGE FUNCTIONS (Deno) E MICROSSERVIÇO kyc_engine (Python)", [
            ("Webhooks e pagamentos", "asaas-webhook-guard, pix-webhook, ceo-treasury-authority"), ("Identidade e KYC", "kyc-argon-vision-gate, kyc-carbon-webhook, kyc-expiry-reminder"),
            ("IA e e-mail", "voice-triage-structurer, enviar-email-aprovacao, excluir-conta"), ("kyc_engine", "Argon (Gemini) + Carbon (VIO PKCS#7, SERPRO mTLS); WORM AES-256-GCM")]),
        ("CAMADA 4 — DADOS E LEDGER IMUTÁVEL  ·  Supabase: PostgreSQL 17, Auth, Realtime e Storage", [
            ("Ledgers append-only", "warranty_pool_ledger, escrow_maturation_entries (BIGINT)"), ("RPCs SECURITY DEFINER", "Ordem de bloqueios R1 < R2 < R3 < R4 (sem deadlock)"),
            ("Cofres private.*", "RLS forçado; geo-privacy HMAC; cofre do CEO"), ("Índices e tempo real", "9 índices; bounding box O(log N + K); SKIP LOCKED")]),
    ], layer_h=124, gap=16), "Arquitetura do Desperrengue em 4 camadas"))
    out.append(sec("arquitetura", "Dois aplicativos, um backend (Dual-APK)"))
    out.append(figure(Ecosystem(), "Ecossistema: app público e app CEO sobre o mesmo backend, com integrações externas"))
    out.append(P("<b>Por que dois aplicativos?</b> Segurança e higiene binária. Se as telas executivas e as regras de governança estivessem no APK público, um descompilador poderia expor estratégias comerciais e endpoints. "
                 "O app CEO é compilado separadamente, ofuscado, com bloqueio de captura de tela (FLAG_SECURE), cofre monocrático e uma guarda estática no CI que garante que o APK público contenha <b>0 byte</b> de código administrativo."))
    out.append(sec("arquitetura", "Stack tecnológica"))
    rows = [
        ["Aplicativo", "Flutter 3.47, Dart 3.13, Riverpod 3.4, GoRouter 18, FlutterMap 8.3, Google ML Kit, Speech-to-Text", "Interface multiplataforma, visão no aparelho, mapas e voz."],
        ["Backend e dados", "PostgreSQL 17 (Supabase), Auth GoTrue, Realtime WSS, Storage com RLS, Deno (Edge Functions)", "Banco relacional transacional e regras no servidor."],
        ["Microsserviço de KYC", "Python 3.12, FastAPI, OpenCV, zxing", "Verificação criptográfica e documental avançada."],
        ["Integrações", "Asaas, Efí Bank, Banco Inter (mTLS), SEFAZ (NF-e), SERPRO Datavalid, VIO ICP-Brasil, OSRM, OpenStreetMap, ViaCEP, Gemini, Resend", "Pagamentos, fiscal, identidade, mapas, IA e e-mail."],
        ["Engenharia e design", "VS Code, Android Studio, Gradle Kotlin, Git/GitHub, Figma, Node.js 24, pdf-lib, e-CNPJ A1", "Desenvolvimento, protótipos, geração de PDF e certificação."],
        ["Qualidade e DevOps", "flutter test e analyze, guardas estáticas, PGlite + pgcrypto, Pytest assíncrono, GitHub Actions (ci.yml, beta-release.yml), OTA via HTTPS", "Testes multicamada e entrega contínua."],
        ["Build e proteção", "AOT com --obfuscate, ProGuard/R8, split-debug-info", "Binários protegidos."],
    ]
    out += table_with_caption("Stack tecnológica auditada (pubspec, requirements e funções de borda)", tbl([["Camada", "Tecnologias", "Para quê"]] + rows, [0.18, 0.52, 0.30], bold_first_col=True))
    out.append(sec("arquitetura", "Princípios arquiteturais"))
    out.append(bullets([
        "<b>Regras no banco, não só no app:</b> dinheiro e garantia são operações atômicas (RPCs <font name='Mono'>SECURITY DEFINER</font>) — tudo ou nada.",
        "<b>Imutabilidade:</b> ledgers só recebem novos registros (<i>append-only</i>); correções são novos lançamentos.",
        "<b>Valores em centavos inteiros (BIGINT):</b> elimina erro de arredondamento de ponto flutuante.",
        "<b>Ordem global de bloqueios:</b> toda função bloqueia jobs → mediações → maturações → perfis, nessa ordem; assim o grafo de espera é acíclico e deadlock é impossível.",
        "<b>Idempotência:</b> chaves UUID v4 impedem pagamento duplicado em reenvios.",
        "<b>Zero-trust e minimização:</b> o servidor valida tudo; guarda-se o mínimo (hash do CPF, biometria só no aparelho).",
        "<b>Isolamento de tarefas pesadas:</b> visão, hash e PDF rodam em isolates para manter a interface a 120 FPS.",
    ]))
    out.append(sec("arquitetura", "Decisões arquiteturais registradas (ADRs)"))
    rows = [
        ["0001", "Supabase (BaaS) como backend relacional e transacional único", "19/09/2026"],
        ["0002", "Flutter como cliente multiplataforma (Android, iOS e web/PWA)", "19/09/2026"],
        ["0003", "Regras de negócio no banco via RLS, triggers e RPCs SECURITY DEFINER", "09/10/2026"],
        ["0004", "Unificação de perfis em public.profiles e identificadores em inglês", "09/10/2026"],
        ["0005", "Modelo multimodo (cliente e profissional) por flags booleanas", "19/10/2026"],
        ["0006", "Pagamento em custódia (escrow) e liberação presencial por PIN", "19/10/2026"],
        ["0007", "Privacidade por minimização: tabelas segregadas, trava temporal e views", "19/10/2026"],
        ["0008", "Migrations versionadas e testes SQL transacionais abortados", "09/10/2026"],
        ["0009", "Roteamento determinístico por função pura (destinationFor) e AuthGate", "09/10/2026"],
        ["0010", "Webhook do banco para Edge Function autenticado por segredo no Vault", "09/10/2026"],
        ["0011", "Avaliações bidirecionais cegas, ranqueamento bayesiano e selos", "23/10/2026"],
        ["0012", "Conquistas escalonadas: catálogo no cliente e desbloqueio por trigger", "23/10/2026"],
        ["0013", "Exclusão de conta escopada (LGPD) com trava financeira e dossiê em PDF", "29/10/2026"],
        ["0014", "Design tokens semânticos, tema tri-state e modo escuro com contraste WCAG", "29/10/2026"],
        ["0015", "Abertura do app: splash coreografada, init paralela e sessão segura", "29/10/2026"],
        ["0016", "Vitrine de cases (portfólio LIFO), curadoria e Case de Sucesso", "29/10/2026"],
        ["0017", "Distribuição contínua (APK beta / PWA) e verificação de atualização in-app", "29/10/2026"],
        ["0018", "Carteira do cliente, livro-razão de partida dobrada e Pix sandbox", "29/10/2026"],
        ["0019", "Serviço agendado × em execução, dupla trava (relógio + Haversine) e dossiês", "05/11/2026"],
        ["0020", "Fundo de Garantia em 3 camadas, motor antifraude O(1)/O(log N) e KYC biométrico/OCR", "08/11/2026"],
        ["0021", "KYC zero-trust híbrido (Argon + Carbon), VIO/ICP-Brasil, anti-swap 180 s e SHAP (LGPD)", "12/11/2026"],
        ["0022", "Trava temporal e espacial de privacidade geográfica (HMAC-SHA256) e sanitização EXIF", "12/11/2026"],
        ["0023", "Cockpit soberano do fundador, Dual-APK zero-footprint, CPC 47 em BIGINT e programação dinâmica", "14/11/2026"],
    ]
    out += table_with_caption("Índice das 23 decisões arquiteturais (todas com status “Aceito”)", tbl([["ADR", "Decisão", "Data"]] + rows, [0.09, 0.77, 0.14], align=["L", "L", "C"], bold_first_col=True))
    out.append(sec("arquitetura", "Mapa do repositório"))
    rows = [
        ["app/", "Aplicativo Flutter (público e CEO): lib/core (modelos, serviços, segurança, UI), lib/features (cliente, profissional, compartilhado, auth, founder), test/."],
        ["supabase/", "migrations/ (42 migrações SQL), functions/ (11 Edge Functions), tests/ (suítes SQL smoke)."],
        ["kyc_engine/", "Microsserviço Python (FastAPI) de KYC: app/ e tests/ (64 testes)."],
        ["docs/", "Documentação: especificação, contexto, SWOT, BSC, fluxo de caixa, ADRs, jurídico (SLU), UI/UX, apresentação e planilhas."],
        ["scripts/ e .github/", "Scripts utilitários (ícones, verificação de links, dossiê) e fluxos de CI/CD (ci.yml, beta-release.yml)."],
        ["Tratados (PDF)", "Três tratados técnicos extensos (v2.8.2, v2.8.6 e v2.11.0) preservados na raiz e em docs/."],
    ]
    out += table_with_caption("Estrutura do repositório", tbl([["Pasta", "Conteúdo"]] + rows, [0.20, 0.80], bold_first_col=True))
    return out


def cap_dados():
    out = chapter("dados", [
        "Seis tabelas centrais (profiles, jobs, warranty_pool_ledger, escrow_maturation_entries, job_mediations, kyc_submissions) sustentam o negócio.",
        "Quatro invariantes contábeis garantem que o dinheiro nunca “sobra” nem “falta”, e a busca geoespacial cresce de forma logarítmica.",
        "Onze integrações externas e 11 funções de borda conectam pagamentos, fiscal, identidade, mapas, IA e e-mail.",
    ])
    out.append(sec("dados", "Modelo entidade-relacionamento (visão simplificada)"))
    out.append(figure(ERD(height=290), "Diagrama entidade-relacionamento simplificado das 6 tabelas centrais"))
    out.append(sec("dados", "Dicionário de dados das tabelas centrais"))
    rows = [
        ["profiles", "Identidade civil unificada (id = auth.uid) e reputação.", "cpf_hash (único), face_liveness_hash, liveness_verified, ocr_verified, kyc_biometric_verified, pix_key_cpf_matched, relative_trust_score, waterfall_tier_rank, completed_jobs_count, abandoned_warranty_count, clawback_debt_cents, has_open_dispute, is_trusted_anchor, last_latitude/longitude."],
        ["jobs", "Ordem de serviço com Smart Split, custódia e provas.", "labor_amount_cents, materials_amount_cents, escrow_status, completion_pin_hash, auto_release_at, hashes de fotos (dHash), status (8 estados), check-in com geofence."],
        ["warranty_pool_ledger", "Livro-razão do Fundo de Garantia (append-only).", "entry_type (carve_out_credit, rework_debit, clawback), amount_cents, balance_after_cents (sempre ≥ 0)."],
        ["escrow_maturation_entries", "Reserva de maturação do repasse.", "job_id (UNIQUE), provider_id, amount_cents, release_at (D+2/5/7), status; impede pagamento duplicado."],
        ["job_mediations", "Disputas e mediação em camadas.", "job_id, aberto por, motivo, SLA do 1º profissional, camada (1 a 3), status (por exemplo resolved_layer1)."],
        ["kyc_submissions", "Evidências de verificação.", "hashes de documentos, flags de liveness e OCR, score do face match, status e expiração (90 dias)."],
    ]
    out += table_with_caption("Tabelas centrais e campos relevantes", tbl([["Tabela", "Função", "Campos e invariantes principais"]] + rows, [0.18, 0.24, 0.58], bold_first_col=True, fs=8.8))
    out.append(sec("dados", "Quatro invariantes contábeis"))
    out.append(numbered([
        "<b>Conservação no split:</b> repasse líquido + receita líquida + reserva do fundo = GMV (em centavos inteiros).",
        "<b>Não negatividade do fundo:</b> todo crédito aumenta o saldo; todo débito de retrabalho exige saldo anterior suficiente.",
        "<b>Unicidade da liquidação:</b> índice UNIQUE em job_id da maturação impede pagar duas vezes o mesmo serviço.",
        "<b>Teto de retrabalho:</b> o gasto da camada 3 é limitado ao menor valor entre o saldo do fundo e um múltiplo da mão de obra (documentos citam 100% e 120%; ver Apêndice E).",
    ]))
    out.append(callout("Exemplo numérico (ordem de R$ 500)", "Em centavos: 45.500 (profissional) + 4.050 (receita) + 450 (fundo) = 50.000 (GMV). A invariante 1 é verificada em milhares de combinações pelos testes (cerca de 4.400 casos de centavos).", "exemplo"))
    out.append(sec("dados", "Desempenho e complexidade"))
    out.append(P("A busca de profissionais próximos usaria, na forma ingênua, a fórmula de Haversine sobre <b>todos</b> os profissionais — custo que cresce rápido. O Desperrengue primeiro corta por uma <b>caixa delimitadora</b> (latitude e longitude) com um índice B-Tree, "
                 "e só então calcula a distância exata dos poucos candidatos locais, passando a <b>O(log N + K)</b>."))
    out.append(figure(LineChart(["1.000", "5.000", "10.000", "50.000", "100.000"],
                                [("Haversine ingênuo O(N log N)", [12, 58, 125, 310, 440], (4, 3), 1.6), ("Caixa delimitadora O(log N + K)", [0.8, 1.2, 1.5, 2.1, 2.6], None, 2.2)],
                                ymax=450, ytitle="Tempo da consulta (ms)", xtitle="Profissionais cadastrados", yfmt="%d", height=240),
                      "Latência da busca espacial no PostgreSQL (medição de referência do projeto)"))
    out.append(P("Outros custos constantes: distância de Hamming de 64 bits entre fotos (O(1), bit a bit), cálculo da reputação RTS por gatilho incremental (O(1)) e cache de imagens em RAM (0 ms)."))
    out.append(sec("dados", "Concorrência sem deadlock"))
    out.append(P("Transações concorrentes sobre a mesma ordem (por exemplo, uma mediação e um pagamento) poderiam travar uma à outra. O sistema elimina a “espera circular”, uma das quatro condições de Coffman: "
                 "toda função adquire bloqueios <font name='Mono'>SELECT ... FOR UPDATE</font> na ordem <b>jobs (R1) → job_mediations (R2) → escrow_maturation_entries (R3) → profiles (R4)</b>. "
                 "Como todo bloqueio segue índice crescente, o grafo de espera é um DAG e o deadlock é matematicamente impossível. A fila de liberação automática usa <font name='Mono'>SKIP LOCKED</font>, para vários trabalhadores não disputarem as mesmas linhas."))
    out.append(sec("dados", "Catálogo de funções (RPCs) e funções de borda"))
    rows = [
        ["submit_client_kyc", "RPC", "Grava a verificação e concede +30 pts de RTS."],
        ["complete_job_and_schedule_escrow / complete_job_with_pin", "RPC", "Conclui o serviço e agenda a liquidação (PIN ou 24 h)."],
        ["settle_escrow_with_carveout_and_maturation", "RPC", "Executa o split, o carve-out de 1,5% e a maturação."],
        ["open_warranty_mediation / trigger_layer3_rework", "RPC", "Abre a mediação; aciona o resgate cego e o clawback."],
        ["calculate_relative_trust_score", "Função", "Calcula o RTS; gatilho mantém o degrau da cascata em O(1)."],
        ["get_job_location_for_viewer", "RPC", "Entrega o endereço conforme a fase temporal (geo-lock)."],
        ["delete_own_account_scoped", "RPC", "Exclusão de conta (cliente, profissional ou total)."],
        ["record_legal_mandate_acceptance", "RPC", "Registra o aceite dos termos com selo SHA-256."],
        ["process_autonomous_escrow_and_mediation_queues", "RPC", "Fila de liberação automática e mediação (SKIP LOCKED)."],
        ["asaas-webhook-guard, pix-webhook", "Edge", "Recebem e validam webhooks de pagamento (segredo no Vault)."],
        ["kyc-argon-vision-gate, kyc-carbon-webhook, kyc-expiry-reminder", "Edge", "KYC híbrido e lembretes de renovação (15 e 5 dias)."],
        ["voice-triage-structurer", "Edge", "Triagem multimodal com IA em cascata de provedores."],
        ["ceo-treasury-authority, ceo-vault-authority", "Edge", "Autoridade de tesouraria e cofre do CEO (JWT, step-up)."],
        ["enviar-email-aprovacao, excluir-conta, signup-eligibility-guard", "Edge", "E-mails transacionais, exclusão e guarda de cadastro."],
    ]
    out += table_with_caption("Funções principais do backend", tbl([["Função", "Tipo", "O que faz"]] + rows, [0.46, 0.09, 0.45], bold_first_col=False, fs=8.8))
    out.append(sec("dados", "Integrações externas"))
    rows = [
        ["Asaas, Efí Bank, Banco Inter", "PIX, split e liquidação; conta PJ", "Sandbox hoje; produção após CNPJ (D-12)."],
        ["SEFAZ (NF-e / NFC-e)", "Valida a chave de 44 dígitos das peças", "Anti-replay e re-checagem em 26 h."],
        ["SERPRO Datavalid e VIO ICP-Brasil", "Validação de identidade e assinatura", "Planejado no cenário Ideal (mTLS)."],
        ["OSRM, OpenStreetMap, ViaCEP", "Rotas, mapas e endereços", "Em uso; rota curva offline como fallback."],
        ["Google Gemini (e cascata Groq, OpenAI, OpenRouter)", "IA de triagem e visão documental", "Em uso, com mascaramento de dados pessoais."],
        ["Resend (e-mail)", "E-mails transacionais com DKIM/SPF", "Em uso."],
        ["GitHub Releases", "Distribuição OTA com SHA-256", "Em uso (beta)."],
    ]
    out += table_with_caption("Integrações e status", tbl([["Serviço", "Uso", "Status"]] + rows, [0.32, 0.38, 0.30], bold_first_col=True))
    return out


def cap_seguranca():
    out = chapter("seguranca", [
        "Segurança em profundidade: identidade verificada, evidências físicas, custódia, reputação e antifraude trabalham em série.",
        "A teoria dos jogos mostra que o conluio dá prejuízo certo: o valor esperado da fraude é negativo.",
        "A IA ajuda na triagem, mas guias de segurança são determinísticos e dados pessoais são mascarados antes de sair do aparelho.",
    ])
    out.append(sec("seguranca", "Defesa em profundidade"))
    out.append(P("Nenhuma trava isolada é perfeita; por isso o sistema combina camadas independentes. As <b>14 travas antifraude</b> e os 6 vetores de ataque estão detalhados no %s; aqui está a lógica geral:" % R("regras")))
    out.append(tbl([
        ["Camada de defesa", "Pergunta que responde", "Como funciona"],
        ["Identidade", "Quem é?", "KYC bilateral: CPF, prova de vida, documento, face match, antecedentes e renovação a cada 90 dias."],
        ["Evidência física", "Isso aconteceu mesmo?", "Câmera traseira obrigatória, GPS (≤ 150 m) sem mock, dHash entre fotos, PIN presencial."],
        ["Dinheiro", "Quem pode mexer no valor?", "Custódia 100%, maturação por reputação, clawback, circuit breaker e livro-razão imutável."],
        ["Grafo", "Existe vínculo entre as partes?", "Sorteio cego do 2º especialista com poda por dispositivo, CPF, face, histórico e sub-rede de IP."],
        ["Privacidade", "Quem vê o endereço e quando?", "Geo-lock temporal HMAC; EXIF removido; dados em minimização."],
        ["Governança", "Quem opera o sistema?", "App CEO isolado, cofre monocrático, WORM de auditoria e anticoação."],
    ], [0.18, 0.24, 0.58], bold_first_col=True))
    out.append(sec("seguranca", "KYC passo a passo (em linguagem simples)"))
    out.append(figure(Flow([
        ("1. Dados e CPF", "O app confere se o CPF é válido (dois dígitos verificadores) e se ainda não foi usado."),
        ("2. Prova de vida", "Câmera frontal ao vivo: olhar de frente, piscar e virar o rosto. Tela de computador é rejeitada."),
        ("3. Foto do documento", "Moldura do tamanho de um cartão; nitidez, reflexo e foto repetida (frente × verso) são checados."),
        ("4. Comparar rostos", "A selfie é comparada com a foto do documento em 4 orientações."),
        ("5. Ler os dados (OCR)", "O app lê nome e CPF do documento e compara com o que foi digitado."),
        ("6. Selo de identidade", "Se tudo conferir, a conta recebe o selo e +30 pontos de reputação."),
    ], per_row=3, box_h=82, row_gap=26, size=8.6), "KYC em 6 passos: todo o processamento sensível acontece no aparelho"))
    out.append(sec("seguranca", "Custódia financeira em 3 camadas"))
    out.append(figure(ThreeLayers(), "Garantia em 3 camadas: custódia e retorno técnico, mediação documentada e resgate cego com Fundo"))
    out.append(P("<b>Liberação do dinheiro.</b> Há dois caminhos. No <b>caminho A</b>, o cliente informa o PIN de 4 dígitos presencialmente, e a liquidação ocorre no ato. "
                 "No <b>caminho B</b>, se o cliente está ausente, o serviço fica “aguardando aprovação” por 24 h; sem contestação, o sistema libera sozinho. "
                 "Se houver contestação com foto nativa, abre-se a mediação e a maturação é congelada."))
    out.append(sec("seguranca", "Teoria dos jogos: por que o conluio não compensa"))
    out.append(P("Imagine um trio — um cliente (A), um profissional simulador (B) e um cúmplice (C) — tentando drenar o fundo com um falso defeito. Seis travas atuam em série. Para uma ordem de R$ 1.000 de mão de obra:"))
    rows = [
        ["Aporte do grupo (cliente A paga a ordem)", "− R$ 1.000,00", "Desembolso real."],
        ["Retenção da plataforma (taxa de 15%)", "− R$ 150,00", "Irrecuperável."],
        ["Cenário 2A: B é conta nova (RTS &lt; 85) — saldo de R$ 850 retido em D+5/D+7", "R$ 0,00 para B", "A disputa congela e reverte; conta bloqueada e clawback."],
        ["Cenário 2B: camada 3 acionada — cúmplice C é podado pelo grafo; honesto H recebe o resgate", "Fundo paga H", "B recebe clawback de R$ 850 e banimento."],
        ["Balanço do grupo fraudador", "− R$ 150 a − R$ 1.000", "Valor esperado do payoff = − taxa × mão de obra &lt; 0."],
    ]
    out += table_with_caption("Matriz de payoff do conluio triplo (exemplo de R$ 1.000)", tbl([["Evento", "Resultado", "Observação"]] + rows, [0.52, 0.18, 0.30], bold_first_col=False))
    out.append(callout("Conclusão", "A estratégia “fraudar” é estritamente dominada (Equilíbrio de Nash): o grupo perde dinheiro em todos os cenários, e o cliente não pode escolher o segundo profissional.", "resumo"))
    out.append(sec("seguranca", "Segurança do aplicativo CEO"))
    rows = [
        ["Cofre monocrático", "Titular único; qualquer outra tentativa grava um “canário de intrusão” na cadeia de auditoria (WORM, SHA-256)."],
        ["Senha mestra forte", "12 a 64 caracteres, entropia mínima, sem sequências; derivação PBKDF2-HMAC-SHA256 (210 mil rodadas) e armazenamento cifrado (AES-256)."],
        ["Duplo fator", "Código de 6 dígitos por e-mail após a senha; janela de 2 desafios no mesmo dispositivo e limite de 5 tentativas."],
        ["Anticoação", "PIN reverso silencioso: parece normal na rua, mas congela 100% do saldo real."],
        ["mTLS 1.3 e webhook", "Túnel com certificado para o banco; transferência externa bloqueada em menos de 50 ms se não autorizada."],
        ["Proteção do aparelho", "FLAG_SECURE (sem capturas), APK separado e ofuscado, atualização OTA com verificação SHA-256."],
    ]
    out += table_with_caption("Controles do cockpit do CEO", tbl([["Controle", "Descrição"]] + rows, [0.22, 0.78], bold_first_col=True))
    out.append(sec("seguranca", "IA multimodal de triagem: privacidade e resiliência"))
    rows = [
        ["Mascaramento de dados pessoais", "Telefones, CPFs, ruas e e-mails são ocultados antes do envio; medidas técnicas (220 V, 32 A, 9.000 BTUs) são protegidas."],
        ["Remoção de metadados", "Fotos reduzidas a 1.024 px e sem EXIF/GPS."],
        ["Isolamento de segredos", "Chave de IA própria para a triagem, separada da chave do KYC; autenticação JWT obrigatória (401 sem sessão)."],
        ["Anti prompt-injection", "Texto do cliente e texto dentro das fotos são tratados como não confiáveis."],
        ["Cascata de provedores", "Gemini → Groq → OpenAI → OpenRouter → fallback determinístico local (sem inventar análises)."],
        ["Cache local", "16 análises em memória com hash SHA-256: reduz custo e latência."],
        ["Guia de emergência fixo", "Instruções de segurança imediata são determinísticas e nunca geradas por IA."],
    ]
    out += table_with_caption("Salvaguardas da IA de triagem", tbl([["Salvaguarda", "Como funciona"]] + rows, [0.28, 0.72], bold_first_col=True))
    out.append(callout("Atenção — transparência com o usuário", "Fotos, áudio e texto passam por provedores de IA de terceiros (após mascaramento). A política de privacidade e o formulário de segurança de dados das lojas devem declarar esse tratamento; "
                       "hoje a documentação de lojas informa 0% de compartilhamento para fotos. Recomenda-se alinhar esses textos antes da publicação (Apêndice E).", "atencao"))
    return out


def cap_qualidade():
    out = chapter("qualidade", [
        "A qualidade é verificada em pirâmide: 762+ testes Flutter, 622+ asserções SQL em banco real, 64 testes Python e 0 avisos de análise estática.",
        "Testes adversariais (red team) tentam fraudar o sistema com conluio, fotos recicladas e GPS falso.",
        "O pipeline de CI/CD só libera um build se o portão de qualidade passar; versões seguem SemVer e changelog público.",
    ])
    out.append(sec("qualidade", "A pirâmide de verificação"))
    rows = [
        ["Flutter / Dart", "762+ testes em 75 arquivos; 0 avisos no flutter analyze", "Domínio, widgets, visão computacional, red team, guardas estáticas e design system."],
        ["SQL (PostgreSQL real)", "622+ asserções em 16 suítes; 42 migrações", "Executadas com PGlite + pgcrypto; invariantes contábeis, RLS, exclusão LGPD, geo-privacidade."],
        ["Python (kyc_engine)", "64 testes em 3 suítes", "Argon (OCR e visão), Carbon (PKCS#7, mTLS) e fluxo ponta a ponta com injeção de prompt."],
        ["Red team", "9 blindagens (SEC-01 a SEC-09) e baterias adversariais", "Conluio triplo, foto reciclada, GPS falso, replay de nota fiscal e contas Sybil."],
        ["Homologação em campo", "7 ensaios (HOM-01 a HOM-07)", "Aparelhos reais, câmera, voz, GPS e rede móvel."],
        ["Decisões documentadas", "23 ADRs com critérios de verificação", "Cada decisão relevante tem alternativas e consequências registradas."],
    ]
    out += table_with_caption("Resumo da qualidade (contagens da versão 2.36.0)", tbl([["Nível", "Quantidade", "O que cobre"]] + rows, [0.20, 0.32, 0.48], bold_first_col=True))
    out.append(callout("Nota sobre contagens", "Os números crescem a cada versão (por exemplo, 529 testes na v2.8.1, 559 na v2.8.6 e 762+ na v2.36.0). Este documento usa os valores mais recentes citados na apresentação de banca v2.36.0.", "premissa"))
    out.append(sec("qualidade", "Principais testes adversariais (red team)"))
    rows = [
        ["Conluio triplo", "Cliente, profissional e cúmplice tentam drenar o fundo.", "O valor esperado do ataque é negativo; o grafo poda o cúmplice."],
        ["Foto reciclada", "Reenvio da mesma foto como “depois”.", "dHash bloqueia (Hamming ≤ 5) ou superfície lisa (MAD &lt; 4)."],
        ["Tela no lugar do rosto", "Monitor ou parede na prova de vida.", "Filtro de pele e razão de azul rejeitam."],
        ["GPS falso", "Aplicativo de localização simulada.", "Bloqueio por isMocked e check-in ≤ 150 m."],
        ["Replay de nota fiscal", "Mesma NF-e em várias ordens.", "Chave de 44 dígitos única e re-checagem em 26 h."],
        ["Conta laranja / Sybil", "Várias contas com o mesmo CPF ou rosto.", "UNIQUE em cpf_hash e face_hash; same-holder do PIX."],
        ["Prompt injection", "Texto malicioso em áudio ou foto.", "Entrada tratada como não confiável; saída com esquema estrito."],
    ]
    out += table_with_caption("Ataques simulados e como o sistema reage", tbl([["Ataque", "Cenário", "Resposta"]] + rows, [0.20, 0.38, 0.42], bold_first_col=True))
    out.append(sec("qualidade", "Pipeline de integração e entrega contínua"))
    out.append(figure(Flow([
        ("Código na main", "Versão semântica; migrações versionadas."),
        ("Portão de qualidade", "flutter analyze, testes Dart, SQL e Python, guardas estáticas e verificador de links."),
        ("Compilação AOT", "Tree-shaking, R8/ProGuard e ofuscação; símbolos separados."),
        ("Artefatos", "AAB (Google Play), APK assinado (GitHub Releases) e PWA (480 px)."),
        ("Entrega OTA", "Release beta-latest com digest SHA-256; verificação no app."),
    ], per_row=3, box_h=76, row_gap=26, size=8.6), "Pipeline de build, teste e distribuição"))
    out.append(sec("qualidade", "Práticas de engenharia"))
    out.append(bullets([
        "<b>Guardas estáticas:</b> testes que falham se algo indevido entrar no build público (por exemplo, a permissão de instalar pacotes só existe no manifesto do app CEO).",
        "<b>Migrações idempotentes e testes transacionais:</b> cada migração é validada em banco limpo, com testes que abortam a transação ao final.",
        "<b>Changelog e SemVer:</b> toda alteração relevante é registrada (Keep a Changelog) com número de versão e referência a ADR.",
        "<b>Transparência sobre limites:</b> os testes usam simulações de rede; o teste final com IA real ocorre no uso autenticado.",
    ]))
    return out


# ================================================================================================
# PARTE VII — Marketing e Go-to-Market
# ================================================================================================
def cap_gtm():
    out = chapter("gtm", [
        "A entrada no mercado é hiperlocal: começar por Poços de Caldas, cidade de cerca de 164 mil habitantes, com profissionais âncora e condomínios.",
        "O desafio do “ovo e da galinha” é resolvido começando pela oferta (15–20 profissionais ativos) e protegido pelo Sinal Verde de 4 critérios.",
        "Há uma linha do tempo clara: homologação, virada D-30 a D+0, piloto de 90 dias e expansão por polos.",
    ])
    out.append(sec("gtm", "Estratégia: ondas hiperlocais"))
    out.append(P("Um marketplace só funciona quando os dois lados têm densidade suficiente em uma mesma região. Por isso o Desperrengue não lança “no Brasil inteiro”: entra por <b>uma cidade</b>, prova o modelo e replica por <b>polos urbanos</b> "
                 "(cidades com mais de 150 mil habitantes e alto uso de Pix)."))
    rows = [
        ["Fase 0 — Homologação (hoje)", "Operar em SANDBOX_PRE_CNPJ (custo fixo R$ 0); prospectar 15–25 profissionais em Poços de Caldas.", "4 critérios do Sinal Verde", "Profissionais ativos; estabilidade de 7 dias."],
        ["Fase 1 — Virada (D-30 a D+0)", "Abrir a SLU, contas PJ, certificados e 1 corrida real de R$ 10 conciliada.", "Sinal Verde 4/4", "Desvio de 0 centavo na conciliação."],
        ["Fase 2 — Piloto (90 dias)", "Atender condomínios e moradores de Poços; medir funil, taxa efetiva e fundo.", "Operação pública", "OS/mês; PIN ≥ 80%; ICA ≥ 1,5×."],
        ["Fase 3 — Replicação", "Abrir novos polos com o mesmo pacote (software, contratos, antifraude).", "Piloto estável", "Break-even por polo; densidade."],
        ["Fase 4 — B2B", "API do Passaporte para imobiliárias e seguradoras.", "Base de laudos", "Contratos B2B; sinistralidade."],
    ]
    out += table_with_caption("Fases do go-to-market", tbl([["Fase", "Ações", "Condição de entrada", "Métricas"]] + rows, [0.22, 0.38, 0.18, 0.22], bold_first_col=True))
    out.append(sec("gtm", "Resolvendo o ovo e a galinha (cold start)"))
    out.append(P("O risco clássico é ter clientes sem profissionais (o app “não responde em 60 s”) ou profissionais sem clientes (eles abandonam). O projeto trata isso de quatro formas:"))
    out.append(bullets([
        "<b>Oferta primeiro:</b> credenciar profissionais âncora (degrau 1 da cascata, liquidação mais rápida D+2) antes de abrir a demanda.",
        "<b>Cascata de 5 degraus:</b> mesmo com os degraus 1 e 2 vazios, o despacho funciona usando os degraus 3 e 4 com segurança (RN-MZ-03).",
        "<b>Reserva semente:</b> aporte inicial do fundo de garantia (RN-MZ-04), para garantir os primeiros serviços.",
        "<b>Densidade por condomínio:</b> concentrar o lançamento em áreas condominiais para atender em raio de 5 km desde a primeira semana.",
    ]))
    out.append(sec("gtm", "O Sinal Verde: critérios objetivos para abrir a empresa"))
    out.append(P("O aplicativo CEO mostra um semáforo com <b>4 critérios</b>. A empresa só é aberta (e a mensalidade contábil só começa) quando <b>todos</b> estão verdes ao mesmo tempo:"))
    rows = [
        ["1. Estabilidade", "7 dias seguidos sem divergência (zero drift) e saques de teste em sandbox realizados.", "Operação confiável antes de custo fixo."],
        ["2. Incidentes críticos", "Nenhum incidente de severidade P0 ou P1 em aberto.", "Sem falhas graves de segurança ou dinheiro."],
        ["3. Liquidez em Poços de Caldas", "Mínimo de 15 profissionais ativos (ideal: 20).", "Oferta suficiente para responder rápido."],
        ["4. Reserva de decolagem", "Reserva de pelo menos R$ 1.000,00 (meta: R$ 1.300,00).", "Colchão para os primeiros meses."],
    ]
    out += table_with_caption("Semáforo SLU: 4 critérios do Sinal Verde", tbl([["Critério", "Meta", "Por que importa"]] + rows, [0.22, 0.46, 0.32], bold_first_col=True))
    out.append(sec("gtm", "Posicionamento e mensagens-chave"))
    out.append(callout("Declaração de posicionamento", "Para moradores urbanos que precisam de reparos e têm medo de estranhos em casa, o Desperrengue é o aplicativo de serviços residenciais que verifica quem entra, retém o pagamento até você aprovar e dá garantia de 90 dias. "
                       "Diferente de apps de moedas e grupos de WhatsApp, protege os dois lados e deixa um laudo do imóvel.", "resumo"))
    rows = [
        ["Morador", "“Profissional verificado na sua porta, sem susto.”", "Segurança, pagamento só com o seu PIN, garantia de 90 dias, laudo do imóvel."],
        ["Profissional", "“Orce de graça. Receba garantido.”", "Orçamento grátis, 0% sobre peças, pagamento em custódia, reputação que rende dinheiro."],
        ["Síndico / imobiliária", "“Prestadores pré-auditados e laudos certificados.”", "Cadastro verificado, Passaporte ABNT, menos conflito de vistoria."],
    ]
    out += table_with_caption("Mensagens-chave por público", tbl([["Público", "Mensagem", "Provas"]] + rows, [0.18, 0.34, 0.48], bold_first_col=True))
    out.append(sec("gtm", "Parcerias de entrada"))
    out.append(bullets([
        "<b>Condomínios e síndicos:</b> credenciamento de prestadores pré-auditados e acesso facilitado em portarias.",
        "<b>Imobiliárias e administradoras:</b> Passaporte como documento de vistoria de saída.",
        "<b>SENAI, CREA e CFT:</b> certificação técnica que vale pontos de reputação e atrai bons profissionais.",
        "<b>Seguradoras residenciais (fase B2B):</b> Score de Vistoria para reduzir sinistros.",
    ]))
    out.append(sec("gtm", "Metas de entrada (cálculos derivados do plano financeiro)"))
    rows = [
        ["Mês 1", "15", "≈ 43 clientes ativos", "Primeiras indicações e âncoras."],
        ["Mês 3 (equilíbrio)", "40", "≈ 114 clientes ativos", "Break-even operacional."],
        ["Mês 6", "95", "≈ 271 clientes ativos", "Retorno do aporte inicial."],
        ["Mês 12", "250", "≈ 714 clientes ativos", "Caixa de R$ 5.605,54."],
    ]
    out += table_with_caption("Base ativa de clientes necessária por marco (4,2 pedidos/ano)", tbl([["Marco", "OS/mês", "Base ativa necessária", "Comentário"]] + rows, [0.22, 0.12, 0.30, 0.36], align=["L", "C", "L", "L"], bold_first_col=True))
    out.append(callout("Leitura", "Base ativa = OS/mês ÷ (4,2 ÷ 12). É uma ordem de grandeza: no começo, boa parte das OS vem de clientes novos, não de recorrência. O ponto importante é que o equilíbrio exige cerca de uma centena de clientes ativos — número alcançável por indicação e condomínios em uma cidade de 63 mil domicílios.", "premissa"))
    return out


def cap_funil():
    out = chapter("funil", [
        "O funil do cliente tem cinco etapas (aquisição, ativação, receita, retenção e indicação); o do profissional tem seis, da descoberta ao status de âncora.",
        "A jornada de marketing do cliente vai de “descobrir” a “recomendar”, com o Passaporte em PDF como motor viral.",
        "Com CAC de R$ 42 e verba de mídia de R$ 300–500/mês, a mídia paga cobre só 7 a 12 clientes/mês: o crescimento depende de canais orgânicos.",
    ])
    out.append(sec("funil", "Funil de vendas do cliente (AARRR)"))
    out.append(P("O funil abaixo adapta o modelo <b>AARRR</b> (<i>Acquisition, Activation, Revenue, Retention, Referral</i>) ao Desperrengue. Cada etapa tem um indicador (KPI) a medir no piloto."))
    out.append(figure(Funnel([
        ("Aquisição", "O morador descobre o app por condomínio, indicação, busca local ou anúncio por CEP.", "visitas e instalações por canal"),
        ("Ativação", "Conclui o cadastro, a verificação (KYC) e publica o primeiro pedido.", "KYC concluído; pedido publicado"),
        ("Receita", "Aceita um orçamento e paga em custódia; o serviço é concluído e liquidado.", "OS liquidada; ticket; take efetivo"),
        ("Retenção", "Volta a contratar (média de 4,2 pedidos/ano) por causa da garantia e do histórico.", "OS por cliente/ano; recompra"),
        ("Indicação", "Compartilha o Passaporte PDF e recomenda o app a vizinhos e à imobiliária.", "Passaportes enviados; convites"),
    ], height=300), "Funil de vendas do cliente: etapas, descrição e indicador"))
    out.append(sec("funil", "Funil do profissional"))
    rows = [
        ["1. Descoberta", "Vê o app por indicação de colegas, SENAI/CREA/CFT ou anúncio.", "Visitas; cadastros iniciados."],
        ["2. Cadastro", "Cria conta e escolhe o modo Profissional (ou aproveita o KYC de cliente).", "Cadastros concluídos."],
        ["3. Verificação", "Envia documento, selfie e registro profissional; aceita os termos e o mandato.", "% aprovado; tempo de aprovação."],
        ["4. Primeiro orçamento", "Recebe um chamado e envia o primeiro orçamento gratuito.", "Chamados por profissional; orçamentos enviados."],
        ["5. Primeira OS concluída", "Executa, fotografa, recebe o PIN e é pago.", "Primeira OS concluída; tempo até a 1ª OS."],
        ["6. Âncora", "Acumula serviços e certificações e atinge RTS ≥ 85 (liquidação D+0/D+2).", "% da rede em tiers de elite (meta ≥ 65%)."],
    ]
    out += table_with_caption("Funil do profissional e indicadores", tbl([["Etapa", "O que acontece", "Indicador"]] + rows, [0.22, 0.46, 0.32], bold_first_col=True))
    out.append(sec("funil", "Jornada do cliente em termos de marketing"))
    rows = [
        ["Consciência", "Percebe que existe uma forma segura de contratar.", "Condomínio, grupo de WhatsApp, busca local, Passaporte de um vizinho.", "Conteúdo educativo: “como contratar com segurança”.", "Alcance local; cliques."],
        ["Consideração", "Compara o app com indicação e apps de moedas.", "Página do app, avaliações, selo de verificação.", "Provas: KYC, garantia de 90 dias, depoimentos.", "Instalações; cadastros."],
        ["Decisão", "Decide publicar o primeiro pedido.", "Voz em menos de 60 s, orçamentos grátis, cupom de primeira compra.", "Facilidade e preço transparente.", "Pedidos publicados."],
        ["Uso", "Contrata, paga e aprova.", "Custódia, PIN, check-in, chat, mapa.", "Transparência a cada etapa.", "OS liquidadas; PIN."],
        ["Fidelização e indicação", "Guarda o histórico, volta e recomenda.", "Passaporte, Score de Vistoria, conquistas, avisos de renovação.", "Lembretes preventivos e benefícios.", "Recompra; indicações."],
    ]
    out += table_with_caption("Jornada do cliente: estágios, ações e indicadores", tbl([["Estágio", "Comportamento", "Pontos de contato", "Conteúdo", "Indicador"]] + rows, [0.14, 0.20, 0.26, 0.22, 0.18], bold_first_col=True, fs=8.8))
    out.append(sec("funil", "A matemática do funil (cálculos derivados)"))
    rows = [
        ["CAC (custo de aquisição de cliente)", "R$ 42,00", "Premissa do projeto."],
        ["Verba de anúncios (M1–M6)", "R$ 300 a R$ 500/mês", "Premissa do cenário Lean."],
        ["Clientes pagos possíveis por mês com a verba", "≈ 7 a 12", "R$ 300 ÷ 42 = 7,1; R$ 500 ÷ 42 = 11,9."],
        ["Clientes ativos necessários no mês 3", "≈ 114", "Ver Cap. %d." % CH_NUM["gtm"]],
        ["Participação da mídia paga na base do mês 3", "≈ 6% a 10% (por mês)", "O restante precisa vir de canais orgânicos."],
        ["Payback do CAC (base madura)", "1,2 ordem (≈ 3,4 meses)", "R$ 42 ÷ R$ 35,10 de receita por ordem."],
    ]
    out += table_with_caption("Números do funil e sua leitura", tbl([["Indicador", "Valor", "Cálculo / fonte"]] + rows, [0.46, 0.22, 0.32], bold_first_col=True))
    out.append(callout("Atenção", "A meta de equilíbrio no mês 3 só é plausível com forte aquisição <b>orgânica</b> (condomínios, indicações e o loop do Passaporte). Se o piloto mostrar que a mídia paga é necessária em maior escala, "
                       "o orçamento de marketing e o ponto de equilíbrio precisam ser recalculados.", "atencao"))
    return out


def cap_mktdigital():
    out = chapter("mktdigital", [
        "O mix de canais combina o que já está definido (lojas, PWA, anúncios por CEP, Passaporte viral, condomínios, parcerias técnicas, e-mail) com ferramentas propostas para o piloto.",
        "Cada ferramenta tem papel no funil e é identificada como documentada ou proposta.",
        "O orçamento inicial é enxuto (R$ 690 de lojas no mês 1 e R$ 300–500/mês de anúncios), com medição pelo próprio cockpit.",
    ])
    out.append(sec("mktdigital", "Mapa de canais"))
    rows = [
        ["Google Play, App Store e PWA", "Aquisição, ativação", "Moradores e profissionais", "R$ 690 (publicação, M1)", "Documentado"],
        ["Anúncios por CEP (busca e mapas locais)", "Aquisição", "Moradores da região", "R$ 300–500/mês", "Documentado"],
        ["Loop viral do Passaporte em PDF", "Indicação, aquisição B2B", "Imobiliárias, seguradoras, vizinhos", "R$ 0 (produto)", "Documentado"],
        ["Condomínios, síndicos e imobiliárias", "Aquisição e confiança", "Moradores e prestadores", "Tempo da equipe", "Documentado"],
        ["Parcerias SENAI, CREA e CFT", "Aquisição de oferta", "Profissionais certificados", "Tempo da equipe", "Documentado"],
        ["E-mail transacional (DKIM/SPF)", "Ativação e retenção", "Usuários cadastrados", "Incluído em R$ 140/mês", "Documentado"],
        ["Cupom de primeira compra (“PRIMEIRA15”)", "Decisão", "Novos clientes", "R$ 15 por 1º pedido", "Visto no protótipo"],
        ["WhatsApp (grupos de condomínio e WhatsApp Business)", "Consciência e suporte", "Moradores e síndicos", "Baixo", "Proposto"],
        ["Redes sociais locais e Google Meu Negócio", "Consciência e prova social", "Moradores", "Baixo", "Proposto"],
        ["Landing page e lista de espera por condomínio", "Smoke test e captação", "Moradores e síndicos", "Baixo", "Proposto"],
    ]
    out += table_with_caption("Canais, papel no funil e status", tbl([["Canal", "Papel no funil", "Público", "Custo", "Status"]] + rows, [0.30, 0.18, 0.20, 0.17, 0.15], bold_first_col=True, fs=8.8))
    out.append(sec("mktdigital", "Ferramentas de marketing digital"))
    rows = [
        ["Landing page / página de lista de espera", "Teste de fumaça: medir interesse por CEP e condomínio antes de gastar.", "Conversão de visita em cadastro."],
        ["Google Ads local e Google Meu Negócio", "Capturar quem busca “eletricista perto de mim”.", "Cliques, custo por instalação."],
        ["ASO (otimização nas lojas)", "Textos, ícone e capturas de tela focados em segurança e garantia.", "Taxa de instalação."],
        ["E-mail e notificações no app (Resend)", "Onboarding, lembretes de KYC (15 e 5 dias) e reengajamento.", "Abertura; conclusão do KYC."],
        ["WhatsApp Business", "Canal de suporte e relacionamento com síndicos e profissionais.", "Tempo de resposta."],
        ["Testes A/B", "Comparar textos do KYC, botão “orçar grátis” e mensagens de convite.", "Conversão por variante."],
        ["Analytics e cockpit CEO", "Eventos ao vivo de cadastro, pedido, pagamento e disputa; funil em tempo real.", "Funil por etapa e por canal."],
        ["Programa de indicação / Passaporte", "Estimular o envio do laudo a imobiliárias e vizinhos.", "Passaportes enviados; novos cadastros por indicação."],
    ]
    out += table_with_caption("Ferramentas, uso e métrica", tbl([["Ferramenta", "Uso no Desperrengue", "Métrica"]] + rows, [0.30, 0.46, 0.24], bold_first_col=True))
    out.append(sec("mktdigital", "Orçamento de marketing do cenário Lean"))
    rows = [
        ["Taxas de lojas (Google Play e Apple)", "R$ 690", "Mês 1 (único)"],
        ["Anúncios locais", "R$ 300 a R$ 500", "Mensal (M1–M6)"],
        ["Supabase + e-mail transacional", "≈ R$ 140", "Mensal (infraestrutura, apoia ativação)"],
        ["Cupom de primeiro pedido", "R$ 15 por cliente novo", "Variável (a decidir a regra)"],
    ]
    out += table_with_caption("Itens de marketing e aquisição no orçamento", tbl([["Item", "Valor", "Periodicidade"]] + rows, [0.46, 0.26, 0.28], bold_first_col=True))
    out.append(sec("mktdigital", "Calendário proposto dos primeiros 90 dias"))
    rows = [
        ["Semanas 1 a 2", "Preparação", "Landing page e lista de espera; perfil no Google Meu Negócio; materiais para síndicos; política de privacidade pública."],
        ["Semanas 3 a 4", "Oferta", "Credenciar 15–20 profissionais âncora; treinar o fluxo; reunir depoimentos e portfólios."],
        ["Semanas 5 a 8", "Piloto fechado", "Condomínios selecionados; concierge e acompanhamento manual; medir funil e PIN."],
        ["Semanas 9 a 12", "Abertura", "Lojas e PWA; anúncios locais; ativar programa de indicação e envio do Passaporte; teste A/B do KYC."],
    ]
    out += table_with_caption("Calendário de lançamento (proposta, a calibrar pelo piloto)", tbl([["Período", "Foco", "Ações"]] + rows, [0.18, 0.18, 0.64], bold_first_col=True))
    out.append(sec("mktdigital", "Indicadores de marketing e metas de referência"))
    rows = [
        ["CAC", "≤ R$ 42", "Custo total de aquisição ÷ clientes pagos."],
        ["Conversão do KYC", "A definir após 100 cadastros", "KYC concluído ÷ cadastros."],
        ["Tempo até o 1º pedido", "Menos de 60 s para publicar", "Medido no app."],
        ["Liquidação por PIN", "≥ 80%", "BSC (Cap. %d)." % CH_NUM["bsc"]],
        ["Frequência de recompra", "≥ 4,2 pedidos/cliente/ano", "Unit economics (Cap. %d)." % CH_NUM["unit"]],
        ["Passaportes enviados", "A definir", "Indica o loop viral B2B."],
    ]
    out += table_with_caption("Indicadores de marketing", tbl([["Indicador", "Meta de referência", "Como medir"]] + rows, [0.26, 0.30, 0.44], bold_first_col=True))
    return out


def build_parts_vi_vii(part_page):
    out = []
    out += part_page(5)
    for f in (cap_arquitetura, cap_dados, cap_seguranca, cap_qualidade):
        out += f()
    out += part_page(6)
    for f in (cap_gtm, cap_funil, cap_mktdigital):
        out += f()
    return out
