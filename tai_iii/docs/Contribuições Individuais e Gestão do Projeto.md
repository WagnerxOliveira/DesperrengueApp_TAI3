# Contribuições Individuais, Implementação Real e Gestão do Projeto — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Etapa 3 — Item 7 e Critérios de Avaliação GitHub (Contribuições Individuais, Kanban, Gitflow, Completude Documental e Implementações Reais)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Arquitetura do Sistema](./Arquitetura%20do%20Sistema.md) · [Projeto de Interface](./Projeto%20de%20Interface.md)

---

## 1. Visão Geral da Execução em Equipe

Conforme os critérios estabelecidos para a Etapa 3 e apresentação final do projeto, a evolução do **Desperrengue** foi conduzida de forma colaborativa, versionada no GitHub com commits rastreáveis, branches temáticas, documentação completa das três etapas e **implementação real profunda tanto no Frontend (Flutter) quanto no Backend (PostgreSQL 17, Deno Edge Functions e Python FastAPI)** — superando amplamente o estágio de protótipos.

---

## 2. Equipe e Frentes de Contribuição no Projeto

A equipe multidisciplinar organizou as entregas combinando responsabilidades de produto, negócios, engenharia de requisitos, interface, backend, segurança cibernética e qualidade:

| Integrante | Papéis e Principais Contribuições Técnicas, Estratégicas e Documentais |
| :--- | :--- |
| **Wagner Oliveira Claudiano** | Arquitetura full-stack e engenharia de produto até a `v2.41.0`; implementação das jornadas Flutter Multi-Modo (`ClientShell`, `ProviderShell`, `ClientSetupScreen`, Carteira Bipartida e Cockpit Soberano Dual-APK); motor financeiro *Smart Split* e Garantia de 3 Camadas em PostgreSQL 17 (`45` migrações SQL e `14` Edge Functions Deno); microsserviço Python `kyc_engine` (Argon + Carbon, VIO ICP-Brasil, SERPRO mTLS 1.3); motor PDF **ABNT NBR 5674**; blindagem de segurança/LGPD e suítes automatizadas de testes (`2.852` testes Dart, `68` Python e `18` suítes SQL). |
| **Washington Freitas** | Estruturação e consolidação de entregáveis de gestão, arquitetura e finanças no repositório (incluindo commits estruturais da Etapa 3: projeção e planilha de Fluxo de Caixa de 12 meses, Balanced Scorecard com 16 objetivos nas 4 perspectivas, Análise de Ambientes PESTEL/SWOT, documentação de Arquitetura/Stack e organização do índice de entregas), além de contribuições no fluxo de autenticação, banco de dados e governança do repositório. |
| **Gabriel Araújo** | Modelagem estratégica de negócios, proposta de valor bilateral, estruturação do Lean Canvas, análise de precificação (*Smart Split* vs. plataformas legadas), *Unit Economics* (`CAC`, `ARPU`, `LTV/CAC`), comparativo de cenários **Lean vs. Ideal** e coautoria na especificação funcional e roteiro de defesa técnica. |
| **Alex S. Bueno** | Pesquisa empírica e validação de problema com usuários (`N = 46` respondentes entre moradores e técnicos), levantamento de contexto e mercado (`TAM/SAM/SOM`), definição de norteadores estratégicos (Propósito, Missão, Visão e Valores alinhados aos ODS da ONU), personas e validação de usabilidade das jornadas do aplicativo. |

---

## 3. Evidências de Implementação Real em Profundidade (Frontend + Backend)

A Etapa 3 destaca que *"a entrega ideal já inclui a implementação de funcionalidades em profundidade, incluindo o backend, indo além de protótipos"*. Abaixo apresenta-se o inventário real do que já está **100% codificado e funcional** no repositório:

| Subsistema | O que está Implementado de Verdade no Código (`v2.41.0`) | Diretório / Evidência no Repositório |
| :--- | :--- | :--- |
| **1. Aplicativo Mobile & Web PWA Completo** | Telas reais funcionais (não mockups): Autenticação PKCE/OTP, Onboarding Biométrico em 4 etapas, 33 categorias com ditado por voz, Mapa ao vivo com trava de privacidade, Orçamento *Smart Split*, Execução com fotos *Antes/Depois* e PIN de 4 dígitos, 4ª Aba *Em Mediação*, Carteira PIX e Passaporte PDF. | [`app/lib/`](../../app/lib/) |
| **2. Isolamento Dual-APK Executivo** | Ponto de entrada dedicado (`main_founder.dart`) para governança, tesouraria SLU, conciliação CPC 47 e exportação contábil `PDF + CSV SHA-256`, sem deixar vestígios no APK público. | [`app/lib/main_founder.dart`](../../app/lib/main_founder.dart) e [`app/lib/features/founder/`](../../app/lib/features/founder/) |
| **3. Banco Transacional PostgreSQL 17** | **45 migrações SQL idempotentes**, RLS ativo em todas as tabelas, livros-razão imutáveis (*WORM*) em centavos `BIGINT`, triggers $O(1)$ de reputação ($RTS$), busca espacial $O(\log N + K)$ e RPCs `SECURITY DEFINER` sem *deadlocks*. | [`supabase/migrations/`](../../supabase/migrations/) |
| **4. Camada Serverless (14 Edge Functions)** | Integração PIX e guarda de webhooks (`asaas-pix-bridge`, `asaas-webhook-guard`, `pix-webhook`), auditoria de Nota Fiscal de 44 dígitos (`sefaz-nfe-auditor`), portão de visão KYC, estruturação de voz, e-mails transacionais e exclusão LGPD. | [`supabase/functions/`](../../supabase/functions/) |
| **5. Microsserviço Python KYC Zero-Trust** | Serviço FastAPI em container não-root com verificação criptográfica CNH VIO (`CMS PKCS#7 / ECDSA P-256` ICP-Brasil), NFC `EF.SOD`, protocolo Anti-Swap `180s`, 5 Hard Vetos determinísticos pré-LLM, cliente SERPRO mTLS 1.3 e explicabilidade SHAP. | [`kyc_engine/`](../../kyc_engine/) |
| **6. Verificação Automatizada Massiva** | **`2.852` testes Flutter** (`99` suítes), **`68` testes Python Pytest**, **`18` suítes de contrato SQL** em PostgreSQL 17 real e scripts Node.js de auditoria de PDF, privacidade geográfica e *Red Team* de tesouraria (12 rodadas). | [`app/test/`](../../app/test/), [`kyc_engine/tests/`](../../kyc_engine/tests/), [`supabase/tests/`](../../supabase/tests/) e [`scripts/`](../../scripts/) |

---

## 4. Organização no Kanban, Padrão Gitflow e Governança no GitHub

Para cumprir rigorosamente os critérios de avaliação de Engenharia de Software no GitHub (*1. Commits individuais; 2. Organização no Kanban; 3. Completude da documentação; 4. Implementações com uso de branches*), o repositório adota as seguintes práticas verificáveis:

### 4.1. Fluxo de Branches Inspirado no Gitflow
- **`main` (Produção / Release Estável):** Mantém apenas código integrado que passa por análise estática (`0` erros) e pelo pipeline completo de CI ([`ci.yml`](../../.github/workflows/ci.yml)).
- **Branches de Funcionalidade (`feat/*`) e Correção (`fix/*`):** Cada entrega evolutiva foi desenvolvida em branches dedicadas e rastreáveis no repositório remoto (como `feat/auth-and-infra-setup`, `feat/auth/supabase-login-flow`, `feat/etapa3-documentacao-e-gestao`, `feat/agendamento-chat-dossie`, `feat/warranty-3layers-antifraud-client-kyc-ocr`, `feat/ceo-executive-ux-v2.16.0`, `fix/foundation-hardening`, entre outras) antes da integração na `main`.
- **`gh-pages`:** Branch dedicada à distribuição automatizada Web/Beta.

```mermaid
flowchart LR
    Main["Branch main\n(Versão Estável Testada pelo CI)"] --> Feat1["feat/auth-and-infra-setup\n& feat/etapa3-documentacao-e-gestao"]
    Main --> Feat2["feat/agendamento-chat-dossie\n& feat/warranty-3layers-antifraud..."]
    Main --> Fix1["fix/foundation-hardening\n& evolução contínua até v2.41.0"]
    Feat1 --> PR["Pull Request + CI GitHub Actions\n(Links MD + Deno + PG17 + Testes)"]
    Feat2 --> PR
    Fix1 --> PR
    PR --> Main2["Merge Auditado em main"]
```

### 4.2. Quadro Kanban e *Definition of Done* (DoD)
As tarefas das Etapas 1, 2 e 3 foram organizadas em fluxo **Kanban** (*Backlog $\rightarrow$ To Do $\rightarrow$ In Progress $\rightarrow$ Em Revisão / CI $\rightarrow$ Done*), seguindo as regras documentadas em [`CONTRIBUTING.md`](../../.github/CONTRIBUTING.md), [`PULL_REQUEST_TEMPLATE.md`](../../.github/PULL_REQUEST_TEMPLATE.md) e nos templates de *Issues* ([`bug_report.md`](../../.github/ISSUE_TEMPLATE/bug_report.md) e [`feature_request.md`](../../.github/ISSUE_TEMPLATE/feature_request.md)):
1. **Commits Semânticos (*Conventional Commits*):** Uso padronizado de prefixos claros (`feat:`, `fix:`, `docs:`, `test:`, `refactor:`) facilitando auditoria individual pelo histórico do Git.
2. **Critério de Pronto (*Definition of Done*):** Uma tarefa só avança para *Done* no Kanban quando possui código funcional, migração SQL idempotente (quando aplicável), testes automatizados passando, documentação `.md` atualizada sem links quebrados e registro de decisão arquitetural entre os **23 ADRs** ([`docs/adr/README.md`](../../docs/adr/README.md)).
