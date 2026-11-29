# Guia Completo: Como Apresentar o Projeto **Desperrengue** para os Professores (Banca Avaliadora)

> **Projeto:** Desperrengue (`v2.36.0` — Ecossistema Multi-Modo de Serviços Residenciais)  
> **Equipe do Projeto:** **Alex · Gabriel Araújo · Wagner Oliveira · Washington Freitas**  
> **Arquivos de Apoio:** [`Desperrengue_Apresentacao_Banca.pptx`](./Desperrengue_Apresentacao_Banca.pptx) · [`Desperrengue_Apresentacao_Banca.html`](./Desperrengue_Apresentacao_Banca.html) · [`Desperrengue_Apresentacao_Banca.pdf`](./Desperrengue_Apresentacao_Banca.pdf)

---

## 1. Como a Banca de Professores Avalia (Estratégia Psicológica)

Professores universitários de Computação, Engenharia e Negócios não avaliam apenas "uma ideia bonita de startup". Eles procuram **cinco evidências rigorosas** durante a defesa:

1. **Problema Real Comprovado (não achismo):** Começar citando a pesquisa de campo bilateral (**N = 46**, *The Mom Test*): **96,4%** dos moradores contratam na informalidade por insegurança e **100%** dos técnicos rejeitam pagar moedas antecipadas.
2. **Coerência de Negócio & Risco Legal Zero:** Provar que a empresa é viável matematicamente e juridicamente — *Smart Split* (0% em peças), **CPC 47 / SLU Anexo III** (redução de **91%** na base tributável), **Break-Even no Mês 3** (`40 OS/mês`) e **LTV/CAC de 9,65×**.
3. **Rigor em Engenharia de Software:** Mostrar rastreabilidade direta entre **Personas → Histórias do Usuário (`US`) → Requisitos (`RF` / `RNF` ISO 25010) → UML 2.5 → Arquitetura em 4 Camadas**.
4. **Profundidade Técnica Verificável:** Citar números e invariantes reais do código (`O(log N + K)`, `O(1)` bitwise `dHash`, `BIGINT` centavos sem deriva `float`, DAG anti-deadlock `R1 < R2 < R3 < R4`, `HMAC-SHA256` no Geo-Privacy Lock e Dual-APK CEO).
5. **Execução Empírica (Funciona de Verdade):** Provar que não é apenas protótipo em Figma: **762+ testes Flutter**, **64 testes Python KYC**, **622+ asserções SQL**, **42 migrações PostgreSQL**, **11 Edge Functions Deno** e demonstração ao vivo (*Live Demo*).

---

## 2. Cronogramas Prontos (4 Integrantes, Dupla, 10 min e Solo)

### 2.1. Versão Oficial para os 4 Integrantes — 20 Minutos (5 min por Orador)

| Tempo | Duração | Orador | Slides | Foco da Fala |
| :---: | :---: | :--- | :---: | :--- |
| `00:00–05:00` | `5,0 min` | **Alex** *(ou Bloco 1)* | **01 – 07** | Abertura da equipe, 3 patologias (Akerlof/Bypass/Risco Moral), pesquisa `N=46`, Objetivos, Público-Alvo/TAM-SAM-SOM e Missão/Visão/Valores. |
| `05:00–10:00` | `5,0 min` | **Gabriel Araújo** *(ou Bloco 2)* | **08 – 14** | Proposta de Valor bilateral, Lean Canvas, Unit Economics (`LTV/CAC 9,65×`), Fluxo M1–M12, Smart Split (`0%` peças), Cenários Lean vs. Ideal e Tributação CPC 47 (`-91%`). |
| `10:00–15:00` | `5,0 min` | **Washington Freitas** *(ou Bloco 3)* | **15 – 20** | Especificação do projeto (32 regras), Personas, Histórias do Usuário (`US-01..07`), Requisitos `RF-01..42`, `RNF-01..25` (ISO 25010) e Diagrama de Caso de Uso UML 2.5. |
| `15:00–20:00` | `5,0 min` | **Wagner Oliveira** *(+ Apoio Live Demo)* | **21 – 24 + Demo** | Arquitetura em 4 Camadas, APIs & Ferramentas, Qualidade (`762+` Flutter, `64` Python, `622+` SQL), Roadmap, Live Demo Dual-Device e Fechamento. |

### 2.2. Versão em Dupla — 20 Minutos (Wagner Oliveira & Gabriel Araújo • 50% / 50%)

| Tempo | Duração | Orador | Slides | Foco da Fala |
| :---: | :---: | :--- | :---: | :--- |
| `00:00–03:30` | `3,5 min` | **Wagner Oliveira** | **01 – 07** | Abertura, 3 patologias (Akerlof/Bypass/Risco Moral), pesquisa `N=46`, Objetivos, TAM/SAM/SOM e Missão/Visão/Valores. |
| `03:30–07:30` | `4,0 min` | **Gabriel Araújo** | **08 – 11** | Proposta de Valor bilateral, Lean Canvas (9 blocos), Unit Economics (`LTV/CAC 9,65×`), Fluxo M1–M12, BSC e Precificação *Smart Split* (`0%` peças). |
| `07:30–10:30` | `3,0 min` | **Wagner Oliveira** | **12 – 14** | Cenário Lean (pré-CNPJ R$ 0 → Break-Even M3), Cenário Ideal (Escala SOM R$ 45,6M) e Enquadramento Tributário (SLU Anexo III `6%` + CPC 47). |
| `10:30–14:00` | `3,5 min` | **Gabriel Araújo** | **15 – 20** | Especificação (32 regras), 3 Personas, User Stories (`US-01..07`), Requisitos `RF`/`RNF` (ISO 25010) e Diagrama de Caso de Uso UML 2.5. |
| `14:00–17:00` | `3,0 min` | **Wagner Oliveira** | **21 – 23** | Arquitetura 4 Camadas (Backend, Frontend, Isolates, Dual-APK CEO), APIs/Ferramentas, Qualidade Red Team e Roadmap. |
| `17:00–20:00` | `3,0 min` | **Equipe (Live Demo)** | **24 + Demo** | Live Demo sincronizada (Cliente + Profissional + PIN + Passaporte ABNT PDF + Cockpit CEO) e fechamento. |

### 2.3. Versão Compacta — 10 Minutos (Apresentação Rápida / Pitch Acadêmico)
- **`00:00–02:00` (Slides 01, 03, 04, 06):** Gancho com os dados de `N = 46`, 3 patologias e mercado TAM/SAM/SOM (pule verbalmente Slides 02, 05 e 07 em 1 frase cada).
- **`02:00–05:00` (Slides 08, 09, 11, 12–14):** Proposta de Valor, Lean Canvas, *Smart Split* (`0%` peças), Lean vs. Ideal e xeque-mate tributário CPC 47 (`-91%` base).
- **`05:00–07:30` (Slides 16–20):** Personas + 1 User Story exemplo + destaques de RF/RNF + leitura rápida do Caso de Uso UML.
- **`07:30–10:00` (Slides 21–24 + Mini-Demo):** Arquitetura 4 Camadas, APIs/Ferramentas, `826+` testes automatizados e abertura ao vivo do Passaporte ABNT / App.

### 2.4. Versão Apresentador Único (15 Minutos Solo)
- Siga a exata ordem dos **5 Atos** (`3 min` por Ato). Use o painel de **Notas do Apresentador (`N`)** no HTML ou o modo **Exibição do Apresentador** no PowerPoint para manter ritmo constante (~35–45 segundos por slide nos slides de conteúdo e 90 segundos nos slides-âncora: 04, 11, 14, 20 e 21).

---

## 3. Roteiro Cirúrgico Slide a Slide (Slides 01 a 24)

### Abertura & Agenda
- **Slide 01 — Capa Executiva (`0:45`):** Apresente o nome, a equipe e a tese central em 1 frase: *"Resolvemos os três gargalos dos serviços residenciais com Smart Split (0% sobre peças), Garantia em 3 Camadas e KYC Biométrico a custo zero."*
- **Slide 02 — Estrutura em 5 Atos (`0:25`):** Mostre o mapa mental da defesa para a banca saber exatamente onde está a cada momento (Contexto → Negócio → Finanças/Tributo → Engenharia/UML → Arquitetura/Prova).

### ATO I — Contexto, Propósito e Mercado
- **Slide 03 — Introdução (`0:45`):** Conecte à teoria econômica de **George Akerlof (1970)**: sem verificação, bons profissionais fogem e resta informalidade. Cite as 3 patologias: moedas/leads, bitributação de peças (até 50% da MO confiscada) e risco moral pós-serviço.
- **Slide 04 — Motivação `N = 46` (`1:00`):** Aponte diretamente para o gráfico de barras: **96,4%** dos moradores estão na informalidade por medo (**60,7%** temem estranhos sem triagem), e **100%** dos 18 técnicos rejeitam comprar moedas. **91,3%** validaram o modelo Desperrengue.
- **Slide 05 — Objetivos (`0:35`):** Leia o Objetivo Geral e ressalte que os 5 Objetivos Específicos (`OE-01` a `OE-05`) correspondem a módulos reais no repositório.
- **Slide 06 — Público-Alvo & TAM/SAM/SOM (`0:45`):** Explique os 3 públicos (Moradores B2C, Técnicos 33 categorias e Imobiliárias/Seguradoras B2B) e mostre pés no chão: TAM `R$ 142,8 Bi` → SAM `R$ 38,4 Bi` → SOM 36m `R$ 45,6 Mi`, começando com `1.445 OS` no Ano 1 Lean.
- **Slide 07 — Missão, Visão e Valores (`0:30`):** Frise que nossos valores estão codificados em regras de banco (Justiça = 0% peças; Zero-Trust = Liveness/PIN; Solvência = BIGINT; Memória = ABNT NBR 5674) e alinhados aos ODS 8, 9, 11 e 16.

### ATO II — Proposta de Valor & Plano de Negócios
- **Slide 08 — Proposta de Valor (`0:50`):** Leia os dois lados: para o morador, segurança na porta + PIN + garantia 90d + Passaporte; para o técnico, orçamento R$ 0 + 0% em peças + Escrow + PIX D+0. Finalize citando a tabela comparativa.
- **Slide 09 — Lean Canvas (`0:55`):** Varra os blocos rapidamente destacando a **Vantagem Injusta**: KYC biométrico 100% *on-device* a **R$ 0,00**, Fundo Garantidor autossustentável de **1,5%** e *lock-in* patrimonial do imóvel.
- **Slide 10 — Unit Economics, Fluxo Ano 1 & BSC (`1:00`):** Mostre a saúde financeira: `LTV/CAC = 9,65×` (Payback `1,2 OS`), **Break-Even no Mês 3 (`40 OS`)**, retorno do capital inicial (`R$ 2.500`) no **Mês 6** e **ROI +124,2%** no Ano 1, com governança nas 4 perspectivas do BSC.

### ATO III — Precificação, Cenários Lean/Ideal & Tributação
- **Slide 11 — Modelo de Precificação (`1:00`):** Use o exemplo visual da barra de **R$ 500** (`R$ 300 MO + R$ 200 Peças`). No Desperrengue o técnico recebe **R$ 455 (91%)** contra R$ 400 nos apps legados. Explique os 3 motores de receita e a fórmula de equilíbrio do fundo: `1 / 0,015 = 67 OS`.
- **Slide 12 — Cenário Lean (`0:50`):** Mostre disciplina de *bootstrapping*: pré-CNPJ a **R$ 0,00**, OPEX inicial de **R$ 400–800/mês**, validação em Poços de Caldas/MG com Smoke Test e Concierge antes de gastar capital.
- **Slide 13 — Cenário Ideal & Comparativo (`0:50`):** Mostre o contraste claro na tabela: da equipe enxuta de 4 fundadores em `Sweat Equity` até a squad completa com Open Finance, SERPRO mTLS e OPEX de R$ 50k–150k+/mês para sustentar o SOM de `R$ 45,6 Mi`.
- **Slide 14 — Enquadramento Tributário (`1:00`):** Mostre a tabela de simulação fiscal: tributar o GMV daria **prejuízo de -R$ 16,15 por OS**. Via **SLU (`206-2`) + Simples Anexo III (`6%`) + Cláusula-Mandato (Art. 653 CC) + CPC 47**, a base cai **91%** e gera **78,6% de margem líquida**.

### ATO IV — Especificação do Projeto & Engenharia de Requisitos
- **Slide 15 — Especificação do Projeto (`0:45`):** Apresente a amplitude funcional: Dual-Role em `public.profiles`, Dual-APK CEO, 33 categorias, Garantia 90d em 3 Camadas, Geo-Privacy Lock, Passaporte ABNT e as 32 Regras Normativas.
- **Slide 16 — Personas (`0:40`):** Conecte rostos às regras: **Mariana (34a)**, **Carlos Eduardo (38a, NR-10/MEI)** e **Motor Autônomo / CEO**.
- **Slide 17 — Histórias do Usuário (`0:45`):** Destaque 2 ou 3 histórias-chave (`US-01` Dual-Mode, `US-03` Orçamento 0% peças, `US-05` PIN + Mediação 3 Camadas) mostrando rastreabilidade direta para regras (`RN-*`) e testes BDD.
- **Slide 18 — Requisitos Funcionais (`0:45`):** Mostre os 8 blocos cobrindo **RF-01 a RF-42** sem leitura exaustiva — destaque o fluxo fim a fim (Identidade → Abertura Voz → Orçamento NF-e → Escrow PIN → Mediação → ABNT/CEO).
- **Slide 19 — Requisitos Não Funcionais (`0:55`):** Enfatize números verificáveis (ISO 25010): **120 FPS (`8,33 ms`)**, **Cache `0 ms`**, **Busca `O(log N + K)`**, **Hamming `O(1)`**, **Zero Deadlocks (DAG `R1 < R2 < R3 < R4`)**, **`BIGINT` centavos** e **RLS + AES-256-GCM + mTLS**.
- **Slide 20 — Diagrama de Caso de Uso UML 2.5 (`1:00`):** Leia o diagrama da esquerda para a direita: Herança `Cliente`/`Profissional` → `Usuário Unificado`, fronteira `Desperrengue`, relacionamentos `<<include>>` (ex.: VIO/NF-e e Geo-Lock HMAC) e `<<extend>>` (Mediação 3 Camadas), e atores externos à direita.

### ATO V — Arquitetura da Aplicação & Fechamento
- **Slide 21 — Arquitetura da Aplicação (`1:05`):** Explique as 4 camadas de cima para baixo:
  1. **Presentation (Flutter 3.47):** App público Dual-Role + APK CEO separado (`main_founder.dart`);
  2. **Application & Isolates:** Pipeline especulativo (`< 50 ms`) + *Worker Isolates* (`dHash`, ML Kit, PDF) sem travar os 120 FPS;
  3. **Serverless & Microsserviço:** 11 Edge Functions Deno + `kyc_engine` Python FastAPI (Argon/Carbon/SERPRO);
  4. **Data & Ledger:** PostgreSQL 17 (`42` migrações, RLS forçado, 9 índices, `SKIP LOCKED`).
- **Slide 22 — APIs, Integrações & Ferramentas (`0:45`):** Cite rapidamente os 4 quadrantes (Pagamentos/Gov/Mapas/IA, SDKs Flutter & Python, Ferramentas de Engenharia/Design e QA/CI-CD).
- **Slide 23 — Qualidade Comprovada & Roadmap (`0:45`):** Dê o choque de credibilidade: **762+ testes Flutter (0 warnings)**, **622+ asserções SQL reais**, **64/64 testes Python Red Team**, **23 ADRs** e o plano de virada SLU (`D-30 → D+0`) em Poços de Caldas.
- **Slide 24 — Encerramento & Live Demo (`0:30`):** Leia a frase-síntese, reforce os 4 números finais e convide os professores para a demonstração prática.

---

## 4. Roteiro de Live Demo (2–3 Minutos) & Plano B Anti-Falha

### Roteiro Ideal (Dual-Device: Celular/Emulador Cliente + Celular/PWA Profissional)
1. **Abertura por Voz / Categorias + Privacidade Geo:** Mostre o Cliente abrindo um chamado nas 33 categorias e, na tela do Profissional, mostre que o endereço está ofuscado no círculo de **500–800m** até o dia do atendimento.
2. **Orçamento Smart Split:** Profissional envia orçamento separando **Mão de Obra** e **Peças (0% taxa)**.
3. **Custódia + PIN + Passaporte ABNT:** Cliente aprova, informa o **PIN de 4 dígitos** e gera o **Passaporte do Imóvel em PDF (`DSP-PASS-*` com SHA-256)** na hora.
4. **Cockpit CEO (Opcional/Bônus):** Se sobrar 30 segundos, abra o ícone Obsidian/Ouro do **Desperrengue CEO** mostrando o isolamento Dual-APK e a conciliação CPC 47 em tempo real.

### Plano B Anti-Falha (Caso o Wi-Fi ou Projetor Falhem)
- Leve o **`Desperrengue_Apresentacao_Banca.pdf`** (funciona em qualquer visualizador sem depender de rede), o **`Desperrengue_Apresentacao_Banca.html`** local e um **vídeo MP4 gravado em tela cheia** da Live Demo + um **PDF já exportado do Passaporte ABNT NBR 5674**. Se a rede cair, rode o vídeo narrando por cima sem perder 1 segundo de ritmo!

---

## 5. As 12 Perguntas Mais Difíceis da Banca (Respostas Cirúrgicas)

### Bloco A — Negócios, Contabilidade & Direito
1. **"Como vocês garantem que cliente e prestador não façam o segundo serviço por fora (*bypass*)?"**
   - *Resposta:* Atacamos a causa econômica e não apenas com proibição contratual: isentamos **100% das peças (`0%`)** e cobramos apenas `12%–15%` sobre a mão de obra. Além disso, quem fecha por fora perde a **Garantia de 3 Camadas**, o **Smart Escrow**, a pontuação de mérito (**RTS**) que libera PIX `D+0` e o registro oficial no **Passaporte ABNT NBR 5674**.
2. **"Qual o risco trabalhista de vínculo empregatício com os prestadores?"**
   - *Resposta:* Zero subordinação jurídica: o profissional define livremente seus preços, horários, raio geográfico e aceites (sem metas mínimas ou exclusividade), e o Contrato Social SLU (`CNAE 6319-4/00`) + Cláusula-Mandato (`Art. 653 CC`) delimitam atuação estrita de intermediação tecnológica.
3. **"Por que o Fisco não vai tributar o GMV inteiro de vocês?"**
   - *Resposta:* Porque atendemos aos critérios do **CPC 47 / IFRS 15 (itens B34–B38 — Agente vs. Principal)**: não controlamos o serviço nem o preço, o split na fonte (Asaas/Inter) segrega contabilmente os `85%` do técnico e `100%` das peças com NF-e, e nossa NFS-e é emitida exclusivamente sobre os `13,5%` de comissão própria (`CNAE 6319-4/00`, Simples Anexo III).
4. **"R$ 2.500 de aporte inicial não é pouco demais para lançar um marketplace?"**
   - *Resposta:* Seria pouco se pagássemos R$ 2,50–6,80 por KYC de usuário em bureaus e servidores caros. Como o KYC Tier-0 roda **100% on-device (R$ 0,00)**, o Supabase + Resend custam R$ 140/mês e o pré-CNPJ opera em `SANDBOX_PRE_CNPJ` (custo fixo R$ 0), atingimos o Break-Even no Mês 3 com apenas `40 OS/mês` em um único cluster urbano (Poços de Caldas/MG).
5. **"E se um cliente e dois prestadores combinarem um falso defeito para roubar o Fundo de Garantia de 1,5%?"**
   - *Resposta:* Provamos algebricamente que o conluio tem **payoff negativo garantido de -15%**: (a) o cliente não escolhe o 2º prestador — o servidor faz despacho cego com podagem em Grafo Zero-Vínculo (`device_fingerprint`, `cpf_hash`, `face_liveness_hash`, histórico e pernoite); (b) o mecanismo *Clawback First* confisca primeiro a reserva `D+5`/`D+7` do prestador original infrator; e (c) a taxa de `15%` já foi retida irrecuperavelmente.
6. **"A coleta de selfie e CNH viola a LGPD (dados biométricos sensíveis — Art. 11)?"**
   - *Resposta:* Não, porque aplicamos minimização estrita: o processamento Tier-0 (Liveness, Face Match 128-D e OCR) acontece na memória do aparelho, persistimos apenas hashes e metadados necessários com consentimento específico, expurgamos EXIF/GPS das fotos antes do upload e, quando o `kyc_engine` atua, os dossiês são cifrados em repouso em envelope WORM **AES-256-GCM com HKDF-SHA256** e explicabilidade SHAP (Art. 20), além de existir autoatendimento de exclusão granular (`delete_own_account_scoped`).

### Bloco B — Engenharia de Software & Computação
7. **"Por que colocar regras de negócio no PostgreSQL via RPC em vez de uma API Node/Java separada?"**
   - *Resposta:* Para garantir **atomicidade ACID e menor latência de rede** em operações financeiras críticas (Escrow, Split, Clawback e Locks). Em vez de múltiplas idas e voltas entre API e banco, uma única chamada `SECURITY DEFINER` com `SET search_path = public` executa as validações, adquire os bloqueios e grava os ledgers em centavos `BIGINT` na mesma transação.
8. **"Como vocês garantem que transações concorrentes na Mediação e no Escrow não causem Deadlock?"**
   - *Resposta:* Eliminando a 4ª condição de Coffman (Espera Circular). Todas as funções PL/pgSQL adquirem `SELECT ... FOR UPDATE` em uma ordem parcial global estrita: `1º jobs (R1) → 2º job_mediations (R2) → 3º escrow_maturation_entries (R3) → 4º profiles (R4)`. Como toda aresta do grafo de espera tem índice crescente (`i < j`), o grafo é um **DAG acíclico** — deadlock é matematicamente impossível.
9. **"Como a busca geoespacial escala para dezenas de milhares de técnicos sem PostGIS pesado?"**
   - *Resposta:* Usamos **Podagem Espacial por Caixa Delimitadora Axial (*Axial Bounding Box*)**: primeiro calculamos `Δlat` e `Δlng` e filtramos pelo índice B-Tree composto parcial `idx_profiles_rescue_waterfall_bbox` em **`O(log N)`**, e só calculamos a trigonometria esférica de Haversine sobre os `K ≪ N` candidatos locais — resultando em **`O(log N + K)`** (< 12 ms).
10. **"Por que criar um segundo APK isolado (`Desperrengue CEO`) em vez de uma rota `/admin` dentro do mesmo app?"**
    - *Resposta:* Por segurança e higiene binária (*Zero-Footprint*). Se telas executivas, simulações de Monte Carlo e regras anti-coação estivessem no APK público, um descompilador DEX/AOT poderia expor estratégias comerciais e endpoints. Compilando `lib/main_founder.dart` separado com `--obfuscate`, `FLAG_SECURE`, cofre monocrático SHA-256 e guarda estática no CI, o APK público tem **0 bytes** de código administrativo.
11. **"Como rodam visão computacional e geração de PDF a 120 FPS sem travar a interface?"**
    - *Resposta:* Todo frame de câmera passa por *downsampling* e o cálculo de luminância inteira (`bit-shift`), convolução Laplaciana `3×3`, `dHash` 64-bit, OCR/Face Match e geração do `%PDF-1.4` rodam fora da *Main UI Isolate* via `Isolate.run` (`runOffMainThread`), mantendo o orçamento abaixo de **8,33 ms/frame**; além disso, cronômetros usam `RepaintBoundary` e imagens usam cache RAM L1 de **0 ms**.
12. **"Como vocês provam que esses números e regras funcionam e não são só documentação?"**
    - *Resposta:* Pela pirâmide de testes automatizados executada no repositório: **762+ testes Flutter/Dart** (incluindo ~4.400 combinações de centavos no Smart Split e bateria Red Team), **64 testes Python** (`pytest` no `kyc_engine` cobrindo PKCS#7, mTLS e Prompt Injection), **622+ asserções SQL reais** executadas em PostgreSQL via `PGlite + pgcrypto`, e **0 warnings** no `flutter analyze`.

---

## 6. Checklist Pré-Banca (D-1 e Dia D)

- [ ] **D-1:** Testar o arquivo [`Desperrengue_Apresentacao_Banca.pptx`](./Desperrengue_Apresentacao_Banca.pptx) no notebook que irá para a sala (conferir modo Apresentador com notas visíveis) **E** testar o [`Desperrengue_Apresentacao_Banca.pdf`](./Desperrengue_Apresentacao_Banca.pdf) + [`Desperrengue_Apresentacao_Banca.html`](./Desperrengue_Apresentacao_Banca.html) em pendrive/offline.
- [ ] **D-1:** Ensaiar 2 vezes cronometrando exatamente os tempos da Seção 2 (quem passa o slide para quem, e onde entra a fala de transição).
- [ ] **D-1:** Gravar um vídeo MP4 curto da Live Demo funcionando para usar como **Plano B** instantâneo se o projetor/Wi-Fi falhar.
- [ ] **Dia D (30 min antes):** Checar adaptador HDMI/USB-C, colocar celular no Modo Não Perturbe durante a demo, deixar o app logado nas duas contas (ou Web PWA 480px + Android lado a lado) e abrir o PDF de backup em aba paralela.
- [ ] **Postura de Defesa:** Olhar para os professores (não ler o slide palavra por palavra — o slide é resumo visual; **você** é a explicação cirúrgica), falar pausadamente nos números-âncora (`96,4%`, `0% peças`, `-91% base tributária`, `9,65× LTV/CAC`, `O(log N + K)`), e quando um professor elogiar ou criticar um ponto, anotar com postura receptiva antes de responder objetivamente.
