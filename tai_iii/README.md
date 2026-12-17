# Trabalho Acadêmico Integrado III (TAI III) — Desperrengue (`v2.42.0`)

[![CI](https://github.com/WagnerxOliveira/DesperrengueApp_TAI3/actions/workflows/ci.yml/badge.svg)](https://github.com/WagnerxOliveira/DesperrengueApp_TAI3/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter)](https://flutter.dev)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17%20%2B%20RLS-3ECF8E?logo=supabase)](https://supabase.com)
[![Testes](https://img.shields.io/badge/Testes%20Automatizados-2852%20Flutter%20%7C%2068%20Python%20%7C%2018%20Su%C3%ADtes%20SQL-10B981)](../app/test/)

Bem-vindo ao diretório central da disciplina **Trabalho Acadêmico Integrado III (TAI III — Curso de Ciência da Computação, PUC Minas — Campus Poços de Caldas)** do projeto **Desperrengue**.

Este diretório reúne, de forma extremamente organizada, objetiva e em linguagem de fácil entendimento, **todos os entregáveis acadêmicos, estratégicos, financeiros e de engenharia exigidos nas Etapas 1, 2 e 3**, além dos dossiês especiais de **Valuation** e **Segurança Cibernética no Produto**, alinhados à implementação real **`v2.41.0`** do repositório.

---

## 1. Sobre o Produto: O que é o Desperrengue?

O **Desperrengue** é uma plataforma digital multiplataforma (**Android, iOS e Web PWA**) de intermediação e custódia financeira para serviços de manutenção e reparos residenciais (agendados e de emergência), construída em torno de uma **conta única Multi-Modo**: o mesmo usuário verificado pode atuar como **Cliente** (*contratando reparos para sua casa*) e como **Profissional** (*prestando serviços em 33 categorias técnicas*).

### Os 4 Pilares que Diferenciam o Produto no Mercado:
1. **Fim das "Moedas de Orçamento" e *Smart Split* (`0%` sobre peças):** O trabalhador envia orçamentos de graça (`R$ 0,00`) e recebe `100%` do valor de materiais/peças comprovados por Nota Fiscal; a comissão da plataforma (`12%` a `15%`) incide **apenas sobre a mão de obra efetivamente concluída**.
2. **Pagamento Protegido em Custódia (*Smart Escrow*) + PIN Presencial:** O valor pago via PIX fica retido com segurança e só é liberado mediante confirmação presencial com **PIN de 4 dígitos** e fotos *Antes/Depois* auditadas.
3. **Garantia Real de 90 Dias em 3 Camadas:** A cada serviço, `1,5%` da mão de obra alimenta automaticamente um Fundo Garantidor autossustentável (ponto de equilíbrio a cada `67` ordens), garantindo retorno prioritário do técnico ou envio gratuito de um 2º especialista verificado.
4. **Segurança Biométrica *Zero-Trust* e Passaporte do Imóvel (`ABNT NBR 5674`):** Prova de vida facial ao vivo na câmera frontal a custo local `R$ 0,00`, validação criptográfica governamental CNH VIO/ICP-Brasil, endereço residencial protegido por trava temporal/espacial e emissão automática de laudo predial em PDF assinado (`SHA-256`).

---

## 2. Índice Geral das Entregas Organizado por Etapa

Todos os documentos oficiais encontram-se na pasta [`./docs/`](./docs/) e seguem rigorosamente o padrão de nomenclatura e vinculação solicitado nas atividades da disciplina:

### Etapa 1 — Contexto, Estratégia Inicial e Requisitos
- [Documento de Contexto](./docs/Documento%20de%20Contexto.md) *(Problema, Seleção Adversa, Pesquisa `N = 46`, Objetivos, Público-Alvo, TAM/SAM/SOM e seções integradas de **Lean Canvas** e **Missão, Visão e Valores**)*
- [Especificação do Projeto](./docs/Especifica%C3%A7%C3%A3o%20do%20Projeto.md) *(Personas, Histórias de Usuários, Requisitos Funcionais `RF`, Não Funcionais `RNF` ISO 25010, Restrições, Casos de Uso UML e Regras de Negócio)*
- [Lean Canvas](./docs/Lean%20Canvas.md) *(Formulário completo de 8 blocos + Síntese da Ideia de TAI III e Matriz Visual de 9 Blocos de Ash Maurya)*
- [Missão, Visão e Valores](./docs/Miss%C3%A3o,%20Vis%C3%A3o%20e%20Valores.md) *(Propósito, Missão, **Visão com prazos, indicadores e metas numéricas** e Valores traduzidos em regras do sistema)*

### Etapa 2 — Modelagem Econômica, Cenários, Tributação e Precificação
- [Documento de Contexto](./docs/Documento%20de%20Contexto.md) *(Versão consolidada e atualizada)*
- [Especificação do Projeto](./docs/Especifica%C3%A7%C3%A3o%20do%20Projeto.md) *(Versão consolidada e atualizada com rastreabilidade de código e testes)*
- [Plano de Negócios](./docs/Plano%20de%20Neg%C3%B3cios.md) *(**Cenário Lean vs. Cenário Ideal** de custos e investimentos, Enquadramento Tributário SLU Simples Anexo III / CPC 47, Modelo de Precificação e Unit Economics)*
- [Custos e Despesas](./docs/Custos%20e%20Despesas.md) *(Classificação completa: Custos CSP/CMV vs. Despesas G&A, Marketing/CAC, Meios de Pagamento, Financeiras e Opex; Fixos/Variáveis e Diretos/Indiretos)*
- [Tributos e Enquadramento Tributário](./docs/Tributos%20e%20Enquadramento%20Tribut%C3%A1rio.md) *(As 5 espécies tributárias da CF/88, SLU `206-2`, Simples Anexo III `6%`, Cláusula-Mandato Art. 653 CC e redução lícita de `91%` na base via CPC 47)*
- [Precificação](./docs/Precifica%C3%A7%C3%A3o.md) *(Precificação orientada a valor, Benchmarking, *Smart Split* B2C, planos SaaS B2B com recorrência **Mensal, Trimestral e Anual** e métricas **CAC, ARPU e LTV**)*

### Etapa 3 — Interface, Arquitetura, Gestão Estratégica e Implementação
1. [Projeto de Interface](./docs/Projeto%20de%20Interface.md) *(Fluxos de navegação, Wireframes e rastreabilidade com as telas reais implementadas em Flutter)*
2. [Template Padrão e Design System](./docs/Template.md) *(Tematização dinâmica Marca/Cliente/Profissional + Dark Mode, Paleta de Cores, Tipografia, Grid `480px` e Catálogo de Componentes)*
3. [Arquitetura do Sistema](./docs/Arquitetura%20do%20Sistema.md) *(Planejamento e justificativa da Stack Frontend/Backend/Banco/Microsserviço, 4 Camadas, Diagrama ER, Performance $O(\log N + K)$ e CI/CD)*
4. [Balanced Scorecard (BSC)](./docs/Balanced%20Scorecard%20(BSC).md) *(Mapa Estratégico de Causa e Efeito e **Planilha BSC completa com 16 objetivos — 4 para cada uma das 4 perspectivas**)*
5. [Análise de Ambientes (SWOT)](./docs/An%C3%A1lise%20de%20Ambientes%20(SWOT).md) *(Ambiente Interno vs. Externo, PESTEL, 5 Forças de Porter e Matrizes SWOT / FOFA e TOWS Cruzada)*
6. [Fluxo de Caixa](./docs/Fluxo%20de%20Caixa.md) *(**Planilha Mensal Completa de 12 Meses — Jan a Dez**: Entradas, Saídas, Balanço e Saldo Acumulado, *Break-Even* Mês 3, *Payback* Mês 6 e `ROI +124,2%`)*
7. [Contribuições Individuais e Gestão do Projeto](./docs/Contribui%C3%A7%C3%B5es%20Individuais%20e%20Gest%C3%A3o%20do%20Projeto.md) *(Papéis da equipe, funcionalidades reais implementadas no Frontend/Backend, Kanban, Gitflow e testes)*

### Dossiês Estratégicos e Técnicos Especiais
- [Valuation da Startup](./docs/Valuation.md) *(Estágio de maturidade VC, Fluxo de Caixa Descontado de 5 anos, Taxa de Desconto $r = 45\%$, Perpetuidade de Gordon $g = 3,0\%$, Enterprise Value, Ponte para Equity Value Pre-Money, Piso IP `R$ 1,85 Mi` na `v2.42.0` e resolução dos 3 Desafios Teóricos)*
- [Plano Estratégico Rumo a 50 Milhões](./docs/Plano%20Estrat%C3%A9gico%20Rumo%20a%2050%20Milh%C3%B5es.md) *(Auditoria de Valuation com Autenticidade Verdadeira `Zero Autoengano`, Motores SaaS B2B ABNT NBR 5674, Antecipação Fiduciária `D+0` `2,2%`, Rebate B2B NF-e `0%` p/ trabalhador e Equação Auditada de `R$ 50,31 Milhões`)*
- [Segurança Cibernética no Produto](./docs/Seguran%C3%A7a%20Cibern%C3%A9tica%20no%20Produto.md) *(Defesa em Profundidade, RLS PostgreSQL 17, KYC Zero-Trust Argon + Carbon, CNH VIO ICP-Brasil, SERPRO mTLS 1.3, 14 Travas Antifraude, Geo-Privacy Lock, Dual-APK, Criptografia `AES-256-GCM`, LGPD e baterias *Red Team*)*

---

## 3. Resumo da Stack Tecnológica e Indicadores Reais do Repositório (`v2.42.0`)

| Camada / Indicador | Implementação Verificável no Repositório |
| :--- | :--- |
| **Aplicação Multiplataforma** | **Flutter `3.47` (Dart `3.x`)** em [`../app/`](../app/README.md) — Android, iOS e Web PWA (`120 FPS` + `Isolate.run`), além de binário executivo isolado (`main_founder.dart`). |
| **Banco de Dados & Regras** | **PostgreSQL `17` (Supabase)** em [`../supabase/`](../supabase/README.md) — `46` migrações SQL, *Row Level Security* (RLS) estrito, RPCs `SECURITY DEFINER` e livros-razão `BIGINT` WORM. |
| **Backend Serverless** | **15 Edge Functions em Deno / TypeScript** em [`../supabase/functions/`](../supabase/functions/) (PIX Asaas, Auditoria NF-e SEFAZ, Verificador B2B SHA-256 Zero-PII, Webhooks HMAC, Triagem por Voz e Resend SMTP). |
| **Microsserviço Criptográfico KYC** | **Python `3.12` + FastAPI** em [`../kyc_engine/`](../kyc_engine/README.md) (QR Code VIO ICP-Brasil, Anti-Swap `180s`, 5 Hard Vetos determinísticos e SERPRO Datavalid mTLS 1.3). |
| **Qualidade Automatizada** | **`2.860+` testes Flutter** (`100` suítes), **`68` testes Python Pytest**, **`19` suítes SQL** em PostgreSQL 17 e **`23` ADRs** em [`../docs/adr/`](../docs/adr/README.md). |

---

## 4. Equipe do Projeto

- **Alex S. Bueno**
- **Gabriel Araújo**
- **Wagner Oliveira Claudiano**
- **Washington Freitas**

---

## 5. Como Executar e Auditar Rapidamente o Projeto

```powershell
# 1. Executar o aplicativo Flutter (Android / iOS / Web) e a suíte de testes mobile
cd ../app
flutter pub get
flutter analyze
flutter test

# 2. Executar os 68 testes do microsserviço Python de KYC Zero-Trust (na raiz do repositório)
cd ..
$env:PYTHONPATH = "kyc_engine"
pytest kyc_engine/tests/ -v

# 3. Auditar 100% dos links Markdown de todo o repositório (incluindo tai_iii/)
node scripts/check-md-links.mjs
```
