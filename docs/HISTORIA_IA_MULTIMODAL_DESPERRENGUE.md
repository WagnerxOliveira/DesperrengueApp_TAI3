# A História da IA Multimodal do Desperrengue: Do Áudio e Foto ao Relato Perfeito

> **Para quem é este documento?**  
> Este guia foi escrito em formato de **história passo a passo** para que qualquer pessoa — seja fundadora do produto, pessoa desenvolvedora, designer ou avaliadora técnica — compreenda com clareza **o que acontece nos bastidores** desde o instante em que um cliente abre a tela de pedido até a chegada de um relato cristalino na mão do profissional.

---

## Prólogo — O Problema Que Queríamos Resolver

Imagine uma cena comum em qualquer casa ou empresa do Brasil:

Um cliente nota água pingando embaixo da pia ou sente cheiro de plástico aquecendo no quadro de energia. Ele abre o aplicativo **Desperrengue**, mas:

1. **Não sabe o nome técnico das peças** — chama *sifão* de *"aquele cano torto"*, *disjuntor bipolar* de *"chavinha do chuveiro"*, *capacitor* de *"pecinha do motor"*.
2. **Fala como se conversa no dia a dia** — grava áudios com saudações (*"oi, boa tarde, tudo bem?"*), pausas (*"ééé..."*), ruídos e erros do corretor de voz (*"disjutor"*, *"microondas"*, *"9000 btus"*, *"fiacao"*).
3. **Esquece informações que já estão na foto** — tira foto da etiqueta de voltagem (`220V`), do terminal escurecido ou da goteira na rosca, mas não descreve isso em texto.

Do outro lado da ponte está o **profissional prestador de serviço**, que precisa entender rápido **o que é o serviço, onde fica, o que a imagem mostra, quais materiais levar e se há risco imediato** — tudo em linguagem direta, sem jargões obscuros para o cliente e sem ambiguidades para o técnico.

Assim nasceu a arquitetura da **IA Multimodal de Triagem e Estruturação de Texto do Desperrengue**.

---

## Capítulo 1 — Antes da Primeira Palavra: A Identidade da IA

Uma instrução comum de IA diz apenas *"resuma o áudio do usuário"*. Quando se faz isso, o modelo ora escreve como robô, ora inventa peças que ninguém mencionou, ora usa termos difíceis que o cliente leigo não entende.

Por isso, o coração do sistema — o `SYSTEM_PROMPT` dentro da Edge Function [`supabase/functions/voice-triage-structurer/index.ts`](../supabase/functions/voice-triage-structurer/index.ts) — começa estabelecendo uma **identidade obrigatória antes de tudo**:

> *"Antes de qualquer outra função, você é uma Especialista Multidisciplinar Sênior em Estruturação de Texto, Comunicação Clara e Triagem Técnica de Serviços do aplicativo Desperrengue (Brasil)."*

A partir dessa identidade, a IA sempre raciocina em **4 Eixos Simultâneos**:

| Eixo | O que faz na prática | Exemplo simples |
| :--- | :--- | :--- |
| **Eixo 1 — Comunicação de Duplo Público e Linguagem Cidadã** | Escreve textos curtos, humanos e claros tanto para o **cliente leigo** quanto para o **profissional**. Se cita um item técnico essencial, deixa o papel dele evidente. | Em vez de *"troca de módulo de interrupção térmica monopolar"*, escreve *"Avaliar o quadro e substituir o disjuntor de 32A se necessário"*. |
| **Eixo 2 — Visão Computacional & Evidência Visual** | Ao ver fotos, separa com rigor **Fato Visível** (mancha, gota, fio solto, etiqueta legível) de **Hipótese a Confirmar no Local** e prioriza o ponto focal marcado pelo usuário. Também avisa em `photo_quality_tip` se a foto estiver escura ou distante. | *"Terminal superior com escurecimento visível na foto."* + *"Dica: aproxime a câmera da etiqueta de amperagem."* |
| **Eixo 3 — Triagem Multidisciplinar (33 Categorias)** | Aplica conhecimento prático brasileiro (elétrica 127V/220V, hidráulica PVC, GLP/GN, climatização split, marcenaria, serralheria, TI, cuidados etc.) alinhado às **33 categorias oficiais** do app. | Reconhece que *"split pingando água pra dentro"* pertence a `Ar-condicionado` e envolve dreno obstruído ou inclinação. |
| **Eixo 4 — Segurança e Anti-Alucinação** | **Jamais inventa** medidas, voltagens, marcas ou causas invisíveis. Além disso, isola áudio, texto e textos dentro das fotos dentro de `<untrusted_client_audio_or_text>` para impedir *prompt injection*. | Se ninguém disse a voltagem e não dá para ler na etiqueta, cria uma **pergunta rápida** (`"É 127V ou 220V?"`) em vez de chutar. |

---

## Capítulo 2 — A Jornada Passo a Passo do Pedido na Tela

Vamos acompanhar uma história real de ponta a ponta: **Dona Marina precisa de ajuda com o disjuntor do chuveiro**.

```mermaid
flowchart TD
    A["1. Dona Marina anexa a foto do quadro elétrico"] --> B["ServiceImageAiPreparer\nRedimensiona <= 1024px e remove EXIF/GPS (LGPD)"]
    B --> C{"Já existe texto digitado\nmanualmente?"}
    C -- "Não / apenas rascunho automático" --> D["Modo photo_pre_audio\nIA gera texto estruturado inicial +\ncausa provável + materiais + perguntas"]
    C -- "Sim (texto manual)" --> E["Card não-invasivo\nBotão 'Integrar ao relato' em 1 toque"]
    D --> F["2. Dona Marina grava um áudio ou envia arquivo (.m4a/.mp3/...)"]
    E --> F
    F --> G["Modo multimodal_fusion\nFunde áudio + foto + categoria em 1 texto único\nsem duplicar cabeçalhos RESUMO:"]
    G --> H["3. IA devolve photo_quality_tip e\nclarifying_questions clicáveis"]
    H --> I["Cliente toca na pílula e responde\n('É 220V') -> fuseWithUpdatedContext"]
    I --> J["4. SmartTriageService.enrichWithAiBrief\nUne diagnóstico/materiais da IA +\nContenção de Emergência 60s determinística"]
    J --> K["Pedido publicado para Cliente e Profissional\ncom leitura dual via StructuredClientBriefView"]
```

### Passo 1 — Antes Mesmo de o Áudio Existir (`photo_pre_audio`)

1. Dona Marina toca em adicionar foto no [`RequestWizardScreen`](../app/lib/features/client/presentation/request_wizard.dart).
2. Se quiser ajustar foco ou legenda, o [`PhotoContextStudioSheet`](../app/lib/core/ui/image_picking.dart) abre após a captura e dispara automaticamente o callback `PhotoContextAnalyzer`: a IA observa a imagem e sugere legenda e ação, **nunca sobrescrevendo** caso a cliente digite antes ou toque em um chip rápido.
3. Antes de qualquer byte sair do celular, [`ServiceImageAiPreparer`](../app/lib/core/services/multimodal_request_ai_service.dart):
   - Ajusta orientação EXIF (`bakeOrientation`) e reduz o maior lado para **no máximo 1024 px** (processado em *Isolate* via `compute` quando a foto original tiver 256 KB ou mais, evitando engasgo de interface);
   - Re-codifica em JPEG leve e passa pelo [`ImageMetadataStripper`](../app/lib/core/utils/image_metadata_stripper.dart), apagando 100% de metadados EXIF/GPS (privacidade / LGPD).
4. O aplicativo chama `analyzePhotosPreAudio(...)` em segundo plano. Em segundos, **antes mesmo de ela tocar no microfone**, a descrição já aparece estruturada com base real na foto e na categoria escolhida — com proteção: se ela já tivesse digitado manualmente alguma frase, a IA **jamais apaga** o texto dela e mostra apenas o aviso amigável com os botões **Integrar ao relato** ou **Manter meu texto**.

### Passo 2 — O Áudio Entra em Cena e Tudo Se Funde (`multimodal_fusion`)

Agora Dona Marina decide explicar melhor falando:

- **Pelo microfone ao vivo** no [`VoiceDictationPanel`](../app/lib/features/client/presentation/voice_dictation.dart): o [`VoiceDictationController`](../app/lib/features/client/presentation/voice_dictation.dart) guarda o contexto estruturado anterior e envia a transcrição para [`StructuredVoiceRefiner`](../app/lib/core/services/text_refine_service.dart) + [`MultimodalRequestAiService`](../app/lib/core/services/multimodal_request_ai_service.dart), evitando duplicação de títulos (`RESUMO:`).
- **Ou enviando um arquivo de áudio pronto** (botão *Enviar áudio* no painel de voz, aceitando `.m4a`, `.mp3`, `.wav`, `.ogg`, `.opus`, `.webm`, `.aac` e `.flac` com teto seguro de 4 MB validado em [`AiAudioAttachment`](../app/lib/core/services/multimodal_request_ai_service.dart)).

A fala bruta cheia de vícios (*"oi boa noite disjutor lorenzete ta cheirando queimado..."*) é transformada pela IA — considerando ao mesmo tempo a voz + as fotos já anexadas + a categoria selecionada — em um **único relato limpo e coeso**.

```mermaid
sequenceDiagram
    actor C as Cliente (App)
    participant P as ServiceImageAiPreparer + PII Guard
    participant M as MultimodalRequestAiService (Cache LRU)
    participant E as Edge Function (voice-triage-structurer)
    participant G as Cascata IA (Gemini -> Groq -> OpenAI -> OpenRouter)
    participant T as SmartTriageService (Triagem + Contenção 60s)

    C->>P: Anexa Foto / Grava ou Envia Áudio
    P->>M: Foto <=1024px sem EXIF + specs protegidas (220V, 32A)
    M->>M: Checa Cache LRU (SHA-256)
    alt Cache Miss
        M->>E: POST JWT (mode, images[], audio, transcript, category_hint)
        E->>G: Prompt 4 Eixos + Schema JSON Estrito (maxOutputTokens=2048)
        G-->>E: JSON validado (resumo, visual_findings, root_cause, materials, questions)
        E-->>M: Payload normalizado (provider + model_used)
    end
    M->>T: StructuredVoiceBrief
    T-->>C: SmartTriageCard (materiais IA + contenção 60s preservada)
```

### Passo 3 — A Conversa Rápida Que Elimina Orçamentos no Escuro

Logo abaixo do campo de descrição, o banner `_MultimodalAiStatusBanner` no [`RequestWizardScreen`](../app/lib/features/client/presentation/request_wizard.dart) agora faz duas coisas inteligentes sem poluir a tela:

1. **Orientador de Foto (`photo_quality_tip`)**: Se a foto estiver escura, desfocada ou longe demais, exibe uma faixa suave avisando: *"Dica para a foto: aproxime a câmera dos números do disjuntor."*
2. **Perguntas Clarificadoras Interativas (`clarifying_questions`)**: Em vez de o profissional descobrir na porta da casa que faltava uma escada alta ou saber se a rede era `127V` ou `220V`, a IA mostra pílulas tocáveis como `"O chuveiro é 127V ou 220V?"`. Ao tocar, abre-se um campo compacto ali mesmo; o cliente digita `"É 220V"` e clica em **Atualizar relato**. Na hora, `fuseWithUpdatedContext(..., supplementalAnswer: ...)` reescreve o texto com a informação nova, atualiza a triagem de materiais e oculta a pergunta já respondida.

### Passo 4 — União Com a Triagem de Segurança em 60 Segundos

Um detalhe cirúrgico desta arquitetura é **onde a IA criativa para e onde a segurança determinística assume**:

- A função [`SmartTriageService.enrichWithAiBrief`](../app/lib/core/services/smart_triage_service.dart) (acionada via [`SmartTriageController`](../app/lib/core/state/smart_triage_controller.dart) e pelo wizard) pega o diagnóstico visual/auditivo da nuvem (`probableRootCause`, `estimatedDurationRange`, `probableMaterials` em `AiMaterialHint`, `recommendedTools`, `safetyRisk` e `confidenceScore`) e enriquece o `SmartTriageResult`.
- **Porém**, o guia passo a passo de segurança imediata (`EmergencyContainmentGuide` — ex.: *"Desligue o disjuntor geral antes de tocar no quadro"* ou *"Feche o registro e não acenda fósforo em caso de gás"*) permanece **100% determinístico e imutável**, garantindo que nenhuma variação estatística de LLM enfraqueça instruções críticas de vida ou patrimônio.
- E qualquer material que o cliente já tenha marcado como *"Já tenho em casa"* (`clientAlreadyHasIt`) é preservado automaticamente mesmo após o enriquecimento pela IA.

---

## Capítulo 3 — Privacidade, Chaves Segregadas, Cascata de Nuvem e Resiliência Offline

Construir IA em aplicativo real exige proteger **privacidade**, **fatura de nuvem** e **disponibilidade**. Eis como cada proteção funciona por baixo dos panos:

1. **Segredo Isolado no Cofre (`GEMINI_TRIAGE_API_KEY`)**  
   O projeto Supabase `eisfkemgooqbgqljvwvs` já utilizava a variável `GEMINI_API_KEY` na Edge Function de verificação de documentos ([`kyc-argon-vision-gate`](../supabase/functions/kyc-argon-vision-gate/index.ts)). Para que picos de uso na triagem de pedidos jamais afetem o fluxo de validação de identidade (KYC), `voice-triage-structurer` lê prioritariamente `GEMINI_TRIAGE_API_KEY` (com fallback opcional para `GEMINI_API_KEY` caso não configurada).

2. **Autenticação Obrigatória e CORS**  
   Requisições `OPTIONS` recebem `204` com cabeçalhos CORS liberados; requisições `POST` validam o token JWT via cliente autenticado do Supabase — qualquer chamada sem sessão válida é barrada imediatamente com **HTTP `401`** (`{"error":"Sessão expirada."}`).

3. **Mascaramento de PII Sem Cegar Dados Técnicos**  
   Antes de enviar textos para a nuvem, [`MultimodalRequestAiService.maskPiiPreservingTechnicalSpecs`](../app/lib/core/services/multimodal_request_ai_service.dart) usa o `AddressPrivacy.maskForThirdParty` para ocultar telefones, CPFs, ruas e e-mails, mas **protege antes via tokens temporários** medidas técnicas essenciais (`110V`, `220V`, `32A`, `9000 BTUs`, `6mm`), devolvendo-as intactas para que o modelo entenda o problema técnico sem receber dados pessoais sensíveis.

4. **Cache LRU SHA-256 no Aparelho**  
   Para proteger limites de taxa (RPM/RPD) da camada gratuita e acelerar respostas repetidas, [`MultimodalRequestAiService`](../app/lib/core/services/multimodal_request_ai_service.dart) mantém um cache LRU de até 16 análises em memória indexado por hash SHA-256 (modo, texto/fala, resposta suplementar, categoria, notas e assinatura das imagens/áudio). Se o usuário responder uma pergunta ou anexar outra imagem, o hash muda e a IA recalcula; se os insumos forem idênticos, a resposta volta instantaneamente sem nova chamada remota.

5. **Cascata Resiliente de Provedores + Fallback Offline Honesto**  
   A Edge Function [`voice-triage-structurer`](../supabase/functions/voice-triage-structurer/index.ts) orquestra os provedores em cascata:
   - **Provedor 1 — Google Gemini Multimodal Nativo**: `GEMINI_TRIAGE_MODEL` (padrão `gemini-2.5-flash`) com fallback para `gemini-2.5-flash-lite`, enviando o áudio gravado (e eventuais anexos opcionais) em uma única requisição com `GEMINI_RESPONSE_SCHEMA`, `maxOutputTokens: 3072` e `thinkingConfig: { thinkingBudget: 512 }` (ou `0` no `flash-lite`), além da guarda `audio_intelligible` contra áudios silenciosos ou incompreensíveis.
   - **Provedor 2 — Groq**: Transcreve áudio bruto via `whisper-large-v3-turbo` e estrutura com `meta-llama/llama-4-scout-17b-16e-instruct` (com imagem) ou `llama-3.3-70b-versatile` (somente texto).
   - **Provedor 3 — OpenAI**: Transcreve com `whisper-1` e estrutura com `gpt-4o-mini`.
   - **Provedor 4 — OpenRouter**: Usa `OPENROUTER_VISION_MODEL` (com imagem) ou `meta-llama/llama-3.3-70b-instruct:free`.
   - **Provedor 5 — Fallback Determinístico Local no App**: Se houver falha de rede, timeout ou nenhuma chave externa estiver disponível, [`StructuredVoiceBriefEngine`](../app/lib/core/utils/structured_voice_brief.dart) entra em cena aplicando correção gramatical via `LanguageToolRefiner` (com fallback local), reparo fonético técnico (`repairTechnicalSpeech`), detecção de cômodos/equipamentos/marcas, inferência local de categoria (`_inferCategoryLocally`) e perguntas locais (`_buildLocalClarifyingQuestions`) — e **sem nunca inventar análises visuais** para fotos sem nota prévia nem inventar transcrição para áudio binário sem resposta remota.

---

## Capítulo 4 — Linguagem para Dois Mundos: Cliente e Profissional Lendo a Mesma Verdade

O objeto [`StructuredVoiceBrief`](../app/lib/core/utils/structured_voice_brief.dart) organiza a saída em rótulos padronizados que permitem **parsing reverso** (`tryParseStructuredText`) tanto quando o texto vem da nuvem quanto quando é editado manualmente pelo cliente:

- `RESUMO:` (visão direta do problema para o cliente e o profissional)
- `SERVIÇO SOLICITADO:` (ação prática esperada, traduzida de forma clara)
- `LOCAL E EQUIPAMENTO:` (cômodo, aparelho, marca e especificação como `220V` ou `32A`)
- `ANÁLISE DA IMAGEM:` (exclusivamente o que foi observado nas fotos, sem suposições)
- `SINTOMAS:` (sinais relatados no áudio ou texto)
- `HISTÓRICO:` (quando começou ou frequência)
- `OBSERVAÇÕES:` (o que o cliente já tentou ou anotou nas fotos)
- `URGÊNCIA / HORÁRIO:` (melhor janela de visita ou caráter urgente)

Na exibição final — compartilhada pelas telas do cliente ([`client_job_screen.dart`](../app/lib/features/client/presentation/client_job_screen.dart) e [`detalhe_servico_cliente_screen.dart`](../app/lib/features/client/presentation/detalhe_servico_cliente_screen.dart)) e pelo dossiê do profissional ([`dossie_servico_profissional_screen.dart`](../app/lib/features/provider/presentation/dossie_servico_profissional_screen.dart)) — o componente [`StructuredClientBriefView`](../app/lib/features/shared/presentation/smart_triage_widgets.dart) exibe blocos visuais separados, destacando **Serviço solicitado** e **Identificado nas imagens** em cartões de leitura rápida.

Enquanto isso, nas listas resumidas de pedidos, [`SmartOrderHeadlineFormatter`](../app/lib/core/ui/duotone_service_icons.dart) remove prefixos como `RESUMO:`, `SERVIÇO SOLICITADO:`, `ANÁLISE DA IMAGEM:`, `LOCAL E EQUIPAMENTO:` e `SINTOMAS:` para gerar manchetes limpas e naturais sem truncamento bruto.

---

## Capítulo 5 — O Salto de Evolução: Da v1 Estruturadora para a v2 Copiloto Diagnóstico

| Dimensão | Versão Inicial (v1) | Versão Atual Aprimorada (v2) |
| :--- | :--- | :--- |
| **Prompt & Raciocínio** | Identidade de estruturação + regras de anti-alucinação | **4 Eixos Multidisciplinares** explícitos + separação rígida entre *fato visível* e *hipótese* |
| **Capacidade de Saída (`index.ts`)** | Campos de resumo, escopo, sintomas, histórico, achados visuais e categoria (`maxOutputTokens` padrão anterior) | Schema expandido para `maxOutputTokens: 2048` com `probable_root_cause`, `estimated_duration_range`, `estimated_complexity`, `probable_materials`, `recommended_tools`, `clarifying_questions`, `confidence_score`, `photo_quality_tip` e `model_used` |
| **Triagem Unificada no App** | Triagem dependia apenas de palavras-chave após a IA preencher o texto | [`SmartTriageService.enrichWithAiBrief`](../app/lib/core/services/smart_triage_service.dart) funde os achados visuais/auditivos da nuvem com a contenção de emergência 60s e posses do cliente |
| **Interatividade na Tela** | Banner estático de sucesso após estruturar | Banner interativo em [`RequestWizardScreen`](../app/lib/features/client/presentation/request_wizard.dart) com `photo_quality_tip` e chips clicáveis de `clarifying_questions` para refinar o pedido em 1 resposta |
| **Cota & Reparos Locais** | Toda troca no rascunho disparava chamada remota | **Cache LRU SHA-256** (16 entradas) + correção fonética e inferência de categoria locais ampliadas |

---

## Capítulo 6 — Mapa Rápido de Arquivos (Onde Mora Cada Responsabilidade)

| Camada | Arquivo | Papel Principal |
| :--- | :--- | :--- |
| **Nuvem / Edge Function** | [`supabase/functions/voice-triage-structurer/index.ts`](../supabase/functions/voice-triage-structurer/index.ts) | Autenticação JWT, CORS, `SYSTEM_PROMPT` 4 eixos, `OFFICIAL_CATEGORIES` (33), `GEMINI_RESPONSE_SCHEMA`, cascata Gemini -> Groq -> OpenAI -> OpenRouter |
| **Orquestração & Privacidade** | [`app/lib/core/services/multimodal_request_ai_service.dart`](../app/lib/core/services/multimodal_request_ai_service.dart) | Preparo de imagens sem EXIF (`ServiceImageAiPreparer`), validação de áudio até 4 MB (`AiAudioAttachment`), PII guard, cache LRU SHA-256 |
| **Modelo Semântico & Fallback** | [`app/lib/core/utils/structured_voice_brief.dart`](../app/lib/core/utils/structured_voice_brief.dart) | `StructuredVoiceBrief`, `AiMaterialHint`, parser reverso `tryParseStructuredText` e `StructuredVoiceBriefEngine` offline |
| **Ponte de Voz / Refino** | [`app/lib/core/services/text_refine_service.dart`](../app/lib/core/services/text_refine_service.dart) | `LanguageToolRefiner` + `StructuredVoiceRefiner` ligando transcrição ao orquestrador multimodal |
| **Triagem Clínica & Segurança** | [`app/lib/core/services/smart_triage_service.dart`](../app/lib/core/services/smart_triage_service.dart) & [`smart_triage_controller.dart`](../app/lib/core/state/smart_triage_controller.dart) | `enrichWithAiBrief` unindo diagnóstico multimodal da nuvem e guia determinístico de contenção em 60s |
| **Captura & Estúdio de Foto** | [`app/lib/core/ui/image_picking.dart`](../app/lib/core/ui/image_picking.dart) | `PhotoContextStudioSheet` com pré-análise automática (`PhotoContextAnalyzer`) que respeita edições do cliente |
| **Experiência de Criação** | [`app/lib/features/client/presentation/request_wizard.dart`](../app/lib/features/client/presentation/request_wizard.dart) & [`voice_dictation.dart`](../app/lib/features/client/presentation/voice_dictation.dart) | Pré-análise antes do áudio, upload de arquivo de áudio, proteção contra sobrescrita, `photoQualityTip` e perguntas clarificadoras interativas |
| **Leitura Cliente & Profissional** | [`smart_triage_widgets.dart`](../app/lib/features/shared/presentation/smart_triage_widgets.dart), [`duotone_service_icons.dart`](../app/lib/core/ui/duotone_service_icons.dart), [`client_job_screen.dart`](../app/lib/features/client/presentation/client_job_screen.dart), [`detalhe_servico_cliente_screen.dart`](../app/lib/features/client/presentation/detalhe_servico_cliente_screen.dart), [`dossie_servico_profissional_screen.dart`](../app/lib/features/provider/presentation/dossie_servico_profissional_screen.dart) | Visualização estruturada (`StructuredClientBriefView`) para ambos os públicos e formatação limpa de manchetes |
| **Suíte de Testes** | [`app/test/multimodal_ai_request_structurer_test.dart`](../app/test/multimodal_ai_request_structurer_test.dart) | Testes unitários e de widget cobrindo parser, EXIF/resize, upload de áudio, pré-análise de foto, cache LRU, `enrichWithAiBrief` e perguntas clarificadoras |

---

## Capítulo 7 — O Selo de Qualidade: O Que Já Foi Verificado e Publicado

Todas as verificações abaixo foram executadas após as últimas alterações de código:

1. **Segredo e Publicação no Supabase (`eisfkemgooqbgqljvwvs`)**:
   - Chave isolada `GEMINI_TRIAGE_API_KEY` confirmada na listagem de segredos do projeto.
   - Edge Function `voice-triage-structurer` publicada via `supabase functions deploy voice-triage-structurer --no-verify-jwt --project-ref eisfkemgooqbgqljvwvs` (`Deployed Functions.`).
   - *Smoke tests* HTTP ao vivo na URL de produção: `OPTIONS` retornou **204** com `Access-Control-Allow-Origin: *`, e `POST` sem autenticação foi bloqueado com **401** (`{"error":"Sessão expirada."}`).
2. **Paridade de Categorias**:
   - Conferência programática confirmou **33/33 categorias idênticas** entre `OFFICIAL_CATEGORIES` (TypeScript) e `kCategories` em [`marketplace_models.dart`](../app/lib/core/models/marketplace_models.dart) (`MISSING: []`, `EXTRA: []`).
3. **Análise Estática Dart (`dart analyze`)**:
   - **0 erros e 0 avisos** (`No issues found!`) nos 14 arquivos Dart modificados e no arquivo de testes.
4. **Bateria Completa de Testes Automatizados (`flutter test`)**:
   - **158 testes aprovados (`All tests passed!`)** em 8 suítes (`multimodal_ai_request_structurer_test.dart`, `voice_structured_brief_and_kyc_v234_test.dart`, `client_flow_widgets_test.dart`, `smart_triage_test.dart`, `design_system_guards_test.dart` — garantindo conformidade com o Design System —, `dossier_test.dart`, `client_history_test.dart` e `ux_client_and_shared_polish_test.dart`).
## Capítulo 8 — Evolução v4 (Remoção Total da Triagem Inteligente Multimodal no Cliente e Ciclo de Áudio Estritamente Pós-Pause em PT-BR Acessível)

Para eliminar definitivamente informações incorretas ou chutes de peças na jornada do **Usuário Cliente** e entregar uma experiência de gravação por voz impecável:

1. **Remoção Completa da Triagem Inteligente Multimodal para o Usuário Cliente:**
   - Todos os componentes de triagem heurística (`SmartTriageTriggerBar`, `SmartTriageCard` e `EmergencyContainmentBanner`) e o consumo de `JobTriageStore` foram removidos integralmente de **todas** as telas do cliente ([`request_wizard.dart`](../app/lib/features/client/presentation/request_wizard.dart), [`order_tracking_screen.dart`](../app/lib/features/client/presentation/order_tracking_screen.dart), [`scheduled_service_screen.dart`](../app/lib/features/shared/presentation/scheduled_service_screen.dart) no ramo `!asProvider` e [`client_job_screen.dart`](../app/lib/features/client/presentation/client_job_screen.dart)).
   - O lado do **Profissional** (`ProviderJobScreen`, `ProviderExecutionScreens`, `DossieServicoProfissionalScreen` e `ScheduledServiceScreen(asProvider: true)` com `ProviderTriageBriefCard`) permanece preservado sem regressões.
   - O renderizador [`StructuredClientBriefView`](../app/lib/features/shared/presentation/smart_triage_widgets.dart) em `compactMode: true` (visão do cliente) exibe apenas o texto do próprio cliente com rótulos cotidianos, omitindo badges especulativos de risco.
2. **Ciclo de Gravação Estritamente Pós-Pause (Zero Escrita ao Vivo) em [`voice_dictation.dart`](../app/lib/features/client/presentation/voice_dictation.dart) e [`audio_capture_service.dart`](../app/lib/core/services/audio_capture_service.dart):**
   - Enquanto o cliente fala no microfone, **nenhum caractere é escrito** em `"O que precisa ser feito?"` (invariante garantida tanto na captura de áudio real `AudioCaptureEngine` quanto no fallback `SpeechEngine`, que acumula em buffer interno sem chamar `_write`).
   - Durante a gravação, o microfone exibe o botão de **Pause** (`Icons.pause_rounded`), onda sonora reativa ao volume real e cronômetro.
   - Somente **após o cliente tocar em Pause**, a gravação encerra, o botão do microfone fica bloqueado contra toques acidentais (`refining == true`) e a IA inicia a análise do áudio.
   - Somente **após a IA finalizar**, o texto reformulado é escrito diretamente em `"O que precisa ser feito?"` (ou oferecido no cartão não-invasivo `_pendingAiBrief` caso o cliente tenha digitado algo durante o processamento), onde o cliente pode **editar livremente** ou **apagar tudo** (cancelando gravação/análise e oferecendo `Desfazer`).
   - A captura multiplataforma valida duração/tamanho mínimo (`AudioClipTooShortException`), lê o `content-type` real e revoga `blob:` URLs na Web ([`audio_clip_loader_web.dart`](../app/lib/core/services/audio_clip_loader_web.dart)) e apaga arquivos temporários imediatamente no mobile ([`audio_clip_loader_io.dart`](../app/lib/core/services/audio_clip_loader_io.dart)).
3. **Excelência Editorial PT-BR na Edge Function [`voice-triage-structurer/index.ts`](../supabase/functions/voice-triage-structurer/index.ts):**
   - O `SYSTEM_PROMPT` e o `GEMINI_RESPONSE_SCHEMA` (com `maxOutputTokens: 3072` e `timeoutMs: 28000` para áudio) produzem `formatted_description` em português do Brasil com pontuação impecável, linguagem simples de fácil entendimento (sem jargões técnicos rebuscados nem cabeçalhos burocráticos em caixa alta), estrutura limpa sem repetições, proibição absoluta de inventar peças/materiais e guarda `audio_intelligible` (`AudioUnintelligibleException`) para áudios vazios ou incompreensíveis.
   - [`StructuredVoiceBrief`](../app/lib/core/utils/structured_voice_brief.dart) e [`SmartOrderHeadlineFormatter`](../app/lib/core/ui/duotone_service_icons.dart) mantêm 100% de retrocompatibilidade tanto com o novo formato natural com tópicos `•` quanto com pedidos legados `RESUMO:`.
