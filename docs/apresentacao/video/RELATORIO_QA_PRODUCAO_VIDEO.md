# Relatório Executivo e Técnico de Produção & Auditoria de QA — Vídeo Oficial Ponta a Ponta do Ecossistema Desperrengue (`v2.41.0+`)

**Data da Auditoria:** `2026-12-04`  
**Versão Auditada do App:** `2.41.0+239921600` ([pubspec.yaml](file:///c:/00_Desperrengue/app/pubspec.yaml))  
**Resolução Master / Framerate / Duração:** `1920x1080` (`Full HD 16:9`) · `60 FPS` · `21.236 quadros` (`05m 53,95s` / `353,95 s` — superando com folga o mínimo obrigatório de `180,00 s`)  
**Conformidade com a Regra Zero:** **100% aprovado** — **86 telas reais** renderizadas nativamente pelo motor Flutter `3.47.5` (`1170x2532` Retina `3.0x`), zero "UI fake" em HTML/CSS/SVG, zero bytes adicionados ao APK/PWA de produção.

---

## 1. Pacote Oficial de Entregáveis (`docs/apresentacao/video/`)

| # | Arquivo Entregável | Perfil Técnico Auditado (`ffprobe` + `loudnorm`) | Tamanho | Status |
| :---: | :--- | :--- | :---: | :---: |
| **1** | [Desperrengue_Apresentacao_Completa_1080p60.mp4](file:///c:/00_Desperrengue/docs/apresentacao/video/Desperrengue_Apresentacao_Completa_1080p60.mp4) | **Master 1080p60** com legendas PT-BR integradas (`y=984`) · `H.264 (High)` · `yuv420p` · `60 fps` · `AAC 48 kHz Estéreo` (`-14,03 LUFS / -1,46 dBTP`) · `353,95 s` · `+faststart` | `48,02 MB` | **APROVADO** |
| **2** | [Desperrengue_Apresentacao_Completa_Clean_1080p60.mp4](file:///c:/00_Desperrengue/docs/apresentacao/video/Desperrengue_Apresentacao_Completa_Clean_1080p60.mp4) | **Clean 1080p60** sem legendas queimadas na imagem · `H.264 (High)` · `yuv420p` · `60 fps` · `AAC 48 kHz Estéreo` (`-14,03 LUFS / -1,46 dBTP`) · `353,93 s` · `+faststart` | `46,71 MB` | **APROVADO** |
| **3** | [Desperrengue_Apresentacao_Completa.srt](file:///c:/00_Desperrengue/docs/apresentacao/video/Desperrengue_Apresentacao_Completa.srt) | Legendas sincronizadas ao milissegundo em Português (`UTF-8`, `96` blocos temporais de `00:00:00,250` a `00:05:49,577`, zero vazamento de tokens fonéticos) | `9,8 KB` | **APROVADO** |
| **4** | [Desperrengue_Apresentacao_WhatsApp_720p.mp4](file:///c:/00_Desperrengue/docs/apresentacao/video/Desperrengue_Apresentacao_WhatsApp_720p.mp4) | **Compacta 720p30** otimizada para envio imediato em WhatsApp/Telegram (`< 25 MB`) · `H.264 (High)` · `yuv420p` · `30 fps` · `AAC 48 kHz Estéreo` (`-14,06 LUFS / -1,36 dBTP`) · `353,97 s` · `+faststart` | `12,16 MB` | **APROVADO** |
| **5** | [RELATORIO_QA_PRODUCAO_VIDEO.md](file:///c:/00_Desperrengue/docs/apresentacao/video/RELATORIO_QA_PRODUCAO_VIDEO.md) | Dossiê executivo e técnico dos 6 Quality Gates (`Gate 0` a `Gate 5`), telemetria `ffprobe`/`loudnorm` e rastreabilidade `1:1` | — | **APROVADO** |

---

## 2. Dossiê Canônico de Continuidade Narrativa e Matemática (`OS #DSP-8F42A`)

Todas as **22 cenas** e **86 telas reais** compartilham uma única história contínua, humana e matematicamente exata até o centavo (zero PII de cidadãos reais):

- **Cliente (Smartphone Esquerdo · Aura Turquesa Guardião `#0F766E` / `#2DD4BF`):**
  - **Mariana Silva** (`mariana.silva@email.com` · `(35) 99812-4410` · CPF fictício Módulo 11 válido `529.982.247-25` exibido com máscara LGPD `***.982.247-**`)
  - **Endereço Real (protegido até `00h00` do dia do serviço):** `Rua das Acácias, 245 - Apto 302, Jardim dos Estados, Poços de Caldas - MG` (`CEP 37701-042`)
  - **Endereço Público sob `Geo-Privacy Lock` (`HMAC-SHA256`):** `Jardim dos Estados • Poços de Caldas - MG` (círculo aproximado `500–800 m`; rua, número e apto 100% ocultos)
- **Profissional (Smartphone Direito · Aura Azul Safira `#1B3A78` / `#60A5FA`):**
  - **Carlos Eduardo Mendes** (`Eletricista Residencial · NR-10 / MEI` · `Poços de Caldas - MG` · Raio `15 km` · Nota `4,9 ★` · `342` serviços concluídos · Selos *Super Profissional*, *Sempre Pontual*, *Mestre da Organização*, *Preço Honesto*)
- **Ordem de Serviço (`OS #DSP-8F42A`) & Invariante Contábil `Smart Split` (`BIGINT` centavos):**
  - **Serviço:** `Trocar disjuntor bipolar 40A e revisar quadro de distribuição` · Agendado para `15/12/2026 às 09h00` (com demonstração complementar do modo **Radar SOS de Emergência**)
  - **Carteira A — Mão de Obra (`labor_amount`):** `R$ 300,00` → Taxa Operacional `13,5%` (`R$ 40,50`) + Reserva Atuarial de Garantia `1,5%` (`R$ 4,50` em `warranty_pool_ledger` WORM) = `R$ 45,00` (`15,0%`) → **Líquido Mão de Obra = `R$ 255,00` (`85,0%`)**
  - **Carteira B — Peças e Materiais com NFC-e de 44 dígitos (`materials_amount`):** `R$ 200,00` (`ELETROCALDAS MATERIAIS ELETRICOS LTDA`, `CNPJ 11.222.333/0001-81`, `NFC-e nº 000.048.291 Série 001`, chave Módulo 11 `3126 1211 2223 3300 0181 6500 1000 0482 9111 2345 6780`) → **Taxa `0,0%` (`R$ 0,00`)** → **Reembolso Integral = `R$ 200,00` (`100,0%`)**
  - **Total Retido em Custódia (`Smart Escrow LOCKED_100`):** **`R$ 500,00`**
  - **Valor Líquido Total Creditado ao Profissional:** **`R$ 455,00`** (`91,0%` do GMV; economia direta de **`+ R$ 30,00`** frente a plataformas que taxam peças em `15%`)
  - **PIN Presencial de Liberação:** **`4 8 2 9`** (digitação completa `0 → 1 → 2 → 3 → 4` sincronizada à locução + proteção silenciosa de **PIN Invertido Anti-Coação `FROZEN_UNDER_DURESS`** da `v2.41.0`)

---

## 3. Auditoria Empírica dos 6 Quality Gates Obrigatórios (`Gate 0` a `Gate 5`)

### [x] GATE 0 — Compilação Limpa & Sincronização de Pré-Voo `v2.41.0+`
- **Substituição de contratos legados:** removida qualquer referência a `speech_service.dart`, sincronizando o harness [capture_showcase_screens_test.dart](file:///c:/00_Desperrengue/video_studio/flutter_capture_harness/capture_showcase_screens_test.dart) com [audio_capture_service.dart](file:///c:/00_Desperrengue/app/lib/core/services/audio_capture_service.dart) (`AudioCaptureEngine` com teto defensivo de `180s`), [voice_dictation.dart](file:///c:/00_Desperrengue/app/lib/features/client/presentation/voice_dictation.dart), [order_tracking_screen.dart](file:///c:/00_Desperrengue/app/lib/features/client/presentation/order_tracking_screen.dart) e tipografia acessível `WCAG >= 14 sp`.
- **Indicadores formais `v2.41.0` verificados e refletidos no vídeo:** `2.852` testes Flutter em `99` suítes, `68` testes Python KYC, `45` migrações SQL idempotentes (`18` suítes SQL) e `14` Edge Functions Deno.
- **Análise estática (`flutter analyze` em `c:\00_Desperrengue\app`):** **`No issues found!`** (`0` erros, `0` warnings).

### [x] GATE 1 — Paridade Matemática, Contábil e Cromática
- **Verificador automatizado ([post_render_qa_and_variants.py](file:///c:/00_Desperrengue/video_studio/scripts/post_render_qa_and_variants.py)):** `14 / 14` asserções aprovadas em [final_video_qa_summary.json](file:///c:/00_Desperrengue/video_studio/final_video_qa_summary.json):
  - Presença exata de `v2.41.0`, `Mariana Silva`, CPF mascarado `***.982.247-**`, `Carlos Eduardo`, `Poços de Caldas - MG`, `#DSP-8F42A`, agenda canônica `15/12/2026 às 09:00` (sem regressão para `05/12`), `R$ 300,00 + R$ 200,00 = R$ 500,00 -> R$ 455,00` (`+ R$ 30,00`), sequência completa do PIN `4829` (`0..4` dígitos + `quatro, oito, dois, nove` no áudio e `.srt`), métricas formais `v2.41.0` e paridade `100%` com `capture_manifest.json`.
  - Paleta **Santuário Turquesa Guardião** (`#0F766E` / `#2DD4BF`), **Azul Safira** (`#1B3A78` / `#60A5FA`), **Esmeralda Fiduciário** (`#127E50` / `#34D399`) e **Obsidian & Ouro 24k CEO** (`#07090D` / `#F59E0B`), com **zero ocorrências** do laranja legado (`#A83E06` / `#FF6B00`).

### [x] GATE 2 — Fidelidade Pixel-Perfect das Telas Reais Flutter (`1170x2532` Retina `3.0x`)
- **Manifesto e Relatório QA:** [capture_manifest.json](file:///c:/00_Desperrengue/video_studio/public/screens/capture_manifest.json) e [gate2_screens_qa.json](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/gate2_screens_qa.json).
- **Métricas empíricas:**
  - **Telas nativas capturadas:** `86 / 86` PNGs em resolução exata `1170x2532` (`390x844 @ 3.0x`).
  - **Overflows de layout (`RenderFlex`):** **`0`** em todas as 86 telas.
  - **Densidade visual (`stddev`):** `100%` com `stddev >= 6.0` (zero telas pretas/vazias), fontes `PlusJakartaSans`, `Inter` e `MaterialIcons` carregadas nativamente (zero glifos ausentes/*tofu*), preview real de câmera (`_StudioCameraPlatform`) nos modais de *Active Liveness* e *Scanner ID-1*, fotos reais decodificadas em `InstantImageCacheEngine` (aferição `14,2 A`, cupom `NFC-e` `EletroCaldas` de `R$ 200,00` e CNH demo Frente/Verso) e tiles reais OpenStreetMap de Poços de Caldas.
- **Pranchas inspecionadas visualmente (`6/6`):**
  - [screens_sheet_01.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/screens_sheet_01.png) · [screens_sheet_02.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/screens_sheet_02.png) · [screens_sheet_03.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/screens_sheet_03.png) · [screens_sheet_04.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/screens_sheet_04.png) · [screens_sheet_05.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/screens_sheet_05.png) · [screens_sheet_06.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/screens_sheet_06.png).

### [x] GATE 3 — Qualidade Broadcast de Áudio (`EBU R128`) & Duração Mínima (`>= 180,0 s`)
- **Relatório `loudnorm` ([audio_qa_report.json](file:///c:/00_Desperrengue/video_studio/audio_qa_report.json) & [final_video_qa_summary.json](file:///c:/00_Desperrengue/video_studio/final_video_qa_summary.json)):**
  - **Duração total medida (`ffprobe`):** **`353,95 s` (`05m 53,95s`)** — estritamente `>= 180,00 s`.
  - **Loudness Integrado no Master WAV (`master_mix.wav`):** **`-14,02 LUFS`** / **`-1,50 dBTP`** (`LRA: 3,60 LU`).
  - **Loudness Integrado pós-codificação AAC nos MP4 finais:** **`-14,03 LUFS / -1,46 dBTP`** (Master & Clean `1080p60`) e **`-14,06 LUFS / -1,36 dBTP`** (WhatsApp `720p30`) — cravados no alvo `-14,0 ± 1,0 LUFS` e estritamente `<= -1,0 dBTP`.
  - **Sincronia A/V (`|dur_video - dur_audio|`):** `0,0170 s` (Master), `0,0353 s` (Clean) e `0,0257 s` (WhatsApp) — muito abaixo do limite `<= 0,150 s`.

### [x] GATE 4 — Conformidade `ffprobe`, `+faststart` e Inspeção Pós-Render Quadro a Quadro
- **Resumo auditado ([final_video_qa_summary.json](file:///c:/00_Desperrengue/video_studio/final_video_qa_summary.json)):**

| Parâmetro `ffprobe` / `loudnorm` | Master `1080p60` | Clean `1080p60` | WhatsApp `720p30` | Critério Exigido |
| :--- | :---: | :---: | :---: | :---: |
| **Resolução** | `1920x1080` | `1920x1080` | `1280x720` | `1920x1080` / `1280x720` |
| **Codec / Profile** | `h264 (High)` | `h264 (High)` | `h264 (High)` | `h264 (High)` |
| **Pixel Format** | `yuv420p` | `yuv420p` | `yuv420p` | `yuv420p` |
| **Framerate** | `60 fps` | `60 fps` | `30 fps` | `60 fps` / `30 fps` |
| **Áudio** | `aac 48000Hz 2ch` | `aac 48000Hz 2ch` | `aac 48000Hz 2ch` | `aac 48000 Hz stereo` |
| **Loudness / True Peak** | `-14,03 LUFS / -1,46 dBTP` | `-14,03 LUFS / -1,46 dBTP` | `-14,06 LUFS / -1,36 dBTP` | `-14 ± 1 LUFS / <= -1,0 dBTP` |
| **Duração (`>= 180,0 s`)** | `353,95 s` | `353,93 s` | `353,97 s` | `>= 180,00 s` |
| **Delta A/V (`<= 0,15 s`)** | `0,0170 s` | `0,0353 s` | `0,0257 s` | `<= 0,150 s` |
| **Átomo `moov` no início (`+faststart`)** | `True` (primeiros `64 KB`) | `True` (primeiros `64 KB`) | `True` (primeiros `64 KB`) | `True` |
| **Tamanho Final** | `48,02 MB` | `46,71 MB` | `12,16 MB` | WhatsApp `< 25,0 MB` |

- **Inspeção visual pós-renderização quadro a quadro (`S01_peak.png` .. `S22_peak.png` + `S22_closing_card.png`):**
  - [video_post_render_sheet_01.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/video_post_render_sheet_01.png) (`S01` a `S12`)
  - [video_post_render_sheet_02.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/video_post_render_sheet_02.png) (`S13` a `S22` + `CLOSING`)
  - Quadros de pico auditados em alta resolução ([S04_peak.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/rendered_scene_peaks/S04_peak.png), [S07_peak.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/rendered_scene_peaks/S07_peak.png), [S14_peak.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/rendered_scene_peaks/S14_peak.png), [S16_peak.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/rendered_scene_peaks/S16_peak.png), [S19_peak.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/rendered_scene_peaks/S19_peak.png), [S20_peak.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/rendered_scene_peaks/S20_peak.png), [S21_peak.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/rendered_scene_peaks/S21_peak.png), [S22_peak.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/rendered_scene_peaks/S22_peak.png) e [S22_closing_card.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/rendered_scene_peaks/S22_closing_card.png)): zero corte de texto, varredura *dark wipe* 60 FPS limpa em `S21`, zero sobreposição de legendas nos celulares (faixa `y=984` abaixo da zona segura `bottom: 76px`) e Card Institucional Final `100%` opaco (`#05080F`) sem legendas residuais.

### [x] GATE 5 — Regressão Zero no Repositório de Produção
- **Isolamento estrito:** Todo o pipeline audiovisual opera exclusivamente em `c:\00_Desperrengue\video_studio\`, com `0` arquivos temporários dentro de `app/test/` ou `app/lib/`.
- **Execução verde das suítes de contrato:**
  - `pytest kyc_engine/tests/`: **`68 passed`** (`100%` verde em `11,13 s`).
  - `flutter analyze` em `app/`: **`No issues found!`** (`11,9 s`).
  - Suítes críticas de contrato Flutter (`eng_static_guards_test.dart`, `onda4_product_ceo_and_audio_cap_test.dart`, `design_system/app_tokens_type_motion_test.dart`, `ceo_common_marketplace_coexistence_test.dart`): **`65 passed, 0 failed`**.

---

## 4. Tabela de Rastreabilidade `Cena ↔ Tempo ↔ Telas Reais ↔ Arquivos Dart/SQL/Edge`

| Cena | Janela (`s`) | Ato / Palco | Telas Reais Flutter (`public/screens/*.png`) | Arquivos-Fonte Reais (`app/lib/**` & `supabase/**`) |
| :---: | :---: | :--- | :--- | :--- |
| **S01** | `0,0 – 15,6` | Ato 0 · `hero_brand` | `00_splash_1`, `00_splash_2`, `00_login` | `features/boot/animated_splash_screen.dart`, `features/auth/presentation/login_screen.dart` |
| **S02** | `15,6 – 30,1` | Ato 1 · `single_left_info` | `01_signup_form`, `01_signup_otp`, `01_cinema_1`, `01_cinema_3`, `01_role_select_mariana` | `cadastro_dados_basicos.dart`, `existing_account_sheets.dart`, `cadastro_verificacao_otp.dart`, `desperrengue_welcome_cinema_screen.dart`, `role_selection_screen.dart` |
| **S03** | `30,1 – 46,5` | Ato 1 · `single_left_info` | `01_kyc_step1_dados`, `01_kyc_step2_endereco`, `01_kyc_step3_liveness_red`, `01_kyc_step3_liveness_green` | `client_setup_screen.dart`, `person_name_formatter.dart`, `address_form.dart`, `active_liveness_fullscreen_modal.dart` |
| **S04** | `46,5 – 61,5` | Ato 1 · `single_left_info` | `01_kyc_step4_scanner_red`, `01_kyc_step4_scanner_green`, `01_kyc_step4_scanner_back_green`, `01_kyc_step5_ocr_review`, `01_kyc_step6_pf_check`, `01_verify_email_gate`, `01_account_activated_mariana` | `document_guided_scanner_modal.dart`, `document_ocr_review_step.dart`, `criminal_background_check_step.dart`, `verify_approval_email_screen.dart`, `account_activated_welcome_screen.dart`, `kyc-argon-vision-gate/index.ts` |
| **S05** | `61,5 – 78,5` | Ato 1 · `single_left_info` | `01_role_select_carlos_dual`, `01_provider_terms_mandate`, `01_provider_setup_profile`, `01_provider_setup_ready` | `role_selection_screen.dart`, `role_terms_acceptance_screen.dart`, `provider_profile_screens.dart`, `provider_portfolio_widgets.dart` |
| **S06** | `78,5 – 91,6` | Ato 2 · `single_left_info` | `02_client_home_top`, `02_client_categories_33` | `client_shell.dart`, `client_atmosphere.dart`, `category_picker.dart`, `duotone_service_icons.dart` |
| **S07** | `91,6 – 110,1` | Ato 2 · `single_left_info` | `02_wizard_step0_category`, `02_wizard_step1_multimodal`, `02_smart_triage_60s`, `02_wizard_step2_schedule`, `02_wizard_step3_summary`, `02_emergency_radar_bonus`, `02_published_overlay` | `request_wizard.dart`, `voice_dictation.dart`, `audio_capture_service.dart`, `smart_triage_widgets.dart`, `published_overlay.dart`, `voice-triage-structurer/index.ts` |
| **S08** | `110,1 – 128,3` | Ato 3 · `dual_sync` | `03_client_waiting_empty` ‖ `03_provider_dashboard`, `03_provider_geolock_open`, `03_provider_emergency_accept` | `client_job_screen.dart`, `provider_shell.dart`, `geo_privacy_widgets.dart`, `provider_job_screen.dart` (`EmergencyDecisionScreen`) |
| **S09** | `128,3 – 143,1` | Ato 3 · `dual_sync` | `03_client_waiting_empty` ‖ `03_provider_quote_top`, `03_provider_quote_filled`, `03_provider_awaiting_client` | `provider_job_screen.dart` (`QuoteFormScreen`, `AwaitingResponseScreen`) |
| **S10** | `143,1 – 156,9` | Ato 4 · `dual_sync` | `04_client_waiting_3_quotes`, `04_provider_public_profile`, `04_quote_received_detail` ‖ `03_provider_awaiting_client` | `client_job_screen.dart`, `provider_public_profile_screen.dart` |
| **S11** | `156,9 – 172,9` | Ato 4 · `dual_sync` | `04_client_payment_escrow`, `04_client_wallet_escrow`, `04_scheduled_future_client`, `04_chat_alignment` ‖ `04_scheduled_future_provider`, `04_chat_alignment` | `client_job_screen.dart`, `carteira_cliente_screen.dart`, `scheduled_service_screen.dart`, `chat_screen.dart`, `20261204160000_ledger_clawback_worm_checkout_and_gate_fixes.sql` |
| **S12** | `172,9 – 187,0` | Ato 5 · `dual_sync` | `05_live_map_en_route` ‖ `05_geolock_serviceday_unlocked`, `05_live_location_sheet_provider` | `order_live_map_modal_screen.dart`, `geo_privacy_widgets.dart`, `live_location_map.dart` |
| **S13** | `187,1 – 203,6` | Ato 5 · `dual_sync` | `05_live_map_en_route` ‖ `05_scheduled_today_provider_ready`, `05_execution_top_checkin`, `05_execution_forensic_checkin` | `scheduled_service_screen.dart`, `provider_execution_screens.dart`, `forensic_photo_service.dart` |
| **S14** | `203,6 – 220,1` | Ato 6 · `single_left_info` | `06_material_nfce_capture`, `06_smart_split_card_complete` | `material_receipt_capture_screen.dart`, `fintech_warranty_widgets.dart`, `sefaz-nfe-auditor/index.ts` |
| **S15** | `220,1 – 237,8` | Ato 6 · `single_left_info` | `06_execution_forensic_checkout`, `06_warranty_intro`, `06_evidence_checklist_0_4`, `06_evidence_checklist_2_4`, `06_evidence_checklist_4_4` | `provider_execution_screens.dart` (`ServiceExecutionScreen` Check-Out, `WarrantyIntroScreen`, `EvidenceChecklistScreen`) |
| **S16** | `237,8 – 256,0` | Ato 6 · `dual_sync` | `06_client_tracking_pin_4829`, `06_client_completion_celebration` ‖ `06_provider_pin_0`, `06_provider_pin_1`, `06_provider_pin_2`, `06_provider_pin_3`, `06_provider_pin_4`, `06_provider_paid_celebration` | `order_tracking_screen.dart`, `completion_screens.dart`, `provider_execution_screens.dart` (`complete_job_with_pin` + `FROZEN_UNDER_DURESS`) |
| **S17** | `256,0 – 274,5` | Ato 7 · `single_left_info` | `07_provider_wallet_credited`, `07_provider_pix_withdraw` | `wallet_tab.dart`, `pix_withdraw_screen.dart`, `asaas-pix-bridge/index.ts` (`Same-Holder CPF PIX Lock`) |
| **S18** | `274,5 – 291,0` | Ato 7 · `dual_sync` | `07_client_rating_5stars`, `07_client_rating_blind_sent` ‖ `07_provider_rate_client_5stars`, `07_reviews_revealed_badges` | `completion_screens.dart`, `provider_execution_screens.dart`, `review_widgets.dart` |
| **S19** | `291,0 – 307,6` | Ato 8 · `dual_sync` | `08_abnt_property_passport`, `08_abnt_passport_pdf_preview`, `08_client_dossier_completed` ‖ `08_provider_dossier_lgpd_closed` | `fintech_warranty_widgets.dart` (`showPassportPreviewDialog`), `detalhe_servico_cliente_screen.dart`, `dossie_servico_profissional_screen.dart` |
| **S20** | `307,6 – 321,7` | Ato 8 · `single_left_info` | `08_orders_tab_4th_mediation`, `08_warranty_3layers_forensic`, `08_warranty_forensic_comparator` | `client_orders_tab.dart`, `fintech_warranty_widgets.dart` (`ForensicSplitViewComparator`), `warranty_escrow_service.dart` |
| **S21** | `321,7 – 334,1` | Ato 8 · `dark_wipe` | `02_client_home_top`, `08_dark_client_home` ‖ `07_provider_wallet_credited`, `08_dark_provider_wallet` | `app_tokens.dart`, `app_theme.dart`, `client_shell.dart`, `wallet_tab.dart` |
| **S22** | `334,1 – 353,9` | Epílogo · `hero_epilogue` | `08_ceo_cockpit_live`, `08_ceo_treasury_cpc47`, `08_ceo_slu_4_4_semaphore` + Card Institucional Final (`#05080F` 100% opaco) | `founder_cockpit_screen.dart`, `founder_treasury_and_slu_widgets.dart`, `ceo-treasury-authority/index.ts` |

---

## 5. Reprodutibilidade Determinística do Estúdio (`video_studio/`)

1. **Ativos Cartográficos OSM, Cupom NFC-e & CNH Demo:** `python c:\00_Desperrengue\video_studio\scripts\build_map_and_doc_assets.py`
2. **Captura Headless Retina `3.0x` (`86` telas Flutter `1170x2532`):** copiar temporariamente `video_studio/flutter_capture_harness/capture_showcase_screens_test.dart` para `app/test/_video_capture_tmp/`, executar `C:\01_flutter_dev\flutter\bin\flutter.bat test test/_video_capture_tmp/capture_showcase_screens_test.dart`, remover `app/test/_video_capture_tmp/` e validar com `python c:\00_Desperrengue\video_studio\scripts\verify_captured_screens.py`
3. **Áudio Broadcast (`edge-tts` + SFX 48 kHz + BGM + EBU R128 `-14 LUFS` + `.srt`):** `python c:\00_Desperrengue\video_studio\scripts\build_audio_and_timeline.py`
4. **Renderização 1080p60 (Remotion 4 + NVENC/x264) + Master + Clean + WhatsApp 720p30 + Gates QA:** `powershell -ExecutionPolicy Bypass -File c:\00_Desperrengue\video_studio\scripts\render_all_deliverables.ps1`
