# Plano (G2) · uow-loja-2026-0209 · Limites próprios do HospedaMais

UoW `feature`, R2, do G1 em loja-product#13. Este plano divide a mudança em quatro fatias e detalha a **fatia 1**. As
outras ganham um G2 incremental quando começarem. Dividir em fatias não muda o escopo: os 18 critérios continuam valendo.

## Fatias

| # | O que entrega | Critérios | Repositório | Classe |
| --- | --- | --- | --- | --- |
| **1** | **API: limites do HospedaMais, quanto ainda cabe e qual limite barrou, com o que fazer** | CA-02 a CA-12, CA-15, CA-16, CA-18 | loja-checkout-api | R2 |
| 2 | Tela da loja: escolha e carrinho, chamando a API | CA-01, e a exibição de CA-02 a CA-09 | a definir no G2 da fatia | a definir |
| 3 | Carrinho misto: cada gift card no seu limite | CA-13, CA-14 | loja-checkout-api | R2 |
| 4 | Bloqueio da análise antifraude sem cara de limite | CA-17 | loja-checkout-api | R2 |

Tudo fica atrás da flag `limite-proprio-hospedamais`, **desligada**. Pela DEC-08, ela só liga depois das quatro fatias,
quando o cliente puder usar a mudança de ponta a ponta, por um G4 só de flag. Pela DEC-10, quem desliga é o dono do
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

## Aprovação

G2 pelo Tech Lead (missiodev). G3 R2 com duas pessoas além do autor, uma delas dona do código.
