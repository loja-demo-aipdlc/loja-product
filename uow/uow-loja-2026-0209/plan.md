# Plano (G2) · uow-loja-2026-0209 · Limites próprios do HospedaMais

UoW `feature`, R2, do G1 em loja-product#13. Este plano divide a mudança em quatro fatias e detalha a **fatia 1** e, no G2 incremental, a **fatia 2**. As
outras ganham um G2 incremental quando começarem. Dividir em fatias não muda o escopo: os 18 critérios continuam valendo.

## Fatias

| # | O que entrega | Critérios | Repositório | Classe |
| --- | --- | --- | --- | --- |
| **1** | **API: limites do HospedaMais, quanto ainda cabe e qual limite barrou, com o que fazer** | CA-02 a CA-12, CA-15, CA-16, CA-18 | loja-checkout-api | R2 |
| **2** | **Tela da loja: escolha e carrinho, chamando a API** (G2 incremental abaixo) | CA-01, e a exibição de CA-02 a CA-09 | loja-web e loja-checkout-api | R2 |
| 3 | Carrinho misto: cada gift card no seu limite | CA-13, CA-14 | loja-checkout-api | R2 |
| 4 | Bloqueio da análise antifraude sem cara de limite | CA-17 | loja-checkout-api | R2 |

Tudo fica atrás da flag `limite-proprio-hospedamais`, **desligada**. Pela DEC-11 (loja-product#16), que ajusta a DEC-08,
ela liga quando a tela (fatia 2) estiver pronta; as fatias 3 e 4 seguem depois. Pela DEC-10, quem desliga é o dono do
serviço, também por um G4 só de flag.

## Fatia 1 · o que muda

**Caminhos:** `src/checkout/limits.py` (novo), `src/checkout/app.py` (rota nova), o registro da flag (hoje em
`src/checkout/pricing/discount.py`), `tests/test_limites_hospedamais.py` (novo) e `tests/test_app.py`.

1. **Limites por SKU** em `limits.py`: só o `hospedamais`, com 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
   (DEC-01, DEC-05). Valores em centavos, como no resto do app.
2. **Uso do mês simulado.** O sistema de limites da empresa não existe nesta organização. O app guarda uma tabela fixa
   de clientes fictícios com o valor já comprado no mês (R$ 0, 1.000, 1.200, 1.500, 2.000 e 2.500, os casos dos
   critérios). O cliente é identificado pelo `customer_id` do corpo. Quem apresenta diz que é simulado.
3. **Rota `POST /carrinho/limites`.** Recebe o carrinho e, opcionalmente, o item que a pessoa quer adicionar. Devolve
   quanto ainda cabe (valor e unidades), qual limite restringe e, quando barra, qual limite foi atingido, o valor do
   limite, quanto resta e o que fazer. **Com a flag desligada, a rota responde 404**, e nada do que existe hoje muda.
4. **Regras da mensagem:**
   - O valor que ainda cabe é o menor entre o que resta no pedido e o que resta no mês. A mensagem fala desse limite.
   - Quando dois limites de valor estouram juntos, a mensagem fala só do que tem menos saldo e do que fazer (DEC-09,
     CA-18). Em empate, fala do pedido.
   - O que fazer: no limite do pedido, diminuir a quantidade ou o valor. No limite do mês, diminuir o valor ou esperar o
     próximo mês. No de unidades, diminuir a quantidade (DEC-07, CA-15, CA-16).
   - Nenhuma mensagem fala de risco, fraude ou análise antifraude, nem promete que a compra será concluída (RN-05,
     CA-05, CA-06). Os testes procuram essas palavras.
   - Os textos ficam num só lugar. São provisórios até o PO revisar no PR do código.

## Respostas da engenharia às perguntas do PRD

| Pergunta do PRD | Resposta nesta fatia |
| --- | --- |
| Como configurar os limites próprios | Tabela por SKU no app (`limits.py`), como o contrato prevê (regra por SKU) |
| Corpo do pedido com o carrinho misto e qual motivo vem com dois limites | Fatia 1 só trata HospedaMais. O carrinho misto é a fatia 3. Dois limites: DEC-09 |
| Cliente identificado na escolha | Sim, pelo `customer_id`. A tela da escolha é a fatia 2 |
| Falha técnica `503` | Fora: o sistema de limites é simulado e não falha. Se entra no escopo, é decisão do PO |
| Evento de analytics com SKU e motivo | Fora da fatia 1. Fica para quando houver medição real |
| Quem desliga se a fraude passar de 0,30% | Respondido na DEC-10 |

## Verificação

- **Testes antes do código, no mesmo PR.** Uma sessão escreve os testes a partir do `.feature`, sem ver o código. Outra
  sessão escreve o código até os testes passarem. Não é a independência de autor da CORE-15, que o perfil Base não
  exige; o PR diz isso.
- **Um teste por critério**, com o ID no nome (por exemplo, `test_ca_18_dois_limites_fala_do_mes`), com a flag ligada.
  Mais um teste com a flag desligada: a rota responde 404 e o total do carrinho não muda.
- **Na imagem publicada** (`test_app.py`, depois do merge): com a flag desligada, `/health` mostra a flag desligada e a
  rota responde 404.
- **Hoje, build e testes rodam só depois do merge.** Antes do merge, o PR mostra a saída dos testes rodados pelo autor, e
  quem revisa pode rodar de novo. O check do PR confere o quórum, não os testes.

## Ordem

1. Este G2 entra.
2. Os testes da fatia 1 são escritos, e o código depois.
3. O G3 entra com duas aprovações: missiodev (que declara a flag `limite-proprio-hospedamais`) e PedroLeale.
4. O deploy roda com a flag desligada, por um G4. Ligar a flag fica para depois da fatia 4 (DEC-08).

## Riscos e reversão

- **Com a flag desligada, nada muda para o cliente:** a rota nova responde 404, e o total do carrinho é o mesmo.
- **Erro na regra de limite:** só aparece com a flag ligada. Desligar a flag volta ao comportamento de hoje (DEC-10).
- **Sem mudança de esquema, de dados ou de infraestrutura.** Reverter o G3 também é seguro.

## Para o PO decidir no PR do código

- **Unidades e valor estourando juntos** (o CA-18 cobre só dois limites de valor): a proposta é falar das unidades,
  porque diminuir o valor não resolve. Isso fica registrado como decisão do PO, como a DEC-09.
- **Texto final das mensagens**, que hoje são provisórias.

## Fatia 2 · o que muda (G2 incremental)

A tela da loja, no componente novo `loja-web` (site estático em S3 + CloudFront, deploy pela uow-loja-2026-0210), e o
que a API precisa para ser chamada por ela. São **duas fatias**, uma por repositório, cada uma com o seu G3. Pela DEC-11,
a flag liga quando esta fatia estiver pronta, num G4 só para os dois componentes.

### Pedido de trabalho por fatia

Este bloco diz a quem implementa (pessoa ou agente) **em que componente** mexer. O repositório, os caminhos possíveis,
os donos e a autonomia vêm do catálogo do componente (`loja-policies/catalog`), e não deste plano: o plano não escolhe
repositório nem permissão.

```yaml
fatias:
  - id: 2a-tela
    componente: loja-web
    o_que: "Tela de escolha e carrinho do HospedaMais, mostrando o saldo e o que barrou, a partir da API"
    criterios: [CA-01, CA-02, CA-03, CA-04, CA-05, CA-06, CA-07, CA-08, CA-09]
    flag: limite-proprio-hospedamais
    caminhos: [site/, tests/]
    depende_de: [2b-cors]
  - id: 2b-cors
    componente: checkout-api
    o_que: "CORS para a origem da tela, só com a flag ligada"
    criterios: []
    flag: limite-proprio-hospedamais
    caminhos: [src/checkout/app.py, tests/test_cors.py, tests/test_app.py]
    depende_de: []
```

### 2a · Tela (loja-web)

**Caminhos:** `site/` e `tests/` (novos: `site/limites.js`, `site/app.js`, `site/estilo.css`; muda `site/index.html`).

1. **Flag pela release.** A tela lê o `/config.json` da release no ar, que o deploy grava com as flags do G4. **Com a
   flag desligada ou sem `config.json`, a página é a de hoje** e não chama a API.
2. **Cliente simulado.** Como na fatia 1, o cliente é escolhido numa lista de clientes fictícios (os `customer_id` da
   tabela de uso do mês), com o aviso "cliente de demonstração". Não há login.
3. **Escolha (CA-01).** Ao abrir o HospedaMais, a tela chama `POST /carrinho/limites` com o carrinho vazio e mostra o
   saldo do mês.
4. **Carrinho (CA-02 a CA-04).** A cada mudança, mostra quanto ainda cabe (valor e unidades) e qual limite restringe.
5. **Adicionar (CA-07 a CA-09).** Antes de adicionar, a tela pergunta à API com o item em `add`. Se a API barrar, o item
   não entra, e a tela mostra qual limite foi atingido, o valor dele, quanto resta e o que fazer.
6. **Textos (CA-05, CA-06).** As mensagens de limite vêm da API, que é o lugar único dos textos (fatia 1). A tela só tem
   rótulos. Nenhum texto da tela fala de risco, fraude ou análise antifraude, nem promete que a compra será concluída.
7. **Falha da API.** Erro de rede ou resposta inesperada mostra "não foi possível consultar o saldo agora", **nunca**
   como limite atingido (é o problema de hoje com o `503`, LAC-02). A compra não é finalizada nesta tela.

A API é a do ambiente de produção (URL da função, fixa no `site/app.js`). Não há segredo no site.

### 2b · CORS (loja-checkout-api)

**Caminhos:** `src/checkout/app.py`, `tests/test_cors.py` (novo) e `tests/test_app.py`. Os testes com a flag ligada ficam em
`tests/test_cors.py`, que chama o app no processo: o `tests/test_app.py` roda contra a imagem publicada, com a flag
desligada, e só confere que não há cabeçalho de CORS.

- Com a flag ligada, a API responde ao CORS só para a origem da tela (`https://d7l4qmbm9b7jt.cloudfront.net`), com
  `POST` e `content-type`. Com a flag desligada, nada muda: sem cabeçalho de CORS, como hoje.
- **Por que atrás da flag**, e não como fatia separada sem flag (o desenho da etapa web previa R1 sem flag): numa UoW
  `feature` R2 de squad reduzida, o G3 exige que um aprovador declare a fatia atrás de flag (CORE-36). E, com as duas
  fatias atrás da mesma flag, o motor recusa um G4 que ligue a flag na tela sem ligar na API ("o plano liga X sem a
  mudança dela em Y"). É assim que a dependência da tela na API fica conferida, sem regra nova.
- **Classe:** R2, a da UoW. Pela natureza seria R1, mas o motor não lê a classe por fatia deste plano: um PR sem fatia
  registrada fica com a classe da UoW, porque a classe só desce por decisão (CORE-12). O quórum R2 já é o que esta squad
  usa.

### Verificação da fatia 2

- **Testes antes do código**, como na fatia 1: uma sessão escreve os testes, outra o código.
- **Tela:** a lógica fica em `site/limites.js` (sem dependências), testada com `node --test` a partir das respostas da
  API em cada critério (CA-01 a CA-09), com o ID no nome do teste. Mais: flag desligada não chama a API; falha da API
  não aparece como limite; nenhum texto da tela tem as palavras proibidas.
- **CORS:** teste com a flag ligada (origem da tela recebe o cabeçalho; outra origem não) e desligada (nenhum
  cabeçalho).
- **De ponta a ponta, depois do deploy:** a tela no CloudFront com os clientes de CA-01, CA-03 e CA-08.
- **Limite honesto:** os scripts de CI local dos agentes foram feitos para Python. Para a tela, o CI local usa
  `node --test` e o rastreio de critérios; a análise estática (SAST) do JavaScript fica de fora nesta fatia.

### Ordem da fatia 2

1. Este G2 entra.
2. O pedido de trabalho é gerado a partir do bloco acima e do catálogo. Os agentes rodam só no repositório de cada fatia.
3. G3 da 2b (API) e G3 da 2a (tela), cada um com missiodev e PedroLeale; um aprovador declara a flag
   `limite-proprio-hospedamais`.
4. Um G4 só, pelo dono do serviço: deploy da API e primeiro deploy da tela, com a flag **ligada** nos dois (DEC-11).

### Riscos e reversão da fatia 2

- **Desligar a flag (DEC-10)** é um G4 com os dois componentes. Na API é imediato depois do deploy. Na tela, depende da
  troca do origin path e da invalidação do cache: **alguns minutos**, não instantâneo.
- **CORS errado:** a tela não consegue chamar a API e mostra "não foi possível consultar o saldo". Nenhuma compra muda.
- **Primeiro deploy da tela:** o `deploy.yml` do `loja-web` nunca rodou. Se o teste depois da troca falhar, o origin
  path volta à pasta inicial.

## Aprovação

G2 pelo Tech Lead (missiodev). G3 R2 com duas pessoas além do autor, uma delas dona do código.
