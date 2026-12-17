# Plano Estratégico e Engenharia de Valor: Do Piso Pré-Receita aos `R$ 50 Milhões` — Desperrengue (`v2.42.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável Especial:** Arquitetura de Destravamento de Valor, Motores SaaS B2B + Embedded Fintech e Auditoria de Valuation com Autenticidade Verdadeira (`Zero Autoengano`)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Valuation da Startup](./Valuation.md) · [Plano de Negócios](./Plano%20de%20Neg%C3%B3cios.md) · [Segurança Cibernética no Produto](./Seguran%C3%A7a%20Cibern%C3%A9tica%20no%20Produto.md)

---

## 1. Princípio Inegociável: Autenticidade Verdadeira (`Zero Autoengano`)

Em avaliação de empresas de tecnologia (*Valuation*), existe uma fronteira intransponível entre **capacidade tecnológica construída** e **faturamento comercial recorrente auditado**:

1. **O que o código sozinho faz imediatamente:** Elimina o risco técnico de execução (*Tech Risk*), eleva o **Piso Auditado de Reposição de Propriedade Intelectual (IP)** e constrói dentro do produto os motores de receita recorrente (**SaaS B2B**) e financeira (**Embedded Fintech**) capazes de capturar múltiplos superiores de mercado.
2. **O que nenhum código honesto pode falsificar:** Uma empresa em modo `SANDBOX_PRE_CNPJ` (sem CNPJ SLU ativo em produção e sem notas fiscais / boletos pagos por clientes reais) possui **Receita Comercial Auditada igual a `R$ 0,00`**. Portanto, **o Desperrengue não vale `R$ 50 milhões` hoje** — ele passa a ter **100% dos trilhos tecnológicos prontos** na `v2.42.0` para conquistar esse valor no mercado real assim que executar a tração comercial descrita neste plano.

---

## 2. Quanto o Desperrengue Vale Hoje com Autenticidade Verdadeira (`v2.42.0`)?

Com a entrega da versão **`v2.42.0`** (`46` migrações PostgreSQL 17, `15` Edge Functions Deno, microsserviço Python de KYC Zero-Trust Argon + Carbon, aplicativo multiplataforma Flutter + binário executivo isolado `Desperrengue CEO`), a avaliação real auditável hoje divide-se em três lentes complementares e transparentes:

| Metodologia de Avaliação Hoje (`SANDBOX_PRE_CNPJ`) | Valor Real Auditado (`R$`) | Fundamento Técnico e Financeiro Verificável |
| :--- | :---: | :--- |
| **1. FCD Conservador do Cenário Lean (Baseline TAI III)** | **`R$ 1.190.369,38`** (`~R$ 1,19 Mi`) | Valor Presente dos 5 anos do plano-base B2C local descontado a $r = 45\%\text{ a.a.}$ e perpetuidade $g = 3,0\%$ + caixa inicial de `R$ 2.500,00` ([Valuation.md](./Valuation.md)). |
| **2. Piso Auditado de Reposição Tecnológica / IP (`v2.42.0`)** | **`R$ 1.850.000,00`** (`R$ 1,85 Mi`) | Custo real de mercado no Brasil (`18`–`24` meses de esquadrão sênior: Mobile Flutter, Engenheiro PostgreSQL/Fintech, Especialista Visão Computacional/KYC e AppSec) para reconstruir do zero todo o ativo auditado na `v2.42.0`. **Este é o valor exibido sem inflação no motor `AuthenticValuationAndB2bService` enquanto `operating_mode != 'PRODUCTION_SLU'`.** |
| **3. Faixa Pre-Seed Scorecard Venture (Mesa de Captação Anjo/VC)** | **`R$ 2.800.000,00` a `R$ 4.200.000,00`** | Faixa praticada por fundos Pre-Seed brasileiros (*Scorecard / Berkus*) para startups com produto Deep-Tech 100% funcional em produção técnica, endereçando TAM nacional bilionário com arquitetura tributária CPC 47 (`6%` sobre a comissão). |

---

## 3. Por que o Modelo Puro B2C Valia `R$ 1,19 Mi` e Como a Engenharia `v2.42.0` Destrava a Rota até `R$ 50 Mi`

No mercado brasileiro de Venture Capital e M&A, marketplaces puramente transacionais B2C sofrem compressão de múltiplo (`2,5x` a `3,5x` Receita Líquida) porque dependem de novos chamados esporádicos. Já plataformas que combinam **SaaS B2B com retenção normativa (`6,0x` a `8,0x` ARR)** e **Embedded Fintech de risco controlado (`5,0x` a `6,0x` Receita Líquida)** comandam múltiplos mais que o dobro superiores.

Na versão **`v2.42.0`**, implementamos diretamente no código-fonte os **4 Motores de Expansão de Múltiplo**:

### 3.1. Motor 1 — SaaS B2B Recorrente ABNT NBR 5674 (Condomínios, Imobiliárias e Seguradoras)
- **Implementação real:** Migração [`20261217100000_b2b_saas_fintech_advance_rebate_and_valuation_engine.sql`](../../supabase/migrations/20261217100000_b2b_saas_fintech_advance_rebate_and_valuation_engine.sql), Edge Function [`b2b-passport-verifier/index.ts`](../../supabase/functions/b2b-passport-verifier/index.ts) e interface [`b2b_abnt_portal_sheets.dart`](../../app/lib/features/shared/presentation/b2b_abnt_portal_sheets.dart).
- **Como funciona:** Condomínios (síndicos respondem civilmente pela norma **ABNT NBR 5674**), imobiliárias (**Lei do Inquilinato nº 8.245/1991**) e seguradoras contratam assinaturas recorrentes (`R$ 490/mês` a `R$ 14.900/mês`, com descontos exatos em centavos de `-8%` no ciclo trimestral e `-18%` no anual) para gerenciar o **Cronograma Preventivo Predial** e auditar laudos via **Verificador Criptográfico SHA-256 Zero-PII** (100% aderente à LGPD).

### 3.2. Motor 2 — Antecipação Fiduciária `D+N -> D+0` (`2,20%` Spread Limpo)
- **Implementação real:** Tabela WORM `public.escrow_instant_advances`, RPC `public.request_escrow_instant_advance` e integração nativa em [`wallet_tab.dart`](../../app/lib/features/provider/presentation/wallet_tab.dart).
- **Como funciona:** Quando o cliente aprova o serviço presencialmente com o **PIN de 4 dígitos**, o risco de chargeback comercial já foi superado, restando apenas a janela de maturação (`D+5` padrão / `D+2` âncora). Profissionais com `RTS >= 70`, zero disputas abertas e zero dívida de Clawback podem antecipar o recebível para **PIX imediato (`D+0`)** pagando `2,20%` (`220 bps`), gerando receita financeira de margem quase pura com conservação exata de centavos no livro-razão.

### 3.3. Motor 3 — Rebate B2B de Materiais via NF-e 44 Dígitos (`0%` Cobrado do Trabalhador)
- **Implementação real:** Tabelas `public.b2b_homologated_suppliers` e `public.b2b_supplier_rebate_ledger` (WORM) + RPC `public.settle_b2b_supplier_rebate_for_fiscal_doc`.
- **Como funciona:** Mantém intacta a promessa sagrada do *Smart Split* (**`0,0%` de taxa cobrada do prestador sobre peças e materiais**), mas monetiza o volume da Carteira B no lado B2B: distribuidores e *Home Centers* homologados pagam um *rebate* comercial (`3%` a `5%`) sobre compras comprovadas por **NF-e/NFC-e de 44 dígitos** originadas nos chamados do app.

### 3.4. Motor 4 — Auditoria Executiva Ao Vivo no `Desperrengue CEO` + Portal Jurídico das Lojas
- **Implementação real:** [`founder_authentic_valuation_card.dart`](../../app/lib/features/founder/presentation/founder_authentic_valuation_card.dart), [`authentic_valuation_and_b2b_service.dart`](../../app/lib/core/services/authentic_valuation_and_b2b_service.dart), [`privacidade.html`](../../app/web/privacidade.html) e [`termos.html`](../../app/web/termos.html).
- **Como funciona:** O painel `Financeiro` do CEO monitora em tempo real os 3 motores de receita e bloqueia matematicamente qualquer autoengano em `SANDBOX_PRE_CNPJ`, enquanto as páginas estáticas públicas atendem às exigências de publicação da Google Play Store e Apple App Store.

---

## 4. A Equação Auditada dos `R$ 50.000.000,00` (Soma das Partes + Prova Cruzada FCD)

Para que uma auditoria independente (*Big Four* ou fundo institucional de Série A) ateste um *Valuation* de **`R$ 50 milhões`** no Brasil sem qualquer exagero, a empresa precisa atingir em modo **`PRODUCTION_SLU`** a seguinte combinação verificável de receitas líquidas anualizadas:

| Unidade de Receita Auditada (`PRODUCTION_SLU`) | Meta Operacional Concreta no Mercado | Receita Líquida Anualizada (`R$`) | Múltiplo Conservador Brasil | **Valor Auditado da Unidade (`R$`)** |
| :--- | :--- | :---: | :---: | :---: |
| **1. SaaS B2B ABNT NBR 5674** | `~300` Condomínios + `45` Imobiliárias + `3` Seguradoras pagantes (`is_paid_verified = true`) | `R$ 4.860.000,00` *(ARR)* | `6,8x` ARR | **`R$ 33.048.000,00`** |
| **2. Marketplace B2C Multi-Polos** | `~10.575` chamados concluídos/mês em `8` a `12` cidades médias (`13,5%` líq. s/ mão de obra média `R$ 225`) | `R$ 3.855.000,00` | `3,2x` Rec. Líq. | **`R$ 12.336.000,00`** |
| **3. Embedded Fintech (`D+0` + Rebate NF-e)** | `35%` de adesão à antecipação `D+0` (`2,2%`) + `R$ 10 Mi/ano` de peças em lojistas parceiros (`4%` rebate) | `R$ 895.000,00` | `5,5x` Rec. Líq. | **`R$ 4.922.500,00`** |
| **CONSOLIDADO SÉRIE A** | **Receita Líquida Total Auditada = `R$ 9,61 milhões/ano`** | **`R$ 9.610.000,00`** | `5,23x` Blended | **`R$ 50.306.500,00`** |

- **Prova Cruzada pelo Fluxo de Caixa Descontado (FCD 5 Anos):** No estágio de Série A validada ($r = 25,0\%\text{ a.a.}$ e perpetuidade $g = 3,5\%\text{ a.a.}$), partindo da receita líquida anualizada de `R$ 9,61 milhões` com crescimento orgânico decrescente (`42% -> 34% -> 26% -> 18% -> 12%`) e margem de caixa livre convergindo de `36%` para `56%`, o motor determinístico `_compute5YearDcfPresentValueCents` apura um *Enterprise Value* de **`R$ 53,63 milhões`**, confirmando matematicamente o patamar de **`R$ 50+ milhões`**.

---

## 5. Cronograma de Execução no Mercado Real (4 Fases Auditáveis)

| Fase | Janela | Meta de Mercado Fora do Código | Patamar de Valuation Destravado |
| :--- | :---: | :--- | :---: |
| **Fase 0 — Engenharia Pronta (`v2.42.0`)** | **Concluída Hoje** | Produto completo + motores SaaS B2B, Fintech `D+0`, Rebate NF-e, Portal Legal e Auditoria CEO implementados e testados. | **`R$ 1,85 Mi`** *(Piso IP)* / **`R$ 2,8–4,2 Mi`** *(Pre-Seed)* |
| **Fase 1 — Virada Jurídica SLU & Polo 1** | Meses `1` a `4` | Constituir CNPJ SLU em Poços de Caldas/MG, ativar `PRODUCTION_SLU` no Asaas/Inter, homologar `15` condomínios/imobiliárias e `400` ordens B2C/mês. | **`R$ 5,5 Mi` a `R$ 8,0 Mi`** *(Seed Inicial)* |
| **Fase 2 — Cinturão Sul de Minas & Interior SP** | Meses `5` a `14` | Expandir para Pouso Alegre, Varginha, Passos, São João da Boa Vista e Mogi Guaçu (`110` contratos B2B + `3.200` ordens B2C/mês + `12` Home Centers com Rebate NF-e). | **`R$ 16,0 Mi` a `R$ 22,0 Mi`** *(Seed Plus)* |
| **Fase 3 — Escala Série A (`8–12` Polos + Seguradoras)** | Meses `15` a `30` | Atingir `348` contratos B2B ativos (`R$ 4,86 Mi` ARR), `10.575` ordens B2C/mês (`R$ 3,86 Mi` líq.) e `R$ 895 mil/ano` em Fintech `D+0` + Rebate NF-e. | **`R$ 50,31 Milhões`** *(Auditável Big Four / VC)* |
