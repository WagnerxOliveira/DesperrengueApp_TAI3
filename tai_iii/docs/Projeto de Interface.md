# Projeto de Interface (UI/UX e Telas Implementadas) — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Etapa 3 — Item 1 (Fluxo de Navegação, Wireframes, Prototipação e Rastreabilidade com Telas Reais em Flutter)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Template Padrão e Design System](./Template.md) · [Arquitetura do Sistema](./Arquitetura%20do%20Sistema.md)

---

## 1. Visão Geral da Experiência do Usuário

O projeto de interface do **Desperrengue** foi concebido para atender pessoas frequentemente sob estresse (por exemplo, um morador lidando com um vazamento hidráulico ou pane elétrica) e profissionais trabalhando em campo sob luz solar intensa. Por isso, toda a interface segue três princípios práticos:
1. **Clareza imediata e zero poluição visual:** Cada tela destaca uma única decisão principal (CTA claro), escondendo a complexidade criptográfica e bancária nos bastidores.
2. **Transição fluida entre Cliente e Profissional (Multi-Modo):** A cor predominante e os rótulos da interface adaptam-se automaticamente ao papel ativo (*Turquesa Guardião* `#0F766E` / `#2DD4BF` no **Modo Cliente** e *Azul Técnico* `#1B3A78` / `#5B8DE0` no **Modo Profissional**), evitando qualquer confusão operacional.
3. **Implementação real além de protótipos:** Diferentemente de projetos restritos a mockups estáticos, **todas as jornadas principais já estão codificadas, funcionais e testadas em Flutter 3.47** (`app/lib/features/`), rodando em Android, iOS e navegador Web PWA dentro de um container responsivo centralizado de `480px`.

---

## 2. Mapa Global do Fluxo de Telas (*User Flow*)

```mermaid
flowchart TD
    Boot["Abertura do App (BootGate & Splash)\nVerificação de Sessão e Atualização OTA"] --> Auth["Autenticação Segura\nLogin / Cadastro + Código OTP"]
    Auth --> KYC["Onboarding Civil & Biométrico (4 Etapas)\nCPF Mod-11 -> Endereço -> Selfie Ao Vivo -> CNH/RG"]
    KYC --> Router{"Seletor Multi-Modo\n(Mesma Conta Verificada)"}

    Router -->|"Modo Cliente"| CShell["Painel do Morador (ClientShell — 4 Abas)"]
    Router -->|"Modo Profissional"| PShell["Painel do Técnico (ProviderShell — 4 Abas)"]

    CShell --> C1["1. Abrir Pedido (33 Categorias)\nFoto + Ditado por Voz + Contenção 60s"]
    C1 --> C2["2. Mapa & Comparação de até 3 Orçamentos\n(Mão de Obra separada de Peças)"]
    C2 --> C3["3. Pagamento PIX em Custódia + Chat\n+ Acompanhamento e PIN de 4 Dígitos"]
    C3 --> C4["4. Avaliação + Passaporte do Imóvel (PDF)\nou 4ª Aba 'Em Mediação' (Garantia 90d)"]

    PShell --> P1["1. Radar de Chamados Próximos\n(Endereço Ofuscado por Geo-Privacy)"]
    P1 --> P2["2. Envio de Orçamento Gratuito\nSmart Split (0% Taxa em Peças c/ NF-e)"]
    P2 --> P3["3. Execução em Campo:\nCheck-in GPS + Fotos Antes/Depois + PIN"]
    P3 --> P4["4. Carteira Digital Bipartida:\nSaldo Livre PIX vs. Saldo em Maturação"]
```

---

## 3. Anatomia e *Wireframes* das Principais Jornadas Implementadas

### 3.1. Onboarding Civil e Biométrico em 4 Etapas (`ClientSetupScreen`)
Para proteger tanto moradores quanto prestadores sem burocracia manual, o cadastro inicial guia o usuário em quatro passos rápidos e intuitivos:

```text
┌──────────────────────┐ ┌──────────────────────┐ ┌──────────────────────┐ ┌──────────────────────┐
│ ETAPA 1/4: DADOS     │ │ ETAPA 2/4: ENDEREÇO  │ │ ETAPA 3/4: BIOMETRIA │ │ ETAPA 4/4: DOCUMENTO │
├──────────────────────┤ ├──────────────────────┤ ├──────────────────────┤ ├──────────────────────┤
│ Nome Completo*       │ │ Onde precisa do      │ │ Prova de Vida Facial │ │ Scanner Guiado CNH/RG│
│ [Mariana Alves     ] │ │ atendimento?         │ │      ╭────────╮      │ │ ╔══════════════════╗ │
│                      │ │ CEP: [37701-000] [🔍]│ │    ╭─╯ (●) (●)╰─╮    │ │ ║ [FOTO] NOME OCR  ║ │
│ Celular (c/ DDD)*    │ │ Rua: [Assis Fig...]  │ │    │     ▼      │    │ │ ║  3x4   CPF + VIO ║ │
│ [(35) 99999-9999   ] │ │ Nº: [140] Comp:[Ap22]│ │    ╰─╮ ◄─Giro─►╭─╯   │ │ ╚══════════════════╝ │
│                      │ │                      │ │      ╰────────╯      │ │ [✓ Frente] [✓ Verso] │
│ CPF do Titular*      │ │ 📍 Zona validada     │ │ [████████░░] 80%     │ │ ┌──────────────────┐ │
│ [123.456.789-09  ✓ ] │ │ (Número oculto até   │ │ 1.✓ Centralizar rosto│ │ │Leitura Automática│ │
│ (Validado na hora)   │ │  aprovar o técnico)  │ │ 2.✓ Piscar os olhos  │ │ │Compatível: 92% ✓ │ │
│                      │ │                      │ │ 3.▶ Girar levemente  │ │ └──────────────────┘ │
│ [Continuar       ➔ ] │ │ [Ir para Biometria ➔]│ │ [Capturar Ao Vivo  ] │ │ [Concluir Cadastro ] │
└──────────────────────┘ └──────────────────────┘ └──────────────────────┘ └──────────────────────┘
```

### 3.2. Abertura Rápida com Ditado por Voz (60s) e Mapa com Privacidade Geográfica
- **Triagem Inteligente por Voz:** Em uma emergência, o cliente não precisa digitar textos longos. Ele escolhe uma das **33 categorias** (em [`category_picker.dart`](../../app/lib/features/client/presentation/category_picker.dart)), fala no microfone o que aconteceu e recebe imediatamente um cartão de **primeiros socorros do imóvel em 60 segundos** (ex.: orientando desligar o disjuntor geral antes de encostar em área úmida).
- **Mapa Ordenado (`1º, 2º, 3º`) e Proteção de Endereço:** O mapa exibe a disponibilidade de especialistas verificados na região ordenados por reputação e proximidade, enquanto os componentes de privacidade geográfica ([`geo_privacy_widgets.dart`](../../app/lib/features/shared/presentation/geo_privacy_widgets.dart)) mantêm o número exato da residência protegido por trava temporal e espacial até a janela autorizada do serviço.

### 3.3. Orçamento *Smart Split*, Execução com PIN e Carteira Bipartida
- **Comparação Transparente de Propostas:** O morador recebe no máximo **3 orçamentos gratuitos**, visualizando claramente quanto é **Mão de Obra** e quanto é **Reembolso de Peças/Materiais** (com Nota Fiscal auditada).
- **Check-out Presencial Seguro:** Ao finalizar o conserto, o profissional registra as fotos *Antes e Depois* diretamente pela câmera no fluxo de execução ([`provider_execution_screens.dart`](../../app/lib/features/provider/presentation/provider_execution_screens.dart)) e solicita ao morador o **PIN de 4 dígitos** exibido apenas no celular do cliente.
- **Carteira Digital Bipartida (`wallet_tab.dart`):** Na aba financeira do prestador ([`wallet_tab.dart`](../../app/lib/features/provider/presentation/wallet_tab.dart) e [`pix_withdraw_screen.dart`](../../app/lib/features/provider/presentation/pix_withdraw_screen.dart)), os valores aparecem separados de forma cristalina entre **Saldo Livre para Saque PIX Imediato** e **Saldo em Maturação** (`D+2`, `D+5` ou `D+7`).

```text
┌──────────────────────────────────────────────────────────┐
│  💳 CARTEIRA DO PROFISSIONAL (Smart Split — 0% em Peças) │
├───────────────────────────┬──────────────────────────────┤
│  SALDO LIVRE P/ PIX       │  EM MATURAÇÃO (GARANTIA)     │
│  R$ 910,00                │  R$ 455,00 (Libera em D+2)   │
│  [ Sacar p/ Meu CPF ➔ ]   │  Nível Âncora Ouro • RTS 92  │
└───────────────────────────┴──────────────────────────────┘
```

### 3.4. A 4ª Aba "Em Mediação" e o Comparador Visual Triplo
Caso surja qualquer falha técnica dentro dos **90 dias de garantia**, tanto o cliente quanto o profissional acompanham o caso na 4ª aba **"Em Mediação"**, que exibe um comparador visual lado a lado das três evidências fotográficas (**Foto Antes $\times$ Foto Depois $\times$ Foto da Reclamação**) e o cronômetro transparente de SLA (`6h` para resposta e `24h` para reparo pelo técnico original antes do acionamento automático de um 2º especialista).

---

## 4. Matriz de Rastreabilidade: Protótipos $\times$ Telas Reais Implementadas em Flutter

| Módulo / Jornada | Especificação de Tela | Implementação Real no Código (`app/lib/`) | Status (`v2.41.0`) |
| :--- | :--- | :--- | :---: |
| **Abertura, Sessão e Roteamento** | Splash animada, checagem de versão e AuthGate | [`main.dart`](../../app/lib/main.dart) e [`post_auth_router.dart`](../../app/lib/features/auth/presentation/post_auth_router.dart) | Implementado & Testado |
| **Cadastro Civil, Selfie 3D e Scanner CNH** | Onboarding 4 etapas + scanner guiado | [`client_setup_screen.dart`](../../app/lib/features/client/presentation/client_setup_screen.dart) e [`document_guided_scanner_modal.dart`](../../app/lib/features/client/presentation/document_guided_scanner_modal.dart) | Implementado & Testado |
| **Jornada do Cliente (33 Categorias, Voz e Tracking)** | Shell de 4 abas, seleção, acompanhamento e mapa | [`client_shell.dart`](../../app/lib/features/client/presentation/client_shell.dart), [`category_picker.dart`](../../app/lib/features/client/presentation/category_picker.dart) e [`order_tracking_screen.dart`](../../app/lib/features/client/presentation/order_tracking_screen.dart) | Implementado & Testado |
| **Execução do Profissional e Carteira PIX** | Check-in GPS, evidências, PIN e saque PIX | [`provider_execution_screens.dart`](../../app/lib/features/provider/presentation/provider_execution_screens.dart), [`wallet_tab.dart`](../../app/lib/features/provider/presentation/wallet_tab.dart) e [`pix_withdraw_screen.dart`](../../app/lib/features/provider/presentation/pix_withdraw_screen.dart) | Implementado & Testado |
| **Chat, Agendamento, Mapa Ao Vivo e Mediação** | Comunicação interna, trava geográfica e garantia | [`chat_screen.dart`](../../app/lib/features/shared/presentation/chat_screen.dart), [`geo_privacy_widgets.dart`](../../app/lib/features/shared/presentation/geo_privacy_widgets.dart) e [`fintech_warranty_widgets.dart`](../../app/lib/features/shared/presentation/fintech_warranty_widgets.dart) | Implementado & Testado |
| **Passaporte ABNT em PDF e Cockpit Executivo** | Exportação PDF `%PDF-1.4` e APK administrativo isolado | [`desperrengue_official_pdf_service.dart`](../../app/lib/core/services/desperrengue_official_pdf_service.dart) e [`founder_cockpit_screen.dart`](../../app/lib/features/founder/presentation/founder_cockpit_screen.dart) | Implementado & Testado |

---

## 5. Ergonomia, Acessibilidade e Fluidez (`120 FPS`)

- **Contraste e Leitura em Campo (WCAG AA/AAA):** Todos os pares de texto e superfície foram calibrados para leitura nítida tanto no modo claro quanto no modo escuro (*Quiet Luxury Dark*).
- **Linguagem Humana em Erros de Câmera/Documento:** O tradutor [`kyc_human_feedback_translator.dart`](../../app/lib/core/ui/kyc_human_feedback_translator.dart) converte métricas ópticas internas em orientações simples em português (*"Aproxime um pouco o documento e evite reflexo de lâmpada"*).
- **Zero Travamentos de Tela:** Cronômetros regressivos operam isolados em `RepaintBoundary`, enquanto leituras de imagem rodam em *Worker Isolates* paralelos.
