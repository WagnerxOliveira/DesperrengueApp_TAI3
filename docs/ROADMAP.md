# Roadmap Tecnológico, Evolução Arquitetural e Horizontes de Pesquisa — Desperrengue (`v2.41.0`)

> **Classificação Epistemológica:** Planejamento Estratégico de Engenharia de Sistemas, Cronograma de Entregas Consolidado e Horizontes de P&D  
> **Estado Atual do Repositório:** Versão de Produção `v2.41.0+239921600` (Dezembro de 2026) — **100% dos Marcos de Engenharia Core, Blindagem Transacional PostgreSQL 17 (`45` Migrações), `14` Edge Functions Deno (`asaas-pix-bridge` / `sefaz-nfe-auditor`), Cockpit Soberano CEO, AppSec Zero-PII e Pacote Jurídico SLU Concluídos e Auditados (`2.852` Testes Dart + `68` Testes Python KYC)**

---

## 1. Cronograma Vetorial de Engenharia (`gantt`)

O diagrama de Gantt a seguir documenta a trajetória evolutiva do **Desperrengue**, desde a concepção da infraestrutura relacional até a consolidação da versão `v2.41.0` em dezembro de 2026 e os horizontes de expansão institucional B2B:

```mermaid
gantt
    title "Roadmap de Engenharia e Evolução Tecnológica — Desperrengue (2026–2027)"
    dateFormat  YYYY-MM-DD
    axisFormat  %m/%Y

    section Fase 1: Fundação & Core
    Esquema Unificado Supabase & RLS Estrito           :done, f1_1, 2026-08-01, 2026-09-10
    Identidade Multi-Modo (Cliente + Prestador)        :done, f1_2, 2026-09-05, 2026-09-28
    Design System Quiet Luxury & Santuário Cliente     :done, f1_3, 2026-09-20, 2026-11-29

    section Fase 2: UX, IA & Patrimônio
    Catálogo de 33 Categorias & Copiloto Multimodal    :done, f2_1, 2026-10-10, 2026-11-28
    Mapa Full-Screen, Geo-Privacy Lock & SOS Aberto    :done, f2_2, 2026-10-25, 2026-12-04
    Passaporte do Imóvel (ABNT NBR 5674 + SHA-256)     :done, f2_3, 2026-11-04, 2026-11-07
    Dual-APK Isolado (Público + CEO Privado)           :done, f2_4, 2026-11-07, 2026-12-04

    section Fase 3: Fintech, Tesouraria & Antifraude
    Garantia 3 Camadas, Clawback D+N & Ledger WORM     :done, f3_1, 2026-11-07, 2026-12-04
    Tesouraria Bivalente SLU, mTLS 1.3 & Anti-Coação   :done, f3_2, 2026-11-14, 2026-12-04
    Ponte PIX Asaas Conta Mestre & Auditoria SEFAZ 44d :done, f3_3, 2026-11-28, 2026-12-04

    section Fase 4: Biometria, AppSec & CI/CD
    Câmera Frontal Ao Vivo & OCR Multi-Pass Zero-PII   :done, f4_1, 2026-11-08, 2026-12-04
    Portão Argon Vision Fail-Closed & Hardening KYC    :done, f4_2, 2026-11-12, 2026-12-04
    CI Postgres 17 + Deno Check (14 Fns) + 2852 Testes :done, f4_3, 2026-11-08, 2026-12-04

    section Fase 5: Virada Externa SLU & B2B (2027)
    Abertura SLU Poços de Caldas, Chaves & Go-Live Rua :active, f5_0, 2026-12-05, 2027-01-15
    API Gateway B2B para Imobiliárias & Seguradoras    :f5_1, 2027-01-15, 2027-03-30
    Diagnóstico Preventivo Assistido por Visão (NPU)   :f5_2, 2027-02-15, 2027-05-15
    Liquidação Open Finance & Split Bancário Direto    :f5_3, 2027-04-01, 2027-07-30
```

---

## 2. Balanço Consolidado dos Marcos Entregues até `v2.41.0` (Dezembro de 2026)

| Fase | Marco Arquitetural | Artefatos de Engenharia Auditados | Status |
| :--- | :--- | :--- | :---: |
| **Fase 1** | **Unificação de Perfis, RLS, Santuário Cromático e Acessibilidade WCAG AA** | Tabela única `public.profiles`, `BootGate`, `UpdateGate`, exclusão segura LGPD (`excluir-conta` + `purge_account`), *Turquesa Guardião* (`#0F766E`) e tipografia $\ge 14\text{ sp}$. | **CONCLUÍDO (`100%`)** |
| **Fase 2** | **33 Categorias, Copiloto Multimodal, SOS Aberto e Passaporte `ABNT NBR 5674`** | Fusão Foto+Voz (`voice-triage-structurer`), limite defensivo de gravação `180s`, despacho emergencial aberto (`"Para Agora"`), *Geo-Privacy Lock* (`HMAC-SHA256`) e PDF vetorial. | **CONCLUÍDO (`100%`)** |
| **Fase 3** | **Ledger Unificado, Clawback Atômico `D+N`, Tesouraria Bivalente SLU e Asaas/SEFAZ** | `45` migrações PostgreSQL 17, `_wallet_of` sem dupla contagem, WORM em `warranty_pool_ledger` e `escrow_maturation_entries`, trava `ENG-06` (`42501`), `asaas-pix-bridge`, `asaas-webhook-guard` e `sefaz-nfe-auditor`. | **CONCLUÍDO (`100%`)** |
| **Fase 4** | **AppSec Zero-PII, Portão KYC Fail-Closed, Cockpit CEO e CI/CD Integral** | `private.compute_cpf_hash` (`HMAC-SHA256` Vault), `kyc-argon-vision-gate` *fail-closed* (`HTTP 503`), `confirmar-email-aprovacao` anti-scanner `GET -> POST`, `kyc_engine` não-root (`68` testes Pytest), governança soberana CEO (`DIV-12`), APK CEO privado (`DIV-13`) e `2.852` testes Dart. | **CONCLUÍDO (`100%`)** |

---

## 3. Horizontes de Pesquisa e Desenvolvimento (Fase 5 — 2027)

1. **Barramento B2B de Interoperabilidade Imobiliária e Securitária (*Property Passport API*):**
   * Exposição de *endpoints* REST/GraphQL autenticados via mTLS para que imobiliárias e companhias seguradoras verifiquem programaticamente a assinatura SHA-256 (`DSP-PASS-*`) e o *Score de Vistoria* de um imóvel durante processos de vistoria de saída ou subscrição de apólices.
2. **Pré-Diagnóstico de Patologias Construtivas em NPU Local:**
   * Expansão do pipeline de `Isolate.run` para classificar visualmente infiltrações, oxidação de barramentos em quadros elétricos e fissuras estruturais a partir das fotos de abertura do chamado, sugerindo automaticamente a lista de materiais ($V_{\text{Mat}}$) antes mesmo do deslocamento do profissional.
3. **Integração Direta com Arranjos de Liquidação *Open Finance* (PIX Automático Bacen):**
   * Acoplamento nativo das tabelas `escrow_maturation_entries` e `warranty_pool_ledger` às APIs de liquidação instantânea do Banco Central do Brasil para execução automatizada de *split* bancário e débito autorizado de *Clawback*.
