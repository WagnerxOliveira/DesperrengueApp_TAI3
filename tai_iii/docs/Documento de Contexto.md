# Documento de Contexto — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Etapa 1 e Etapa 2 (Versão Consolidada e Atualizada)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Lean Canvas Detalhado](./Lean%20Canvas.md) · [Missão, Visão e Valores Detalhados](./Miss%C3%A3o,%20Vis%C3%A3o%20e%20Valores.md) · [Especificação do Projeto](./Especifica%C3%A7%C3%A3o%20do%20Projeto.md)

---

## 1. Introdução

Contratar um eletricista, encanador, chaveiro ou técnico de ar-condicionado para resolver um problema urgente dentro de casa ainda é uma experiência marcada por insegurança, improvisação e desconfiança no Brasil. De um lado, moradores hesitam em abrir a porta de suas residências para desconhecidos sem identidade verificada ou pagar adiantado sem garantia de que o conserto funcionará. De outro lado, bons profissionais autônomos sofrem com aplicativos tradicionais que cobram caro apenas para "desbloquear o contato" de um potencial cliente — sem nenhuma garantia de que o serviço será fechado.

O **Desperrengue** nasce para resolver esse impasse de ponta a ponta. Trata-se de uma plataforma multiplataforma (**Android, iOS e Web PWA**) de intermediação e custódia financeira para serviços residenciais sob demanda e de emergência, construída sobre um modelo **Multi-Modo Unificado**: uma única conta civil verificada permite ao cidadão atuar tanto como **Cliente** (*"Preciso de um serviço"*) quanto como **Profissional** (*"Quero trabalhar"*).

---

## 2. O Problema e sua Fundamentação Prática

Na economia, o prêmio Nobel **George Akerlof** demonstrou o fenômeno chamado **Seleção Adversa**: quando o consumidor não consegue distinguir antes da compra quem é um ótimo profissional e quem é um mau prestador, a desconfiança derruba a disposição de pagar um preço justo e afasta os melhores especialistas do mercado digital.

Em pesquisa empírica de validação conduzida pela equipe com **46 participantes reais** (*28 moradores e 18 profissionais técnicos*), combinada à análise dos aplicativos atuais de classificados, identificaram-se **quatro falhas graves** no setor:

1. **Cobrança injusta por "moedas de orçamento" (venda predatória de *leads*):** Em plataformas legadas, o trabalhador precisa pagar antecipadamente para enviar um orçamento, mesmo quando o cliente desiste ou nem responde. Na nossa pesquisa de campo, **100% dos 18 técnicos entrevistados** rejeitaram esse modelo de cobrança antecipada.
2. **Insegurança física dentro do lar:** **96,4% dos moradores** relataram recorrer a indicações informais de boca a boca ou grupos de WhatsApp porque **60,7% sentem medo** de receber estranhos em casa sem verificação rigorosa de identidade civil e antecedentes.
3. **Fuga da plataforma (*bypass*) causada por taxa sobre peças e materiais:** Aplicativos que cobram comissão linear (`20%` a `30%`) sobre o valor total do serviço acabam taxando também as peças compradas pelo técnico. Se a mão de obra custa `R$ 200,00` e a peça custa `R$ 300,00` (total `R$ 500,00`), uma taxa linear de `20%` retira `R$ 100,00` — confiscando **metade (`50%`) do ganho real do trabalhador** e forçando cliente e técnico a combinarem o serviço "por fora".
4. **Falta de garantia real pós-serviço e ausência de histórico do imóvel:** Pagamentos diretos via PIX informal deixam o morador desamparado caso um vazamento ou curto-circuito volte a ocorrer horas depois, além de não gerarem comprovante técnico padronizado (**ABNT NBR 5674**) para imobiliárias, condomínios e seguradoras.

```mermaid
flowchart LR
    subgraph Tradicional["Modelo Tradicional / Apps de 1ª Geração"]
        T1["Técnico paga moedas p/ orçar\n+ Zero biometria 3D"] --> T2["Taxa de 20%-30% sobre peças\n-> Acordo por fora (Bypass)"]
        T2 --> T3["Sem garantia pós-serviço\ne zero histórico do imóvel"]
    end

    subgraph Desperrengue["Solução Desperrengue (v2.41.0)"]
        D1["Orçamento 100% Gratuito\n+ Biometria Ao Vivo e CNH/RG"] --> D2["Smart Split Justo:\n0% sobre peças | 12%-15% só na Mão de Obra"]
        D2 --> D3["Custódia por PIN + Garantia 90 dias\n+ Passaporte ABNT em PDF"]
    end

    Tradicional -. "Transformação do Mercado" .-> Desperrengue
```

---

## 3. Objetivos do Projeto

### 3.1. Objetivo Geral
Desenvolver e validar uma plataforma digital segura, rápida e economicamente justa para contratação de serviços residenciais agendados e emergenciais, eliminando a cobrança por orçamentos, protegendo o pagamento em custódia até a confirmação presencial do serviço e assegurando garantia técnica real de **90 dias**.

### 3.2. Objetivos Específicos

| Código | Objetivo Específico | Entrega Implementada no Repositório (`v2.41.0`) |
| :---: | :--- | :--- |
| `OE-01` | Garantir a identidade real de clientes e profissionais antes do atendimento domiciliar, sem inviabilizar o custo da operação. | Onboarding com **Prova de Vida Facial Ao Vivo** na câmera frontal, scanner guiado de CNH/RG com OCR a custo marginal `R$ 0,00` no aparelho e motor criptográfico [`kyc_engine/`](../../kyc_engine/README.md). |
| `OE-02` | Eliminar o incentivo ao "acerto por fora" (*bypass*) e proteger a renda líquida do trabalhador autônomo. | **Particionamento Orçamentário (*Smart Split*)**: **taxa `0,0%` sobre peças/materiais** comprovados por Nota Fiscal (NF-e 44 dígitos) e comissão de `12%` a `15%` apenas sobre a mão de obra. |
| `OE-03` | Proteger o dinheiro do cliente contra serviços incompletos e assegurar cobertura real em caso de defeito posterior. | **Custódia (*Smart Escrow*)** liberada mediante **PIN presencial de 4 dígitos** e **Garantia de 90 Dias em 3 Camadas**, financiada automaticamente pela reserva fiduciária de `1,5%`. |
| `OE-04` | Reduzir o tempo de atendimento em emergências domésticas e proteger a privacidade do endereço da família. | Triagem assistida por **ditado de voz** com instruções de contenção em 60 segundos, despacho geográfico rápido e **Trava Temporal e Espacial de Privacidade Geográfica** ([ADR-0022](../../docs/adr/ADR-0022-temporal-geo-privacy-lock.md)). |
| `OE-05` | Transformar cada manutenção concluída em valorização patrimonial documentada para o imóvel. | Emissão automática do **Passaporte Oficial de Manutenção do Imóvel** em PDF vetorial assinado com hash `SHA-256`, alinhado à norma **ABNT NBR 5674** e à Lei do Inquilinato (Lei nº 8.245/1991). |

---

## 4. Justificativa

A relevância do **Desperrengue** apoia-se em evidências práticas e tecnológicas concretas:

- **Validação direta com usuários reais (`91,3%` de aprovação):** Na pesquisa de campo (`N = 46`), `91,3%` dos entrevistados aprovaram o modelo de custódia com orçamento gratuito, e `92,9%` dos moradores destacaram a garantia contra falhas e a verificação documental como fatores decisivos para contratar pelo aplicativo.
- **Viabilidade econômica superior para o trabalhador:** Enquanto uma ordem de `R$ 500,00` (`R$ 300,00` de mão de obra + `R$ 200,00` de peças) deixa apenas `R$ 400,00` ao técnico em apps com taxa linear de `20%`, no **Desperrengue** o profissional recebe **`R$ 455,00` (`91,0%` do total pago pelo cliente)**, além de proteção contra inadimplência.
- **Inovação tecnológica acessível:** Ao processar a prova de vida facial e a leitura óptica inicial diretamente no celular do usuário (em *Worker Isolates* do Flutter sem travar a tela) e reservar validações criptográficas governamentais para etapas críticas, a plataforma reduz o custo inicial de verificação cadastral a `R$ 0,00` por usuário na fase enxuta.

---

## 5. Público-Alvo e Dimensionamento de Mercado (TAM, SAM e SOM)

### 5.1. Perfis de Público Atendidos

| Segmento | Quem São | Principais Necessidades Atendidas |
| :--- | :--- | :--- |
| **1. Demanda Residencial (B2C)** | Proprietários, inquilinos, estudantes universitários, idosos e famílias urbanas. | Encontrar rapidamente um técnico confiável e verificado, saber quanto vai pagar antes, ter o pagamento protegido por PIN e contar com garantia de 90 dias. |
| **2. Oferta Técnica (Profissionais — 33 Categorias)** | Eletricistas, encanadores, chaveiros, técnicos de refrigeração, montadores, pintores e MEIs. | Receber chamados reais próximos de sua localização sem gastar dinheiro comprando "moedas", não pagar comissão sobre materiais e receber via PIX com segurança. |
| **3. Parceiros Institucionais (B2B)** | Imobiliárias, administradoras de condomínios e seguradoras residenciais. | Homologar manutenções prediais e vistorias de entrada/saída de aluguel com laudos auditáveis (**Passaporte ABNT NBR 5674**). |

### 5.2. Potencial de Mercado (TAM / SAM / SOM)

- **TAM (*Total Addressable Market* — Mercado Total Brasileiro):** `R$ 142,8 bilhões/ano` movimentados em manutenção, reparos domiciliares e conservação predial no Brasil.
- **SAM (*Serviceable Available Market* — Mercado Endereçável Digital Urbano):** `R$ 38,4 bilhões/ano` em chamados urbanos de manutenção residencial contratados digitalmente nas 33 categorias atendidas.
- **SOM (*Serviceable Obtainable Market* — Meta Capturável em 36 Meses):** `R$ 45,6 milhões/ano` de volume transacionado (GMV) na expansão regional a partir do polo inicial em **Poços de Caldas e Sul de Minas Gerais**, iniciando de forma realista com **`1.445` serviços concluídos (`R$ 260.100,00` de GMV)** no Ano 1 do Cenário Lean.

---

## 6. Lean Canvas

> **Referência cruzada:** O detalhamento expandido de cada pergunta acadêmica e das métricas de validação encontra-se também no arquivo dedicado [Lean Canvas.md](./Lean%20Canvas.md).

### 6.1. Roteiro Estruturado do Lean Canvas — TAI III (8 Blocos + Síntese da Ideia)

| Item do Roteiro TAI III | Aplicação Objetiva no Projeto Desperrengue |
| :--- | :--- |
| **1. Problema** | Moradores têm medo de colocar desconhecidos sem triagem dentro de casa e ficam sem garantia após pagar no PIX informal; profissionais autônomos perdem dinheiro pagando "moedas" por orçamentos que não fecham e sofrem cobrança injusta de taxas sobre peças e materiais. |
| **2. Público-Alvo** | **(a)** Moradores e famílias urbanas que precisam de reparos urgentes ou agendados; **(b)** Prestadores autônomos e MEIs de 33 categorias técnicas; **(c)** Imobiliárias, condomínios e seguradoras interessadas em laudos de manutenção predial. |
| **3. Contexto do Problema** | Ocorre diariamente em residências e apartamentos diante de imprevistos (vazamentos, pane elétrica, porta trancada, falha em eletrodomésticos) ou em vistorias de locação, momentos em que a urgência e a falta de informação levam a contratações informais arriscadas. |
| **4. Solução Proposta** | Aplicativo multi-modo com verificação biométrica e documental (CNH/RG), abertura rápida por foto ou voz, até 3 orçamentos gratuitos com separação entre mão de obra e peças (*Smart Split*), pagamento retido em custódia liberado por PIN presencial de 4 dígitos, Garantia de 90 dias em 3 Camadas e emissão de Passaporte do Imóvel em PDF. |
| **5. Proposta de Valor** | **Para o Cliente:** *"Técnico verificado por biometria na sua porta, dinheiro protegido por PIN, garantia real de 90 dias e histórico oficial do imóvel."* <br/>**Para o Profissional:** *"Orçamentos 100% gratuitos, 0% de taxa sobre peças e pagamento garantido em custódia."* |
| **6. Soluções Existentes** | Plataformas de venda de contatos/moedas (como GetNinjas e similares, que não custodiam o pagamento nem garantem o serviço), grupos informais de WhatsApp/redes sociais (sem triagem civil ou garantia) e assistências 24h tradicionais (lentas e restritas a segurados). |
| **7. Funcionalidades Principais** | Cadastro único Cliente/Profissional com prova de vida ao vivo e scanner CNH/RG; abertura de pedido por texto, foto ou voz com dicas de contenção em 60s; mapa em tempo real com trava de privacidade de endereço; orçamento separado (mão de obra vs. materiais com NF-e); pagamento PIX em custódia + check-out por PIN; aba de mediação/garantia em 3 camadas e geração de PDF ABNT NBR 5674. |
| **8. Diferenciais da Ideia** | Taxa `0%` sobre materiais (*Anti-Bypass Smart Split*), verificação biométrica local a custo marginal `R$ 0,00`, Fundo Garantidor autossustentável (`1,5%` cobre 1 retrabalho completo a cada `67` serviços), trava criptográfica de privacidade do endereço do morador e Passaporte do Imóvel assinado digitalmente (`SHA-256`). |
| **Síntese da Ideia** | O **Desperrengue** é um marketplace e fintech de serviços residenciais que substitui a informalidade e a venda predatória de orçamentos por uma contratação segura de ponta a ponta: conecta moradores a técnicos verificados por biometria, retém o pagamento em custódia até a entrega validada por PIN, isenta peças de comissão, protege o serviço por 90 dias e certifica o histórico de manutenção do imóvel. |

### 6.2. Quadro Visual Canônico do Lean Canvas (9 Blocos — Ash Maurya)

<table>
  <thead>
    <tr>
      <th width="20%" align="left">1. PROBLEMA</th>
      <th width="20%" align="left">4. SOLUÇÃO</th>
      <th width="20%" align="left">3. PROPOSTA ÚNICA DE VALOR</th>
      <th width="20%" align="left">9. VANTAGEM INJUSTA</th>
      <th width="20%" align="left">2. SEGMENTOS DE CLIENTES</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td rowspan="2" valign="top">
        <b>Dores Principais:</b><br/>
        • Venda de "moedas" sem garantia de fechar serviço.<br/>
        • Risco de abrir a casa para estranhos não verificados.<br/>
        • Comissão cobrada sobre peças induz ao acordo por fora.<br/>
        • Falta de garantia pós-serviço e de laudo predial.<br/><br/>
        <b>Alternativas Atuais:</b><br/>
        • Apps de venda de leads;<br/>
        • Grupos de WhatsApp;<br/>
        • Indicação informal verbal.
      </td>
      <td valign="top">
        • <b>KYC Biométrico:</b> Prova de vida ao vivo + scanner CNH/RG.<br/>
        • <b>Triagem 60s:</b> Voz + despacho geográfico rápido.<br/>
        • <b>Smart Escrow + PIN:</b> Dinheiro protegido e 3 camadas de garantia.<br/>
        • <b>Passaporte PDF:</b> Laudo ABNT NBR 5674 (`SHA-256`).
      </td>
      <td rowspan="2" valign="top">
        <b>Ao Morador:</b><br/>
        Profissional verificado com biometria, pagamento liberado só com PIN presencial e garantia real de 90 dias.<br/><br/>
        <b>Ao Profissional:</b><br/>
        Zero custo para orçar, 0% de taxa sobre materiais e certeza de recebimento via PIX.<br/><br/>
        <b>Conceito Resumo:</b><br/>
        <code>Custódia Inteligente + Certificação Predial para Reparos Residenciais</code>.
      </td>
      <td valign="top">
        • <b>Biometria Local a R$ 0,00:</b> Visão computacional no celular + validação VIO ICP-Brasil.<br/>
        • <b>Fundo Autossustentável:</b> Reserva de 1,5% se equilibra a cada 67 serviços.<br/>
        • <b>14 Travas Antifraude:</b> Fotos auditadas (`dHash`) e NF-e na SEFAZ.<br/>
        • <b>Efeito Acumulativo:</b> Histórico do imóvel gera retenção natural.
      </td>
      <td rowspan="2" valign="top">
        <b>B2C Moradores:</b><br/>
        Proprietários, inquilinos e famílias.<br/><br/>
        <b>B2C Profissionais:</b><br/>
        Autônomos e MEIs em 33 categorias.<br/><br/>
        <b>B2B Institucional:</b><br/>
        Imobiliárias, condomínios e seguradoras.<br/><br/>
        <b>Early Adopters:</b><br/>
        Condomínios e técnicos certificados de Poços de Caldas/MG.
      </td>
    </tr>
    <tr>
      <td valign="top">
        <b>8. MÉTRICAS-CHAVE</b><br/>
        • GMV (Mão de Obra vs. Peças);<br/>
        • Solvência do Fundo (&gt;= 1,5x);<br/>
        • Tempo de resposta (&lt; 60s SOS);<br/>
        • Liquidação via PIN (&gt;= 80%);<br/>
        • Relação LTV/CAC (9,65x).
      </td>
      <td valign="top">
        <b>5. CANAIS</b><br/>
        • Laudos PDF compartilhados com imobiliárias/síndicos;<br/>
        • Parcerias em condomínios e escolas técnicas (SENAI);<br/>
        • Google Play, App Store, PWA e anúncios hiperlocais.
      </td>
    </tr>
    <tr>
      <td colspan="2" valign="top">
        <b>7. ESTRUTURA DE CUSTOS</b><br/>
        • <b>Verificação Biométrica Local:</b> R$ 0,00 por cadastro no dispositivo.<br/>
        • <b>Estrutura Lean Enxuta:</b> Cloud Supabase + Domínio/Resend (~R$ 140/mês), Contabilidade Digital (R$ 160/mês) e Marketing Hiperlocal (R$ 300–500/mês).<br/>
        • <b>Custos Variáveis:</b> Taxa de gateway PIX (1,5% GMV) e Simples Nacional Anexo III (6% apenas sobre a comissão própria de 13,5%).<br/>
        • <b>Ponto de Equilíbrio (Break-Even):</b> Mês 3 (apenas 40 serviços/mês).
      </td>
      <td colspan="3" valign="top">
        <b>6. FONTES DE RECEITA</b><br/>
        • <b>1. Comissão Justa sobre Mão de Obra (12% a 15%):</b> Taxa <b>0,0% sobre peças/materiais</b>; na taxa padrão de 15%, 13,5% constituem receita operacional da plataforma e 1,5% alimentam a reserva fiduciária da Garantia de 90 dias.<br/>
        • <b>2. Adicional de Conveniência SOS:</b> Despacho prioritário para emergências residenciais.<br/>
        • <b>3. Assinaturas B2B e Rendimento Financeiro:</b> Planos para imobiliárias/seguradoras auditarem o Passaporte do Imóvel + rendimento CDI sobre valores em maturação.
      </td>
    </tr>
  </tbody>
</table>

---

## 7. Missão, Visão e Valores

> **Referência cruzada:** A fundamentação estratégica completa, com desdobramento operacional e indicadores de acompanhamento, está disponível em [Missão, Visão e Valores.md](./Miss%C3%A3o,%20Vis%C3%A3o%20e%20Valores.md).

Seguindo as boas práticas de Planejamento Estratégico da disciplina, os norteadores do **Desperrengue** não são frases genéricas: eles definem **por que a empresa existe**, **onde vai chegar com metas e prazos medidos** e **quais regras guiam cada decisão de negócio e de código**.

- **Propósito:** Transformar a manutenção residencial em uma relação segura, digna e transparente para as famílias e para quem vive do próprio trabalho técnico.
- **Missão:** Conectar famílias e imóveis a profissionais técnicos verificados com rapidez e segurança, protegendo o lar e o dinheiro do cliente por meio de biometria ativa, custódia financeira, garantia real de 90 dias e certificação técnica (**ABNT NBR 5674**), enquanto valoriza o trabalhador autônomo com orçamentos 100% gratuitos e isenção total de taxas sobre peças e materiais.
- **Visão (com Horizonte Temporal, Indicadores e Metas Verificáveis):**
  - **Horizonte de 12 meses (Validação Comercial Inicial — Poços de Caldas/MG):** Atingir o ponto de equilíbrio já no **3º mês** (`40` serviços/mês) e encerrar o **Ano 1** com pelo menos **`250` serviços concluídos/mês** (`1.445` acumulados no ano e `R$ 260.100,00` de GMV), mantendo **NPS $\ge 50$**, avaliação média **$\ge 4,7/5,0$** e **`100%` de solvência** no Fundo Garantidor.
  - **Horizonte de 36 meses (Consolidação Regional):** Tornar-se a plataforma de referência em manutenção residencial certificada no Sul de Minas e interior do Sudeste, alcançando **`R$ 45,6 milhões/ano` de GMV (SOM)**, retenção trimestral de profissionais verificados **$\ge 80\%$**, relação **$\text{LTV}/\text{CAC} \ge 9,0\times$** e adoção institucional do Passaporte do Imóvel por imobiliárias e condomínios parceiros.
- **Valores Inegociáveis:**
  1. **Justiça Econômica com Quem Trabalha:** Nenhum técnico paga para tentar trabalhar; a plataforma só ganha quando o serviço é concluído com sucesso e jamais cobra comissão sobre peças (`0%`).
  2. **Segurança e Confiança em Primeiro Lugar (*Zero-Trust*):** Toda atuação exige identidade civil verificada, prova de vida facial ao vivo, privacidade do endereço do morador e validação presencial por PIN.
  3. **Transparência e Responsabilidade Financeira:** Cada centavo em custódia é contabilizado com precisão inteira (`BIGINT`), separando o dinheiro do prestador, o reembolso de insumos, a reserva de garantia e a receita própria da empresa.
  4. **Simplicidade para o Usuário, Excelência na Engenharia:** Tecnologia avançada no bastidor (visão computacional, criptografia e banco de dados transacional) traduzida em uma interface simples, fluida (`120 FPS`) e acessível inclusive por voz.
  5. **Preservação do Patrimônio e Impacto Sustentável (ODS ONU):** Alinhamento direto aos Objetivos de Desenvolvimento Sustentável **ODS 8** (Trabalho Decente), **ODS 9** (Inovação e Infraestrutura), **ODS 11** (Comunidades e Edificações Sustentáveis) e **ODS 16** (Prevenção à Fraude e Confiança Institucional).
