# Relatório de Engenharia, Produção e Auditoria de QA — Vídeo Oficial de Apresentação do Ecossistema Desperrengue (`v2.40.0`)

**Data da Auditoria:** `2026-11-30`  
**Versão Auditada do App:** `2.40.0+239921500` ([pubspec.yaml](file:///c:/00_Desperrengue/app/pubspec.yaml))  
**Resolução Master / Framerate / Duração:** `1920x1080` (`Full HD 16:9`) · `60 FPS` · `19.484 quadros` (`05m 24,73s` / `324,73 s`)  
**Conformidade com a Regra Zero:** **100% aprovado** — **76 telas reais** renderizadas nativamente pelo motor Flutter (`1170x2532` Retina `3.0x`), zero "UI fake" em HTML/CSS, zero bytes adicionados ao APK/PWA de produção.

---

## 1. Pacote Oficial de Entregáveis (`docs/apresentacao/video/`)

| # | Arquivo Entregável | Perfil Técnico Auditado (`ffprobe`) | Tamanho | Status |
| :--- | :--- | :--- | :---: | :---: |
| **1** | [Desperrengue_Apresentacao_Completa_1080p60.mp4](file:///c:/00_Desperrengue/docs/apresentacao/video/Desperrengue_Apresentacao_Completa_1080p60.mp4) | **Master 1080p60** com legendas PT-BR integradas · `H.264 (High)` · `yuv420p` · `60 fps` · `AAC 48 kHz Estéreo` · `+faststart` | `42,97 MB` | **APROVADO** |
| **2** | [Desperrengue_Apresentacao_Completa_Clean_1080p60.mp4](file:///c:/00_Desperrengue/docs/apresentacao/video/Desperrengue_Apresentacao_Completa_Clean_1080p60.mp4) | **Clean 1080p60** sem legendas fixas · `H.264 (High)` · `yuv420p` · `60 fps` · `AAC 48 kHz Estéreo` · `+faststart` | `43,21 MB` | **APROVADO** |
| **3** | [Desperrengue_Apresentacao_Completa.srt](file:///c:/00_Desperrengue/docs/apresentacao/video/Desperrengue_Apresentacao_Completa.srt) | Arquivo oficial de legendas sincronizadas em Português (`UTF-8`, `79` blocos temporais exatos) | `7,4 KB` | **APROVADO** |
| **4** | [Desperrengue_Apresentacao_WhatsApp_720p.mp4](file:///c:/00_Desperrengue/docs/apresentacao/video/Desperrengue_Apresentacao_WhatsApp_720p.mp4) | **Compacta 720p30** otimizada para envio direto via WhatsApp / Mobile (`< 25 MB`) · `H.264 (High)` · `yuv420p` · `+faststart` | `11,82 MB` | **APROVADO** |
| **5** | [RELATORIO_QA_PRODUCAO_VIDEO.md](file:///c:/00_Desperrengue/docs/apresentacao/video/RELATORIO_QA_PRODUCAO_VIDEO.md) | Dossiê técnico completo dos 5 Gates de Qualidade, telemetria de áudio/vídeo e rastreabilidade 1:1 | — | **APROVADO** |

---

## 2. Dossiê Canônico de Continuidade Cinematográfica (`OS #DSP-8F42A`)

Todas as 22 cenas e 76 telas capturadas compartilham **uma única história contínua**, com invariantes matemáticos conferidos até o centavo:

- **Usuário Cliente (Aparelho Esquerdo · Aura Turquesa Guardião `#0F766E` / `#2DD4BF`):**
  - **Mariana Silva** (`mariana.silva@email.com` · `(35) 99812-4410` · CPF Módulo 11 válido mascarado `***.982.247-**`)
  - Endereço Real (oculto até `00h00` do dia do atendimento): `Rua das Acácias, 245 - Apto 302, Jardim dos Estados, Poços de Caldas - MG` (`CEP 37701-042`)
  - Visão Pública `Geo-Privacy Lock` (`HMAC-SHA256`): `Jardim dos Estados • Poços de Caldas - MG` (raio aproximado `500–800 m`)
- **Usuário Profissional (Aparelho Direito · Aura Azul Safira `#1B3A78` / `#60A5FA`):**
  - **Carlos Eduardo Mendes** (`Eletricista Residencial · NR-10 / MEI` · `Poços de Caldas - MG` · Raio `15 km` · `4,9 ★` · `342` serviços concluídos · Selos *Super Profissional*, *Sempre Pontual*, *Mestre da Organização*, *Preço Honesto*)
- **Ordem de Serviço (`#DSP-8F42A`) & Matemática Invariante `Smart Split`:**
  - **Escopo:** `Trocar disjuntor bipolar 40A e revisar quadro de luz` · Agendado para `15/12/2026 às 09h00` (com demonstração complementar do fluxo **Emergência / Radar SOS**)
  - **Carteira A — Mão de Obra:** `R$ 300,00` → Taxa Operacional `13,5%` (`R$ 40,50`) + Fundo de Reserva de Garantia `1,5%` (`R$ 4,50`) = `R$ 45,00` (`15%`) → **Líquido Mão de Obra: `R$ 255,00`**
  - **Carteira B — Materiais / Peças com NFC-e (44 dígitos Módulo 11):** `R$ 200,00` → **Comissão `0,0%` (`R$ 0,00`)** → **Reembolso Integral: `R$ 200,00`**
  - **Total Retido em Custódia (`LOCKED_100`):** **`R$ 500,00`**
  - **Repasse Líquido Total ao Profissional:** **`R$ 455,00`** (`91,0%` do valor bruto; economia direta de **`+ R$ 30,00`** frente a plataformas que taxam peças em `15%`)
  - **PIN Presencial de Liberação:** **`4 8 2 9`**
  - **Pós-Serviço:** Avaliação Bilateral Cega `5,0 ★` mútua, Passaporte Oficial de Manutenção do Imóvel (`ABNT NBR 5674` / `Lei nº 8.245/91`), Re-bloqueio automático de endereço pós-conclusão (`LGPD`), Garantia Autossustentável em 3 Camadas (`4ª aba Em Mediação`), Temas Claro/Escuro a `120 FPS` e Governança Executiva **Desperrengue CEO** (`Dual-APK`).

---

## 3. Auditoria Empírica dos 5 Quality Gates Obrigatórios

### Gate 1 — Paridade Estrita de Domínio, Matemática & Design Tokens (`v2.40.0`)
- **Fonte auditada:** [app_tokens.dart](file:///c:/00_Desperrengue/app/lib/core/ui/app_tokens.dart), [client_atmosphere.dart](file:///c:/00_Desperrengue/app/lib/core/ui/client_atmosphere.dart), [app_theme.dart](file:///c:/00_Desperrengue/app/lib/core/ui/app_theme.dart), [CHANGELOG.md](file:///c:/00_Desperrengue/docs/CHANGELOG.md).
- **Verificações automatizadas (`verify_gate1_domain_parity`):**
  - Paleta **Santuário do Cliente** confirmada em **Turquesa Guardião** (`#0F766E` claro / `#2DD4BF` escuro) sobre *Porcelana Brisa Mineral* (`#F6FAF9`) e *Obsidiana Oceânica* (`#080D0E`), com **zero ocorrências** do laranja legado (`#A83E06` / `#FF6B00`).
  - Paleta **Modo Profissional** confirmada em **Azul Safira** (`#1B3A78` / `#60A5FA`), **Fiduciário/Escrow** em **Esmeralda** (`#127E50` / `#34D399`) e **Desperrengue CEO** em **Obsidian & Ouro 24k** (`#07090D` / `#F59E0B`).
  - Consistência 100% validada para `Mariana Silva`, `Carlos Eduardo Mendes`, `Poços de Caldas - MG`, `#DSP-8F42A`, `R$ 300,00 + R$ 200,00 = R$ 500,00 -> R$ 455,00` e PIN `4829`.

### Gate 2 — Fidelidade 100% Real das Telas Flutter (`1170x2532` Retina `3.0x`)
- **Harness de captura:** [capture_showcase_screens_test.dart](file:///c:/00_Desperrengue/video_studio/flutter_capture_harness/capture_showcase_screens_test.dart) e manifesto [capture_manifest.json](file:///c:/00_Desperrengue/video_studio/public/screens/capture_manifest.json).
- **Métricas obtidas:**
  - **Telas reais capturadas:** `76 / 76` PNGs em `1170x2532` (`390x844 @ 3.0x`).
  - **Erros de layout (`RenderFlex overflowed`):** **`0`** em todas as 76 telas.
  - **Fontes e ícones reais carregados no motor Flutter:** `PlusJakartaSans`, `Inter` e `MaterialIcons` (`materialicons-regular.otf`), sem qualquer bloco de glifo ausente (`?` / tofu).
  - **Fotografias e mapas reais injetados no cache L1 (`InstantImageCacheEngine`):** retratos realistas de Mariana e Carlos, quadro antes com disjuntor antigo aquecido, 4 fotos reais de evidência pós-serviço (incluindo medição de `14,2 A` com alicate amperímetro), cupom fiscal NFC-e de `R$ 200,00` e tiles reais OpenStreetMap de Poços de Caldas (claro e escuro).
- **Pranchas de inspeção visual auditadas (`5/5`):**
  - [screens_sheet_01.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/screens_sheet_01.png) · [screens_sheet_02.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/screens_sheet_02.png) · [screens_sheet_03.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/screens_sheet_03.png) · [screens_sheet_04.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/screens_sheet_04.png) · [screens_sheet_05.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/screens_sheet_05.png).

### Gate 3 — Engenharia de Áudio Broadcast (`EBU R128` / Streaming) & Sincronia A/V
- **Relatório empírico (`loudnorm` FFmpeg):** [audio_qa_report.json](file:///c:/00_Desperrengue/video_studio/audio_qa_report.json)
  - **Voz Neural PT-BR:** `pt-BR-AntonioNeural` com dicionário fonético dedicado (`Desperrengue`, `KYC`, `NFC-e`, `PIX`, `ABNT NBR 5674`, `NBR 5410`, `PIN quatro, oito, dois, nove`, `LGPD`).
  - **Sound Design Estéreo `48 kHz`:** 7 efeitos sonoros procedurais discretos (`tap`, `whoosh`, `camera_shutter`, `escrow_lock`, `pin_digit`, `success_chord`, `push_chime`) + trilha ambiente harmônica com **auto-ducking dinâmico** (`-25 dBFS` sob fala, `-18 dBFS` em respiros).
  - **Integrated Loudness medido:** **`-14,00 LUFS`** (alvo broadcast `-14,0 ± 1,0 LUFS`).
  - **True Peak medido:** **`-1,50 dBTP`** (zero clipping digital; teto `<= -1,0 dBTP`).
  - **Loudness Range (`LRA`):** **`4,00 LU`**.
  - **Delta de duração Áudio vs. Vídeo (`avDeltaSec`):** `0,017 s` (Master), `0,0003 s` (Clean) e `0,0307 s` (WhatsApp) — todos muito abaixo da tolerância máxima de `0,150 s`.

### Gate 4 — Auditoria de Codificação `ffprobe`, `+faststart` e Inspeção Pós-Renderização
- **Resumo técnico JSON:** [final_video_qa_summary.json](file:///c:/00_Desperrengue/video_studio/final_video_qa_summary.json)

| Parâmetro `ffprobe` | Master `1080p60` | Clean `1080p60` | WhatsApp `720p30` | Critério Exigido |
| :--- | :---: | :---: | :---: | :---: |
| **Resolução** | `1920x1080` | `1920x1080` | `1280x720` | `1920x1080` / `1280x720` |
| **Codec / Profile** | `h264 (High)` | `h264 (High)` | `h264 (High)` | `H.264 High` |
| **Pixel Format** | `yuv420p` | `yuv420p` | `yuv420p` | `yuv420p` estrito |
| **Taxa de Quadros** | `60 fps` | `60 fps` | `30 fps` | `60 fps` / `30 fps` |
| **Áudio** | `aac 48000Hz 2ch` | `aac 48000Hz 2ch` | `aac 48000Hz 2ch` | `AAC 48 kHz Estéreo` |
| **Duração** | `324,75 s` | `324,73 s` | `324,77 s` | Sincronizado (`~324,73 s`) |
| **Átomo `moov` no início (`+faststart`)** | `True` (primeiros `64 KB`) | `True` (primeiros `64 KB`) | `True` (primeiros `64 KB`) | Obrigatório |
| **Tamanho Final** | `42,97 MB` | `43,21 MB` | `11,82 MB` | WhatsApp `< 25 MB` |

- **Inspeção visual pós-renderização das 22 cenas + Card Final:**
  - [video_post_render_sheet_01.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/video_post_render_sheet_01.png) (`S01` a `S12`)
  - [video_post_render_sheet_02.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/video_post_render_sheet_02.png) (`S13` a `S22` + `CLOSING`)
  - [S22_closing_card.png](file:///c:/00_Desperrengue/video_studio/qa_contact_sheets/rendered_scene_peaks/S22_closing_card.png) (inspecionado e refinado para opacidade `100%` `#05080F`, zero transparência residual sobre o painel anterior, zero colisão de legendas com os botões inferiores dos smartphones).

### Gate 5 — Integridade do Repositório de Produção (`Zero Contaminação`)
- **Isolamento físico:** Todo o estúdio Remotion, scripts Python/PowerShell, áudios e pranchas vive em `c:\00_Desperrengue\video_studio\` (listado em `.git/info/exclude`). O harness temporário de captura foi arquivado em [capture_showcase_screens_test.dart](file:///c:/00_Desperrengue/video_studio/flutter_capture_harness/capture_showcase_screens_test.dart) e removido de `app/test/`, adicionando **`0 bytes`** ao bundle de produção do aplicativo.
- **`flutter analyze` em `c:\00_Desperrengue\app`:** **`No issues found!`** (`0` avisos, `0` erros).
- **`flutter test` em `c:\00_Desperrengue\app`:** `2.844` testes aprovados (`0` falhas em layout/overflow da galeria: `GALERIA[layout] violações medidas: 0 overflow=0 render_error=0 clipped=0`; as únicas 2 asserções pendentes em `typography_test.dart` referem-se a trabalho pré-existente não comitado em `order_tracking_screen.dart` anterior a esta produção, mantido 100% intocado).

---

## 4. Mapa Completo das 22 Cenas & Rastreabilidade 1:1 com o Código Flutter

| Cena | Tempo (`s`) | Ato / Palco | Telas Reais Capturadas (`public/screens/*.png`) | Widgets / Arquivos-Fonte Reais (`app/lib/**`) |
| :---: | :---: | :--- | :--- | :--- |
| **S01** | `0,0 – 15,2` | Ato 0 · `hero_brand` | `00_splash_1`, `00_splash_2`, `00_login` | `features/boot/animated_splash_screen.dart`, `features/auth/presentation/login_screen.dart` |
| **S02** | `15,2 – 28,2` | Ato 1 · `client_focus` | `01_signup_form`, `01_signup_otp`, `01_cinema_1`, `01_cinema_3`, `01_role_select_mariana` | `cadastro_dados_basicos.dart`, `cadastro_verificacao_otp.dart`, `desperrengue_welcome_cinema_screen.dart`, `role_selection_screen.dart` |
| **S03** | `28,2 – 41,7` | Ato 1 · `client_focus` | `01_kyc_step1_dados`, `01_kyc_step2_endereco`, `01_kyc_step3_liveness_oval` | `features/client/presentation/client_setup_screen.dart`, `address_form.dart` |
| **S04** | `41,7 – 56,0` | Ato 1 · `client_focus` | `01_kyc_step4_doc_scanner_front`, `01_kyc_step4_ocr_review`, `01_kyc_step6_pf_check`, `01_verify_email_gate`, `01_account_activated_mariana` | `client_setup_screen.dart`, `criminal_background_check_step.dart`, `verify_approval_email_screen.dart`, `account_activated_welcome_screen.dart` |
| **S05** | `56,0 – 71,3` | Ato 1 · `provider_focus` | `01_provider_mandate_art653`, `01_provider_profile_setup`, `01_provider_portfolio_curation`, `01_account_activated_carlos` | `role_terms_acceptance_screen.dart`, `provider_profile_screens.dart`, `provider_portfolio_widgets.dart` |
| **S06** | `71,3 – 84,3` | Ato 2 · `client_focus` | `02_client_home_mariana`, `02_categories_all_33` | `features/client/presentation/client_shell.dart`, `category_picker.dart` |
| **S07** | `84,3 – 100,9` | Ato 2 · `client_focus` | `02_wizard_step1_multimodal`, `02_wizard_triage_60s`, `02_wizard_step2_schedule`, `02_wizard_step3_summary`, `02_published_overlay`, `02_emergency_radar_bonus` | `request_wizard.dart`, `smart_triage_widgets.dart`, `published_overlay.dart`, `client_job_screen.dart` |
| **S08** | `100,9 – 117,2` | Ato 3 · `dual_device` | `04_client_waiting_3_quotes` ‖ `03_provider_dashboard_carlos`, `03_provider_geolock_open` | `client_job_screen.dart`, `provider_shell.dart`, `geo_privacy_widgets.dart` |
| **S09** | `117,2 – 131,8` | Ato 3 · `dual_device` | `04_client_waiting_3_quotes` ‖ `03_provider_quote_top`, `03_provider_quote_filled`, `03_provider_awaiting_client` | `features/provider/presentation/provider_job_screen.dart` |
| **S10** | `131,8 – 145,9` | Ato 4 · `dual_device` | `04_client_waiting_3_quotes`, `04_provider_public_profile`, `04_quote_received_detail` ‖ `03_provider_awaiting_client` | `provider_public_profile_screen.dart`, `client_job_screen.dart` |
| **S11** | `145,9 – 159,5` | Ato 4 · `dual_device` | `04_client_payment_escrow`, `04_client_wallet_escrow`, `04_scheduled_future_client`, `04_chat_alignment` ‖ `04_scheduled_future_provider`, `04_chat_alignment` | `client_job_screen.dart`, `carteira_cliente_screen.dart`, `scheduled_service_screen.dart`, `chat_screen.dart` |
| **S12** | `159,5 – 173,6` | Ato 5 · `dual_device` | `05_live_map_en_route` ‖ `05_geolock_serviceday_unlocked`, `05_live_location_sheet_provider` | `live_location_map.dart`, `geo_privacy_widgets.dart` |
| **S13** | `173,6 – 189,1` | Ato 5 · `dual_device` | `05_live_map_en_route` ‖ `05_scheduled_today_provider_ready`, `05_execution_top_checkin`, `05_execution_forensic_checkin` | `scheduled_service_screen.dart`, `provider_execution_screens.dart` |
| **S14** | `189,1 – 202,9` | Ato 6 · `provider_focus` | `06_material_nfce_capture`, `06_smart_split_card_complete` | `material_receipt_capture_screen.dart`, `fintech_warranty_widgets.dart` |
| **S15** | `202,9 – 219,3` | Ato 6 · `provider_focus` | `06_warranty_intro`, `06_evidence_checklist_0_4`, `06_evidence_checklist_2_4`, `06_evidence_checklist_4_4` | `provider_execution_screens.dart` (`WarrantyIntroScreen`, `EvidenceChecklistScreen`) |
| **S16** | `219,3 – 236,7` | Ato 6 · `dual_device` | `06_client_tracking_pin_4829`, `06_client_completion_celebration` ‖ `06_provider_pin_0`, `06_provider_pin_2`, `06_provider_pin_3`, `06_provider_paid_celebration` | `order_tracking_screen.dart`, `completion_screens.dart`, `provider_execution_screens.dart` |
| **S17** | `236,7 – 251,2` | Ato 7 · `provider_focus` | `07_provider_wallet_credited`, `07_provider_pix_withdraw` | `wallet_tab.dart`, `pix_withdraw_screen.dart` |
| **S18** | `251,2 – 267,2` | Ato 7 · `dual_device` | `07_client_rating_5stars`, `07_client_rating_blind_sent` ‖ `07_provider_rate_client_5stars`, `07_reviews_revealed_badges` | `completion_screens.dart`, `provider_execution_screens.dart`, `review_widgets.dart` |
| **S19** | `267,2 – 285,1` | Ato 8 · `dual_device` | `08_abnt_property_passport`, `08_client_dossier_completed` ‖ `08_provider_dossier_lgpd_closed` | `fintech_warranty_widgets.dart`, `detalhe_servico_cliente_screen.dart`, `dossie_servico_profissional_screen.dart` |
| **S20** | `285,1 – 299,3` | Ato 8 · `client_focus` | `08_orders_tab_4th_mediation`, `08_warranty_3layers_forensic` | `client_orders_tab.dart`, `fintech_warranty_widgets.dart` |
| **S21** | `299,3 – 310,6` | Ato 8 · `dual_device` | `02_client_home_mariana`, `08_dark_client_home` ‖ `07_provider_wallet_credited`, `08_dark_provider_wallet` | `client_shell.dart`, `wallet_tab.dart` (`Brightness.light` ↔ `Brightness.dark`) |
| **S22** | `310,6 – 324,7` | Epílogo · `hero_epilogue` | `08_ceo_cockpit_live` + Card Institucional Oficial de Encerramento | `features/founder/presentation/founder_cockpit_screen.dart` |

---

## 5. Reprodutibilidade do Estúdio (`video_studio/`)

Para regerar qualquer ativo ou renderizar novamente a suíte completa de vídeos sem tocar no código de produção:
1. **Áudio Broadcast + Manifesto + SRT:** `python c:\00_Desperrengue\video_studio\scripts\build_audio_and_timeline.py`
2. **Mapas Reais & Documentos Demo:** `python c:\00_Desperrengue\video_studio\scripts\build_map_and_doc_assets.py`
3. **Renderização Completa + Variantes + Gates de QA:** `powershell -ExecutionPolicy Bypass -File c:\00_Desperrengue\video_studio\scripts\render_all_deliverables.ps1`
