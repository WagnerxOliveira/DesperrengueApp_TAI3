# Valuation da Startup (FCD, Enterprise Value, Equity Value, Sensibilidade VC e Rota Auditada a `R$ 50 Milhões`) — Desperrengue (`v2.42.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Modelagem Teórica e Quantitativa de Valuation para Startups (Fluxo de Caixa Descontado, Perpetuidade de Gordon, Ponte de Equity, Venture Capital e Auditoria Real `v2.42.0`)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Plano Estratégico Rumo a 50 Milhões](./Plano%20Estrat%C3%A9gico%20Rumo%20a%2050%20Milh%C3%B5es.md) · [Plano de Negócios](./Plano%20de%20Neg%C3%B3cios.md) · [Fluxo de Caixa](./Fluxo%20de%20Caixa.md)

---

## 1. Estágio de Maturidade, Risco e Psicologia do Investidor de Venture Capital

Em finanças de startups, o *Valuation* (avaliação econômico-financeira do negócio) muda radicalmente conforme a maturidade da empresa e o nível de incerteza enfrentado pelo investidor:

| Estágio da Jornada VC | Faixa Típica de Taxa de Desconto ($r$) | Foco Principal da Mesa de Negociação | Posição do Desperrengue (`v2.41.0`) |
| :--- | :---: | :--- | :--- |
| **1. Ideação (Anjo / Pre-Seed)** | `40%` a `60%` a.a. | Tamanho de mercado (**TAM/SAM/SOM**), capacidade técnica da equipe e diferencial do produto; a maior parte do valor vem do futuro (*Terminal Value*). | **Fase de partida comercial:** empresa enxuta entrando em operação hiperlocal em Poços de Caldas/MG. |
| **2. Validação (Seed)** | `30%` a `40%` a.a. | Retenção real de usuários, prova de *Unit Economics* (`LTV/CAC`), repetibilidade de vendas e produto estável em produção. | **Diferencial técnico já conquistado:** o software `v2.41.0` já está construído e auditado (`2.852` testes Flutter, `68` Python e `45` migrações SQL), reduzindo drasticamente o risco tecnológico. |
| **3. Crescimento (Série A / B)** | `20%` a `30%` a.a. | Escala acelerada multi-cidades, governança corporativa e liderança regional consolidada. | Horizonte dos Anos 3 a 5 na expansão pelo Sul de Minas e interior do Sudeste. |
| **4. Escala / Maturidade (Late-Stage)** | `12%` a `18%` a.a. | Geração robusta de caixa livre (EBITDA/FCF), previsibilidade e preparação para M&A ou IPO. | Estágio de convergência para o crescimento perpétuo ($g$). |

**Enquadramento adotado neste estudo:** Para manter **rigor conservador e credibilidade máxima perante investidores experientes de Venture Capital**, adotamos no cenário-base a taxa de desconto de estágio inicial **$r = 45,0\%\text{ ao ano}$** (dentro da faixa clássica de Pré-Semente de `40%` a `60%`), demonstrando também na matriz de sensibilidade a valorização natural do negócio conforme a operação avança para o estágio Seed ($r = 35,0\%$).

---

## 2. Fundamentação do Fluxo de Caixa Descontado (FCD) e da Taxa de Desconto ($r$)

### 2.1. A Mecânica do Valor do Dinheiro no Tempo
O método do **Fluxo de Caixa Descontado (FCD)** parte de uma regra econômica simples: **`R$ 1,00` disponível hoje vale mais do que `R$ 1,00` prometido para daqui a cinco anos**, tanto pela inflação e pelos juros da economia quanto pelo risco de o negócio não atingir suas metas. Por isso, projetamos os **Fluxos de Caixa Livres ($FCF_t$)** que a startup gerará em cada ano $t$ e aplicamos uma taxa de desconto exponencial $r$ para trazê-los ao valor presente, somando ao final o **Valor Terminal ($TV$)** descontado:

$$FCD = \sum_{t=1}^{n} \frac{FCF_t}{(1 + r)^t} + \frac{TV}{(1 + r)^n}$$

### 2.2. Por que usar $r = 45\%$ (e nunca uma taxa baixa como `10%`)?
Em empresas industriais maduras listadas em bolsa, a taxa de desconto é calculada pelo custo médio ponderado de capital (**WACC**), que costuma ser baixo porque essas empresas têm histórico de décadas e acesso a crédito bancário barato. Já uma startup em início de operação não possui anos de balanços auditados e enfrenta alto risco competitivo. Em um *pitch* de Venture Capital, apresentar um FCD descontado a `10%` soa irrealista; ao contrário, defender que **a alta escalabilidade do software compensa com sobra uma taxa rigorosa de $r = 45\%$** demonstra maturidade financeira da equipe fundadora.

---

## 3. Projeção Plurianual de 5 Anos ($FCF_1$ a $FCF_5$) Alinhada ao Plano do Projeto

Para garantir coerência absoluta entre todos os documentos do repositório, a projeção de 5 anos parte exatamente do **Ano 1 auditado na planilha [Fluxo de Caixa.md](./Fluxo%20de%20Caixa.md)** (`GMV = R$ 260.100,00` e geração líquida operacional `FCF_1 = R$ 3.106,00`) e escala progressivamente pela região até atingir no **Ano 5 o SOM planejado de `R$ 45,6 milhões/ano` de GMV** ([Documento de Contexto.md](./Documento%20de%20Contexto.md)), com margem madura de fluxo de caixa livre de `33,0%` sobre a receita própria (compatível com a estrutura *asset-light* detalhada em [Custos e Despesas.md](./Custos%20e%20Despesas.md)):

| Ano Projetado | Marco de Expansão Comercial | GMV Anual Movimentado (`R$`) | Receita Própria da SLU (`R$`) | Margem FCF / Receita | **Fluxo de Caixa Livre ($FCF_t$)** | Fator de Desconto $(1 + 0,45)^t$ | **Valor Presente ($PV_t$ a $r = 45\%$)** |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Ano 1** | Validação Polo Poços de Caldas (Lean) | `260.100,00` | `35.316,00` | `8,8%` | **`R$ 3.106,00`** | `1,4500` | **`R$ 2.142,07`** |
| **Ano 2** | Consolidação Local + Imobiliárias B2B | `2.800.000,00` | `294.000,00` | `23,1%` | **`R$ 68.000,00`** | `2,1025` | **`R$ 32.342,45`** |
| **Ano 3** | Expansão Polos Sul de Minas (4 cidades) | `11.500.000,00` | `1.207.500,00` | `28,0%` | **`R$ 338.100,00`** | `3,0486` | **`R$ 110.902,46`** |
| **Ano 4** | Escala Interior Sudeste + Seguradoras | `26.000.000,00` | `2.730.000,00` | `31,0%` | **`R$ 846.300,00`** | `4,4205` | **`R$ 191.448,66`** |
| **Ano 5** | Captura Plena do SOM Regional (`R$ 45,6M`) | `45.600.000,00` | `4.788.000,00` | `33,0%` | **`R$ 1.580.040,00`** | `6,4097` | **`R$ 246.506,33`** |
| **SOMA** | **Valor Presente dos Fluxos Explícitos ($PV_{\text{Fluxos}}$)** | — | — | — | **`R$ 2.835.546,00`** *(nominal)* | — | **`R$ 583.341,96`** |

---

## 4. Cálculo da Perpetuidade — *Terminal Value* ($TV$) pelo Modelo de Gordon

Como é impossível prever cada ano individualmente para todo o sempre, assume-se que após o Ano 5 ($n = 5$) a startup encerra sua fase de hipercrescimento e passa a crescer de forma estável a uma **taxa de crescimento perpétuo ($g$)**, calculada pelo **Modelo de Crescimento de Gordon**:

$$TV = \frac{FCF_n \times (1 + g)}{r - g}$$

### 4.1. Alinhamento com a Economia Real ($g = 3,0\%$ ao ano)
A taxa $g$ jamais pode ser exagerada: adotar um crescimento perpétuo real acima do crescimento de longo prazo do PIB + inflação meta implicaria afirmar matematicamente que, no futuro distante, a startup se tornaria maior do que a economia inteira do país. Seguindo o padrão aceito por fundos institucionais (**`2,0%` a `3,5%`**), adotamos **$g = 3,0\%\text{ a.a.}$**:

$$TV_5 = \frac{1.580.040,00 \times (1 + 0,03)}{0,45 - 0,03} = \frac{1.627.441,20}{0,42} = \text{R\$ } 3.874.860,00$$

Descontando esse montante futuro do Ano 5 para o dinheiro de hoje pelo fator $(1 + 0,45)^5 = 6,409734$:

$$PV_{\text{Terminal Value}} = \frac{3.874.860,00}{6,409734} = \text{R\$ } 604.527,42$$

---

## 5. *Enterprise Value* ($EV$) — O Valor da "Engrenagem Operacional"

O **Enterprise Value ($EV$)** mede o valor intrínseco do negócio operacional limpo, independentemente de como ele é financiado:

$$EV = PV_{\text{Fluxos Projetados}} + PV_{\text{Terminal Value}}$$

$$EV = \text{R\$ } 583.341,96 + \text{R\$ } 604.527,42 = \text{R\$ } 1.187.869,38$$

- **Composição do Valor:** `49,1%` provêm dos fluxos gerados nos primeiros 5 anos e **`50,9%` provêm do *Terminal Value*** (percentual que sobe para `~59,1%` no estágio Seed a $r = 35\%$, confirmando como o valor de longo prazo e a margem sustentável do Ano 5 são decisivos na avaliação de startups).
- **Importância Estratégica:** Em eventual aquisição estratégica (*M&A*) por um grande grupo financeiro, seguradora ou rede varejista de construção, o **$EV$** representa o preço base do ativo tecnológico e da base ativa de usuários.

---

## 6. Ponte para o *Equity Value*, Rodada Pré-Seed/SAFE e Matriz de Sensibilidade

### 6.1. Do *Enterprise Value* ao *Equity Value* (*Pre-Money Valuation*)
Para determinar quanto valem efetivamente as quotas pertencentes aos sócios antes de uma rodada de investimento (**Pre-Money Equity Value**), soma-se o caixa livre já existente na empresa (sem incluir o dinheiro novo que será captado, evitando dupla contagem!) e subtraem-se as dívidas financeiras:

$$\text{Equity Value}_{\text{Pre-Money}} = EV + \text{Caixa Atual} - \text{Dívida Financeira}$$

Considerando a largada da empresa com **`R$ 2.500,00` de caixa livre inicial** aportado pelos sócios e **`R$ 0,00` de dívidas ou empréstimos**:

$$\text{Equity Value}_{\text{Pre-Money}} = \text{R\$ } 1.187.869,38 + \text{R\$ } 2.500,00 - \text{R\$ } 0,00 = \text{R\$ } 1.190.369,38 \approx \text{R\$ } 1,19\text{ milhão}$$

- **Simulação Prática de Captação Anjo (Cenário Ideal):** Caso o Desperrengue capte **`R$ 200.000,00`** via **Mútuo Conversível / SAFE** para acelerar o *Cenário Ideal* ([Plano de Negócios.md](./Plano%20de%20Neg%C3%B3cios.md)), o *Post-Money Valuation* resultante será de **`R$ 1.390.369,38`**, correspondendo a uma participação justa de **`14,38%`** ao investidor-anjo e preservando **`85,62%`** do controle societário com a equipe fundadora.

### 6.2. Matriz de Sensibilidade do *Enterprise Value* ($r \times g$)

A tabela abaixo demonstra o comportamento do **$EV$** variando a taxa de desconto $r$ (de `55%` em risco máximo até `35%` após validação Seed) e o crescimento perpétuo $g$ (`2,0%` a `3,5%`):

| Taxa de Desconto ($r$) \ Crescimento Perpétuo ($g$) | $g = 2,0\%$ (Conservador) | $g = 2,5\%$ (Moderado) | **$g = 3,0\%$ (Cenário-Base)** | $g = 3,5\%$ (Teto Realista) |
| :--- | :---: | :---: | :---: | :---: |
| **$r = 35\%$ (Estágio Seed Validado)** | `R$ 1.873.338,92` | `R$ 1.895.516,07` | **`R$ 1.918.386,25`** | `R$ 1.941.982,47` |
| **$r = 40\%$ (Pré-Seed Avançado c/ MVP Pronto)** | `R$ 1.462.787,08` | `R$ 1.477.218,57` | **`R$ 1.492.040,10`** | `R$ 1.507.267,69` |
| **$r = 45\%$ (Cenário-Base Adotado)** | `R$ 1.168.077,90` | `R$ 1.177.857,22` | **`R$ 1.187.869,38`** | `R$ 1.198.122,80` |
| **$r = 50\%$ (Risco Inicial Elevado)** | `R$ 949.863,26` | `R$ 956.707,70` | **`R$ 963.697,77`** | `R$ 970.838,17` |
| **$r = 55\%$ (Estresse Macroeconômico)** | `R$ 784.215,87` | `R$ 789.134,86` | **`R$ 794.148,45`** | `R$ 799.259,39` |

---

## 7. Resolução Comentada dos 3 Desafios Teóricos de Valuation

### 7.1. Desafio de Sensibilidade — *Se a inflação dispara e os juros sobem, o que acontece com $r$ e com o valuation da startup?*
Quando a inflação sobe e o Banco Central eleva a taxa básica de juros (Selic), os títulos públicos livres de risco passam a pagar muito mais ao investidor. Para compensar o risco de investir em uma startup ilíquida em vez de deixar o dinheiro rendendo juros altos sem risco, os fundos **aumentam a taxa de desconto exigida ($r$)**. Como $(1 + r)^t$ está no **denominador** da equação do FCD e $(r - g)$ está no denominador do *Terminal Value*, o aumento de $r$ comprime fortemente o valor presente dos fluxos futuros (principalmente os mais distantes, dos Anos 4, 5 e perpetuidade), reduzindo o *Valuation* atual da startup — como visto na matriz acima ao passar de $r = 45\%$ (`R$ 1,19 Mi`) para $r = 55\%$ (`R$ 794 mil`).

### 7.2. Anomalia do Gordon Model — *Por que a equação do Terminal Value quebra ou fica negativa se $g \ge r$?*
Na fórmula $TV = \frac{FCF_n \times (1 + g)}{r - g}$, o denominador é a diferença $(r - g)$:
- **Matematicamente:** A fórmula de Gordon é o limite da soma de uma progressão geométrica infinita de razão $\frac{1+g}{1+r}$. Essa série infinita só converge para um número finito quando $\frac{1+g}{1+r} < 1$, isto é, quando **$g < r$**. Se $g = r$, ocorre divisão por zero (valor infinito); se $g > r$, a série diverge para o infinito, mas a fórmula simplificada produz um número **negativo sem sentido econômico**.
- **Economicamente:** Supor $g > r$ para sempre significaria que a empresa cresceria eternamente mais rápido do que seu próprio custo de risco e muito acima do PIB mundial, absorvendo toda a riqueza do planeta.

### 7.3. Mesa de Negociação (*Pre-Money*) — *Por que captar via Mútuo Conversível (SAFE) pode distorcer temporariamente a ponte do Equity Value?*
No Brasil e no ecossistema global de Venture Capital, rodadas iniciais costumam usar **Mútuo Conversível** ou **SAFE** para adiar a alteração imediata do contrato social e evitar risco trabalhista/societário ao investidor. Contabilmente, porém, enquanto não ocorre o evento de conversão em quotas (*evento de liquidez ou rodada qualificada*), o valor captado fica registrado no balanço no **Passivo como "Dívida"**, ao mesmo tempo em que o dinheiro ainda não gasto aumenta o **Caixa**:
- Conforme a startup vai gastando o caixa captado para crescer (contratar e fazer marketing), o **Caixa cai**, mas a rubrica contábil de **Dívida do Mútuo permanece inteira no passivo** até a conversão.
- Se um analista desavisado aplicar mecanicamente $\text{Equity Value} = EV + \text{Caixa} - \text{Dívida}$ sem tratar o mútuo conversível conforme sua natureza econômica de *quasi-equity* (capital próprio em conversão), o *Equity Value* parecerá artificialmente menor — distorção que desaparece assim que o mútuo é convertido em participação societária no *Cap Table*.

---

## 8. Auditoria de Valuation Real Hoje (`v2.42.0`) e Ponte Matemática até `R$ 50 Milhões`

Com a evolução de engenharia da versão **`v2.42.0`** — que adicionou ao produto os motores nativos de **SaaS B2B Recorrente ABNT NBR 5674** (Condomínios, Imobiliárias e Seguradoras), **Verificador Criptográfico SHA-256 Zero-PII**, **Antecipação Fiduciária PIX `D+0` (`2,20%`)**, **Rebate B2B sobre NF-e de 44 dígitos (`0%` cobrado do trabalhador)** e o **Motor de Auditoria de Valuation Autêntico** no `Desperrengue CEO` — consolidamos a distinção rigorosa entre o valor real hoje (pré-receita) e o valuation comercial de Série A:

1. **Valuation Econômico-Financeiro Conservador do Plano-Base B2C (FCD a $r = 45\%$, $g = 3,0\%$):** **`R$ 1.190.369,38`** (`~R$ 1,19 milhão` *Pre-Money Equity Value*).
2. **Valuation Real Hoje pelo Piso Auditado de Reposição Tecnológica / IP (`v2.42.0` em `SANDBOX_PRE_CNPJ`):** **`R$ 1.850.000,00`** (`R$ 1,85 milhão` — custo auditado de engenharia sênior para reconstruir as `46` migrações PostgreSQL 17, `15` Edge Functions Deno, microsserviço Python Argon + Carbon e aplicativos Flutter/CEO, sem inflar `R$ 0,01` de receita fictícia enquanto a SLU não estiver ativa em produção). Na mesa de negociação Anjo/Pre-Seed via método *Scorecard Venture*, o ativo pronto posiciona-se na faixa de **`R$ 2,80 milhões` a `R$ 4,20 milhões`**.
3. **Ponte Auditada até `R$ 50.306.500,00` (`R$ 50+ milhões` em `PRODUCTION_SLU`):** Conforme demonstrado em [Plano Estratégico Rumo a 50 Milhões.md](./Plano%20Estrat%C3%A9gico%20Rumo%20a%2050%20Milh%C3%B5es.md), a combinação de **`R$ 4,86 Mi/ano` de ARR SaaS B2B (`× 6,8`)** + **`R$ 3,855 Mi/ano` de Receita Líquida B2C (`× 3,2`)** + **`R$ 895 mil/ano` de Fintech `D+0` e Rebate NF-e (`× 5,5`)** totaliza **`R$ 50,31 milhões`** por Soma das Partes e **`R$ 53,63 milhões`** na prova cruzada por FCD de 5 anos ($r = 25\%$, $g = 3,5\%$).
