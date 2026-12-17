# Análise de Ambientes e Matriz SWOT (FOFA) — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Etapa 3 — Item 5 (Ambiente Interno vs. Externo, PESTEL, 5 Forças de Porter, Benchmarking e Matriz SWOT / FOFA Cruzada)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Plano de Negócios](./Plano%20de%20Neg%C3%B3cios.md) · [Balanced Scorecard (BSC)](./Balanced%20Scorecard%20(BSC).md)

---

## 1. Conceito Estrutural: Ambiente Interno vs. Ambiente Externo

No Planejamento Estratégico, a Análise de Ambiente identifica tudo aquilo que pode impulsionar ou prejudicar a organização, separando rigorosamente duas esferas de atuação:

1. **Ambiente Interno (Variáveis Controláveis pela Empresa):** Diz respeito aos processos, tecnologias, estrutura financeira e competências próprias do **Desperrengue**. Gera os **Pontos Fortes (*Strengths*)** — características internas que favorecem a missão — e os **Pontos Fracos (*Weaknesses*)** — limitações internas que precisam ser gerenciadas.
2. **Ambiente Externo (Variáveis Não Controláveis pela Empresa):** Compreende os cenários econômico, tributário, social, regulatório, tecnológico e concorrencial do país. Gera as **Oportunidades (*Opportunities*)** — tendências externas favoráveis que a startup pode aproveitar — e as **Ameaças (*Threats*)** — pressões externas das quais o negócio precisa se defender.

---

## 2. Análise Macroambiental Externa (Modelo PESTEL)

| Fator Externo (PESTEL) | Tendência ou Desafio no Cenário Brasileiro | Como a Arquitetura do Desperrengue (`v2.41.0`) Responde |
| :--- | :--- | :--- |
| **P — Político-Tributário** | Complexidade fiscal municipal/federal e risco de bitributação sobre valores repassados a autônomos e MEIs. | Enquadramento **SLU Simples Nacional Anexo III (`6%`)** + **Cláusula-Mandato (Art. 653 CC)** e contabilidade **CPC 47 (*Smart Split*)**, tributando apenas a comissão própria (`-91%` de base). |
| **E — Econômico** | Trabalhadores autônomos sensíveis a custos antecipados e famílias cautelosas contra prejuízos em reparos malfeitos. | **Zero cobrança de moedas para orçar**, **taxa `0%` sobre materiais** e pagamento protegido em custódia com Garantia de 90 dias. |
| **S — Sociocultural** | Elevada preocupação com segurança pública urbana e receio de receber estranhos dentro do lar (`60,7%` na pesquisa). | **KYC Biométrico Ao Vivo**, validação CNH VIO ICP-Brasil, **Trava de Privacidade Geográfica** do endereço e confirmação presencial por **PIN de 4 dígitos**. |
| **T — Tecnológico** | Popularização do PIX instantâneo24x7 e de smartphones com boas câmeras, mas também aumento de golpes digitais e fotos falsas. | Liquidação integrada via PIX com trava de mesmo CPF (*Same-Holder*), prova de vida anti-monitor e comparação perceptual `dHash` 64-bit contra fotos recicladas. |
| **E — Ecológico e Patrimonial** | Necessidade de conservação preventiva das edificações urbanas para evitar desperdício de água, energia e depreciação predial. | Emissão automática do **Passaporte Oficial de Manutenção do Imóvel (`ABNT NBR 5674`)** em PDF assinado (`SHA-256`), incentivando manutenções preventivas duráveis. |
| **L — Legal e Regulatório** | Rigor da **LGPD (Lei nº 13.709/2018)** para biometria/dados pessoais e do **Código de Defesa do Consumidor (Art. 26, II — garantia legal de 90 dias)**. | Pseudonimização de CPF com *Pepper*, limpeza de GPS/EXIF em fotos, explicabilidade SHAP (Art. 20 LGPD) e garantia operacional automatizada de 90 dias em 3 camadas. |

---

## 3. Análise Setorial: As 5 Forças Competitivas de Michael Porter

```mermaid
flowchart TD
    F1["1. Ameaça de Novos Entrantes: BAIXA a MODERADA\nFosso tecnológico: KYC local a R$ 0,00 + VIO ICP-Brasil,\n14 travas antifraude SQL e motor contábil CPC 47"] --> Centro["RIVALIDADE NO SETOR\nApps antigos focam apenas em vender leads;\no Desperrengue compete em Confiança,\nCustódia e Certificação ABNT"]
    F2["2. Poder de Barganha dos Prestadores: MODERADO\nEquilibrado pelo orçamento grátis, 0% de taxa\nem peças e evolução para saque PIX rápido por mérito"] --> Centro
    F3["3. Poder de Barganha dos Clientes: MODERADO\nRetenção natural pelo histórico acumulado no\nPassaporte do Imóvel e pela Garantia de 90 dias"] --> Centro
    F4["4. Ameaça de Substitutos (WhatsApp / Por Fora): MITIGADA\nCombinar 'por fora' faz perder a proteção contra calote,\no Fundo Garantidor de 90 dias e o laudo ABNT SHA-256"] --> Centro
```

---

## 4. Matriz SWOT (FOFA) Completa do Desperrengue

<table>
  <thead>
    <tr>
      <th width="50%" align="left">AMBIENTE INTERNO (Variáveis Controláveis)</th>
      <th width="50%" align="left">AMBIENTE EXTERNO (Variáveis Não Controláveis)</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td valign="top">
        <b>FORÇAS (Strengths — Pontos Fortes)</b><br/><br/>
        • <b>S1. Modelo Anti-Bypass Smart Split:</b> Orçamentos 100% gratuitos e <b>0,0% de comissão sobre peças/materiais</b> com NF-e.<br/>
        • <b>S2. Triagem Biométrica Local a R$ 0,00:</b> Prova de vida facial e OCR inicial processados no celular em <i>Worker Isolates</i> (120 FPS), apoiados pelo motor criptográfico VIO ICP-Brasil.<br/>
        • <b>S3. Garantia Real de 90 Dias Autossustentável:</b> Reserva fiduciária de 1,5% cobre 1 retrabalho completo a cada 67 serviços, com cobrança regressiva (<i>Clawback</i>).<br/>
        • <b>S4. Segurança e Privacidade de Ponta:</b> 14 travas antifraude, Trava Temporal/Espacial de Endereço e mais de <b>2.900 testes automatizados</b> (Flutter, Python e SQL).<br/>
        • <b>S5. Passaporte Predial ABNT NBR 5674:</b> Gera laudos PDF assinados (`SHA-256`) que criam valor B2C e receita recorrente B2B.
      </td>
      <td valign="top">
        <b>OPORTUNIDADES (Opportunities)</b><br/><br/>
        • <b>O1. Insatisfação Massiva com Apps de "Moedas":</b> Rejeição de 100% dos técnicos entrevistados à compra antecipada de contatos.<br/>
        • <b>O2. Digitalização de Imobiliárias e Condomínios:</b> Demanda crescente por laudos auditáveis na entrega de chaves (Lei do Inquilinato) e portarias com prestadores pré-verificados.<br/>
        • <b>O3. Consolidação do PIX no Brasil:</b> Facilita custódia instantânea, split transparente e liquidação rápida.<br/>
        • <b>O4. Expansão em Cidades Médias Universitárias e Polos Regionais:</b> Alta rotatividade de aluguéis e forte demanda por reparos confiáveis (como Poços de Caldas e Sul de Minas).
      </td>
    </tr>
    <tr>
      <td valign="top">
        <b>FRAQUEZAS (Weaknesses — Pontos Fracos)</b><br/><br/>
        • <b>W1. Desafio de Densidade Inicial (Cold-Start Geográfico):</b> Em cada nova cidade, é preciso cadastrar previamente técnicos verificados por bairro para sustentar resposta rápida.<br/>
        • <b>W2. Marca Jovem em Fase de Lançamento:</b> Exige construção inicial de reconhecimento frente ao hábito cultural da indicação boca a boca.<br/>
        • <b>W3. Dependência de Smartphone com Câmera Funcional:</b> Necessário para realizar a selfie de prova de vida e fotografar o antes/depois do reparo.
      </td>
      <td valign="top">
        <b>AMEAÇAS (Threats)</b><br/><br/>
        • <b>T1. Cultura Brasileira de Desintermediação ("Fechar por Fora"):</b> Tentativa de cliente e técnico negociarem diretamente após o primeiro atendimento.<br/>
        • <b>T2. Tentativas de Fraude Digital, Contas Laranjas e Conluio:</b> Golpistas tentando burlar cadastros ou simular defeitos para acionar garantias.<br/>
        • <b>T3. Oscilações Macroeconômicas:</b> Juros elevados ou perda de renda familiar postergando reformas estéticas não urgentes.<br/>
        • <b>T4. Reação Comercial de Grandes Plataformas:</b> Concorrentes estabelecidos aumentando gastos com publicidade paga.
      </td>
    </tr>
  </tbody>
</table>

---

## 5. Matriz SWOT Cruzada (TOWS) — As 4 Posturas Estratégicas de Ação

Cruzando os fatores internos com os externos, conforme a metodologia de Planejamento Estratégico de TAI III, definem-se planos de ação concretos nos quatro quadrantes decisórios:

| Cruzamento Estratégico | Postura Clássica | Estratégia Prática Adotada pelo Desperrengue |
| :--- | :---: | :--- |
| **1. Forças $\times$ Oportunidades (`S1 + S2 + S5` $\times$ `O1 + O2`)** | **Aproveitamento ou Desenvolvimento** *(Ofensiva)* | Capturar rapidamente os melhores eletricistas, encanadores e técnicos insatisfeitos com apps de moedas (`O1`) oferecendo cadastro biométrico gratuito (`S2`) e `0%` de taxa em peças (`S1`), enquanto os laudos PDF do Passaporte ABNT (`S5`) abrem portas em imobiliárias e condomínios (`O2`). |
| **2. Forças $\times$ Ameaças (`S1 + S3 + S4` $\times$ `T1 + T2`)** | **Enfrentamento ou Manutenção** *(Defensiva)* | Neutralizar o "acerto por fora" (`T1`) tornando economicamente vantajoso ficar no app: isenção de peças (`S1`), Garantia de 90 dias (`S3`) e evolução para saque PIX rápido; e bloquear fraudes/conluios (`T2`) com as 14 travas algorítmicas, sorteio cego na Camada 3, `dHash` e *PIX Same-Holder Lock* (`S4`). |
| **3. Fraquezas $\times$ Oportunidades (`W1 + W2` $\times$ `O2 + O4`)** | **Melhoria ou Crescimento** *(Conversão)* | Superar o início em cidade nova (`W1`) e o baixo orçamento inicial de marca (`W2`) lançando de forma hiperlocal concentrada em condomínios residenciais, repúblicas/universitários e imobiliárias de Poços de Caldas (`O2`, `O4`), garantindo alta densidade de atendimento por bairro desde a primeira semana. |
| **4. Fraquezas $\times$ Ameaças (`W2` $\times$ `T3 + T4`)** | **Mitigação e Sobrevivência** *(Blindagem)* | Proteger o caixa contra oscilações econômicas (`T3`) e guerra de anúncios caros (`T4`) focando nas categorias emergenciais inelásticas (vazamento, pane elétrica, chaveiro — que não podem esperar) e mantendo estrutura enxuta no Cenário Lean (*Break-Even* com apenas `40` serviços/mês). |
