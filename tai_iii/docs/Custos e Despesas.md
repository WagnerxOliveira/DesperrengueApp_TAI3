# Custos e Despesas — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Fundamentação e Classificação Contábil-Gerencial de Custos e Despesas (Etapa 2)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Plano de Negócios](./Plano%20de%20Neg%C3%B3cios.md) · [Fluxo de Caixa](./Fluxo%20de%20Caixa.md)

---

## 1. Diferença Fundamental entre Custos e Despesas em uma Empresa de Software

Para estruturar corretamente o Demonstrativo de Resultados (DRE) e avaliar a saúde operacional do **Desperrengue**, aplica-se a pergunta-chave da contabilidade de empresas de tecnologia:

> **"Sem este gasto, existe aplicativo funcionando e pronto para prestar o serviço de intermediação ao usuário?"**
> - Se a resposta é **NÃO** (o gasto é essencial para manter o software no ar, processar dados e entregar o serviço técnico da plataforma), trata-se de **CUSTO — Custo do Serviço Prestado (CSP)** *(equivalente tecnológico ao CMV/CPV/COGS)*.
> - Se a resposta é **SIM** (o gasto serve para administrar a empresa, divulgar a marca, atrair clientes ou liquidar cobranças financeiras), trata-se de **DESPESA**.

Em startups de software como o **Desperrengue**, os custos unitários de entrega digital são enxutos (graças à arquitetura em nuvem e à visão computacional executada no próprio celular do usuário), enquanto as despesas comerciais e administrativas concentram o esforço de crescimento.

```mermaid
flowchart TD
    G["Gastos Totais da Operação Desperrengue"] --> C["1. CUSTOS — Custo do Serviço Prestado (CSP / COGS)\nEssenciais para o software existir e operar"]
    G --> D["2. DESPESAS OPERACIONAIS E FINANCEIRAS\nNecessárias para administrar, vender e cobrar"]

    C --> C1["Infraestrutura Cloud:\nServidores Supabase PostgreSQL 17,\nStorage privado, DNS e e-mail OTP (Resend)"]
    C --> C2["Serviços Técnicos Integrados:\nAPIs de validação documental/mapas\nnecessárias à entrega core"]
    C --> C3["Pessoas de Produto (Cenário Ideal):\nDesenvolvedores dedicados à manutenção\ne evolução direta do aplicativo"]

    D --> D1["Gerais e Administrativas (G&A):\nContabilidade SLU, jurídico, taxas,\nalvará, pró-labore adm e escritório"]
    D --> D2["Marketing e Vendas (Base do CAC):\nGoogle/Meta Ads por bairro,\nparcerias em condomínios e eventos"]
    D --> D3["Meios de Pagamento e Financeiras:\nManutenção de gateway (Adm) +\nTaxas por transação PIX/Cartão (Financeira)"]
    D --> D4["Opex Operacional:\nLicenças administrativas, materiais\ne manutenção de equipamentos"]
```

---

## 2. Classificação Completa dos Gastos do Desperrengue

Na gestão financeira da startup, cada gasto também é classificado sob dois eixos complementares:
1. **Comportamento frente ao volume de vendas:** **Fixos** (não mudam se houver 10 ou 200 pedidos no mês) vs. **Variáveis** (crescem proporcionalmente ao número de cadastros ou serviços fechados).
2. **Facilidade de atribuição ao serviço:** **Diretos** (atribuídos com *exclusividade* ou *precisão* exata à operação do aplicativo) vs. **Indiretos** (compartilhados entre áreas, exigindo *critério de rateio* gerencial).

| Item de Gasto no Desperrengue | Custo (CSP) ou Despesa? | Subgrupo no DRE | Fixo ou Variável? | Direto ou Indireto? | Observação Prática no Produto (`v2.41.0`) |
| :--- | :---: | :--- | :---: | :---: | :--- |
| **Cluster Supabase PostgreSQL 17 + Storage** | **Custo (CSP)** | Cloud Infrastructure | Fixo por faixa (Semivariável) | Direto (Exclusividade) | Hospeda banco transacional, Auth, Edge Functions e fotos de evidência. |
| **Domínio `.tech`, DNS e Resend SMTP (OTP)** | **Custo (CSP)** | Manutenção Cloud de Terceiros | Fixo (c/ franquia mensal) | Direto (Exclusividade) | Disparo autenticado (`DKIM/SPF/DMARC`) de códigos de acesso e alertas. |
| **Prova de Vida Facial 3D e OCR Local** | **Custo Zero (`R$ 0,00`)** | Processamento *On-Device* | — | Direto | Executado na CPU/NPU do celular via `Isolate.run`, economizando `R$ 2,50–6,80`/usuário. |
| **Consulta Governamental SERPRO Datavalid mTLS** | **Custo (CSP)** | Serviço Técnico de Terceiro | Variável por consulta | Direto (Precisão) | Ativado sob demanda/escala comercial no motor [`kyc_engine/`](../../kyc_engine/README.md). |
| **Devs de Manutenção e Evolução do App** | **Custo (CSP)** | Pessoas de Produto | Fixo | Direto (Exclusividade) | No *Cenário Lean* = *Sweat Equity* dos fundadores; no *Cenário Ideal* = folha técnica dedicada. |
| **Publicação Google Play e Apple Developer** | **Custo / Investimento** | Disponibilização nas Lojas | Fixo (único Play / anual Apple) | Direto (Exclusividade) | `R$ 690,00` orçados na largada para distribuição oficial Android e iOS. |
| **Contabilidade Digital SLU e Assessoria Jurídica** | **Despesa** | Gerais e Administrativas (G&A) | Fixo | Indireto | Escrituração Simples Nacional Anexo III / CPC 47 (`R$ 160/mês` no Lean). |
| **Anúncios Geolocalizados e Ações em Condomínios** | **Despesa** | Marketing e Vendas (**CAC**) | Variável / Programável | Indireto | Compõe diretamente o numerador do **Custo de Aquisição de Cliente (CAC)**. |
| **Mensalidade / Manutenção de Plataforma de Gateway** | **Despesa** | Despesa Administrativa | Fixo | Indireto | Custo fixo eventual de manutenção de conta/integração de pagamentos. |
| **Taxa por Transação PIX / Split e Tarifas Bancárias** | **Despesa** | **Despesa Financeira** | **Variável** (`~1,5%` GMV) | Direto por transação | Conforme boa prática contábil, taxas por boleto/cartão/PIX liquidado entram como Despesa Financeira. |
| **Licenças de Produtividade e Manutenção de Equipamentos** | **Despesa** | Opex Administrativo | Fixo | Indireto (Rateio) | Ferramentas internas de gestão, suporte e conservação de máquinas. |

> **Atenção contábil importante sobre meios de pagamento:** Embora pareçam custo à primeira vista, os gastos com gateways de pagamento classificam-se como **Despesas**: a mensalidade de manutenção da integração é **Despesa Administrativa**, enquanto a tarifa cobrada sobre cada transação PIX ou cartão compensado é **Despesa Financeira**.

---

## 3. Comparativo da Estrutura de DRE Gerencial: Cenário Lean vs. Cenário Ideal

A tabela abaixo resume como os blocos de **Custos (CSP)** e **Despesas** comportam-se mensalmente nos dois cenários planejados na Etapa 2:

| Bloco do DRE Gerencial | Cenário Lean — Mês 3 (*Break-Even*: 40 OS/mês) | Cenário Lean — Mês 12 (250 OS/mês) | Cenário Ideal — Escala Regional (3.500 OS/mês + SaaS B2B) |
| :--- | :---: | :---: | :---: |
| **Volume Movimentado (GMV — Terceiros + App)** | `R$ 7.200,00` | `R$ 45.000,00` | `R$ 1.330.000,00` |
| **1. Receita Bruta Própria da Plataforma** | **`R$ 864,00`** | **`R$ 6.300,00`** | **`R$ 148.500,00`** |
| `(-)` Tributos sobre Receita Própria (Simples Anexo III) | `-R$ 51,84` | `-R$ 378,00` | `-R$ 16.825,05` |
| **2. Receita Líquida Operacional** | **`R$ 812,16`** | **`R$ 5.922,00`** | **`R$ 131.674,95`** |
| `(-)` **Custos do Serviço Prestado (CSP — Cloud, APIs e Devs Produto)** | `-R$ 140,00` | `-R$ 490,00` | `-R$ 26.500,00` |
| **3. Lucro Bruto (Margem Bruta Tecnológica)** | **`R$ 672,16` (`82,8%`)** | **`R$ 5.432,00` (`91,7%`)** | **`R$ 105.174,95` (`79,9%`)** |
| `(-)` Despesas Gerais e Administrativas (G&A + Operação) | `-R$ 160,00` | `-R$ 1.660,00` | `-R$ 14.000,00` |
| `(-)` Despesas de Marketing e Vendas (Base do CAC) | `-R$ 300,00` | `-R$ 1.800,00` | `-R$ 28.000,00` |
| `(-)` Despesas Financeiras (Taxas Transacionais de Gateway/PIX) | `-R$ 108,00` | `-R$ 675,00` | `-R$ 13.300,00` |
| **4. Resultado Líquido Operacional do Mês** | **`+R$ 104,16` (Superávit)** | **`+R$ 1.297,00` (`20,6%`)** | **`+R$ 49.874,95` (`33,6%`)** |

---

## 4. Como essa Estrutura Protege o Indicador CAC

Ao isolar rigorosamente todas as verbas de atração, ativação e retenção no grupo **Despesas de Marketing e Vendas**, o Desperrengue calcula com exatidão o seu **CAC (Custo de Aquisição por Cliente)**:

$$\text{CAC} = \frac{\text{Total de Despesas de Marketing e Vendas no Período}}{\text{Número de Novos Clientes Convertidos no Período}}$$

- No **Ano 1 Lean**, o investimento anual planejado de `R$ 10.800,00` em marketing hiperlocal para converter mais de `430` clientes recorrentes mantém o **CAC em faixa altamente eficiente (`~R$ 25,00`)**, subindo de forma controlada até `R$ 42,00` na expansão regional — valor recuperado em apenas **`1,2` pedidos** graças à margem elevada do software.
