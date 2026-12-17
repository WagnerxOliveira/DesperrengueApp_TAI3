# Missão, Visão e Valores — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Planejamento Estratégico Institucional (Propósito, Missão, Visão com Metas/Indicadores e Valores Práticos)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Documento de Contexto](./Documento%20de%20Contexto.md) · [Balanced Scorecard (BSC)](./Balanced%20Scorecard%20(BSC).md)

---

## 1. Por que Missão, Visão e Valores não são "Peças Decorativas" no Desperrengue

Na gestão de empresas, é comum encontrar declarações genéricas de Missão, Visão e Valores penduradas na parede sem nenhuma conexão com a prática diária. Na metodologia de Planejamento Estratégico aplicada em **TAI III**, esses elementos funcionam como a bússola de uma viagem:
- **Propósito:** o impacto humano e social mais profundo que move a organização;
- **Missão:** a razão de existir da empresa hoje e o benefício concreto entregue ao seu público-alvo;
- **Visão:** o destino onde a empresa quer chegar em um **prazo definido**, acompanhado obrigatoriamente de **objetivos, indicadores e metas claras** para saber se está avançando;
- **Valores:** os princípios reais de comportamento, ética e decisão — que, em uma empresa de tecnologia, devem estar refletidos tanto na cultura da equipe quanto nas regras do próprio software.

```mermaid
flowchart LR
    P["PROPÓSITO\nDignificar o trabalho técnico\ne proteger o lar das famílias"] --> M["MISSÃO\nIntermediar reparos com biometria,\ncustódia, garantia 90d e taxa 0% em peças"]
    M --> V["VISÃO (12 e 36 Meses)\nMetas claras de GMV, NPS >= 50,\nSolvência >= 1,5x e adoção ABNT"]
    V --> VAL["VALORES APLICADOS\nCodificados em regras reais:\nSmart Split, Zero-Trust, BIGINT e LGPD"]
```

---

## 2. Propósito Institucional

> **"Transformar o cuidado com a casa e o trabalho técnico autônomo no Brasil em uma experiência segura, justa e digna — eliminando o medo de quem abre a porta do lar e a exploração financeira de quem trabalha com as próprias mãos."**

---

## 3. Missão da Empresa

> **"Conectar moradores e imóveis a profissionais técnicos verificados de forma rápida e segura, protegendo as famílias por meio de biometria ativa, custódia financeira por PIN, garantia real de 90 dias e certificação técnica predial (ABNT NBR 5674), ao mesmo tempo em que valoriza o prestador autônomo com orçamentos 100% gratuitos e isenção integral de taxas sobre peças e materiais."**

### Como a nossa Missão cumpre os critérios de excelência estratégica:
1. **Esclarece o benefício real para cada público-alvo:** segurança física, proteção do dinheiro e memória técnica do imóvel para o morador; fim do prejuízo com "moedas" e preservação da renda líquida para o profissional.
2. **É inspiradora e desafiadora:** propõe substituir a informalidade e o modelo predatório de classificados de primeira geração por uma infraestrutura justa de confiança bilateral.
3. **Serve de base direta para a estratégia:** cada frase da missão desdobra-se em indicadores objetivos no [Balanced Scorecard (BSC)](./Balanced%20Scorecard%20(BSC).md).

---

## 4. Visão de Futuro (com Prazo Definido, Indicadores e Metas)

Uma falha recorrente no mercado é declarar *"ser a maior ou melhor empresa do segmento"* sem definir como nem quando isso será medido. No **Desperrengue**, a Visão é estabelecida em dois horizontes temporais auditáveis:

> **"Consolidar-se, em até 12 meses de operação comercial a partir de Poços de Caldas/MG, como uma plataforma autossustentável com pelo menos 250 serviços concluídos por mês, NPS $\ge$ 50 e 100% de solvência no Fundo Garantidor; e, em até 36 meses, tornar-se a referência regional no Sul de Minas e interior do Sudeste em manutenção residencial certificada, atingindo R\$ 45,6 milhões anuais transacionados (SOM), retenção trimestral de profissionais $\ge$ 80% e homologação ativa do Passaporte do Imóvel junto a condomínios, imobiliárias e seguradoras."**

### Painel de Indicadores e Metas da Visão

| Horizonte | Objetivo da Visão | Indicador de Medição (KPI) | Meta Definida |
| :---: | :--- | :--- | :---: |
| **Curto Prazo (Mês 3)** | Viabilidade operacional enxuta (*Break-Even* Lean) | Volume mensal de ordens liquidadas vs. custos fixos | **$\ge 40$ serviços/mês** (Fluxo de caixa positivo) |
| **Médio Prazo (Mês 12)** | Tração local consistente e encantamento bilateral | Serviços concluídos/mês, GMV anual, NPS e Nota Média | **`250` serviços/mês** (`R$ 260,1 mil` GMV Ano 1), **NPS $\ge 50$**, Nota **$\ge 4,7/5,0$** |
| **Médio Prazo (Mês 12)** | Solidez da Garantia de 90 Dias | Índice de Cobertura Atuarial ($\text{ICA}$) do Fundo de `1,5%` | **$\text{ICA} \ge 1,50\times$** (`0%` de insolvência) |
| **Longo Prazo (Mês 36)** | Escala regional e padrão institucional B2B/B2C | GMV anual capturado (SOM), Retenção da oferta e $\text{LTV}/\text{CAC}$ | **`R$ 45,6 milhões/ano`**, Retenção **$\ge 80\%$** e **$\text{LTV}/\text{CAC} \ge 9,0\times$** |

---

## 5. Valores Organizacionais (Princípios de Conduta e Engenharia)

No **Desperrengue**, os valores orientam desde a seleção e avaliação da equipe até as travas programadas no banco de dados PostgreSQL e no aplicativo Flutter:

| Valor Institucional | O que significa no dia a dia da equipe e da empresa | Como está materializado no Produto (`v2.41.0`) |
| :--- | :--- | :--- |
| **1. Justiça Econômica e Respeito ao Trabalhador** | Jamais cobrar para que um trabalhador apenas tente enviar um orçamento e nunca abocanhar o valor das peças que ele comprou para realizar o conserto. | Orçamentos gratuitos e *Smart Split* com **`0,0%` de comissão sobre materiais** comprovados por NF-e (`RN-AF-11`). |
| **2. Segurança Domiciliar Inegociável (*Zero-Trust*)** | A porta da casa de uma família exige responsabilidade máxima: ninguém opera sem identidade civil comprovada e sem rastreabilidade. | Prova de vida facial ao vivo, validação criptográfica CNH VIO/ICP-Brasil, endereço protegido por trava temporal/espacial e check-out por **PIN de 4 dígitos**. |
| **3. Ética, Transparência e Rigor Contábil** | Tratar o dinheiro em custódia com separação absoluta entre o que pertence ao técnico, o que é garantia do cliente e o que é receita da empresa. | Livro-razão imutável (*Append-Only / WORM*) em centavos inteiros (`BIGINT`), conformidade **CPC 47** e conciliação auditável ao centavo. |
| **4. Empatia, Simplicidade e Acessibilidade** | Resolver emergências domésticas sem jargões difíceis: o aplicativo deve acolher desde um jovem universitário até um morador idoso em momento de estresse. | Abertura por **ditado de voz**, instruções claras de contenção em 60 segundos e mensagens humanas sem códigos técnicos ([`kyc_human_feedback_translator.dart`](../../app/lib/core/ui/kyc_human_feedback_translator.dart)). |
| **5. Responsabilidade Patrimonial e Sustentabilidade** | Valorizar a manutenção preventiva e durável das edificações, reduzindo desperdícios, retrabalhos e litígios imobiliários. | **Passaporte Oficial de Manutenção (`ABNT NBR 5674`)** assinado com `SHA-256` e alinhado aos **ODS 8, 9, 11 e 16 da ONU**. |
