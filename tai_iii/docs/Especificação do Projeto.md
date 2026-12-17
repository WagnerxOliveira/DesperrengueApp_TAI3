# Especificação do Projeto — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Etapa 1 e Etapa 2 (Engenharia de Requisitos, Personas, Histórias de Usuários, Casos de Uso UML, Regras de Negócio e Rastreabilidade)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Documento de Contexto](./Documento%20de%20Contexto.md) · [Arquitetura do Sistema](./Arquitetura%20do%20Sistema.md) · [Segurança Cibernética no Produto](./Seguran%C3%A7a%20Cibern%C3%A9tica%20no%20Produto.md)

---

## 1. Visão Geral da Especificação

Este documento consolida toda a engenharia de requisitos do **Desperrengue (`v2.41.0`)** em linguagem clara e estruturada, conectando as necessidades humanas de moradores e prestadores às regras formais de negócio, segurança e qualidade verificadas por **`2.852` testes automatizados em Flutter**, **`68` testes em Python** e **`18` suítes de testes SQL em PostgreSQL 17**.

---

## 2. Personas do Ecossistema

| Persona | Perfil e Contexto Real | Dores Principais | O que busca no Desperrengue |
| :--- | :--- | :--- | :--- |
| **1. Mariana Alves (34 anos)** — *Moradora / Modo Cliente* | Analista financeira, mora em apartamento alugado com o filho pequeno e trabalha em regime híbrido. | Medo de abrir o apartamento para desconhecidos indicados em grupos informais; já pagou adiantado por um reparo hidráulico que voltou a vazar no dia seguinte; precisa comprovar manutenções para a imobiliária. | Técnicos verificados por biometria, orçamento transparente, pagamento que só é liberado quando o problema está resolvido (via PIN), garantia real de 90 dias e laudo em PDF para a imobiliária. |
| **2. Carlos Eduardo Rocha (38 anos)** — *Eletricista NR-10 / Modo Profissional (MEI)* | Eletricista e técnico de climatização com 12 anos de profissão, formalizado como MEI. | Perdia de `R$ 150` a `R$ 300/mês` comprando "moedas" em apps de anúncios para clientes que nem respondiam; quando fechava serviços com troca de disjuntores, outros apps cobravam taxa em cima das peças. | Enviar orçamentos gratuitamente, receber chamados reais perto de onde está, **não pagar nenhuma taxa sobre peças/materiais** e ter certeza de que o valor do serviço já está garantido em custódia antes de sair de casa. |
| **3. Governança & Operação Soberana** — *Motor Autônomo + Cockpit CEO* | Administração executiva, auditoria antifraude e conciliação contábil/fiscal da SLU. | Escalar a verificação de milhares de documentos sem fila manual lenta, impedir fraudes de conluio ou contas falsas e manter a contabilidade fiscal do Simples Nacional sem bitributação. | Triagem biométrica e criptográfica automatizada (Argon + Carbon + SERPRO), mediação com regras claras de SLA (`6h` / `24h`) e painel executivo isolado em APK dedicado ([ADR-0023](../../docs/adr/0023-founder-sovereign-cockpit-dual-apk.md)). |

---

## 3. Histórias de Usuários (*User Stories*)

| ID | Persona | Eu quero... | Para que... | Critério Objetivo de Aceitação |
| :---: | :--- | :--- | :--- | :--- |
| `US-01` | Usuário Unificado | Cadastrar uma única conta verificada por biometria e CNH/RG e alternar entre **Cliente** e **Profissional** | Eu possa contratar serviços para minha casa e também oferecer meus serviços técnicos sem duplicar cadastros | Mesma entidade `public.profiles` com CPF único (`cpf_hash`) e chaves de modo instantâneas ([ADR-0005](../../docs/adr/0005-modelo-multi-modo-por-flags.md)). |
| `US-02` | Mariana (Cliente) | Descrever uma emergência doméstica falando no microfone e tirando foto na hora | Os técnicos entendam rapidamente o problema e eu receba instruções imediatas de segurança em até 60 segundos | Transcrição estruturada de voz + checklist imediato de contenção (ex.: fechar registro/disjuntor). |
| `US-03` | Mariana (Cliente) | Receber até 3 orçamentos gratuitos com valores separados de **Mão de Obra** e **Peças** | Eu compare preço e reputação de forma justa, sem leilões caóticos nem taxas escondidas | Bloqueio automático após 3 propostas ativas e exibição transparente do *Smart Split*. |
| `US-04` | Mariana (Cliente) | Que meu endereço completo (número e complemento) fique oculto até que eu aprove o profissional e esteja próximo do horário agendado | A privacidade e a segurança da minha família sejam preservadas durante a fase de cotação | Trava Temporal e Espacial `ADR-0022` com coordenadas ofuscadas antes da janela autorizada. |
| `US-05` | Carlos (Profissional) | Enviar orçamentos sem pagar moedas e lançar o valor das peças separado da minha mão de obra com Nota Fiscal | Eu trabalhe sem prejuízo prévio e receba `100%` do reembolso dos materiais comprados (`0%` de taxa) | Isenção `0,0%` em `materials_amount` auditada por chave NF-e de 44 dígitos na SEFAZ. |
| `US-06` | Mariana & Carlos | Que o pagamento PIX fique guardado em custódia e seja liberado mediante **PIN presencial de 4 dígitos** e fotos *Antes/Depois* | O profissional não leve calote e a cliente só libere o pagamento diante do serviço concluído no local | Validação GPS (`<= 150m`), fotos nativas não repetidas (`dHash`) e confirmação de PIN criptografado. |
| `US-07` | Mariana (Cliente) | Acionar a garantia de **90 dias** diretamente na aba **"Em Mediação"** caso o problema volte a ocorrer | O técnico original retorne sem custo ou um **2º especialista verificado** seja enviado pela plataforma | SLA de `6h` para aceite e `24h` para reparo pelo 1º técnico; se descumprido, despacho automático de Camada 3. |
| `US-08` | Mariana (Cliente) | Baixar o **Passaporte Oficial de Manutenção do Imóvel** em PDF após cada serviço | Eu possa comprovar manutenções técnicas junto à imobiliária, condomínio ou seguradora | PDF vetorial gerado com protocolo único e hash `SHA-256` conforme **ABNT NBR 5674**. |
| `US-09` | Carlos (Profissional) | Acompanhar na minha **Carteira Bipartida** o saldo livre para saque PIX e o saldo em maturação, evoluindo de nível por bom desempenho | Minha pontualidade e qualidade reduzam o prazo de liberação até o saque rápido na minha conta | Cálculo automático do *Relative Trust Score* ($RTS \in [0, 100]$) e trava *PIX Same-Holder* (mesmo CPF). |
| `US-10` | Governança / CEO | Auditar a saúde do Fundo Garantidor, conciliar impostos da SLU e exportar o pacote mensal do contador com segurança máxima | A operação mantenha solvência matemática e conformidade tributária sem expor funções administrativas no app público | APK exclusivo `main_founder.dart` (*Zero-Footprint* no APK público) e pacote `PDF + CSV SHA-256`. |

---

## 4. Requisitos Funcionais (`RF`)

| ID | Domínio | Descrição Objetiva do Requisito Funcional | Prioridade |
| :---: | :--- | :--- | :---: |
| `RF-01` | Identidade & Multi-Modo | Autenticar usuários via e-mail/senha com código OTP e OAuth2 PKCE, mantendo perfil único `public.profiles` capaz de operar nos modos **Cliente** e **Profissional**. | Alta |
| `RF-02` | KYC Biométrico & OCR | Realizar prova de vida facial ativa na câmera frontal (desafios de centralização, piscada e rotação) e captura guiada Frente/Verso de CNH ou RG com extração OCR e comparação facial (*Face Match*). | Alta |
| `RF-03` | Validação Criptográfica KYC | Validar matematicamente o CPF (Módulo 11), a assinatura digital governamental do QR Code VIO (ICP-Brasil/SENATRAN) no microsserviço `kyc_engine` e impedir cadastros duplicados (*anti-Sybil*). | Alta |
| `RF-04` | Catálogo & Triagem por Voz | Permitir abertura de pedidos nas **33 categorias residenciais** com fotos tiradas na hora, ditado por voz estruturado e exibição imediata de instruções de contenção em 60 segundos. | Alta |
| `RF-05` | Despacho Geográfico & Mapa | Localizar e ordenar especialistas elegíveis próximos ao imóvel (`1º, 2º, 3º`) combinando distância geográfica e faixa de reputação (*Tiered Waterfall* de 5 degraus). | Alta |
| `RF-06` | Privacidade Geográfica | Ocultar o endereço exato do cliente durante a cotação, exibindo apenas zona aproximada e liberando a coordenada precisa somente ao prestador contratado dentro da janela temporal/espacial autorizada. | Alta |
| `RF-07` | Orçamento *Smart Split* | Permitir até 3 orçamentos gratuitos por pedido, decompondo obrigatoriamente o preço em **Mão de Obra** (taxa de `12%` a `15%`) e **Peças/Materiais** (taxa `0%`, limitada a `60%` do total e comprovada por NF-e). | Alta |
| `RF-08` | Custódia (*Smart Escrow*) | Receber o pagamento via PIX, reter `100%` do valor em custódia segura durante a execução e segregar automaticamente `1,5%` da mão de obra para o Fundo Garantidor de 90 dias na liquidação. | Alta |
| `RF-09` | Execução Forense & PIN | Exigir check-in/check-out por GPS no local (`<= 150m`), checklist fotográfico *Antes e Depois* capturado pela câmera (com verificação `dHash` contra fotos repetidas) e validação do **PIN presencial de 4 dígitos** (ou liberação automática após `24h` sem contestação). | Alta |
| `RF-10` | Garantia 90 Dias (3 Camadas) | Disponibilizar a 4ª aba **"Em Mediação"** com comparador visual triplo (`ANTES | DEPOIS | RECLAMAÇÃO`), congelamento preventivo de repasse em maturação, SLA de `6h`/`24h` para retorno do 1º técnico e despacho automático cego de 2º especialista (Camada 3) custeado por *Clawback* / Fundo Garantidor. | Alta |
| `RF-11` | Carteira & Reputação | Exibir carteira digital dividida em **Saldo Disponível PIX** e **Saldo em Maturação** (`D+2`, `D+5` ou `D+7` conforme nível de confiança), avaliação mútua às cegas pós-serviço e selos de conquista. | Média |
| `RF-12` | Passaporte do Imóvel & LGPD | Gerar em PDF vetorial o **Passaporte Oficial de Manutenção (`ABNT NBR 5674`)** assinado com `SHA-256`, além de permitir exportação de dossiê pessoal e exclusão escopada de conta conforme a **LGPD**. | Média |

---

## 5. Requisitos Não Funcionais (`RNF` — Padrão ISO/IEC 25010)

| ID | Categoria ISO 25010 | Especificação Técnica Verificável | Meta / Limiar |
| :---: | :--- | :--- | :---: |
| `RNF-01` | Eficiência de Desempenho | Processamento pesado de imagens (`dHash`, análise facial, OCR local e montagem de PDF) executado fora da thread principal via `Isolate.run` no Flutter, mantendo fluidez visual em telas de `60 Hz` a `120 Hz`. | Orçamento de quadro $\le 8,33\text{ ms}$ (`0` travamentos de UI) |
| `RNF-02` | Escalabilidade de Busca | Busca geoespacial de prestadores otimizada por caixa delimitadora axial (*Axial Bounding Box*) e índices compostos B-Tree/GiST no PostgreSQL 17. | Complexidade $O(\log N + K)$ (latência `< 15 ms`) |
| `RNF-03` | Segurança de Dados (RLS) | `ENABLE ROW LEVEL SECURITY` ativo em todas as tabelas `public`; nenhuma tabela contábil ou forense aceita `UPDATE`/`DELETE` direto do cliente, operando exclusivamente via RPCs `SECURITY DEFINER`. | `100%` das mutações críticas via RPC segura |
| `RNF-04` | Confiabilidade Contábil | Todos os saldos, repasses, impostos e reservas operam em **aritmética inteira de centavos (`BIGINT`)**, eliminando erros de arredondamento de ponto flutuante, com aquisição de bloqueios em ordem canônica estrita para impedir *deadlocks*. | Deriva financeira `0,00` e `0` *deadlocks* |
| `RNF-05` | Privacidade e LGPD | Pseudonimização irreversível de CPF (`HMAC-SHA256 + Pepper`), limpeza de metadados GPS/EXIF em fotos públicas, criptografia `AES-256-GCM` em evidências de auditoria e explicação auditável de decisões automatizadas (Art. 20 LGPD). | Conformidade integral Lei nº 13.709/2018 |
| `RNF-06` | Portabilidade & Layout | Código Flutter único compatível com **Android, iOS e Web PWA**, utilizando container responsivo centralizado (`maxWidth: 480px`) e contraste acessível **WCAG AA/AAA**. | 3 plataformas a partir da mesma base `app/` |
| `RNF-07` | Testabilidade & CI/CD | Verificação contínua em GitHub Actions validando links Markdown, tipagem estrita das 14 Edge Functions Deno, compilação limpa das 45 migrações PostgreSQL 17 e baterias *Red Team*. | `2.852` testes Dart + `68` Python + `18` suítes SQL |

---

## 6. Restrições do Projeto

1. **Proibição de fotos da galeria em etapas forenses:** Evidências de conclusão, reclamação de garantia e prova de vida exigem captura ao vivo pelo sensor da câmera física para evitar montagens ou reciclagem de imagens antigas.
2. **Titularidade idêntica no saque PIX (*Same-Holder Lock*):** O profissional só pode sacar valores para chave PIX vinculada ao mesmo CPF validado em seu cadastro civil.
3. **Isolamento físico do painel executivo:** As rotinas de tesouraria societária da SLU compilam exclusivamente no ponto de entrada `app/lib/main_founder.dart`, nunca sendo embarcadas no APK público distribuído aos usuários.

---

## 7. Diagrama de Casos de Uso (Visão Integrada do Sistema)

```mermaid
flowchart LR
    Cliente(["Ator: Morador (Modo Cliente)"])
    Pro(["Ator: Técnico (Modo Profissional)"])
    Gov(["Atores Externos:\nSEFAZ / SERPRO / Gateway PIX"])

    subgraph Sistema["Fronteira do Sistema — Desperrengue (v2.41.0)"]
        UC1["UC-01: Realizar Cadastro Único\ne KYC Biométrico Ao Vivo + CNH/RG"]
        UC2["UC-02: Publicar Pedido (33 Categorias)\ncom Foto e Ditado por Voz (60s)"]
        UC3["UC-03: Enviar Orçamento Gratuito\ncom Smart Split (0% em Peças)"]
        UC4["UC-04: Pagar via PIX em Custódia\ne Liberar com PIN de 4 Dígitos"]
        UC5["UC-05: Acionar Garantia 90 Dias\n(Mediação 3 Camadas)"]
        UC6["UC-06: Emitir Passaporte do Imóvel\n(PDF ABNT NBR 5674)"]
        UC7["UC-07: Sacar Saldo Livre via PIX\nna Carteira Bipartida"]
    end

    Cliente --> UC1
    Pro --> UC1
    Cliente --> UC2
    Pro --> UC3
    Cliente --> UC4
    Pro --> UC4
    Cliente --> UC5
    Pro --> UC5
    Cliente --> UC6
    Pro --> UC7

    UC1 -. "Valida VIO / Datavalid" .-> Gov
    UC3 -. "Audita Chave NF-e 44d" .-> Gov
    UC4 -. "Liquida Split PIX" .-> Gov
```

---

## 8. Síntese Didática das Regras de Negócio e Rastreabilidade no Código

Para garantir que todas as promessas do negócio funcionem de verdade sem brechas para golpes, o sistema implementa **4 grupos de regras normativas**:

| Grupo Normativo | O que garante em linguagem simples | Implementação Real Auditada | Testes Automatizados |
| :--- | :--- | :--- | :--- |
| **3 Camadas de Garantia (`RN-CAM-01..03`)** | **Camada 1:** segura `100%` do pagamento até o PIN (ou 24h) e retém o repasse em maturação (`D+7`, `D+5` ou `D+2`). **Camada 2:** dá 90 dias de garantia com prazo de `6h` para o técnico responder e `24h` para consertar. **Camada 3:** se ele falhar, envia outro especialista pago pela retenção (*Clawback*) e pelo fundo de `1,5%`. | [`20261108110000_high_perf_warranty_antifraud_engine.sql`](../../supabase/migrations/20261108110000_high_perf_warranty_antifraud_engine.sql) e [`warranty_escrow_service.dart`](../../app/lib/core/services/warranty_escrow_service.dart) | [`fintech_warranty_security_test.dart`](../../app/test/fintech_warranty_security_test.dart) |
| **14 Travas Antifraude (`RN-AF-01..14`)** | Impedem conluio para sacar dinheiro do fundo (sorteio cego do 2º técnico sem vínculo prévio), bloqueiam GPS falso, rejeitam fotos repetidas (`dHash` 64 bits), auditam Nota Fiscal de peças na SEFAZ e travam contas laranjas. | [`perceptual_hash_guard.dart`](../../app/lib/core/security/perceptual_hash_guard.dart) e Edge Function [`sefaz-nfe-auditor`](../../supabase/functions/sefaz-nfe-auditor/index.ts) | [`red_team_warranty_and_kyc_forensics_test.dart`](../../app/test/red_team_warranty_and_kyc_forensics_test.dart) |
| **Marco Zero (`RN-MZ-01..05`)** | Resolve o início da operação em cidades novas: calcula a pontuação de confiança ($RTS$ de `0` a `100`) com bônus por KYC e qualificação técnica, distribuindo os chamados em cascata de 5 degraus. | Triggers SQL em [`supabase/migrations/`](../../supabase/migrations/) | [`supabase/tests/`](../../supabase/tests/) (`18` suítes SQL) |
| **KYC Biométrico (`RN-KYC-01..06`)** | Garante que a pessoa na frente do celular é real (bloqueando fotos de telas de monitor) e corresponde ao titular do documento CNH/RG válido. | [`document_ocr_and_liveness_service.dart`](../../app/lib/core/services/document_ocr_and_liveness_service.dart) e [`kyc_engine/app/`](../../kyc_engine/app/main.py) | [`argon_carbon_kyc_and_ux_test.dart`](../../app/test/argon_carbon_kyc_and_ux_test.dart) + `68` testes Pytest |
