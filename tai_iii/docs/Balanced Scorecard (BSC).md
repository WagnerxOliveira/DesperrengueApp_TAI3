# Balanced Scorecard (BSC) e Planilha Estratégica — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Etapa 3 — Item 4 (Mapa Estratégico e Planilha Balanced Scorecard com 16 Objetivos — 4 em cada Perspectiva, superando o mínimo de 3 por perspectiva)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Missão, Visão e Valores](./Miss%C3%A3o,%20Vis%C3%A3o%20e%20Valores.md) · [Análise de Ambientes (SWOT)](./An%C3%A1lise%20de%20Ambientes%20(SWOT).md) · [Fluxo de Caixa](./Fluxo%20de%20Caixa.md)

---

## 1. O que é o Balanced Scorecard e Como Ele Governa o Desperrengue

Criado por **Robert Kaplan e David Norton** (*Harvard Business Review*, 1992/1996), o **Balanced Scorecard (BSC)** — ou *Quadro Balanceado de Diretrizes* — funciona como o **painel de instrumentos de um veículo**: olhar apenas para o lucro do mês passado seria como dirigir olhando apenas para o hodômetro, ignorando a temperatura do motor, o nível de combustível e a rotação.

No **Desperrengue**, o BSC traduz a Missão e a Visão da startup em objetivos práticos distribuídos em **quatro perspectivas interligadas por relações de causa e efeito**, equilibrando indicadores **antecedentes** (*Aprendizado e Crescimento* + *Processos Internos*, que constroem capacidade futura) e indicadores **consequentes** (*Clientes* + *Financeira*, que medem o resultado conquistado):

1. **Perspectiva do Aprendizado e Crescimento (Base):** Qualidade da equipe, governança documental, automação de testes e inteligência embarcada a custo marginal zero.
2. **Perspectiva dos Processos Internos:** Excelência operacional na triagem biométrica KYC, velocidade de despacho em emergências, auditoria antifraude de fotos/notas fiscais e mediação de garantia.
3. **Perspectiva dos Clientes (Moradores, Técnicos e Parceiros B2B):** Confiança domiciliar, satisfação (NPS), conversão do mercado informal, retenção da oferta técnica sem cobrança de moedas e valorização do imóvel.
4. **Perspectiva Financeira (Topo):** Crescimento sustentável do volume transacionado (GMV), ponto de equilíbrio rápido (*Break-Even*), solvência do Fundo Garantidor de 90 dias e alta eficiência `LTV/CAC`.

---

## 2. Mapa Estratégico de Causa e Efeito (Kaplan & Norton)

```mermaid
flowchart BT
    subgraph P4["4. PERSPECTIVA DE APRENDIZADO E CRESCIMENTO (Base Tecnológica e Humana)"]
        AC1["AC-01: Qualidade Automatizada\n(2.852 testes Dart + 68 Python + 18 SQL)"]
        AC2["AC-02: Governança Documental & 23 ADRs\n(Mitigação de dependência individual)"]
        AC3["AC-03: Educação e Portfólio Automático\ndos Prestadores Autônomos"]
        AC4["AC-04: Visão Computacional On-Device\na Custo Marginal R$ 0,00 (120 FPS)"]
    end

    subgraph P3["3. PERSPECTIVA DOS PROCESSOS INTERNOS (Operação, Velocidade e Antifraude)"]
        PI1["PI-01: Resposta Rápida Agendada e SOS\n(Triagem por Voz 60s + Busca O(log N+K))"]
        PI2["PI-02: Onboarding KYC Zero-Trust Ágil\n(Selfie 3D + VIO ICP-Brasil + Anti-Swap)"]
        PI3["PI-03: Execução Forense & Garantia 90d\n(Fotos Antes/Depois dHash + PIN 4 Dígitos)"]
        PI4["PI-04: Privacidade Geo-Lock & Blindagem\n(RLS + NF-e SEFAZ + Zero Vazamentos)"]
    end

    subgraph P2["2. PERSPECTIVA DOS CLIENTES E MERCADO (Confiança Bilateral e Retenção)"]
        CL1["CL-01: Percepção Máxima de Segurança\n(NPS >= 50 e Nota Média >= 4,7/5,0)"]
        CL2["CL-02: Migração da Informalidade p/ App\n(Até 3 Orçamentos Grátis + Custódia)"]
        CL3["CL-03: Retenção de Técnicos Qualificados\n(Zero Moedas + 0% Taxa em Peças)"]
        CL4["CL-04: Recorrência e Memória Predial\n(Passaporte ABNT NBR 5674 em PDF)"]
    end

    subgraph P1["1. PERSPECTIVA FINANCEIRA (Sustentabilidade, Margem e Solvência)"]
        FIN1["FIN-01: Expansão do GMV Concluído\n(R$ 45 mil/mês no M12 -> R$ 45,6M SOM)"]
        FIN2["FIN-02: Break-Even no Mês 3 e Margem\n(Smart Split CPC 47 + Simples Anexo III 6%)"]
        FIN3["FIN-03: Eficiência de Aquisição e Retorno\n(LTV/CAC >= 9,0x e Payback <= 1,5 OS)"]
        FIN4["FIN-04: Solvência do Fundo Garantidor\n(Reserva 1,5% c/ ICA >= 1,5x + SaaS B2B)"]
    end

    AC1 --> PI3
    AC2 --> PI4
    AC3 --> CL3
    AC4 --> PI2
    PI1 --> CL2
    PI2 --> CL1
    PI3 --> CL4
    PI4 --> CL1
    CL1 --> FIN1
    CL2 --> FIN1
    CL3 --> FIN2
    CL4 --> FIN3
    PI3 --> FIN4
    FIN1 --> FIN2
```

---

## 3. Planilha Completa do Balanced Scorecard (16 Objetivos — 4 por Perspectiva)

A planilha estratégica abaixo consolida **4 objetivos completos para cada uma das 4 perspectivas** (totalizando **16 objetivos estratégicos**, acima do mínimo exigido de 3 por perspectiva), com indicadores medidos diretamente nas tabelas transacionais do PostgreSQL 17 e nos painéis operacionais do produto:

### 3.1. Perspectiva Financeira (4 Objetivos)

| ID | Objetivo Estratégico | Indicador-Chave (KPI) e Forma de Medição | Meta Definida | Prazo | Iniciativas Estratégicas / Plano de Ação |
| :---: | :--- | :--- | :--- | :---: | :--- |
| `FIN-01` | Expandir de forma consistente o Volume Bruto Transacionado (GMV) em serviços concluídos | GMV mensal liquidado (`SUM(labor_amount + materials_amount)`) e Nº de ordens concluídas/mês em `public.jobs` | Atingir **`R$ 45.000,00/mês`** (`250` serviços/mês no Ano 1 Lean) e escalar rumo ao SOM de `R$ 45,6 Mi/ano` | Mês 1 ao Mês 12 (e ciclo 36m) | Lançamento hiperlocal em Poços de Caldas/MG priorizando categorias de alta urgência e demanda (elétrica, hidráulica, reparos e limpeza). |
| `FIN-02` | Garantir sustentabilidade operacional precoce e alta margem líquida pós-tributos | Fluxo de Caixa Operacional Mensal e Margem Líquida sobre Receita Própria (`13,5%` da mão de obra menos DAS `6%` e despesas) | **Break-Even no Mês 3** (`40` serviços/mês), Payback no **Mês 6** e `ROI = +124,2%` no Ano 1 | Mês 3 ao Mês 12 | Operar sob regime **SLU Simples Nacional Anexo III (`6%`)** com segregação **CPC 47 (*Smart Split*)**, evitando bitributação sobre repasses e peças. |
| `FIN-03` | Manter alta eficiência no Custo de Aquisição de Clientes (CAC) frente ao Valor Vitalício (LTV) | CAC médio (`Despesas Mkt / Novos Clientes`) e razão $\text{LTV} / \text{CAC}$ | **CAC $\le$ `R$ 25,00`** (Lean) / **`R$ 42,00`** (Escala) e relação **$\text{LTV} / \text{CAC} \ge 9,0\times$** (Payback $\le 1,5$ OS) | Contínuo (Revisão Trimestral) | Alavancar aquisição orgânica via parcerias com síndicos de condomínios e viralidade dos laudos PDF do Passaporte enviados a imobiliárias. |
| `FIN-04` | Assegurar autossuficiência matemática do Fundo Garantidor de 90 dias e diversificar receitas B2B | Índice de Cobertura Atuarial ($\text{ICA} = \text{Créditos}_{1,5\% + \text{Clawback}} / \text{Débitos}_{\text{Camada 3}}$) em `warranty_pool_ledger` | **$\text{ICA} \ge 1,50\times$** (`0%` de déficit no fundo) + ativação de planos recorrentes SaaS B2B | Contínuo / 2º Semestre | Segregação automática de `1,5%` em toda mão de obra (equilíbrio a cada `67` serviços), cobrança regressiva (*Clawback*) de infratores e oferta B2B para imobiliárias. |

### 3.2. Perspectiva dos Clientes e Mercado (4 Objetivos)

| ID | Objetivo Estratégico | Indicador-Chave (KPI) e Forma de Medição | Meta Definida | Prazo | Iniciativas Estratégicas / Plano de Ação |
| :---: | :--- | :--- | :--- | :---: | :--- |
| `CL-01` | Consolidar percepção máxima de segurança domiciliar e confiança nas duas pontas | **NPS (*Net Promoter Score*)** pós-serviço e Nota Média Bilateral (estrelas `1` a `5`) | **NPS $\ge 50$** (Zona de Excelência) e avaliação média **$\ge 4,7 / 5,0$** | Contínuo (Desde o Dia 1) | Exigir KYC biométrico completo, exibir selo de identidade verificada, proteger o endereço do cliente e manter avaliação mútua às cegas pós-PIN. |
| `CL-02` | Converter moradores da contratação informal (WhatsApp/boca a boca) para pedidos protegidos no app | Taxa de Conversão de Chamados (`jobs concluídos / jobs abertos`) | **$\ge 30\%$** dos pedidos abertos convertidos em serviços pagos e concluídos | Mês 1 ao Mês 12 | Limitar cada pedido a no máximo **3 orçamentos gratuitos** (evitando paralisia de escolha) e destacar visualmente a proteção da Custódia por PIN. |
| `CL-03` | Atrair e reter os melhores profissionais técnicos por meio de remuneração justa | Taxa de Retenção Trimestral de Prestadores Ativos e Taxa de Resposta a Chamados | **$\ge 80\%$** de retenção trimestral de técnicos homologados e **$\ge 65\%$** de resposta a convites | Mês 1 ao Mês 12 | Manter **custo zero para orçar**, **taxa `0,0%` sobre materiais** com NF-e e redução do prazo de maturação até `D+2` / saque rápido para níveis Ouro/Âncora. |
| `CL-04` | Estimular a recompra recorrente e eliminar o incentivo ao "acerto por fora" (*bypass*) | Taxa de Recompra em 90 dias e Nº de Passaportes **ABNT NBR 5674** emitidos por imóvel | **$\ge 35\%$** de clientes recorrentes no trimestre e `100%` dos serviços gerando histórico predial | Mês 3 ao Mês 12 | Vincular exclusivamente às transações dentro do app a Garantia de 90 dias em 3 Camadas e a atualização criptográfica (`SHA-256`) do Passaporte do Imóvel. |

### 3.3. Perspectiva dos Processos Internos (4 Objetivos)

| ID | Objetivo Estratégico | Indicador-Chave (KPI) e Forma de Medição | Meta Definida | Prazo | Iniciativas Estratégicas / Plano de Ação |
| :---: | :--- | :--- | :--- | :---: | :--- |
| `PI-01` | Garantir velocidade superior de triagem e despacho em chamados urgentes (SOS) e agendados | Tempo de triagem/despacho geográfico (`O(log N + K)`) e tempo até o 1º orçamento | Despacho no radar SOS em **`< 60 segundos`** (latência SQL `< 15 ms`) e 1º orçamento agendado `<= 2h` | Contínuo | Abertura assistida por ditado de voz, busca por *Axial Bounding Box* indexada no PostgreSQL e notificações instantâneas via Supabase Realtime. |
| `PI-02` | Assegurar triagem rigorosa, rápida e sem atrito no Onboarding Biométrico e Documental (KYC) | Taxa de conclusão automática do KYC e bloqueio de fraudes de identidade/câmera virtual | **`100%`** dos perfis ativos verificados ( `0%` de não verificados operando) com feedback imediato | Implementado (`v2.41.0`) e Contínuo | Pipeline híbrido: prova de vida facial ao vivo no celular + validação criptográfica CNH VIO ICP-Brasil, protocolo Anti-Swap `180s` e 5 Hard Vetos no `kyc_engine`. |
| `PI-03` | Minimizar litígios e resolver falhas técnicas dentro dos SLAs da Garantia em 3 Camadas | Taxa de liquidação via PIN presencial, Índice de Disputas e Resolução Amigável pelo 1º técnico | **$\ge 80\%$** liquidados via PIN, disputas **`<= 3%`** e **$\ge 75\%$** resolvidas já pelo 1º técnico no SLA (`6h`/`24h`) | Contínuo | Obrigatoriedade de fotos *Antes/Depois* validadas por `dHash` 64-bit, PIN de 4 dígitos, congelamento preventivo de maturação e despacho cego de Camada 3 se necessário. |
| `PI-04` | Blindar a privacidade de dados pessoais e a integridade fiscal/contábil contra ataques | Nº de vazamentos de endereço/CPF/PIN e aprovação nas suítes *Red Team* e auditoria NF-e | **Zero (`0`)** incidentes de exposição indevida e **`100%`** das NF-e de peças validadas por Módulo 11 | Em cada Release / Commit | Isolamento `job_addresses` com Geo-Privacy Lock (`HMAC-SHA256`), limpeza EXIF, RLS estrito, CPF com *Pepper* e auditoria `sefaz-nfe-auditor`. |

### 3.4. Perspectiva do Aprendizado e Crescimento (4 Objetivos)

| ID | Objetivo Estratégico | Indicador-Chave (KPI) e Forma de Medição | Meta Definida | Prazo | Iniciativas Estratégicas / Plano de Ação |
| :---: | :--- | :--- | :--- | :---: | :--- |
| `AC-01` | Manter excelência em verificação automatizada e regressão zero em todo o código | Suítes automatizadas passando no CI (`flutter test`, `pytest`, `psql` PG17 e Node Guards) e `flutter analyze` | **`100%` de aprovação** (`2.852+` testes Dart, `68+` Python, `18` suítes SQL) e **`0` avisos estáticos** | Contínuo em todo Pull Request | Execução obrigatória do workflow `.github/workflows/ci.yml` bloqueando qualquer alteração que quebre links, tipos Deno ou invariantes contábeis SQL. |
| `AC-02` | Eliminar o risco de dependência individual (*Bus Factor*) por meio de governança documental viva | Índice de cobertura documental (`tai_iii/docs/`, `docs/adr/` e guias de setup multiplataforma) e `0` links quebrados | **`100%`** das decisões críticas documentadas nos **23 ADRs** e `0` erros em `check-md-links.mjs` | Concluído e Contínuo | Padronização de *Conventional Commits*, *Pull Request Template*, ADRs imutáveis e documentação didática acessível para novos membros e auditores. |
| `AC-03` | Capacitar e profissionalizar os trabalhadores autônomos na apresentação digital de seu trabalho | Percentual de prestadores ativos com portfólio verificado *Antes/Depois* e score $RTS \ge 70$ | **$\ge 75\%$** dos profissionais ativos com vitrine de casos reais e **$\ge 65\%$** nos degraus superiores de reputação | Mês 1 ao Mês 6 | Orientações educativas integradas no app e conversão automática das fotos de evidência aprovadas em itens de portfólio verificado ([ADR-0016](../../docs/adr/0016-vitrine-de-cases-lifo.md)). |
| `AC-04` | Preservar custo marginal zero em visão computacional local e fluidez de `120 FPS` na evolução do produto | Custo unitário de captura biométrica local (`R$/usuário`) e tempo de renderização de quadro na UI | **`R$ 0,00`** por prova de vida local e orçamento de quadro **`<= 8,33 ms`** (`120 Hz`) | Contínuo | Manter processamento óptico (`YCbCr`, `dHash`, OCR inicial e motor vetorial `%PDF-1.4`) isolado em `Isolate.run` fora da thread visual principal. |
