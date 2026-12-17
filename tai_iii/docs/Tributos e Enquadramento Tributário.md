# Tributos e Enquadramento Tributário — Desperrengue (`v2.41.0`)

> **Disciplina:** Trabalho Acadêmico Integrado III (TAI III) — Ciência da Computação (PUC Minas — Campus Poços de Caldas)  
> **Entregável:** Planejamento Tributário, Espécies Tributárias Constitucionais e Blindagem Fiscal *Smart Split* (Etapa 2)  
> **Navegação Rápida:** [Voltar ao Hub `tai_iii/README.md`](../README.md) · [Plano de Negócios](./Plano%20de%20Neg%C3%B3cios.md) · [Custos e Despesas](./Custos%20e%20Despesas.md)

---

## 1. Fundamentação: As 5 Espécies Tributárias da Constituição Federal de 1988

Tributos são pagamentos compulsórios previstos em lei e vinculados a um fato gerador. A Constituição Federal brasileira de 1988 estabelece **cinco espécies tributárias**. Na tabela abaixo, analisa-se cada uma delas e sua incidência prática sobre a operação do **Desperrengue**:

| Espécie Tributária (CF/88) | Definição Clara | Exemplos no Brasil | Incide sobre o Desperrengue? Como? |
| :--- | :--- | :--- | :--- |
| **1. Impostos** | Tributos não vinculados a uma contraprestação estatal específica; incidem sobre renda, consumo ou patrimônio e dividem-se em **Federais**, **Estaduais** e **Municipais**. | • **Federais:** IRPJ, IPI<br/>• **Estaduais:** ICMS, IPVA<br/>• **Municipais:** **ISS (ISSQN)**, IPTU | **SIM (ISSQN e IRPJ, unificados no DAS):** O **ISS municipal** (Poços de Caldas/MG) e o **IRPJ federal** incidem apenas sobre a **comissão de intermediação (`13,5%`)**. Não há IPI (não há indústria) nem ICMS próprio (a plataforma não revende peças; apenas intermedia o reembolso comprovado por NF-e). |
| **2. Taxas** | Tributos vinculados à prestação efetiva/potencial de um serviço público específico ou ao exercício do poder de polícia (fiscalização). | Taxa da Junta Comercial, Alvará de Localização e Fiscalização, Vistoria de Bombeiros (AVCB), Emissão de Documentos, Coleta de Lixo. | **SIM (Taxas societárias e municipais):** Taxa de constituição da SLU na **JUCEMG** e Taxa de Fiscalização/Alvará Municipal na Prefeitura de Poços de Caldas/MG (classificadas em G&A). |
| **3. Contribuições Especiais** | Instituídas pela União com finalidade específica (seguridade social, financiamento do trabalhador, categorias profissionais). | **PIS/PASEP**, **COFINS**, **CSLL**, **CPP/INSS** e contribuições sindicais/sistema S. | **SIM (unificadas no DAS):** PIS/PASEP, COFINS, CSLL e CPP já estão embutidas dentro da alíquota única mensal do **Simples Nacional (Anexo III)**, além da retenção de `11%` de INSS sobre o eventual pró-labore do sócio. |
| **4. Contribuições de Melhoria** | Cobradas apenas quando uma obra pública gera valorização imobiliária direta no imóvel do contribuinte. | Pavimentação ou obra urbana que valoriza sede própria. | **NÃO aplicável** na operação digital *asset-light* (sem imóveis próprios). |
| **5. Empréstimos Compulsórios** | Exclusivos da União mediante Lei Complementar para calamidade pública, guerra externa ou investimento público urgente, com previsão de restituição. | Situações constitucionais excepcionais (Art. 148 CF/88). | **NÃO há nenhum vigente** no país aplicável à atividade. |

---

## 2. Escolha do Regime Tributário Ideal para o Desperrengue

A escolha do regime tributário depende de dois fatores centrais: **faturamento anual projetado** e **segmento econômico de atuação**.

### 2.1. Enquadramento Societário e Cadastral
- **Tipo Societário:** **SLU — Sociedade Limitada Unipessoal (Natureza Jurídica `206-2`)**, protegendo o patrimônio pessoal sem necessidade de sócio meramente formal;
- **Município Sede:** **Poços de Caldas / MG** (emissão de **NFS-e** via sistema municipal com certificado **e-CNPJ A1**);
- **CNAE Principal:** **`6319-4/00`** — *Portais, provedores de conteúdo e outros serviços de informação na internet* (com correspondência municipal de intermediação digital — Subitem `10.05` da LC nº 116/2003);
- **Regime Escolhido:** **Simples Nacional — Anexo III** (Lei Complementar nº 123/2006).

### 2.2. Por que o Simples Nacional (Anexo III) Vence o Lucro Presumido e o Lucro Real?

1. **Alíquota inicial de apenas `6,00%` em guia única (DAS):** Na 1ª faixa do Anexo III (receita bruta própria acumulada de até `R$ 180.000,00` em 12 meses), todos os impostos e contribuições federais e municipais somam `6,00%`. Como a receita própria do Desperrengue é de `13,5%` sobre a mão de obra, essa 1ª faixa comporta até **`R$ 1.333.333,33` de serviços movimentados (GMV) por ano** pagando apenas `6%` sobre a comissão!
2. **Dupla proteção contra o Anexo V (`15,5%`):** Além do CNAE `6319-4/00` ser nativo do Anexo III, a política contábil do repositório ([Manual Técnico SLU CPC 47](../../docs/juridico_e_contabil_slu/03_MANUAL_TECNICO_CONTADOR_CPC47_ANEXO_III_POCOS_MG.md)) prevê trava adicional pelo **Fator R $\ge 28\%$** (relação entre folha/pró-labore e receita de comissões), assegurando permanência inquestionável no Anexo III sem encargo patronal extra de `20%` de INSS.
3. **Vantagem frente ao Lucro Presumido:** No Lucro Presumido em município com ISS de `5%`, a carga combinada (`ISS 5,00% + PIS 0,65% + COFINS 3,00% + IRPJ 4,80% + CSLL 2,88%`) atinge **`16,33%`** sobre o faturamento, além de exigir `20%` de INSS patronal sobre a folha — quase **o triplo** da carga inicial do Simples Nacional Anexo III (`6,00%`).

---

## 3. O Coração da Engenharia Fiscal: *Smart Split*, Cláusula-Mandato e CPC 47

O maior erro fiscal que pode quebrar um marketplace iniciante no Brasil é deixar `100%` do dinheiro pago pelo cliente cair como receita própria da plataforma e só depois transferir ao prestador. Se isso ocorrer sem segregação jurídica e contábil, a Receita Federal e a Prefeitura podem cobrar imposto sobre **todo o valor do serviço e até sobre as peças compradas pelo técnico** (bitributação).

O **Desperrengue (`v2.41.0`)** elimina esse risco na raiz por meio de **três mecanismos integrados**:
1. **Cláusula-Mandato Mercantil (Arts. 653 a 691 do Código Civil):** Nos Termos de Uso, o prestador outorga mandato expresso para que a plataforma receba em custódia e liquide os valores em seu nome.
2. **Norma Contábil NBC TG 47 / CPC 47 (Agente vs. Principal):** A plataforma atua juridicamente como **Agente Intermediador**, reconhecendo como Receita Bruta exclusivamente sua comissão própria.
3. **Auditoria Automática da NF-e de Peças (`sefaz-nfe-auditor`):** A parcela de materiais (`0%` de comissão) exige chave de acesso de **44 dígitos** validada por Módulo 11 na SEFAZ, comprovando que se trata de mero reembolso de mercadoria já tributada pelo ICMS no varejo.

```mermaid
flowchart LR
    Pix["Pagamento PIX do Cliente\nExemplo: R$ 500,00\n(R$ 300 MO + R$ 200 Peças)"] --> Split{"Segregação Contábil CPC 47\n& Smart Split na Fonte"}

    Split --> P1["R$ 255,00 (85% da MO)\nPassivo de Repasse ao Técnico\nBase DAS da SLU = R$ 0,00"]
    Split --> P2["R$ 200,00 (100% das Peças c/ NF-e)\nReembolso por Conta e Ordem\nBase DAS da SLU = R$ 0,00"]
    Split --> P3["R$ 4,50 (1,5% da MO)\nProvisão Fiduciária Garantia 90d\n(Passivo Vinculado CDC Art. 26)"]
    Split --> P4["R$ 40,50 (13,5% da MO)\nRECEITA PRÓPRIA TRIBUTÁVEL\nEmite NFS-e e recolhe DAS Anexo III"]
```

---

## 4. Simulação Numérica Comparativa (Ordem de `R$ 500,00`)

Considere uma ordem de serviço residencial de **`R$ 500,00`** (`R$ 300,00` de Mão de Obra + `R$ 200,00` de Peças com NF-e), com taxa total de `15%` sobre a mão de obra (`R$ 40,50` de receita operacional própria + `R$ 4,50` reservados ao Fundo Garantidor):

| Cenário Tributário Simulado | Base Tributada | Alíquota Aplicada | Tributo Pago por Serviço | Resultado Operacional da Plataforma (após imposto) |
| :--- | :---: | :---: | :---: | :---: |
| **1. Modelo Errado (Sem Split — Tributando o GMV no Lucro Presumido)** | `R$ 500,00` | `16,33%` | `R$ 81,65` | **Prejuízo de `-R$ 41,15`** por serviço (Inviável) |
| **2. Modelo Errado (Sem Split — Tributando o GMV no Simples Intermediário)** | `R$ 500,00` | `11,33%` | `R$ 56,65` | **Prejuízo de `-R$ 16,15`** por serviço (Inviável) |
| **3. Desperrengue *Smart Split* (Escala — Simples Anexo III Faixa Interm.)** | **`R$ 40,50` a `R$ 45,00`** | `11,33%` | **`R$ 4,59` a `R$ 5,10`** | **Lucro Operacional de `+R$ 35,40` a `+R$ 35,91`** |
| **4. Desperrengue *Smart Split* (Ano 1 — Simples Anexo III 1ª Faixa)** | **`R$ 40,50`** (`13,5%` MO) | **`6,00%`** | **`R$ 2,43`** (`0,49%` do GMV) | **Lucro Operacional de `+R$ 38,07` (`94%` pós-DAS)** |

**Conclusão fiscal:** A arquitetura tributária do **Desperrengue** é **100% lícita, auditável ao centavo** (exportando mensalmente o pacote `PDF + CSV SHA-256` para o contador) e reduz em **mais de `91%`** a base tributável frente à abordagem ingênua, transformando uma operação que daria prejuízo em um negócio altamente rentável.
