# Plano (G2) · uow-loja-2026-0209 · Limites próprios do HospedaMais

UoW `feature`, R2, do G1 em loja-product#13. Este plano divide a mudança em quatro fatias e detalha a **fatia 1** e, no G2 incremental, a **fatia 2**. As
outras ganham um G2 incremental quando começarem. Dividir em fatias não muda o escopo: os 18 critérios continuam valendo.

## Fatias

| # | O que entrega | Critérios | Repositório | Classe |
| --- | --- | --- | --- | --- |
| **1** | **API: limites do HospedaMais, quanto ainda cabe e qual limite barrou, com o que fazer** | CA-02 a CA-12, CA-15, CA-16, CA-18 | loja-checkout-api | R2 |
| **2** | **Tela da loja: escolha e carrinho, chamando a API** (G2 incremental abaixo) | CA-01, e a exibição de CA-02 a CA-09 | loja-web e loja-checkout-api | R2 |
| **3** | **Carrinho misto: cada gift card no seu limite, na API e na tela** (G2 incremental abaixo) | CA-13, CA-14 | loja-checkout-api e loja-web | R2 |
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
  - id: 2c-visual
    componente: loja-web
    o_que: "A tela de escolha e o carrinho seguem as telas de referência do G1 (adr/telas), sem mudar o comportamento da 2a"
    criterios: [CA-01, CA-02, CA-03, CA-04, CA-05, CA-06, CA-07, CA-08, CA-09]
    flag: limite-proprio-hospedamais
    caminhos: [site/, tests/]
    referencias: [adr/telas/escolha.jpg, adr/telas/carrinho.jpg, adr/telas/carrinho-hoje.jpg]
    depende_de: [2a-tela]
  - id: 2d-api-texto
    componente: checkout-api
    o_que: "Concordância da mensagem de bloqueio por unidades: 'ainda cabe 1 unidade' (hoje: 'ainda cabem 1 unidade')"
    criterios: [CA-09]
    flag: limite-proprio-hospedamais
    caminhos: [src/checkout/limits.py, tests/]
    depende_de: []
  - id: 2e-tela-acabamento
    componente: loja-web
    o_que: "Clique duplo e resposta velha não mudam o carrinho; a ilustração segue a tela de referência"
    criterios: [CA-07, CA-08, CA-09]
    flag: limite-proprio-hospedamais
    caminhos: [site/, tests/]
    referencias: [adr/telas/escolha.jpg, adr/telas/carrinho.jpg]
    depende_de: [2c-visual]
  - id: 3a-api-misto
    componente: checkout-api
    o_que: "Carrinho misto: o HospedaMais no limite próprio e o RotaJá no limite comum, cada um conferido sem contar o outro"
    criterios: [CA-13, CA-14]
    flag: limite-proprio-hospedamais
    caminhos: [src/checkout/limits.py, src/checkout/app.py, tests/]
    depende_de: []
  - id: 3b-tela-misto
    componente: loja-web
    o_que: "Vitrine com HospedaMais e RotaJá; o carrinho mostra os dois e diz qual gift card barrou, a partir da API"
    criterios: [CA-13, CA-14]
    flag: limite-proprio-hospedamais
    caminhos: [site/, tests/]
    referencias: [adr/telas/escolha.jpg, adr/telas/carrinho.jpg]
    depende_de: [3a-api-misto]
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

## Fatia 2c · visual da tela (G2 incremental)

**Por quê.** A tela da 2a está em produção e cumpre CA-01 a CA-09, mas não segue as telas que o PO aprovou no G1. O PRD
citava as telas só pelo código SHA-256, e o pedido de trabalho não as levou ao agente. A [ADR-0001](adr/0001-telas-de-referencia.md)
traz as imagens para esta pasta e diz que a tela as segue.

**Componente e caminhos:** `loja-web`, `site/` e `tests/`. Os testes da 2a continuam valendo e não podem ser
enfraquecidos: o comportamento não muda. A flag continua `limite-proprio-hospedamais`, já ligada em produção. Por isso o
G4 desta fatia é só deploy do `loja-web`, e a mudança aparece para os clientes assim que o deploy termina.

### O que a tela passa a ter

**Escolha** (`adr/telas/escolha.jpg`), de cima para baixo:
1. Cabeçalho verde-escuro com "‹ Gift card" e a **ilustração do cartão HospedaMais** (casa, sol e colina, com o valor
   escolhido no cartão), desenhada no site.
2. Painel claro, de cantos arredondados, sobreposto ao cabeçalho: título **HospedaMais**; "Valor" com quatro botões
   (R$ 50, R$ 100, R$ 200, R$ 500; o escolhido em verde); "Quantidade" com os botões − e + (de 1 a 5).
3. Caixa creme com o saldo do mês: "Neste mês você ainda pode comprar R$ X em HospedaMais", com X vindo da API (CA-01).
   Quando a API barrar, a mesma caixa mostra a mensagem da API em destaque de alerta (CA-07 a CA-09).
4. Botão escuro de largura total: "Adicionar" à esquerda e o total (valor × quantidade) à direita.

**Carrinho** (`adr/telas/carrinho.jpg`), aberto depois de um "Adicionar" que a API aceitou:
1. "‹ Voltar à vitrine", que volta à escolha, e o título **Seu carrinho**.
2. O item num cartão cinza: miniatura da ilustração, "HospedaMais", "R$ X cada" e os botões − e +. O + pergunta à API
   antes (como o "Adicionar"); o − sempre pode.
3. Caixa creme "Você ainda pode adicionar R$ X", e abaixo "Neste pedido, restam R$ Y. No mês, restam R$ Z." (CA-02 a
   CA-04), com os números da API. Sem espaço restante, a caixa mostra a mensagem da API.
4. Linha divisória, "Total" e o valor em destaque, e o botão escuro "Ir para o pagamento".

**Exceções às telas, decididas aqui:**
- **Cliente de demonstração:** uma faixa discreta no topo, acima do cabeçalho, com a lista dos clientes fictícios e
  o aviso "Cliente de demonstração: não há login". Não está nas telas, mas a demo precisa dela (2a, item 2).
- **Pagamento fora desta fatia:** "Ir para o pagamento" aparece desabilitado, com a nota "Demonstração: o pagamento não
  está nesta versão". A compra não é finalizada aqui (2a, item 7).
- **Tamanho:** as telas são de celular (390 px). No computador, a tela fica numa coluna dessa largura, centralizada.
- **Falha da API:** continua "não foi possível consultar o saldo agora", na caixa creme, nunca como limite (LAC-02).
- **Flag desligada:** continua a página de hoje, sem chamar a API.

**Visual:** cores das telas (verde-escuro do cabeçalho e do botão escolhido, creme da caixa de saldo, cinza dos botões
e do cartão do item, azul-marinho quase preto do botão principal); títulos em fonte geométrica pesada; cantos bem
arredondados. Sem dependência nova além de, no máximo, uma fonte do Google Fonts.

### Verificação da 2c

- **Testes antes do código**, em sessões separadas. Os testes da 2a continuam passando. Os testes novos cobrem a lógica
  nova (total, quantidade de 1 a 5, + do carrinho perguntando à API, troca entre escolha e carrinho) em `site/limites.js`
  ou num módulo novo sem dependências.
- **Comparação visual:** capturas da tela local em 390 × 844, na escolha (c-mes-1000, R$ 500 × 3) e no carrinho
  (c-mes-1500 com 3 × R$ 500), lado a lado com as telas-alvo, no PR do G3. O revisor aponta cada diferença que não esteja
  nas exceções acima.
- **Depois do deploy:** as mesmas capturas na URL do CloudFront.

### Ordem da 2c

1. Este G2 entra (Tech Lead).
2. O pedido de trabalho leva as telas (`referencias`). As sessões rodam no clone do `loja-web`.
3. G3 com missiodev e PedroLeale; um aprovador declara a flag `limite-proprio-hospedamais`. O PO (missiodev) confere as
   capturas.
4. G4 só do `loja-web` (deploy; nenhuma flag muda), aprovado pelo dono do serviço, e o deploy.

**Reversão:** um G4 com o artefato da 2a, que está em produção hoje (`sha256:5917614b…`).

## Fatias 2d e 2e · acabamento antes da gravação (G2 incremental)

A tela e a API estão em produção com a flag ligada. Três defeitos aparecem para quem usa, e as revisões da 2a e da 2c os
apontaram. Nenhum muda regra de limite.

### 2d · Texto da API (checkout-api)

Na mensagem de bloqueio por unidades, o verbo concorda com o número: "ainda cabe 1 unidade" e "ainda cabem 2 unidades".
Com 0, "não cabe mais nenhuma unidade". Só `src/checkout/limits.py` e os testes; as outras mensagens ficam como estão.

### 2e · Acabamento da tela (loja-web)

1. **Clique duplo (CA-07 a CA-09).** Enquanto a consulta à API não volta, "Adicionar" e o "+" do carrinho ficam
   desabilitados. Um segundo clique não adiciona de novo, e o item nunca passa do limite por isso.
2. **Resposta velha.** Se o cliente de demonstração mudar durante uma consulta, a resposta da consulta anterior é
   descartada e não muda a tela nem o carrinho do cliente novo.
3. **Ilustração.** A casa do cartão segue `adr/telas/escolha.jpg`: maior, à esquerda do centro e encostada no sol.
4. **Fora da tela de celular.** No computador, o fundo em volta da coluna usa o verde-escuro do cabeçalho, sem branco
   liso.

### Decisões do PO registradas aqui (revisão da 2c)

- **Qual limite restringe, no carrinho:** fica pela comparação "Neste pedido, restam R$ Y. No mês, restam R$ Z." O menor
  dos dois é o que restringe; a tela não precisa nomear.
- **"gift cards"** no título da caixa do carrinho ("Você ainda pode adicionar R$ X e N gift cards") é o texto aprovado,
  como no texto original da Ideia C.

### Verificação e ordem

Testes antes do código, em sessões separadas. A 2e compara capturas com as telas de referência (revisor visual). G3 de
cada fatia com missiodev e PedroLeale; um G4 com os dois componentes, só deploy (a flag não muda).

## Fatia 3 · carrinho misto (G2 incremental)

**Por quê.** Pela DEC-11, a flag ligou com a tela, e o PRD registrou o risco aceito: com a flag ligada, um carrinho com
HospedaMais e outro gift card não confere o outro contra o limite comum (CA-13 e CA-14). Esta fatia fecha esse risco. A
tela de hoje só vende HospedaMais, então o carrinho misto só aparece para o cliente se a tela também mudar: por isso são
**duas fatias**, uma por repositório, cada uma com o seu G3, e um G4 só.

**O que este plano lê do PRD, sem decisão nova:**
- **Limites separados, sem teto combinado** (DEC-06: "cada um segue o seu próprio limite"). A pendência do teto combinado
  continua com a Prevenção à Fraude. Se ela pedir um teto, é G1 incremental e fatia nova.
- **O limite comum vale por gift card.** Na demo, o único outro gift card é o RotaJá, então ler o limite comum por gift
  card ou somando os outros dá o mesmo resultado. A leitura fica registrada aqui para quando houver um terceiro.
- **A mensagem nova para o RotaJá vale só no carrinho misto.** A pendência sobre o RotaJá comprado sozinho continua com a
  pessoa de Produto. Na tela, o RotaJá só é vendido com a flag ligada, e então sempre passa por esta rota.

### 3a · API (checkout-api)

**Caminhos:** `src/checkout/limits.py`, `src/checkout/app.py` (se o corpo mudar) e `tests/`.

1. **Limite por SKU.** `hospedamais` segue o limite próprio (5 unidades, R$ 2.000 por pedido e R$ 3.000 por mês). `rotaja`
   segue o limite comum (2 unidades, R$ 500 por pedido e R$ 1.000 por mês, RN-01 e RN-02). Cada SKU é conferido só com os
   itens dele: o HospedaMais não conta no limite do RotaJá, e o RotaJá não conta no do HospedaMais (CA-13, CA-14). Um SKU
   fora dessa tabela continua fora da rota, como hoje.
2. **Uso do mês simulado do RotaJá:** R$ 0 para todos os clientes de demonstração (CA-13 e CA-14 partem de "o cliente não
   comprou nada no mês"). Quem apresenta diz que é simulado.
3. **Contrato compatível com a tela de hoje.** O corpo do pedido não muda (`customer_id`, `items` e `add`, cada item com o
   `sku`). A resposta ganha:
   - `sku`: de qual gift card os campos de hoje falam. É o SKU do `add`, quando houver; sem `add`, o `hospedamais`, como hoje;
   - `por_sku`: para cada gift card do carrinho (e do `add`), quanto ainda cabe, os saldos do pedido e do mês e qual limite
     restringe.
   Para um carrinho só de HospedaMais, os campos de hoje continuam com os mesmos valores, e a tela em produção segue
   funcionando sem mudança.
4. **Mensagem do RotaJá (CA-14).** O mesmo formato da fatia 1 (qual limite, o valor dele, quanto resta e o que fazer),
   com o nome do gift card: por exemplo, "Limite de unidades do RotaJá atingido: …". Ela não cita o HospedaMais, não fala
   de risco, fraude ou análise antifraude e não promete a compra (RN-05). Os textos continuam num só lugar e são
   provisórios até o PO revisar no G3.

### 3b · Tela (loja-web)

**Caminhos:** `site/` e `tests/`.

1. **Vitrine com dois gift cards.** Na escolha, a pessoa troca entre HospedaMais e RotaJá. O RotaJá tem os valores R$ 50,
   R$ 100, R$ 200 e R$ 250, uma ilustração própria (estrada e carro, no mesmo estilo do cartão do HospedaMais) e o mesmo
   leiaute das telas de referência. A quantidade vai de 1 até o limite do gift card escolhido.
2. **Carrinho com os dois.** Cada item no seu cartão, com o nome do gift card. A caixa de saldo mostra o que ainda cabe
   de cada gift card do carrinho, a partir de `por_sku`.
3. **Barrou (CA-14).** Quando a API barra, o item não entra e a tela mostra a mensagem da API, que diz qual gift card e
   qual limite. Os outros itens do carrinho não mudam.
4. **Tudo o que já vale continua:** os textos de limite vêm da API, clique duplo e resposta velha não mudam o carrinho,
   falha da API nunca aparece como limite, e com a flag desligada a página é a de hoje.
5. **Sem `por_sku` na resposta** (a API de antes da 3a), a tela se comporta como hoje, só com o HospedaMais. Assim a ordem
   dos deploys não quebra nada.

**Exceção às telas de referência:** não há tela de referência do RotaJá. A tela dele segue o leiaute do HospedaMais, e o PO
confere as capturas no G3.

### Verificação da fatia 3

- **Testes antes do código, em sessões separadas** (`Session-Role: tests` e `Session-Role: code`). A sessão do código não
  mexe nos testes ligados a critério: a verificação confere (nível essencial, spec 11.2).
- **API:** um teste por critério, com o ID no nome (`test_ca_13_…`, `test_ca_14_…`), e um teste de compatibilidade: para
  um carrinho só de HospedaMais, a resposta dos casos da fatia 1 não muda. Os testes da fatia 1 continuam passando sem
  alteração.
- **Tela:** a fixture das respostas da API (`tests/fixtures/checkout-api-carrinho-limites.json`) é gerada de novo com o
  código da 3a e ganha os casos de CA-13 e CA-14. Testes com `node --test` para a vitrine com dois gift cards, o carrinho
  misto, o bloqueio do RotaJá e a resposta sem `por_sku`. Capturas em 390 × 844: a escolha do RotaJá e o carrinho de
  CA-14 (c-mes-0, 3 × R$ 500 de HospedaMais e 2 × R$ 100 de RotaJá, tentando o terceiro RotaJá).
- **Depois do deploy:** o mesmo caso de CA-14 na URL do CloudFront. É o "depois" da demo.

### Ordem da fatia 3

1. Este G2 entra.
2. Pedido de trabalho de cada fatia, gerado deste bloco e do catálogo. Primeiro a 3a, porque a fixture da tela sai dela.
3. G3 da 3a e G3 da 3b, cada um com a aprovação do code owner (missiodev). O PO confere a fidelidade aos critérios e as
   capturas.
4. Um G4 com os dois componentes, só deploy (a flag não muda), aprovado pelo dono do serviço.

### Riscos e reversão da fatia 3

- **A flag já está ligada:** a mudança chega aos clientes no deploy. Desligar a flag (DEC-10) volta à página de antes da
  tela, como em qualquer fatia desta UoW.
- **Erro na regra do carrinho misto:** a reversão é um G4 com os artefatos que estão em produção hoje (G4 loja-product#24).
- **Sem mudança de esquema, de dados ou de infraestrutura.**

## Aprovação

G2 pelo Tech Lead (missiodev). G3 R2 com duas pessoas além do autor, uma delas dona do código. Desde a rodada 4 da spec
(nível essencial, desde 04/12/2026), o G3 R2 fecha com o code owner (missiodev) e uma pessoa independente, que
pode ser o PO revisando a fidelidade, com testes de sessão separada.
