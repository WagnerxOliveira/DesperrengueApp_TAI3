# Engenharia de Release, Empacotamento Android/iOS e Publicação na Google Play Store — Desperrengue (`v2.41.0`)

> **Classificação Epistemológica:** Tratado de Engenharia de *Release*, Geometria de Ícones Adaptativos, Otimização de Binários AOT e Conformidade Regulatória de Lojas de Aplicativos  
> **Padrões de Referência:** Google Play Console Policy · Android Adaptive Icons Specification (`API 26+` / `compileSdk 37` · `targetSdk 36`) · Apple Human Interface Guidelines · LGPD (Lei nº 13.709/2018, Arts. 11 e 18)  
> **Implementação Auditada:** [`app/pubspec.yaml`](../app/pubspec.yaml) · [`app/web/manifest.json`](../app/web/manifest.json) · [`app/assets/icons/app_icon_raw.png`](../app/assets/icons/app_icon_raw.png)

---

## 1. Pipeline de Compilação AOT, Assinatura Criptográfica e Distribuição

O ciclo de geração de binários de produção do **Desperrengue** é totalmente automatizado via GitHub Actions (`.github/workflows/`) e reproduzível localmente, gerando tanto o pacote **Android App Bundle (`.aab`)** para a Google Play Store quanto o instalador universal **APK Público Ofuscado (`.apk`)**, mantendo o binário administrativo **Desperrengue CEO** isolado como artefato privado autenticado (`DIV-13`), além do pacote **Web PWA** com *cache-busting* determinístico.

```mermaid
flowchart LR
    classDef src fill:#0F172A,stroke:#38BDF8,stroke-width:2px,color:#F8FAFC;
    classDef gate fill:#064E3B,stroke:#10B981,stroke-width:2px,color:#ECFDF5;
    classDef out fill:#31102F,stroke:#F43F5E,stroke-width:2px,color:#FFF1F2;

    A["Código-Fonte (main)<br/>Versão Semântica: 2.41.0+239921600"]:::src --> B["Quality Gate Obrigatório<br/>Postgres 17 + Deno Check (14 Fns)<br/>+ Flutter Analyze/Tests + Pytest (68)"]:::gate
    B --> C["Compilação AOT & Tree-Shaking<br/>R8 / ProGuard + Dart Obfuscation"]:::gate
    C --> D1["Android App Bundle (.aab)<br/>Google Play Console"]:::out
    C --> D2["APK Público Assinado (.apk)<br/>GitHub Releases (Sem APK CEO)"]:::out
    C --> D3["Build Web PWA (WCAG 1.4.4)<br/>GitHub Pages + Service Worker"]:::out
```

---

## 2. Engenharia Matemática do Ícone Adaptativo (*Safe-Zone* de $57\%\text{–}66\%$)

Em lançadores modernos do sistema Android (como Samsung *One UI Home*, Pixel Launcher e Motorola MyUX), os ícones de aplicativos são compostos por duas camadas de $108 \times 108\text{ dp}$ (`background` e `foreground`) sobre as quais o sistema operacional aplica uma máscara dinâmica (*squircle*, círculo, gota ou quadrado arredondado) que **recorta as bordas externas** até um diâmetro visível de $72 \times 72\text{ dp}$, reservando apenas o círculo central de **$66 \times 66\text{ dp}$ ($61,1\%$ a $66,0\%$ da tela total)** como **Zona de Segurança Absoluta (*Safe-Zone*)**.

Para erradicar qualquer distorção, borramento ou corte de bordas, o ícone mestre do **Desperrengue** ([`app/assets/icons/app_icon_raw.png`](../app/assets/icons/app_icon_raw.png)) é sintetizado matematicamente em alta resolução ($1024 \times 1024\text{ px}$ com *supersampling* $2\times$ a partir de $2048 \times 2048\text{ px}$):

1. **Geometria Simbólica:** Monograma **"D"** reverso em platina escovada tridimensional integrado a uma chave mecânica de precisão no espaço negativo e um selo de verificação (*checkmark*) em bronze/cobre metálico (`#F97316` $\to$ `#D97706`).
2. **Enquadramento Estrito na *Safe-Zone*:** Todo o brasão metálico está inscrito em uma caixa delimitadora central de **$57\%$ da dimensão total** ($584 \times 584\text{ px}$ dentro de $1024 \times 1024\text{ px}$), garantindo folga periférica uniforme de $21,5\%$ em cada extremidade sobre o fundo contínuo *Obsidian Slate* (`#0B0F19`).
3. **Preservação da Identidade Interna:** O ícone metálico "D" é exclusivo das interfaces de sistema operacional (*launcher*, *splash screen* nativa e ícones PWA `192px`/`512px`/`maskable`); dentro da interface do aplicativo, preserva-se a animação vetorial da casa residencial.

```
┌──────────────────────────────────────────────────────────────────────┐
│            MATRIZ DE ÍCONES DE PRODUÇÃO (ANDROID / iOS / PWA)        │
├──────────────────────────────────┬─────────────────┬─────────────────┤
│ Caminho do Artefato no Projeto   │ Resolução Exata │ Escopo de Uso   │
├──────────────────────────────────┼─────────────────┼─────────────────┤
│ assets/icons/app_icon_raw.png    │ 1024 x 1024 px  │ Master Source   │
│ mipmap-xxxhdpi/ic_launcher.png   │  192 x  192 px  │ Android Legacy  │
│ drawable-xxxhdpi/ic_launcher_fg  │  432 x  432 px  │ Adaptive Layer  │
│ ios/Runner/Assets.xcassets (1024)│ 1024 x 1024 px  │ Apple App Store │
│ web/icons/Icon-512.png           │  512 x  512 px  │ PWA Home Screen │
│ web/icons/Icon-maskable-512.png  │  512 x  512 px  │ Android PWA     │
└──────────────────────────────────┴─────────────────┴─────────────────┘
```

---

## 3. Conformidade com o Formulário de Segurança de Dados (*Google Play Data Safety*) e LGPD (Art. 11)

A publicação de aplicativos que operam custódia financeira e verificação de identidade civil exige transparência estrita no formulário **Data Safety** da Google Play Console e na **App Privacy** da Apple App Store:

| Categoria de Dado Sensível | Coletado / Processado | Compartilhado com Terceiros? | Finalidade Legal e Arquitetura de Proteção (LGPD) |
| :--- | :--- | :---: | :--- |
| **Documento Oficial (CNH / CIN / RG), Selfie de Prova de Vida e CPF (`KYC`)** | **Sim (Upload Cifrado TLS 1.3 + AES-256 em Repouso)** | **Operador Cloud de OCR (Sem Retenção / Sem Treino)** | A prova de vida ativa (EAR, Yaw, $YCbCr$) e o OCR primário ocorrem *on-device* (`Isolate.run`), seguidos de upload cifrado das imagens higienizadas (sem EXIF/GPS) do documento oficial (frente/verso) e da selfie de prova de vida ao bucket privado `kyc-documents` sob RLS estrito (acesso exclusivo da conta titular e auditoria antifraude). Quando acionado o portão assistido `kyc-argon-vision-gate` (Google Gemini Vision API paga), os bytes trafegam sem retenção para treino. O CPF é indexado no banco via `HMAC-SHA256` com *pepper* secreto no Supabase Vault (`private.compute_cpf_hash`). |
| **Áudio e Fotos do Pedido (Copiloto IA Multimodal)** | **Sim (Higienizado e Sem Uso para Treino de IA)** | **Operadores de IA (Zero Treinamento)** | Fotos do problema ($\le 1024\text{ px}$, EXIF/GPS 100% expurgados via `sanitizeForUpload`) e áudio de voz (limite rígido de $180\text{ s}$ em `PlatformAudioCaptureEngine`) são processados pela Edge Function `voice-triage-structurer` sob política contratual de **zero uso para treinamento de modelos** (`data_collection: "deny"` / Tier pago API) e revisão gramatical com CPF/e-mail/telefone mascarados. |
| **Localização Geográfica Precisa (`GPS`)** | **Sim (Apenas em Uso / Foreground)** | **Não ($0\%$)** | Utilizada exclusivamente para despacho geoespacial $O(\log N + K)$ de prestadores próximos e validação forense de *check-in*/*check-out* ($\le 150\text{ m}$, bloqueio anti-Mock GPS), protegida pela Trava Temporal de Privacidade (`HMAC-SHA256`). |
| **Fotos de Evidência de Serviço (`Before/After`) e Notas Fiscais** | **Sim (Câmera Ao Vivo + `dHash` 64-bit)** | **Consulta Pública SEFAZ (Apenas Chave 44 Dígitos)** | Capturadas obrigatoriamente pela câmera física (`ImageSource.camera`), higienizadas sem EXIF bruto e vinculadas ao `dHash` perceptual ($\text{Hamming} \ge 5$), ao Passaporte Oficial do Imóvel (`ABNT NBR 5674`) e à auditoria de chave NF-e (`sefaz-nfe-auditor`). |
| **Exclusão de Conta, Bucket KYC e Dados pelo Titular (In-App + URL Web Pública)** | **Autoatendimento *In-App* e Web (`Art. 18 LGPD`)** | — | O titular dispõe de exclusão imediata dentro do app (*Perfil -> Excluir Conta*) **e** via URL pública obrigatória da Google Play / App Store (`https://desperrengue.com.br/excluir-conta` integrada à Edge Function `excluir-conta` e RPC `purge_account`), com emissão opcional do Dossiê PDF de Despedida e expurgo integral de credenciais e objetos em `kyc-documents` (preservando apenas lançamentos fiscais/WORM anonimizados pelo prazo legal do CTN Art. 173). |

---

## 4. Comandos de Compilação de Produção (*Release Build*)

### 4.1. Geração do Android App Bundle (`.aab`) Público para Google Play Store
```bash
cd app
flutter build appbundle --release \
  --dart-define=APP_VARIANT=public \
  --dart-define=PIX_SANDBOX=false \
  --obfuscate \
  --split-debug-info=build/app/outputs/symbols \
  --dart-define=SUPABASE_URL=https://seu-projeto.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_sua_chave
```

### 4.2. Geração do APK Universal Público (`.apk`) para Homologação Direta
```bash
cd app
flutter build apk --release \
  --dart-define=APP_VARIANT=public \
  --dart-define=PIX_SANDBOX=false \
  --obfuscate \
  --split-debug-info=build/public-symbols \
  --dart-define=SUPABASE_URL=https://seu-projeto.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_sua_chave
```
