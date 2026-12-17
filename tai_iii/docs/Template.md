# Template Padrão do Aplicativo e Design System — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Etapa 3 — Item 2 (Template Visual Padrão, Paleta de Cores por Modo, Tipografia, Grid, Layout Base e Catálogo de Componentes)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Projeto de Interface](./Projeto%20de%20Interface.md) · [Arquitetura do Sistema](./Arquitetura%20do%20Sistema.md)

---

## 1. Filosofia do Template Padrão: Identidade Visual Dinâmica por Papel

Como o **Desperrengue** utiliza uma conta única **Multi-Modo** (na qual a mesma pessoa pode contratar um serviço pela manhã e atender chamados técnicos à tarde), o template visual do aplicativo foi projetado com **Tematização Reativa por Papel** baseada em **Material 3**, implementada diretamente em [`app_theme.dart`](../../app/lib/core/ui/app_theme.dart) e [`app_tokens.dart`](../../app/lib/core/ui/app_tokens.dart), com suporte completo a **Modo Claro e Modo Escuro (*Quiet Luxury Dark*)** ([ADR-0014](../../docs/adr/0014-design-tokens-e-modo-escuro.md)):

1. **Tema Institucional / Marca (Pré-Sessão e Autenticação):** Utiliza o **Azul Marinho Institucional (`#003366`)** nas telas neutras de abertura, login, verificação OTP e onboarding inicial, transmitindo sobriedade jurídica e confiança.
2. **Tema Modo Cliente (*Santuário Turquesa Guardião* — `v2.39.0+`):** Evoluiu do laranja inicial do MVP (`#F26B0F`) para a paleta **Turquesa Guardião (`#0F766E` / `#115E59` no modo claro sobre *Porcelana Brisa Mineral* `#F6FAF9`; `#2DD4BF` / `#5EEAD4` no modo escuro sobre *Obsidiana Oceânica* `#080D0E`)**, garantindo contraste branco puro **WCAG AA (`5,45:1`)** nos botões principais e transmitindo serenidade e proteção domiciliar.
3. **Tema Modo Profissional (*Prestador Técnico*):** Ativa o **Azul Profissional (`#1B3A78` / `#5B8DE0`)** no cabeçalho, no painel de execução e na Carteira Digital, reforçando organização técnica, seriedade financeira e distinção visual imediata em relação ao modo cliente.

---

## 2. Paleta Oficial de Cores e Tokens Semânticos

### 2.1. Cores Primárias e Superfícies por Modo

| Token Semântico | Código Hexadecimal | Papel Visual no Template |
| :--- | :---: | :--- |
| `navy` (Marca Institucional) | `#003366` | Cabeçalhos institucionais, telas de autenticação, OTP e identidade central da marca. |
| `clientGuardian` (Modo Cliente Atual) | `#0F766E` / `#2DD4BF` | Ações primárias (CTAs) no Modo Cliente (*Turquesa Guardião* claro/escuro com contraste WCAG AA `5,45:1`). |
| `clientPorcelain` / `clientObsidian` | `#F6FAF9` / `#080D0E` | Superfícies respiráveis do Modo Cliente (*Porcelana Brisa Mineral* no claro e *Obsidiana Oceânica* no escuro). |
| `providerAccent` / `providerBright` | `#1B3A78` / `#5B8DE0` | Identidade primária e botões de ação rápida no Modo Profissional e Carteira Bipartida. |
| `canvasPrimary` (Dark Mode) | `#0B0F19` | Fundo profundo do Modo Escuro (*Quiet Luxury Dark*), reduzindo fadiga visual e destacando câmeras/mapas. |
| `surfaceElevated` (Dark Mode) | `#151C2C` | Cartões elevados de Ordem de Serviço, Mediação e Passaporte ABNT em ambiente escuro. |

### 2.2. Cores Semânticas de Confiança, Custódia e Alerta

| Estado Semântico | Cor Principal | Superfície Suave (`Soft`) | Onde é Aplicado Padronizadamente |
| :--- | :---: | :---: | :--- |
| **Sucesso & Verificação Forense** | `#10B981` / `#2FB67C` | `#E3F6EC` | Selo de identidade aprovada, fotos *Antes/Depois* íntegras, check-in GPS válido e valor liberado. |
| **Custódia (*Smart Escrow*)** | `#2A7F86` | `#D6EFEF` | Banners *"Pagamento Protegido Desperrengue"* indicando que o dinheiro está seguro em custódia. |
| **Atenção, Maturação & SLA** | `#F59E0B` / `#E5C566` | `#FDEFC0` | Saldo em maturação (`D+2` / `D+5` / `D+7`) e cronômetros regressivos de resposta em garantia (`6h` / `24h`). |
| **Erro Crítico / Bloqueio Antifraude** | `#EF4444` / `#C0262D` | `#FADADD` | PIN incorreto, recusa de foto repetida/monitor, cancelamento e ativação do disjuntor de disputa. |
| **Informação & Reputação** | `#1D6FE0` / `#F5B400` | `#DCEBFA` | Tags informativas de agendamento (`#1D6FE0`) e estrelas de avaliação de 1 a 5 (`#F5B400`). |

---

## 3. Tipografia, Iconografia, Grid e Layout Base das Telas

### 3.1. Hierarquia Tipográfica e Numérica
Definida no módulo [`app/lib/core/ui/typography/`](../../app/lib/core/ui/typography/) e formatadores monetários ([`currency_input_formatter.dart`](../../app/lib/core/ui/currency_input_formatter.dart)):
- **Títulos de Tela e Valores Financeiros:** Peso semibold/bold com alinhamento tabular em valores monetários (`R$ 455,00`), códigos OTP e PIN de 4 dígitos, evitando deslocamento horizontal durante contagens regressivas.
- **Corpo e Instruções de Campo:** Tamanho base legível (`14px` a `16px`, altura de linha `1.45`) para leitura confortável em movimento.
- **Códigos Forenses e Protocolos (`SHA-256` / `DSP-PASS-*`):** Fonte monoespaçada para inspeção visual clara em certificados e laudos PDF.

### 3.2. Iconografia Própria e Emblemas Vetoriais
- **Ícones Duotone das 33 Categorias:** Desenhados sob medida em [`duotone_service_icons.dart`](../../app/lib/core/ui/duotone_service_icons.dart) e [`category_brand_emblem.dart`](../../app/lib/core/ui/category_brand_emblem.dart), oferecendo reconhecimento instantâneo das especialidades (elétrica, hidráulica, chaveiro, climatização, etc.).
- **Logotipo e Selos de Conquista:** Renderizados vetorialmente em [`desperrengue_brand_logo.dart`](../../app/lib/core/ui/desperrengue_brand_logo.dart) e [`profile_and_achievement_emblems.dart`](../../app/lib/core/ui/profile_and_achievement_emblems.dart), respeitando nos ícones de aplicativo Android/iOS a *Safe-Zone* central de `57%–66%`.

### 3.3. Grid de Espaçamentos (`8px`) e Container Responsivo (`480px`)
- Todos os espaçamentos internos, margens e raios de borda seguem escala múltipla de `4px`/`8px` (`8`, `12`, `16`, `24`, `32`), com alvos mínimos de toque de **`48x48 dp`** para acessibilidade motora.
- Na raiz do aplicativo ([`main.dart`](../../app/lib/main.dart)), o layout é envolvido por um `ConstrainedBox(maxWidth: 480)`, garantindo que a experiência no navegador desktop/PWA mantenha a mesma ergonomia mobile sem distorcer cartões ou molduras de câmera.

### 3.4. Estrutura Visual Padrão (*Master Layout Blueprint*)

```text
┌────────────────────────────────────────────────────────┐
│ [←] Título Contextual da Tela        [Modo] [🔔] [👤]  │  <- AppBar Padronizada (app_scaffold.dart)
├────────────────────────────────────────────────────────┤
│ 🛡️ FAIXA DE CONFIANÇA / STATUS DA CUSTÓDIA OU SLA      │  <- Banner Semântico Contextual
├────────────────────────────────────────────────────────┤
│                                                        │
│  ┌──────────────────────────────────────────────────┐  │
│  │  CARTÃO PRINCIPAL (surfaceElevated • raio 16px)  │  │  <- Área Central Rolável (padding 16px)
│  │  • Hierarquia clara: Resumo -> Detalhes -> Prova │  │
│  └──────────────────────────────────────────────────┘  │
│                                                        │
│  [        BOTÃO DE AÇÃO PRIMÁRIA (Altura 52px)      ]  │  <- CTA Principal c/ Cor do Modo Ativo
├─────────────┬──────────────┬─────────────┬─────────────┤
│  🏠 Início  │  📋 Pedidos  │ ⚖️ Mediação │ 💳 Carteira │  <- Navegação Inferior Fixa (4 Abas)
└─────────────┴──────────────┴─────────────┴─────────────┘
```

---

## 4. Catálogo de Componentes Reutilizáveis Implementados

| Componente / Arquivo em `app/lib/core/ui/` | Função Padronizada no Aplicativo |
| :--- | :--- |
| [`app_scaffold.dart`](../../app/lib/core/ui/app_scaffold.dart) | Estrutura-mãe das telas com tratamento automático de *SafeArea*, teclado virtual e barras superiores consistentes. |
| [`widgets.dart`](../../app/lib/core/ui/widgets.dart) | Biblioteca unificada de botões primários/secundários, cartões de orçamento, *chips* de status, campos validados e estados vazios (*empty states*). |
| [`media_widgets.dart`](../../app/lib/core/ui/media_widgets.dart) & [`image_picking.dart`](../../app/lib/core/ui/image_picking.dart) | Componentes de captura fotográfica pela câmera física, pré-visualização de evidências *Antes/Depois* e zoom de inspeção. |
| [`serene_route_transitions.dart`](../../app/lib/core/ui/serene_route_transitions.dart) | Transições suaves entre telas calibradas para `60/120 Hz` sem quebras bruscas de contexto. |
| [`kyc_human_feedback_translator.dart`](../../app/lib/core/ui/kyc_human_feedback_translator.dart) | Componente de mensagens acolhedoras em linguagem simples para orientar o usuário em validações biométricas e documentais. |

---

## 5. Padrão Editorial para Documentação Técnica do Repositório

Além do template visual da interface, todos os documentos `.md` do projeto seguem um padrão editorial consistente: cabeçalho de identificação e navegação rápida, contextualização em linguagem acessível, diagramas vetoriais **Mermaid**, tabelas objetivas de decisão/métricas e links rastreáveis validados automaticamente pelo script [`check-md-links.mjs`](../../scripts/check-md-links.mjs) no pipeline de Integração Contínua.
