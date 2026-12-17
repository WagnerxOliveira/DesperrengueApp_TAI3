# Modelo de Precificação, Recorrência e *Unit Economics* — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Estratégia de Precificação de Software/Plataforma, Periodicidade de Recorrência e Métricas CAC, ARPU e LTV (Etapa 2)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Plano de Negócios](./Plano%20de%20Neg%C3%B3cios.md) · [Custos e Despesas](./Custos%20e%20Despesas.md)

---

## 1. Princípio Estratégico: Precificação Orientada a Valor (e não a *Markup* Industrial)

Na indústria física tradicional, o preço é definido somando o custo da matéria-prima a uma margem fixa (*markup*). Em plataformas digitais e empresas de *Software as a Service* (**SaaS**), o software exige alto investimento intelectual inicial de engenharia e design, mas possui custo marginal de reprodução próximo de zero.

Por isso, a precificação do **Desperrengue** não tenta "cobrar caro nos primeiros usuários para pagar as horas já programadas" — o que afastaria clientes e técnicos. Em vez disso, o modelo foi desenhado respondendo às **três perguntas fundamentais da precificação de software**:

### 1.1. Qual o valor concreto que entregamos?
- **Ao Morador:** Economia de tempo em emergências (`< 60s` para triagem), eliminação do risco de calote ou serviço malfeito (pagamento protegido por PIN + Garantia de 90 dias) e valorização documental do imóvel (**Passaporte ABNT NBR 5674**).
- **Ao Profissional:** Acesso gratuito a clientes reais (zero prejuízo com "moedas"), proteção integral do dinheiro das peças compradas (`0%` de taxa) e recebimento garantido via PIX.
- **Às Imobiliárias, Condomínios e Seguradoras (B2B):** Redução drástica de conflitos em vistorias de locação e prevenção de sinistros prediais com laudos assinados digitalmente (`SHA-256`).

### 1.2. Quanto o nosso público pode pagar?
- **No B2C (Moradores e Técnicos):** A contratação residencial é pontual ou emergencial; cobrar mensalidade fixa do morador criaria barreira de entrada. Já uma taxa justa de `12%` a `15%` **apenas sobre a mão de obra concluída** preserva `85%` a `88%` do ganho de serviço do trabalhador e `100%` das peças.
- **No B2B (Imobiliárias e Condomínios):** Empresas gerenciam dezenas ou centenas de imóveis todos os meses; para elas, uma assinatura recorrente previsível representa uma fração mínima frente à economia com vistorias presenciais e litígios.

### 1.3. Quem são e quanto cobram os competidores?

| Competidor / Alternativa | Modelo de Cobrança Praticado | Por que o Modelo Desperrengue é Mais Competitivo |
| :--- | :--- | :--- |
| **Apps de Classificados / Moedas (ex.: GetNinjas)** | Cobram pacotes antecipados de moedas (`R$ 15` a `R$ 45` por contato desbloqueado), mesmo sem fechar negócio. | No Desperrengue, **enviar orçamento custa `R$ 0,00`**; só há comissão se o serviço for realizado e pago. |
| **Marketplaces Lineares Tradicionais** | Cobram `20%` a `30%` sobre o valor total bruto (incluindo peças e materiais). | O Desperrengue cobra **`12%` a `15%` apenas na mão de obra** e **`0,0%` sobre materiais**, evitando fuga por fora. |
| **Indicação Informal / WhatsApp** | Aparente "custo zero", mas sem triagem biométrica, sem custódia e com alto risco de prejuízo em retrabalhos. | Pela mesma faixa de preço de mercado, entrega biometria 3D, custódia por PIN, Garantia de 90 dias e PDF ABNT. |

---

## 2. Arquitetura Híbrida de Modelos de Precificação

O **Desperrengue** combina os melhores modelos estudados em engenharia de negócios digitais, adequando cada cobrança ao perfil do usuário:

### 2.1. Eixo B2C — Pagamento pelo Uso (*Success Fee* Assimétrico — *Smart Split*)
- **Cadastro e Envio de Orçamentos:** **`R$ 0,00`** (*Freemium* operacional de entrada — remove 100% da barreira de adoção).
- **Comissão sobre Serviço Concluído (*Take Rate*):** **`12,0%` a `15,0%` exclusivamente sobre a Mão de Obra (`V_MO`)** e **`0,0%` sobre Peças/Materiais (`V_Mat`)** comprovados por Nota Fiscal:
  - Na alíquota padrão de `15,0%`, **`13,5%`** remuneram a operação da plataforma e **`1,5%`** alimentam automaticamente o Fundo Garantidor de 90 dias.
- **Adicional de Urgência SOS:** Taxa transparente de priorização para chamados emergenciais críticos (vazamentos severos, curto-circuito, chaveiro 24h).

### 2.2. Eixo B2B — Modelo Misto / Planos Orientados a Perfis e Funcionalidades (SaaS Passaporte ABNT)
Voltado a **Imobiliárias, Condomínios e Seguradoras** que utilizam o módulo corporativo de vistoria e histórico predial:

| Plano B2B | Perfil Indicado | Recursos Incluídos | Faixa Mensal de Referência |
| :--- | :--- | :--- | :---: |
| **Condomínio Essencial** | Síndicos e condomínios residenciais | Cadastro de portaria integrada com prestadores pré-auditados por biometria + painel de manutenções das áreas comuns. | **Freemium / `R$ 0,00`** (gera tração B2C nos apartamentos) |
| **Imobiliária Pro** | Imobiliárias de pequeno e médio porte (até `150` imóveis locados) | Consulta e homologação de Passaportes **ABNT NBR 5674** (`SHA-256`) na entrada/saída de inquilinos + despacho prioritário de reparos. | **`R$ 290,00 / mês`** |
| **Enterprise / Seguradoras** | Grandes redes imobiliárias e seguradoras residenciais (volume ilimitado) | Modelo **Misto** (mensalidade base + volume de imóveis/APIs ativas), *Score* preventivo de vistoria predial e relatórios de sinistralidade. | **Sob medida (`R$ 1.200+ / mês`)** |

---

## 3. Periodicidade da Recorrência no Eixo SaaS B2B

Para os planos corporativos B2B, o Desperrengue oferece as **três periodicidades clássicas de recorrência**, balanceando fluxo de caixa, retenção e percepção de valor:

| Periodicidade | Dinâmica de Cobrança | Principais Vantagens | Riscos / Cuidados e Como Mitigamos |
| :--- | :--- | :--- | :--- |
| **1. Recorrência Mensal** | Cobrança a cada mês (`0%` de desconto base). | Baixa barreira de entrada para novas imobiliárias testarem; mantém alto engajamento contínuo e rápida identificação de eventual inadimplência. | Maior risco de cancelamento precoce (*churn*) se o cliente ainda não tiver realizado vistorias suficientes no 1º mês $\rightarrow$ mitigado com onboarding assistido. |
| **2. Recorrência Trimestral** | Pagamento a cada 3 meses (`8%` de desconto). | Janela ideal de **90 dias** para a imobiliária vivenciar entregas de chaves reais e perceber o valor concreto dos laudos PDF; uma única renovação já garante 6 meses de LTV. | Decisão crítica ao final do 3º mês $\rightarrow$ acompanhamento ativo de sucesso do cliente (*Customer Success*) no 60º dia. |
| **3. Recorrência Anual** | Pagamento anual antecipado ou contratualizado (`18%` de desconto). | Gera previsibilidade máxima de caixa, reduz drasticamente o *churn* e financia a expansão comercial sem capital externo caro. | Ciclo de venda comercial mais longo, exigindo confiança consolidada $\rightarrow$ ofertado principalmente na renovação após o 1º trimestre validado. |

---

## 4. Métricas Fundamentais de Precificação: CAC, ARPU e LTV

A sustentabilidade matemática da precificação é comprovada pelo equilíbrio entre os três indicadores centrais da plataforma:

1. **CAC (Custo de Aquisição por Cliente):** Divisão de todo o investimento em marketing e vendas pelo número de novos clientes conquistados no período.
   - *No Desperrengue:* **`R$ 25,00`** no Cenário Lean inicial e **`R$ 42,00`** na fase de expansão regional.
2. **ARPU (*Average Revenue Per User* / Receita Média Líquida por Ordem e Usuário):** Receita própria média gerada para a plataforma.
   - *No Desperrengue (base madura):* Ticket médio de `R$ 380,00` (`R$ 260,00` de mão de obra + `R$ 120,00` de peças isentas) $\implies$ **`R$ 35,10` líquidos por serviço** (`13,5%` sobre `R$ 260,00`, já descontado o `1,5%` do Fundo Garantidor), equivalendo a **`R$ 147,42/ano`** de receita própria por morador ativo (`4,2` chamados/ano).
3. **LTV (*Lifetime Value* — Valor Vitalício Líquido):** Quanto de margem líquida um cliente gera ao longo de todo o seu tempo médio de permanência (*Lifespan* de `3,5` anos estimulado pelo histórico acumulado no Passaporte do Imóvel):

$$\text{LTV} = \text{ARPU}_{\text{Job}} \times \text{Frequência Anual} \times \text{Tempo de Retenção} \times \text{Margem Pós-Impostos}$$

$$\text{LTV} = 35,10 \times 4,2 \times 3,5 \times 0,786 \approx \text{R\$ } 405,40$$

- **Índice de Eficiência ($\text{LTV} / \text{CAC}$):** `R$ 405,40 / R$ 42,00` = **`9,65x`** (muito acima do patamar saudável de `3,0x`, com recuperação do CAC em apenas **`1,2` serviços**).
