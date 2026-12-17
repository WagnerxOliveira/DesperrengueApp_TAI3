# Plano de Negócios — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Etapa 2 (Plano de Negócios Completo: Cenário Lean vs. Cenário Ideal, Enquadramento Tributário e Modelo de Precificação)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Custos e Despesas](./Custos%20e%20Despesas.md) · [Tributos e Enquadramento Tributário](./Tributos%20e%20Enquadramento%20Tribut%C3%A1rio.md) · [Precificação](./Precifica%C3%A7%C3%A3o.md) · [Fluxo de Caixa](./Fluxo%20de%20Caixa.md) · [Valuation](./Valuation.md)

---

## 1. Sumário Executivo do Negócio

O **Desperrengue** opera como um marketplace bilateral e fintech de custódia (*Smart Escrow*) voltado à manutenção e aos reparos residenciais em **33 categorias técnicas**, combinando intermediação transacional justa no varejo (**B2C**) com certificação técnica predial recorrente para imobiliárias, condomínios e seguradoras (**B2B**).

A tese econômica do negócio apoia-se em três pilares que garantem sustentabilidade financeira desde os primeiros meses:
1. **Orçamento `100%` gratuito e *Smart Split* (`0%` sobre peças):** A plataforma só é remunerada quando o serviço é efetivamente executado e incide comissão (`12%` a `15%`) **apenas sobre a mão de obra**, eliminando o incentivo para que técnico e cliente negociem fora do aplicativo.
2. **Custo marginal `R$ 0,00` na triagem biométrica local:** A execução da prova de vida facial e da leitura inicial de CNH/RG diretamente no processador do smartphone do usuário elimina o gasto de `R$ 2,50` a `R$ 6,80` por cadastro cobrado por *bureaus* tradicionais na etapa inicial.
3. **Blindagem contábil e fiscal na fonte (CPC 47 + Simples Nacional Anexo III):** A segregação automática entre o repasse do prestador, o reembolso de materiais com Nota Fiscal, a reserva fiduciária de garantia (`1,5%`) e a receita própria da plataforma (`13,5%`) impede bitributação e preserva alta margem operacional.

---

## 2. Atividade 1 — Estrutura de Custos, Despesas e Investimentos: Cenário Lean vs. Cenário Ideal

> **Aprofundamento contábil:** A classificação detalhada entre Custos (CSP/CMV) e Despesas (G&A, Marketing/CAC, Financeiras e Opex), Fixos vs. Variáveis e Diretos vs. Indiretos encontra-se em [Custos e Despesas.md](./Custos%20e%20Despesas.md).

Para planejar a entrada no mercado com disciplina financeira e preparar a empresa para o crescimento regional, o Plano de Negócios foi modelado em **dois cenários operacionais distintos**:

### 2.1. i) Cenário Lean — Estrutura Inicial Mínima para Viabilizar o Negócio

O **Cenário Lean** foi desenhado para validar a operação real em **Poços de Caldas/MG** com risco financeiro mínimo (*bootstrapping*), utilizando o produto `v2.41.0` já desenvolvido pelos próprios fundadores (*sweat equity*) e infraestrutura em nuvem sob demanda:

- **Investimento Inicial (CAPEX / Aporte Mês 0 — `R$ 2.500,00`):**
  - Taxas únicas de publicação nas lojas oficiais (**Google Play Console** + **Apple Developer Program**): `R$ 690,00`;
  - Reserva de capital de giro inicial para cobrir os 2 primeiros meses de tração hiperlocal e abertura simplificada da empresa: `R$ 1.810,00` (com fase inicial de homologação controlada pré-CNPJ a custo societário `R$ 0,00`).
- **Custos e Despesas Fixas Mensais Enxutas (`R$ 600,00/mês` nos Meses 2–3, evoluindo gradualmente até `R$ 3.950,00/mês` no 2º semestre):**
  - **Custo de Infraestrutura Cloud (CSP):** Cluster Supabase Pro (PostgreSQL 17, Auth, Storage, Edge Functions) + Domínio `.tech` e mensageria Resend SMTP = `R$ 140,00/mês`;
  - **Despesa Geral e Administrativa (G&A):** Contabilidade digital especializada no Simples Nacional e taxas administrativas = `R$ 160,00/mês`;
  - **Despesa de Marketing e Vendas (Aquisição Hiperlocal):** Anúncios geolocalizados por bairro/CEP e ações diretas com síndicos de condomínios = `R$ 300,00/mês` (Meses 1–3), escalando conforme a geração de caixa para `R$ 500,00` (Meses 4–6) e `R$ 1.000,00` a `R$ 1.800,00/mês` (Meses 7–12);
  - **Reforço Operacional no 2º Semestre (a partir do Mês 7, financiado pelo próprio caixa):** Ferramentas complementares de suporte/validação (`R$ 350,00/mês`) e bolsa/ajuda de custo operacional de atendimento (`R$ 1.500,00/mês`).
- **Resultado do Cenário Lean:** Atinge o **Ponto de Equilíbrio (*Break-Even*) já no Mês 3** com apenas **`40` serviços concluídos/mês**, recupera `100%` do aporte inicial no **Mês 6** e fecha o Ano 1 com **`R$ 5.605,54` em caixa acumulado (`ROI = +124,2%`)**.

### 2.2. ii) Cenário Ideal — Estrutura Desejável para Operação Plena e Escala Regional

O **Cenário Ideal** dimensiona os recursos humanos, tecnológicos, regulatórios e mercadológicos desejáveis para expandir o **Desperrengue** pelo Sul de Minas e interior do Sudeste rumo à captura do **SOM de `R$ 45,6 milhões/ano`** de volume transacionado:

- **Investimentos Estruturais (CAPEX & Reserva de Escala — `R$ 180.000,00` a `R$ 250.000,00`):**
  - Constituição societária completa, registro de marca no INPI, assessoria jurídica especializada em fintechs/LGPD e certificação ICP-Brasil e-CNPJ A1 para mTLS governamental: `R$ 18.000,00`;
  - Estações de trabalho, dispositivos físicos dedicados de homologação multiplataforma (Android/iOS) e infraestrutura de observabilidade/segurança: `R$ 32.000,00`;
  - Colchão de liquidez operacional (*runway* de 12 meses para expansão comercial B2B/B2C e fundo reserva de garantia): `R$ 130.000,00` a `R$ 200.000,00`.
- **Custos e Despesas Operacionais Mensais Desejáveis (`R$ 58.500,00/mês` a `R$ 115.000,00/mês` em escala plena):**
  - **Custo de Pessoal Técnico de Produto e Cloud (CSP — `R$ 26.500,00/mês`):** Engenheiros dedicados de evolução mobile/backend + cluster PostgreSQL de alta disponibilidade com réplicas de leitura, CDN, monitoramento 24x7 (Sentry/Grafana) e consultas em alto volume ao **SERPRO Datavalid mTLS 1.3** para novos credenciamentos;
  - **Despesas Gerais, Jurídicas e Suporte N2 de Mediação (G&A — `R$ 14.000,00/mês`):** Pró-labore estruturado (garantindo Fator R $\ge 28\%$), contabilidade consultiva, DPO/compliance LGPD e analistas de suporte/mediação 7 dias por semana;
  - **Despesas Comerciais e Marketing de Expansão (`R$ 18.000,00/mês` a `R$ 45.000,00/mês`):** Executivo de contas B2B (parcerias com redes de imobiliárias, administradoras condominiais e seguradoras), mídia de performance regional e programas de credenciamento técnico junto ao SENAI/CREA/CFT.

### 2.3. Quadro Comparativo Direto: Cenário Lean $\times$ Cenário Ideal

| Dimensão Analisada | Cenário Lean (Validação Inicial — Ano 1) | Cenário Ideal (Operação Desejável & Escala Regional) |
| :--- | :--- | :--- |
| **Objetivo Estratégico** | Validar produto-mercado em Poços de Caldas/MG com autossuficiência rápida | Escalar operação B2C e SaaS B2B no Sul de Minas e interior do Sudeste (SOM) |
| **Investimento Inicial (CAPEX / Giro)** | **`R$ 2.500,00`** (*Bootstrapping* pelos fundadores) | **`R$ 180.000,00` a `R$ 250.000,00`** (Rodada Anjo / Pré-Seed) |
| **Equipe de Operação** | 4 cofundadores multidisciplinares (*Sweat Equity*) + apoio parcial no 2º sem. | Squad dedicada (Engenharia, Produto, Suporte/Mediação 24x7 e Comercial B2B) |
| **Infraestrutura Tecnológica** | Supabase Pro + Edge Functions Deno + Visão Computacional *On-Device* (`R$ 0`) | Cluster HA Multi-Zona + Microsserviço `kyc_engine` dedicado + SERPRO mTLS em lote |
| **Gasto Fixo Mensal (Custos + Despesas)** | **`R$ 600,00/mês`** (início) a **`R$ 3.950,00/mês`** (Mês 12) | **`R$ 58.500,00/mês`** (início da escala) a **`R$ 115.000,00/mês`** (maturidade) |
| **Custos/Despesas Variáveis** | `6,0%` Simples Anexo III (só s/ comissão) + `1,5%` gateway PIX | Escalonamento progressivo Simples Anexo III + liquidação PIX institucional |
| **Ponto de Equilíbrio (*Break-Even*)** | **Mês 3** (`~40` serviços/mês) | **`~1.650` serviços/mês** + contratos recorrentes SaaS B2B com imobiliárias |
| **Capacidade / Meta de Volume** | `15` a `250` serviços/mês (`1.445` ordens e `R$ 260,1 mil` de GMV no Ano 1) | `5.000+` serviços/mês rumo ao SOM de **`R$ 45,6 milhões/ano`** em 36 meses |

---

## 3. Atividade 2.i — Enquadramento Tributário e Principais Tributos

> **Detalhamento jurídico-fiscal completo:** Consulte [Tributos e Enquadramento Tributário.md](./Tributos%20e%20Enquadramento%20Tribut%C3%A1rio.md).

### 3.1. Estrutura Societária e Regime Escolhido
- **Natureza Jurídica:** **Sociedade Limitada Unipessoal — SLU (Código `206-2`)**, sediada em **Poços de Caldas / MG**, garantindo separação patrimonial sem exigência de capital social mínimo elevado.
- **CNAE Primário:** **`6319-4/00`** (*Portais, provedores de conteúdo e outros serviços de informação na internet*), complementado por atividades de intermediação de serviços (Subitem `10.05` da Lista Anexa à LC nº 116/2003).
- **Regime Tributário:** **Simples Nacional — Anexo III** (Lei Complementar nº 123/2006), com alíquota inicial de **`6,00%`** na 1ª faixa (até `R$ 180.000,00` de receita própria de comissões em 12 meses — o que comporta mais de **`R$ 1,33 milhão` de GMV movimentado** na plataforma ainda dentro da faixa mínima de `6%`!). Como dupla proteção contra o Anexo V (`15,5%`), adota-se também a trava do **Fator R $\ge 28\%$** via pró-labore na fase societária plena.

### 3.2. Principais Tributos Envolvidos
1. **Unificados na Guia DAS do Simples Nacional (Anexo III):** **ISSQN** (municipal — Prefeitura de Poços de Caldas/MG), **IRPJ**, **CSLL**, **PIS/PASEP**, **COFINS** e **CPP** (Contribuição Patronal Previdenciária).
2. **Taxas Municipais e Estaduais de Funcionamento:** Taxa de registro na Junta Comercial (**JUCEMG**), Taxa de Fiscalização/Alvará Municipal e certificado digital **e-CNPJ A1**.
3. **Não incidência de ICMS sobre a plataforma:** As peças e materiais utilizados nos reparos já sofreram tributação de ICMS na loja de materiais de construção; no aplicativo, constituem apenas reembolso comprovado por **NF-e de 44 dígitos** auditada na SEFAZ, sem revenda mercantil pela plataforma.

### 3.3. A Blindagem Contábil do *Smart Split* (Evitando Bitributação)
Graças à **Cláusula-Mandato Mercantil (Art. 653 do Código Civil)** e à norma contábil **CPC 47 / IFRS 15 (Agente vs. Principal)**, o Desperrengue tributa **apenas a sua comissão própria**, e nunca o valor que pertence ao trabalhador ou às peças:

| Simulação em Ordem Real de `R$ 500,00` (`R$ 300` Mão de Obra + `R$ 200` Peças) | Erro Comum (Tributar `100%` do GMV de `R$ 500,00`) | Arquitetura Fiscal Desperrengue (*Smart Split* CPC 47) | Impacto Direto no Negócio |
| :--- | :---: | :---: | :---: |
| **Base Tributável da Plataforma** | `R$ 500,00` | **`R$ 40,50` a `R$ 45,00`** (apenas comissão s/ Mão de Obra) | **Redução lícita de `91,0%` na base** |
| **Imposto Simples Anexo III (`6,00%` inicial)** | `R$ 30,00` | **`R$ 2,43` a `R$ 2,70`** | **Economia de mais de `R$ 27,00` por serviço** |
| **Imposto em Faixa Intermediária (`11,33%`)** | `R$ 56,65` (gera prejuízo de `-R$ 16,15`) | **`R$ 4,59` a `R$ 5,10`** | **Preserva `> 78%` de margem líquida** |

---

## 4. Atividade 2.ii — Modelo de Precificação e *Unit Economics*

> **Detalhamento completo de precificação e recorrência:** Consulte [Precificação.md](./Precifica%C3%A7%C3%A3o.md).

O **Desperrengue** combina **três motores de receita complementares**, alinhando o preço cobrado ao valor efetivamente gerado para cada participante:

```mermaid
flowchart LR
    M1["Motor 1 — Transacional B2C\nTake Rate 12% a 15% só na Mão de Obra\n(0% em Peças | 1,5% p/ Fundo Garantia)\n+ Adicional Urgência SOS"] --> R["Sustentabilidade & Escala\nMargem de Contribuição > 78%\nLTV/CAC = 9,65x | Payback = 1,2 OS"]
    M2["Motor 2 — SaaS B2B Recorrente\nPlanos Mensais/Trimestrais/Anuais\np/ Imobiliárias, Condomínios e Seguradoras\n(Passaporte ABNT NBR 5674)"] --> R
    M3["Motor 3 — Embedded Finance\nRendimento CDI s/ Custódia em Maturação\n+ Antecipação Opcional D+5 -> D+0"] --> R
```

### 4.1. Decomposição Transparente de uma Ordem Exemplo de `R$ 500,00`
Em um serviço com `R$ 300,00` de Mão de Obra e `R$ 200,00` de Peças com Nota Fiscal (taxa total de `15%` sobre a mão de obra):
- **Profissional recebe `R$ 455,00` (`91,0%` do total):** `R$ 255,00` líquidos da mão de obra (`85%`) + `R$ 200,00` integrais das peças (`100%`, zero taxa);
- **Fundo Garantidor de 90 Dias recebe `R$ 4,50` (`1,5%` da mão de obra):** reserva fiduciária automática que atinge equilíbrio a cada `67` serviços concluídos (`100% / 1,5% = 66,67`);
- **Desperrengue recebe `R$ 40,50` (`13,5%` da mão de obra):** receita operacional própria de alta margem.

### 4.2. Indicadores Unitários Consolidados (*Unit Economics* na Maturidade Operacional)

| Métrica | Valor Auditado | Como é Calculada e Por que é Saudável |
| :--- | :---: | :--- |
| **Ticket Médio Bruto ($\overline{\text{GMV}}$)** | `R$ 180,00` (Lean Ano 1) $\rightarrow$ `R$ 380,00` (Mix Maduro) | Evolução da validação inicial em reparos rápidos para mix completo com elétrica, hidráulica e climatização. |
| **ARPU por Ordem Líquida ($\text{ARPU}_{\text{Job}}$)** | `R$ 35,10` (no mix maduro de `R$ 260` MO) | `13,5%` de comissão operacional própria após segregar o `1,5%` do Fundo Garantidor. |
| **Custo de Aquisição de Cliente ($\text{CAC}$)** | `R$ 25,00` (Lean) a `R$ 42,00` (Escala) | Impulsionado por parcerias em condomínios e pelo compartilhamento orgânico do Passaporte PDF. |
| **Valor Vitalício do Cliente ($\text{LTV}$)** | `R$ 405,40` | `4,2` pedidos/ano $\times$ `3,5` anos de retenção patrimonial $\times$ margem líquida pós-tributos (`78,6%`). |
| **Relação $\text{LTV} / \text{CAC}$** | **`9,65x`** | Mais de **3 vezes superior** à referência clássica de excelência para startups saudáveis (`3,0x`). |
| **Payback do $\text{CAC}$** | **`1,2` serviços (`~3,4` meses)** | O investimento para atrair o morador retorna praticamente já na segunda contratação. |
