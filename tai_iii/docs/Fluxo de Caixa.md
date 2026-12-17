# Planilha e Engenharia de Fluxo de Caixa — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Etapa 3 — Item 6 (Planilha Mensal de Fluxo de Caixa — 12 Meses: Entradas, Saídas, Balanço e Saldo Acumulado + Dinâmica da Custódia *Smart Escrow*)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Plano de Negócios](./Plano%20de%20Neg%C3%B3cios.md) · [Custos e Despesas](./Custos%20e%20Despesas.md) · [Valuation](./Valuation.md)

---

## 1. Como Ler o Fluxo de Caixa do Desperrengue

Em um marketplace com custódia financeira (*Smart Escrow*), é fundamental separar **o dinheiro movimentado de terceiros (GMV)** do **caixa operacional próprio da empresa**:
- Quando um morador paga um serviço via PIX, a parcela pertencente ao profissional e o reembolso de peças ficam segregados em conta de custódia transitória e **não inflam artificialmente as entradas próprias da empresa** ([Tributos e Enquadramento Tributário.md](./Tributos%20e%20Enquadramento%20Tribut%C3%A1rio.md)).
- As **Entradas Próprias** da plataforma correspondem exclusivamente às taxas de intermediação e serviços de proteção efetivamente auferidos nos chamados concluídos.
- As **Saídas** reúnem todos os tributos (DAS Simples Nacional `6%`), despesas financeiras de liquidação/gateway, custos de nuvem (Supabase/Domínio), publicação nas lojas, marketing hiperlocal, contabilidade e suporte operacional.

---

## 2. Planilha Consolidada de Fluxo de Caixa Mensal (Jan a Dez — Entradas, Saídas, Balanço e Saldo)

Seguindo o padrão executivo de controle mensal de caixa (**Mês $\rightarrow$ Entradas $\rightarrow$ Saídas $\rightarrow$ Balanço do Mês $\rightarrow$ Saldo Acumulado em Caixa**), a tabela abaixo apresenta o desempenho completo do **Ano 1 (Cenário Lean Validado)** a partir do aporte inicial de **`R$ 2.500,00`**:

| Mês de Referência | Serviços Concluídos | GMV Movimentado (`R$`) | **ENTRADAS Próprias (`R$`)** | **SAÍDAS Totais (`R$`)** | **BALANÇO Mensal (`Entradas - Saídas`)** | **SALDO ATUAL / Acumulado (`R$`)** | Marco Operacional |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Mês 0 (Aporte Seed)** | `0` | `0,00` | `2.500,00` | `0,00` | `+2.500,00` | **`2.500,00`** | Capital inicial dos fundadores |
| **Janeiro (Mês 1)** | `15` | `2.700,00` | `324,00` | `1.349,94` | `-1.025,94` | **`1.474,06`** | Inclui taxa única Lojas (`R$ 690,00`) |
| **Fevereiro (Mês 2)** | `25` | `4.500,00` | `540,00` | `699,90` | `-159,90` | **`1.314,16`** | Quase empate operacional |
| **Março (Mês 3)** | `40` | `7.200,00` | `864,00` | `759,84` | **`+104,16`** | **`1.418,32`** | **Break-Even atingido (`40` OS)** |
| **Abril (Mês 4)** | `55` | `9.900,00` | `1.188,00` | `1.019,78` | `+168,22` | **`1.586,54`** | Reforço de marketing local |
| **Maio (Mês 5)** | `75` | `13.500,00` | `1.620,00` | `1.099,70` | `+520,30` | **`2.106,84`** | Aceleração em condomínios |
| **Junho (Mês 6)** | `95` | `17.100,00` | `2.052,00` | `1.179,62` | **`+872,38`** | **`2.979,22`** | **Payback integral (> `R$ 2.500`)** |
| **Julho (Mês 7)** | `120` | `21.600,00` | `3.024,00` | `3.655,44` | `-631,44` | **`2.347,78`** | Reinvestimento: equipe + suporte |
| **Agosto (Mês 8)** | `150` | `27.000,00` | `3.780,00` | `3.781,80` | `-1,80` | **`2.345,98`** | Absorção do novo patamar fixo |
| **Setembro (Mês 9)** | `180` | `32.400,00` | `4.536,00` | `4.208,16` | `+327,84` | **`2.673,82`** | Novo ciclo superavitário |
| **Outubro (Mês 10)** | `210` | `37.800,00` | `5.292,00` | `4.534,52` | `+757,48` | **`3.431,30`** | Ganho de alavancagem operacional |
| **Novembro (Mês 11)** | `230` | `41.400,00` | `5.796,00` | `4.918,76` | `+877,24` | **`4.308,54`** | Alta recorrência de clientes |
| **Dezembro (Mês 12)** | `250` | `45.000,00` | `6.300,00` | `5.003,00` | **`+1.297,00`** | **`5.605,54`** | **Margem líquida de caixa `20,6%`** |
| **TOTAL OPERACIONAL ANO 1** | **`1.445`** | **`260.100,00`** | **`35.316,00`** *(+`2.500` Seed)* | **`32.210,46`** | **`+3.105,54`** *(operacional)* | **`5.605,54`** | **`ROI = +124,2%` no 1º Ano** |

> **Destaque de solvência:** O saldo de caixa acumulado **jamais fica negativo em nenhum mês do ano** (o ponto mínimo de caixa ocorre em Fevereiro com confortáveis `R$ 1.314,16` disponíveis), provando que o aporte inicial de `R$ 2.500,00` dimensiona a operação com ampla margem de segurança.

---

## 3. Planilha Analítica Detalhada por Rubrica (Meses 1 a 12 + Total Anual)

### 3.1. 1º Semestre (Mês 0 ao Mês 6 — Validação, *Break-Even* e *Payback*)

| Rubrica Contábil / Operacional | Mês 0 | Jan (M1) | Fev (M2) | Mar (M3) | Abr (M4) | Mai (M5) | Jun (M6) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Nº de Serviços Concluídos** | `0` | `15` | `25` | `40` | `55` | `75` | `95` |
| **GMV Total Movimentado (`R$ 180` médio)** | `0,00` | `2.700,00` | `4.500,00` | `7.200,00` | `9.900,00` | `13.500,00` | `17.100,00` |
| `(-)` Custódia Repassada aos Técnicos | `0,00` | `-2.376,00` | `-3.960,00` | `-6.336,00` | `-8.712,00` | `-11.880,00` | `-15.048,00` |
| **1. ENTRADAS OPERACIONAIS DA PLATAFORMA** | **`0,00`** | **`324,00`** | **`540,00`** | **`864,00`** | **`1.188,00`** | **`1.620,00`** | **`2.052,00`** |
| `(+) Take Rate` de Intermediação | `0,00` | `324,00` | `540,00` | `864,00` | `1.188,00` | `1.620,00` | `2.052,00` |
| `(+) Serviços Extras / Proteção Estendida` | `0,00` | `0,00` | `0,00` | `0,00` | `0,00` | `0,00` | `0,00` |
| **2. SAÍDAS VARIÁVEIS (Tributos e Gateway)** | **`0,00`** | **`-59,94`** | **`-99,90`** | **`-159,84`** | **`-219,78`** | **`-299,70`** | **`-379,62`** |
| `(-)` Simples Nacional DAS (`6%` s/ Receita) | `0,00` | `-19,44` | `-32,40` | `-51,84` | `-71,28` | `-97,20` | `-123,12` |
| `(-)` Taxas de Gateway e Liquidação PIX (`1,5%`) | `0,00` | `-40,50` | `-67,50` | `-108,00` | `-148,50` | `-202,50` | `-256,50` |
| **3. MARGEM DE CONTRIBUIÇÃO (`1 - 2`)** | **`0,00`** | **`264,06`** | **`440,10`** | **`704,16`** | **`968,22`** | **`1.320,30`** | **`1.672,38`** |
| **4. SAÍDAS FIXAS OPERACIONAIS** | **`0,00`** | **`-1.290,00`** | **`-600,00`** | **`-600,00`** | **`-800,00`** | **`-800,00`** | **`-800,00`** |
| `(-)` Cloud Supabase Pro + Domínio/SMTP | `0,00` | `-140,00` | `-140,00` | `-140,00` | `-140,00` | `-140,00` | `-140,00` |
| `(-)` Publicação Google Play + Apple Dev | `0,00` | `-690,00` | `0,00` | `0,00` | `0,00` | `0,00` | `0,00` |
| `(-)` Marketing Hiperlocal (Ads / Condomínios) | `0,00` | `-300,00` | `-300,00` | `-300,00` | `-500,00` | `-500,00` | `-500,00` |
| `(-)` Contabilidade Digital e Taxas G&A | `0,00` | `-160,00` | `-160,00` | `-160,00` | `-160,00` | `-160,00` | `-160,00` |
| `(-)` Ferramentas de Suporte / Validação | `0,00` | `0,00` | `0,00` | `0,00` | `0,00` | `0,00` | `0,00` |
| `(-)` Ajuda de Custo Operacional / Atendimento | `0,00` | `0,00` | `0,00` | `0,00` | `0,00` | `0,00` | `0,00` |
| **5. BALANÇO LÍQUIDO DO MÊS (`R$`)** | **`+2.500,00`** | **`-1.025,94`** | **`-159,90`** | **`+104,16`** | **`+168,22`** | **`+520,30`** | **`+872,38`** |
| **6. SALDO ACUMULADO EM CAIXA (`R$`)** | **`2.500,00`** | **`1.474,06`** | **`1.314,16`** | **`1.418,32`** | **`1.586,54`** | **`2.106,84`** | **`2.979,22`** |

### 3.2. 2º Semestre (Mês 7 ao Mês 12 + Consolidado Anual — Reinvestimento e Escala Local)

| Rubrica Contábil / Operacional | Jul (M7) | Ago (M8) | Set (M9) | Out (M10) | Nov (M11) | Dez (M12) | **TOTAL ANO 1** |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Nº de Serviços Concluídos** | `120` | `150` | `180` | `210` | `230` | `250` | **`1.445`** |
| **GMV Total Movimentado (`R$`)** | `21.600,00` | `27.000,00` | `32.400,00` | `37.800,00` | `41.400,00` | `45.000,00` | **`260.100,00`** |
| `(-)` Custódia Repassada aos Técnicos | `-19.008,00` | `-23.760,00` | `-28.512,00` | `-33.264,00` | `-36.432,00` | `-39.600,00` | **`-228.888,00`** |
| **1. ENTRADAS OPERACIONAIS DA PLATAFORMA** | **`3.024,00`** | **`3.780,00`** | **`4.536,00`** | **`5.292,00`** | **`5.796,00`** | **`6.300,00`** | **`35.316,00`** |
| `(+) Take Rate` de Intermediação | `2.592,00` | `3.240,00` | `3.888,00` | `4.536,00` | `4.968,00` | `5.400,00` | **`31.212,00`** |
| `(+) Serviços Extras / Proteção Estendida` | `432,00` | `540,00` | `648,00` | `756,00` | `828,00` | `900,00` | **`4.104,00`** |
| **2. SAÍDAS VARIÁVEIS (Tributos e Gateway)** | **`-505,44`** | **`-631,80`** | **`-758,16`** | **`-884,52`** | **`-968,76`** | **`-1.053,00`** | **`-6.020,46`** |
| `(-)` Simples Nacional DAS (`6%` s/ Receita) | `-181,44` | `-226,80` | `-272,16` | `-317,52` | `-347,76` | `-378,00` | **`-2.118,96`** |
| `(-)` Taxas de Gateway e Liquidação PIX (`1,5%`) | `-324,00` | `-405,00` | `-486,00` | `-567,00` | `-621,00` | `-675,00` | **`-3.901,50`** |
| **3. MARGEM DE CONTRIBUIÇÃO (`1 - 2`)** | **`2.518,56`** | **`3.148,20`** | **`3.777,84`** | **`4.407,48`** | **`4.827,24`** | **`5.247,00`** | **`29.295,54`** |
| **4. SAÍDAS FIXAS OPERACIONAIS** | **`-3.150,00`** | **`-3.150,00`** | **`-3.450,00`** | **`-3.650,00`** | **`-3.950,00`** | **`-3.950,00`** | **`-26.190,00`** |
| `(-)` Cloud Supabase Pro + Domínio/SMTP | `-140,00` | `-140,00` | `-140,00` | `-140,00` | `-140,00` | `-140,00` | **`-1.680,00`** |
| `(-)` Publicação Google Play + Apple Dev | `0,00` | `0,00` | `0,00` | `0,00` | `0,00` | `0,00` | **`-690,00`** |
| `(-)` Marketing Hiperlocal (Ads / Condomínios) | `-1.000,00` | `-1.000,00` | `-1.300,00` | `-1.500,00` | `-1.800,00` | `-1.800,00` | **`-10.800,00`** |
| `(-)` Contabilidade Digital e Taxas G&A | `-160,00` | `-160,00` | `-160,00` | `-160,00` | `-160,00` | `-160,00` | **`-1.920,00`** |
| `(-)` Ferramentas de Suporte / Validação | `-350,00` | `-350,00` | `-350,00` | `-350,00` | `-350,00` | `-350,00` | **`-2.100,00`** |
| `(-)` Ajuda de Custo Operacional / Atendimento | `-1.500,00` | `-1.500,00` | `-1.500,00` | `-1.500,00` | `-1.500,00` | `-1.500,00` | **`-9.000,00`** |
| **5. BALANÇO LÍQUIDO DO MÊS (`R$`)** | **`-631,44`** | **`-1,80`** | **`+327,84`** | **`+757,48`** | **`+877,24`** | **`+1.297,00`** | **`+3.105,54`** *(op.)* |
| **6. SALDO ACUMULADO EM CAIXA (`R$`)** | **`2.347,78`** | **`2.345,98`** | **`2.673,82`** | **`3.431,30`** | **`4.308,54`** | **`5.605,54`** | **`5.605,54`** |

---

## 4. Gráfico da Evolução de Entradas Operacionais vs. Saldo de Caixa Acumulado

```mermaid
xychart-beta
    title "Entradas Mensais da Plataforma vs. Saldo de Caixa Acumulado no Ano 1 (R$)"
    x-axis "Meses do Ano 1" ["Jan", "Fev", "Mar", "Abr", "Mai", "Jun", "Jul", "Ago", "Set", "Out", "Nov", "Dez"]
    y-axis "Valor em Reais (R$)" 0 --> 6500
    bar "Entradas Mensais da Plataforma (R$)" [324, 540, 864, 1188, 1620, 2052, 3024, 3780, 4536, 5292, 5796, 6300]
    line "Saldo de Caixa Acumulado (R$)" [1474, 1314, 1418, 1587, 2107, 2979, 2348, 2346, 2674, 3431, 4309, 5606]
```

---

## 5. Dinâmica do Fluxo de Custódia (*Smart Escrow*) e Autossuficiência do Fundo Garantidor (`1,5%`)

Além do fluxo operacional da empresa, o motor contábil em PostgreSQL 17 (`BIGINT` centavos) protege cada ordem individualmente com **conservação exata ao centavo**:

$$\text{GMV}_{\text{Total}} = \text{Repasse}_{\text{Prestador}} + \text{Receita}_{\text{LíquidaApp}} + \text{Reserva}_{\text{Garantia 1,5\%}}$$

- **Ponto de Equilíbrio do Fundo Garantidor ($N_{\text{equilíbrio}}$):** Como `1,5%` da mão de obra de cada serviço liquidado alimenta o livro-razão `public.warranty_pool_ledger`, o número de serviços necessários para acumular `100%` do valor de um novo serviço completo de retrabalho é:

$$N_{\text{equilíbrio}} = \frac{100\%}{1,5\%} = \frac{1}{0,015} = 66,67 \approx 67 \text{ serviços concluídos}$$

- Como a imensa maioria das garantias já é resolvida amigavelmente pelo técnico original na Camada 2 (custo `R$ 0,00` ao fundo) ou coberta pela retenção em maturação / *Clawback* do infrator, o Fundo Garantidor mantém superávit permanente sem drenar o caixa operacional da startup.
