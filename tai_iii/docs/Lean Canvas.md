# Lean Canvas — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Modelagem Estratégica de Negócios (Roteiro Oficial TAI III + Matriz Canônica de 9 Blocos de Ash Maurya)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Documento de Contexto](./Documento%20de%20Contexto.md) · [Plano de Negócios](./Plano%20de%20Neg%C3%B3cios.md)

---

## 1. Visão Geral

O **Lean Canvas** é a ferramenta estratégica utilizada para sintetizar e testar as hipóteses fundamentais do **Desperrengue** de maneira ágil, conectando o problema real validado em campo (`N = 46` entrevistados) à arquitetura tecnológica (`v2.41.0`) e à sustentabilidade financeira da startup.

Para atender com máxima clareza aos critérios da disciplina, este documento apresenta:
1. O **Formulário Estruturado Oficial de TAI III** (8 blocos investigativos + Síntese da Ideia);
2. O **Quadro Visual Completo dos 9 Blocos de Ash Maurya** (*Running Lean*);
3. A **Rastreabilidade Prática** entre cada bloco de negócio e o que já está construído e testado no código-fonte.

---

## 2. Formulário Oficial — Lean Canvas TAI III (8 Blocos + Síntese)

### 1. Problema — *Qual problema, necessidade ou oportunidade foi identificada?*
O mercado brasileiro de reparos e manutenções residenciais sofre com uma tripla falha de confiança e incentivo:
- **Para o morador:** alto risco de segurança ao permitir a entrada de desconhecidos sem validação biométrica ou documental dentro de casa (`60,7%` dos moradores entrevistados relataram esse receio), risco de pagar adiantado por um serviço malfeito e falta de garantia técnica real após a saída do prestador.
- **Para o profissional autônomo:** plataformas tradicionais cobram pacotes antecipados de "moedas" apenas para revelar o telefone do cliente, gerando prejuízo frequente quando o orçamento não é aprovado (`100%` de rejeição entre os técnicos ouvidos na pesquisa). Além disso, aplicativos que cobram `20%` a `30%` sobre o valor bruto confiscam a margem do trabalhador sempre que o serviço envolve compra de peças e materiais.
- **Para o imóvel:** as manutenções feitas na informalidade não deixam registro técnico padronizado (**ABNT NBR 5674**), dificultando vistorias de aluguel e comprovações junto a seguradoras.

### 2. Público-Alvo — *Quem é afetado pelo problema ou poderia se beneficiar da solução?*
- **Clientes Residenciais (B2C):** Proprietários de imóveis, locatários, estudantes, casais, idosos e famílias urbanas que precisam de reparos rápidos ou agendados com segurança.
- **Profissionais Técnicos (Oferta — 33 Categorias):** Eletricistas, encanadores, chaveiros, técnicos de climatização, montadores, serralheiros, pintores e prestadores autônomos/MEIs que buscam fluxo constante de clientes sem pagar por orçamentos.
- **Organizações Parceiras (B2B):** Imobiliárias (vistorias da Lei do Inquilinato nº 8.245/1991), síndicos/administradoras de condomínios e seguradoras residenciais.

### 3. Contexto do Problema — *Onde e em quais situações esse problema ocorre?*
O problema ocorre cotidianamente em casas, apartamentos e condomínios urbanos em dois cenários típicos:
1. **Situações de Urgência Doméstica ("Perrengues"):** Vazamentos hidráulicos, queda de disjuntores/curto-circuito, chaves quebradas na fechadura ou pane em equipamentos essenciais, quando o morador precisa de atendimento rápido em poucos minutos e fica vulnerável a golpes ou preços abusivos.
2. **Manutenções Preventivas e Transições de Locação:** Revisões periódicas e entregas de chaves em contratos de aluguel, nas quais a falta de recibos técnicos auditados gera disputas entre inquilinos, proprietários e imobiliárias.

### 4. Solução Proposta — *Qual é a ideia inicial para resolver ou minimizar o problema?*
Uma plataforma mobile e web (**Desperrengue**) com conta única **Multi-Modo** (Cliente e Profissional) que integra:
- **Triagem de Identidade Zero-Trust:** Prova de vida facial ao vivo na câmera frontal + leitura óptica e criptográfica de CNH/RG;
- **Orçamento Gratuito com *Smart Split*:** Até 3 propostas gratuitas por chamado, separando o valor da **Mão de Obra** do valor de **Peças/Materiais**;
- **Pagamento em Custódia (*Smart Escrow*) + PIN:** O valor pago via PIX fica protegido e só é liberado quando o cliente informa o **PIN presencial de 4 dígitos** após conferir o serviço e as fotos de evidência;
- **Garantia de 90 Dias em 3 Camadas + Passaporte do Imóvel:** Suporte automatizado de retorno técnico ou envio de segundo especialista custeado pelo fundo da plataforma, gerando certificado PDF oficial (**ABNT NBR 5674**).

### 5. Proposta de Valor — *Qual benefício ou diferencial a solução pretende oferecer?*
- **Ao Cliente:** Tranquilidade total do chamado ao pós-venda — profissional identificado biometricamente, endereço protegido até a janela de atendimento, pagamento que só sai da custódia após o serviço pronto e garantia real de 90 dias.
- **Ao Profissional:** Justiça financeira — zero gasto com moedas para orçar, **zero taxa (`0%`) sobre peças e materiais comprovados por nota fiscal**, proteção contra calote (o dinheiro já está depositado em custódia antes do início do trabalho) e recebimento rápido via PIX conforme sua reputação.

### 6. Soluções Existentes — *Já existem produtos ou soluções semelhantes? O que fazem?*
- **Classificados de venda de *leads* (ex.: GetNinjas, Habitissimo):** Funcionam apenas como vitrines que vendem o contato do cliente ao prestador por moedas; não participam do pagamento, não oferecem custódia nem garantem o conserto.
- **Grupos de WhatsApp, Facebook e indicações informais:** Gratuitos, porém lentos em emergências, sem verificação criminal/biométrica, sem nota/laudo técnico e sem proteção financeira contra serviços defeituosos.
- **Assistências 24h de seguradoras e bancos:** Atendem apenas pequenos reparos paliativos para clientes que já possuem apólice ativa, com agendamento burocrático e sem escolha transparente de orçamentos.

### 7. Funcionalidades Principais — *O que a solução deverá permitir que o usuário faça?*
1. Cadastrar-se e validar identidade com selfie ao vivo (desafios de movimento/piscada) e scanner guiado de CNH/RG, podendo alternar entre os modos **Cliente** e **Profissional**;
2. Abrir chamados em **33 categorias** usando texto, fotos da câmera e **ditado por voz**, recebendo instruções imediatas de segurança em 60 segundos (ex.: fechar registro ou desligar quadro elétrico);
3. Visualizar profissionais próximos no mapa ordenado por mérito (`1º, 2º, 3º`) e comparar até 3 orçamentos detalhados em **Mão de Obra** e **Materiais**;
4. Pagar com segurança em custódia (PIX), acompanhar o deslocamento em tempo real, conversar pelo chat interno e aprovar a conclusão com **PIN presencial de 4 dígitos** e fotos *Antes/Depois*;
5. Acionar a **4ª aba "Em Mediação"** dentro dos 90 dias de garantia caso surja defeito e exportar o **Passaporte Oficial de Manutenção do Imóvel** em PDF assinado (`SHA-256`).

### 8. Diferenciais da Ideia — *O que torna a proposta diferente ou mais adequada que as soluções existentes?*
1. **Modelo *Anti-Bypass Smart Split* (`0%` sobre peças):** Elimina matematicamente o motivo que fazia técnicos e clientes fugirem de outros aplicativos quando havia compra de materiais;
2. **KYC Biométrico *On-Device* a `R$ 0,00` + Validação Governamental VIO/ICP-Brasil:** Viabiliza verificar tanto prestadores quanto clientes sem o custo proibitivo de bureaus tradicionais na triagem inicial;
3. **Fundo Garantidor Autossustentável de `1,5%`:** A cada `67` serviços concluídos, a própria reserva operacional cobre integralmente um eventual retrabalho por um segundo profissional independente, com cobrança regressiva (*Clawback*) do prestador faltoso;
4. **Trava Temporal e Espacial de Privacidade Geográfica:** O endereço exato do morador permanece criptografado e oculto durante a fase de orçamento, sendo liberado apenas ao técnico contratado próximo ao horário do atendimento;
5. **Passaporte Predial ABNT NBR 5674:** Cria memória técnica permanente do imóvel, gerando valor recorrente para proprietários, imobiliárias e seguradoras.

### Síntese da Ideia — *Descrição breve do projeto proposto*
O **Desperrengue** é uma plataforma digital multi-modo de serviços residenciais que une segurança biométrica, custódia financeira inteligente e certificação predial. Nela, o morador contrata especialistas verificados com pagamento protegido por PIN e garantia real de 90 dias, enquanto o profissional envia orçamentos de graça, não paga nenhuma taxa sobre peças e tem seu recebimento garantido via PIX.

---

## 3. Fluxo de Acoplamento dos 9 Blocos do Lean Canvas

```mermaid
flowchart TB
    B1["1. Problema:\nMoedas predatórias, insegurança\ndomiciliar e taxa sobre peças"] --> B4["4. Solução:\nKYC 3D + Smart Split (0% peças)\n+ Escrow PIN + Passaporte PDF"]
    B2["2. Segmentos:\nMoradores, Técnicos (33 cat.)\ne Imobiliárias/Condomínios"] --> B3["3. Proposta Única de Valor:\nSegurança e Garantia 90d p/ Cliente\nOrçamento R$ 0 e 0% em Peças p/ Técnico"]
    B4 --> B3
    B9["9. Vantagem Injusta:\nBiometria On-Device R$ 0,00 +\nFundo 1,5% + 14 Travas Antifraude"] --> B3
    B3 --> B5["5. Canais:\nViralidade do Laudo PDF, Condomínios,\nSENAI, Play Store / App Store / PWA"]
    B4 --> B8["8. Métricas-Chave:\nGMV, Solvência >= 1,5x, SLA < 60s,\nLTV/CAC = 9,65x, Break-Even Mês 3"]
    B8 --> B7["7. Custos:\nCloud enxuta (~R$ 140/mês),\nDAS 6% s/ comissão, Gateway 1,5%"]
    B5 --> B6["6. Receitas:\nTake Rate 12%-15% só na Mão de Obra,\nUrgência SOS, SaaS B2B e Float CDI"]
    B7 <--> B6
```

---

## 4. Rastreabilidade Direta: Hipóteses do Canvas $\times$ Código Implementado (`v2.41.0`)

| Bloco do Lean Canvas | Evidência Concreta no Repositório | Indicador de Validação |
| :--- | :--- | :--- |
| **Problema & UVP** | [`fintech_warranty_models.dart`](../../app/lib/core/models/fintech_warranty_models.dart) e [`anti_bypass_fintech_controller.dart`](../../app/lib/core/state/anti_bypass_fintech_controller.dart) | `91,0%` repassados ao técnico no exemplo padrão de `R$ 500,00` (`R$ 300` MO + `R$ 200` Peças). |
| **Solução (KYC & Voz)** | [`client_setup_screen.dart`](../../app/lib/features/client/presentation/client_setup_screen.dart), [`voice_dictation.dart`](../../app/lib/features/client/presentation/voice_dictation.dart) e [`kyc_engine/`](../../kyc_engine/README.md) | Custo marginal `R$ 0,00` na captura local + `68` testes automatizados Python no motor Zero-Trust. |
| **Canais & Lock-in B2B** | [`desperrengue_official_pdf_service.dart`](../../app/lib/core/services/desperrengue_official_pdf_service.dart) | Geração vetorial `%PDF-1.4` com selo `SHA-256` conforme **ABNT NBR 5674**. |
| **Receitas & Custos** | [`20261108110000_high_perf_warranty_antifraud_engine.sql`](../../supabase/migrations/20261108110000_high_perf_warranty_antifraud_engine.sql) e [Fluxo de Caixa.md](./Fluxo%20de%20Caixa.md) | *Break-Even* no **Mês 3** (`40` serviços/mês), *Payback* no **Mês 6** e `ROI = +124,2%` no Ano 1. |
| **Vantagem Injusta** | [`perceptual_hash_guard.dart`](../../app/lib/core/security/perceptual_hash_guard.dart) e [Segurança Cibernética no Produto.md](./Seguran%C3%A7a%20Cibern%C3%A9tica%20no%20Produto.md) | `2.852` testes Flutter (`99` suítes) e `18` suítes SQL validando as 14 travas antifraude. |
