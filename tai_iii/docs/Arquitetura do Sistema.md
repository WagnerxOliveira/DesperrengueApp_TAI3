# Arquitetura do Sistema e Planejamento da Stack — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Etapa 3 — Item 3 (Planejamento Completo da Stack, Arquitetura em 4 Camadas, Modelo de Banco de Dados, Performance e CI/CD)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Especificação do Projeto](./Especifica%C3%A7%C3%A3o%20do%20Projeto.md) · [Segurança Cibernética no Produto](./Seguran%C3%A7a%20Cibern%C3%A9tica%20no%20Produto.md)

---

## 1. Planejamento e Justificativa da Stack Tecnológica

Atendendo à recomendação da Etapa 3 de apresentar claramente as linguagens, tecnologias de banco de dados e frameworks adotados, a stack do **Desperrengue (`v2.41.0`)** foi selecionada para unir produtividade multiplataforma, rigor transacional financeiro e custo operacional enxuto:

| Camada da Stack | Tecnologias e Versões Adotadas | Por que foi escolhida para o Desperrengue? |
| :--- | :--- | :--- |
| **Frontend Mobile & Web** | **Flutter `3.47` (Dart `3.x`)** + **Riverpod / State Controllers** | Compila a partir de uma única base de código ([`app/`](../../app/README.md)) aplicativos nativos de `120 FPS` para **Android e iOS**, além de **Web PWA**, suportando processamento paralelo em `Isolate.run` para visão computacional e PDF sem travar a interface. |
| **Banco de Dados & Core Transacional** | **PostgreSQL `17`** (hospedado no **Supabase**) + `pgcrypto` | Garante transações **ACID** indispensáveis para custódia financeira (*Smart Escrow*), **Row Level Security (RLS)** nativo por linha, aritmética exata em centavos (`BIGINT`) e `45` migrações SQL versionadas ([`supabase/migrations/`](../../supabase/migrations/)). |
| **Backend Serverless (Edge)** | **14 Edge Functions em Deno / TypeScript** | Executam integrações sensíveis próximas do banco sem expor chaves secretas no celular: split PIX (`asaas-pix-bridge` / `asaas-webhook-guard`), auditoria fiscal (`sefaz-nfe-auditor`), triagem por voz (`voice-triage-structurer`), e-mails (`Resend`) e webhooks assinados. |
| **Microsserviço de IA & Criptografia KYC** | **Python `3.12` + FastAPI + Pydantic v2** ([`kyc_engine/`](../../kyc_engine/README.md)) | Ecossistema ideal para validar assinaturas digitais governamentais (`CMS PKCS#7 / ECDSA P-256` da cadeia **ICP-Brasil/SENATRAN** no QR Code VIO da CNH), conectar ao **SERPRO Datavalid via mTLS 1.3** e orquestrar visão multimodal com travas determinísticas. |
| **Tempo Real, Storage & Mensageria** | **Supabase Realtime (WebSockets)** + **Supabase Storage RLS** + **Resend SMTP** | Atualiza status de pedidos, chat e disputas instantaneamente; guarda documentos KYC cifrados em buckets privados e envia códigos OTP com autenticação DNS (`DKIM`, `SPF`, `DMARC`). |
| **Qualidade & CI/CD** | **GitHub Actions** ([`ci.yml`](../../.github/workflows/ci.yml)), `flutter test`, `pytest`, `psql` PG17 e Node.js `24` | Valida automaticamente a cada commit todos os links da documentação, a tipagem das 14 Edge Functions, a compilação das 45 migrações SQL e as baterias de segurança *Red Team*. |

---

## 2. Arquitetura de Software em 4 Camadas Desacopladas

```mermaid
flowchart TB
    subgraph L1["Camada 1 — Apresentação Multiplataforma (Flutter 3.47 — app/lib/features/)"]
        PublicApp["App Público Multi-Modo (main.dart)\nCliente <-> Profissional | Container 480px | 120 FPS"]
        FounderApp["APK Executivo Isolado (main_founder.dart)\nCockpit Soberano SLU & Tesouraria (Zero-Footprint)"]
    end

    subgraph L2["Camada 2 — Estado & Pipeline Especulativo (app/lib/core/state/ & services/)"]
        Controllers["AntiBypassFintechController & WarrantyEscrowService\nPré-aquecimento GPS + Upload Paralelo c/ UUID v4 Idempotente"]
    end

    subgraph L3["Camada 3 — Worker Isolates Locais & Microsserviço KYC (Python FastAPI)"]
        Isolates["Isolate.run no Aparelho (Custo R$ 0,00):\nProva de Vida Facial + dHash 64-bit + PDF ABNT %PDF-1.4"]
        KycMicro["Microsserviço kyc_engine/ (FastAPI):\nVIO ICP-Brasil PKCS#7 + 5 Hard Vetos + SERPRO mTLS 1.3"]
    end

    subgraph L4["Camada 4 — Backend Serverless & Banco Transacional (Supabase / PostgreSQL 17)"]
        Edge["14 Edge Functions Deno TypeScript\n(Asaas PIX, SEFAZ NF-e 44d, Webhooks HMAC, Voz, E-mail)"]
        PG[("PostgreSQL 17 + RLS Estrito (45 Migrações)\nRPCs SECURITY DEFINER + Ledgers Imutáveis WORM")]
    end

    L1 --> L2
    L2 --> L3
    L2 --> L4
    L3 --> L4
```

### Como as 4 camadas trabalham juntas na prática:
1. **Fluidez no celular (Camadas 1 e 2):** Quando o profissional conclui um reparo, o aplicativo já pré-aquece o GPS na abertura da tela e envia a foto em segundo plano com uma chave única (`idempotency_key`), fazendo a confirmação parecer instantânea (`< 50 ms` percebidos) e evitando cobranças duplicadas se a internet oscilar.
2. **Processamento pesado fora da tela (Camada 3):** Cálculos intensos — como comparar a assinatura visual de fotos (`dHash`), analisar os desafios da selfie ao vivo ou desenhar o PDF do Passaporte do Imóvel — rodam em *Worker Isolates* separados na CPU do smartphone, enquanto validações governamentais profundas rodam no `kyc_engine` em Python.
3. **Fonte única da verdade no banco (Camada 4):** Nenhuma regra financeira depende de confiança no aplicativo cliente. O PostgreSQL 17 impõe **Row Level Security (RLS)** em todas as tabelas e só permite movimentações contábeis por meio de funções internas blindadas (`SECURITY DEFINER`).

---

## 3. Modelo de Dados Relacional das Tabelas Centrais

O diagrama abaixo representa as entidades principais que sustentam a conta unificada, os serviços, a custódia em maturação, o fundo garantidor de 90 dias, as mediações e o KYC:

```mermaid
erDiagram
    PROFILES ||--o{ JOBS : "client_id / provider_id"
    PROFILES ||--o{ ESCROW_MATURATION_ENTRIES : "provider_id"
    PROFILES ||--o{ WARRANTY_POOL_LEDGER : "prestador / socorrista"
    PROFILES ||--o{ JOB_MEDIATIONS : "partes_da_disputa"
    PROFILES ||--o{ KYC_SUBMISSIONS : "user_id"
    JOBS ||--o| ESCROW_MATURATION_ENTRIES : "job_id (1:1)"
    JOBS ||--o{ WARRANTY_POOL_LEDGER : "lancamentos_garantia"
    JOBS ||--o{ JOB_MEDIATIONS : "historico_mediacao"

    PROFILES {
        uuid id PK
        text cpf_hash UK "HMAC-SHA256 + Pepper"
        numeric external_trust_score "Score RTS 0..100"
        smallint waterfall_tier_rank "Degrau 1..5"
        boolean has_open_dispute "Disjuntor de Seguranca"
        bigint available_wallet_cents "Saldo Livre PIX"
        bigint maturing_wallet_cents "Saldo em Maturacao D+N"
        bigint clawback_debt_cents "Divida Regressiva Camada 3"
    }

    JOBS {
        uuid id PK
        uuid client_id FK
        uuid provider_id FK
        bigint labor_amount_cents "Mao de Obra (12%-15%)"
        bigint materials_amount_cents "Pecas c/ NF-e (0%)"
        text escrow_status "Custodia Condicional"
        text checkout_pin_hash "Hash do PIN 4 Digitos"
        timestamptz warranty_expires_at "Garantia 90 Dias"
    }

    ESCROW_MATURATION_ENTRIES {
        uuid id PK
        uuid job_id FK
        uuid provider_id FK
        text maturation_status "MATURING | RELEASED | FROZEN | CLAWED_BACK"
        timestamptz release_scheduled_at "Janela D+2, D+5 ou D+7"
    }

    WARRANTY_POOL_LEDGER {
        uuid id PK
        uuid job_id FK
        text entry_type "CARVEOUT_1_5_PCT | REWORK_DEBIT | CLAWBACK_RECOVERY"
        bigint amount_cents "Lancamento Imutavel WORM"
        text idempotency_key UK "Protecao Anti-Duplicidade"
    }

    JOB_MEDIATIONS {
        uuid id PK
        uuid job_id FK
        text phase_status "Fases 1 a 5 (SLA 6h / 24h)"
        uuid rescuer_provider_id FK "2o Especialista Camada 3"
    }

    KYC_SUBMISSIONS {
        uuid id PK
        uuid user_id FK
        text verification_status "Veredito Argon + Carbon"
        jsonb shap_top_3_factors "Explicabilidade LGPD Art. 20"
    }
```

> Além dessas tabelas centrais, o esquema segrega dados sensíveis em tabelas dedicadas — como `job_addresses` (endereço protegido por trava temporal/espacial) e `job_secrets` (segredos de verificação) — conforme documentado nos **23 Architecture Decision Records** ([`docs/adr/README.md`](../../docs/adr/README.md)).

---

## 4. Engenharia de Performance, Escalabilidade e Concorrência

1. **Busca Geoespacial Rápida em $O(\log N + K)$:** Em vez de calcular trigonometria esférica pesada (fórmula de Haversine) sobre toda a tabela de prestadores ($O(N)$), o banco calcula primeiro uma caixa retangular de latitude/longitude (*Axial Bounding Box*) que aproveita índices B-Tree compostos para filtrar apenas os $K$ candidatos do bairro em poucos milissegundos, aplicando o refino exato de distância apenas sobre esse subconjunto mínimo.
2. **Comparação Forense de Fotos em $O(1)$:** Cada foto de evidência gera uma impressão digital visual de 64 bits (`dHash`). Comparar duas fotos resume-se a uma operação lógica `XOR` seguida de contagem de bits (`POPCNT` — distância de Hamming), executada instantaneamente no celular e no banco.
3. **Ausência Matemática de *Deadlocks* Transacionais:** Todas as funções PL/pgSQL adquirem bloqueios de linha (`SELECT ... FOR UPDATE`) respeitando sempre a mesma ordem hierárquica estrita (`1. jobs` $\rightarrow$ `2. job_mediations` $\rightarrow$ `3. escrow_maturation_entries` $\rightarrow$ `4. profiles`), tornando impossível a ocorrência de espera circular entre transações simultâneas, enquanto filas assíncronas utilizam `FOR UPDATE SKIP LOCKED`.
