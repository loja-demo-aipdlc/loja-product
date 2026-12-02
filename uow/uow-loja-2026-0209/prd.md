# PRD · Limites próprios do HospedaMais · uow-loja-2026-0209

Gerado sem IA a partir do pacote da squad (`5b8f4609560f4892`). Mudar este arquivo depois do G1 é G1 incremental.
Empresa, pessoas e números são fictícios. Os códigos citados (EVID-, RN-, TEC-, LAC-, OBJ-, JOR-) são das fontes
fictícias da demo, que não estão neste repositório.

## Problema
- O limite comum (2 unidades e R$ 500 por pedido, R$ 1.000 por mês) é igual para todo gift card e não cobre o valor de uma hospedagem (EVID-02, EVID-03; RN-01, RN-02).
- O limite mensal só aparece no checkout, depois de montar o carrinho (EVID-04, JOR-01).
- A mensagem é genérica ("limite excedido") e não diz qual limite foi atingido (EVID-05, TEC-01).
- Os chamados são uma amostra de quatro casos. Mostram dores, não medem frequência (EVID-02 a 05).

## O que muda
- Só o HospedaMais passa a ter limites próprios, no teto de RN-04 para risco baixo: 5 unidades e R$ 2.000 por pedido, R$ 3.000 por mês (DEC-01, DEC-05; EVID-06, RN-04).
- Na escolha do gift card, o cliente vê o saldo do mês (DEC-03, CA-01).
- No carrinho, o cliente vê quanto ainda pode adicionar, contando o pedido e o mês (DEC-03, CA-02 a CA-04).
- No carrinho com outros gift cards, cada um segue o seu próprio limite: HospedaMais no limite próprio, os outros no limite comum (DEC-06, CA-13, CA-14).
- Quando um limite impede a compra, a mensagem diz qual limite foi atingido e quanto resta, sem mostrar risco nem análise antifraude (RN-05, CA-05, CA-07 a CA-09).
- A mensagem também diz o que a pessoa pode fazer: diminuir a quantidade ou o valor, ou esperar o próximo mês se for o limite do mês (DEC-07, CA-15, CA-16).
- Bloqueio da análise antifraude não aparece como limite nem traz essa orientação (RN-03, RN-05, CA-17).

## Fica fora
- Score do cliente: fora por enquanto (DEC-04).
- Outros gift cards: só o HospedaMais recebe limites próprios (DEC-05). Os demais seguem com RN-01 e RN-02.
- Mudança do limite comum: exige aprovação da Prevenção à Fraude (RN-01, RN-02).

## Decisões de Produto (frase exata)
| ID | Decisão | Frase exata | Quem |
| --- | --- | --- | --- |
| DEC-01 | Explorar a opção C, com os limites no teto do que a pessoa pode decidir | Vamos explorar a C, com os limites no teto do que eu posso decidir. | Pessoa de Produto (nome não informado) |
| DEC-02 | Medir em março de 2027, fora das férias; meta de 3.000 pedidos de HospedaMais no mês; se chegar e a fraude ficar dentro do limite, manter; se não chegar, melhorar | Então vamos medir em março de 2027, fora das férias. A meta é chegar a 3.000 pedidos de HospedaMais no mês. Se chegar e a fraude ficar dentro do limite, a gente mantém. Se não chegar, melhora. | Pessoa de Produto (nome não informado) |
| DEC-03 | Manter o saldo na escolha; no carrinho, mostrar quanto ainda dá para adicionar, contando o pedido e o mês | Quero manter o saldo na escolha. No carrinho, mostra quanto ainda dá pra adicionar, contando o pedido e o mês. Registra esse ajuste. | Pessoa de Produto (nome não informado) |
| DEC-04 | O score do cliente fica fora por enquanto | Ótimo! O score fica fora por enquanto. Pode fechar a proposta pra eu revisar com o [Tech Lead]. | Pessoa de Produto (nome não informado) |
| DEC-05 | A C vale só para o HospedaMais e entra no escopo | Bem visto! A C vale só para o HospedaMais e entra no escopo. | Pessoa de Produto (nome não informado) |
| DEC-06 | No carrinho com outros gift cards, cada um segue o seu próprio limite | No carrinho com outros gift cards, cada um segue o seu próprio limite. | Pessoa de Produto (nome não informado) |
| DEC-07 | Quando barrar, a mensagem diz também o que a pessoa pode fazer: diminuir a quantidade ou o valor, ou esperar o próximo mês se for o limite do mês | Quando barrar, a mensagem diz também o que a pessoa pode fazer: diminuir a quantidade ou o valor, ou esperar o próximo mês se for o limite do mês. | Pessoa de Produto (nome não informado) |

### Decisões de 01/12/2026, depois do pacote
O PO aceitou as sugestões feitas no ensaio da etapa 0 com a frase "pode seguir com as sugestões". Estas decisões não
passaram pela squad de agentes.

| ID | Decisão | Quem |
| --- | --- | --- |
| DEC-08 | A flag só liga quando o cliente puder usar a mudança de ponta a ponta, e não com a primeira fatia sozinha | Pessoa de Produto |
| DEC-09 | Quando dois limites estouram juntos, a mensagem fala só do limite que mais restringe (o que tem menos saldo) e do que fazer | Pessoa de Produto |
| DEC-10 | Se a fraude passar do limite de segurança, quem desliga é o dono do serviço, por um G4 só de mudança de flag | Pessoa de Produto |

Custo e esforço: **[SIMULAÇÃO · Liderança]** "Cabe no orçamento da squad." Com isso, a mudança fica dentro do que Produto
pode decidir. As pendências sobre a mensagem de dois limites, o custo e quem desliga a mudança ficam respondidas.

### Decisão de 02/12/2026, depois do primeiro deploy
A fatia 1 (API) chegou à produção com a flag desligada. O PO escolheu a opção "b" com a frase "vamos com a b, pode usar a
proposta da DEC-11". A decisão não passou pela squad de agentes e **ajusta a DEC-08**.

| ID | Decisão | Quem |
| --- | --- | --- |
| DEC-11 | No piloto, a flag liga quando a tela estiver pronta; carrinho misto e antifraude seguem depois, por fatias próprias | Pessoa de Produto |

Risco aceito com a DEC-11: com a flag ligada, um carrinho com HospedaMais e outro gift card ainda não confere o outro
gift card contra o limite comum (CA-13 e CA-14), e o bloqueio da análise antifraude ainda não tem tratamento próprio
(CA-17). Esses critérios continuam valendo e entram pelas fatias 3 e 4.

## Critérios de aceite
Em `limites-hospedamais.feature` (18 cenários). Cada cenário cita a decisão ou a regra de origem.
CA-01 a CA-17 vêm da squad. O CA-18 foi escrito fora da squad, a partir da DEC-09.

## Classe proposta
R2: muda regra de negócio do `checkout-api` (limites de compra). Entra atrás da flag `limite-proprio-hospedamais`, desligada.

## Respostas recebidas
- [SIMULAÇÃO · Tech Lead] "Testei em homologação. O mês do HospedaMais é contado separadamente, e dá para consultar o saldo na escolha e no carrinho, antes do pagamento." Responde LAC-01 e a consulta de saldo antes do pagamento. Vale como resposta dele na demo e continua simulada.
- O motor devolve motivo, limite e valor disponível (TEC-01, TEC-03.2).
- Hoje o `503` do motor aparece como limite atingido (LAC-02, TEC-01).
- Bloqueio da análise antifraude (RN-03) não pode aparecer como limite nem trazer orientação de diminuir ou esperar (RN-05).

## Para a engenharia definir
- Como configurar os limites próprios do HospedaMais no motor (o contrato prevê regra por SKU, TEC-03.1).
- Corpo do pedido de validação com todos os itens do carrinho misto e qual motivo vem se dois limites estouram (TEC-01).
- Se o cliente já está identificado na escolha, para mostrar o saldo (TEC-01, saldo por `clienteId`).
- Tratamento da falha técnica `503` do motor, hoje mostrada como limite atingido (LAC-02).
- Evento de analytics com SKU e motivo do bloqueio (LAC-03).
- Quem desliga a mudança se a fraude passar de 0,30% (OBJ-02).

## Pendências
- [Tech Lead] não respondeu: cliente identificado na escolha, `503` (LAC-02), analytics (LAC-03) e quem desliga a mudança. Quem responde: Tech Lead, e Engenharia de Checkout.
- Corpo do pedido de validação com todos os itens e qual motivo vem se dois limites estouram. Quem responde: Engenharia de Checkout.
- Carrinho misto: há teto combinado ou limites separados? A decisão diz "cada um segue o seu próprio limite" (DEC-06); nenhum teto combinado está registrado. Quem responde: Prevenção à Fraude.
- Se a mensagem nova (qual limite, quanto resta, orientação) vale também para outros gift cards comprados sozinhos: não decidido. DEC-06 só diz que, no carrinho misto, cada um segue o seu próprio limite. Quem responde: pessoa de Produto.
- Se o tratamento do `503` entra no escopo: não foi pedido. Quem responde: pessoa de Produto.
- Em que momento o limite mensal barra a compra (carrinho ou checkout): não decidido. TEC-01 diz que o mês é validado no checkout; a resposta simulada do [Tech Lead] cobre só a consulta de saldo. Quem responde: pessoa de Produto e Engenharia de Checkout.
- Texto final das mensagens, inclusive o de bloqueio da análise antifraude: nenhum texto neutro está nas fontes. Quem responde: pessoa de Produto.
- Quem desliga a mudança se a fraude passar de 0,30%: sem responsável nas fontes. Quem responde: Prevenção à Fraude e liderança.
- Hashes da consulta de outubro de 2026 em `aposta.md`: não informados. Quem responde: agente de dados.
- Nome da pessoa de Produto nas decisões: não informado.
- Custo e esforço da mudança: não informados (TEC-03). Quem responde: liderança ou pessoa de Produto.
- A aprovação acontece na página de decisão, fora do chat. Nada neste pacote está aprovado.

## Como vamos medir
Registrado com a pessoa de Produto antes da construção. Esta organização usa o perfil Base, sem G0: o texto abaixo é
referência para o G5 futuro e não é imutável pelo motor.

Ideia: C. Limites próprios para o gift card HospedaMais no teto de RN-04 (5 unidades e R$ 2.000 por pedido, R$ 3.000 por mês), com aviso antes de barrar (qual limite e quanto resta, sem mostrar a classificação de risco, RN-05). Os outros gift cards seguem com RN-01 e RN-02. (DEC-01 registra a escolha da ideia C; DEC-05 registra que a C vale só para o HospedaMais)
Métrica principal: Pedidos concluídos de HospedaMais por mês (OBJ-01)
Hoje: 2.600 pedidos concluídos (outubro de 2026; EVID-01; hashes da consulta não informados)
Meta: 3.000 pedidos concluídos de HospedaMais no mês (DEC-02)
Período: março de 2027 (01/03/2027 a 31/03/2027) (DEC-02)
Limite de segurança: no máximo 0,30% dos pedidos concluídos de HospedaMais do mês medido com fraude confirmada. Acima disso, desligar e remover a mudança (OBJ-02, [SIMULAÇÃO · nome não informado])
Espera: 30 dias depois do mês medido, para confirmar as fraudes (OBJ-02, [SIMULAÇÃO · nome não informado])
Resposta a partir de: 30/04/2027
O que poderemos dizer: se os pedidos de HospedaMais em março de 2027 chegaram a 3.000 e se a fraude confirmada ficou dentro de 0,30% dos pedidos concluídos, 30 dias depois. Como acompanhamento, quantas sessões foram barradas por limite (outubro de 2026: 3.900, sendo 59% por pedido e 41% por mês). Sessões barradas não são meta.
O que não poderemos dizer: que a mudança causou o resultado (sem grupo de controle, TEC-01); que março é comparável a outubro (só há outubro como mês de base); que uma sessão barrada é uma venda perdida; que a taxa de 0,15% de fraude (EVID-06) vale para limites maiores, pois veio do limite baixo; quanto do bloqueio é por quantidade e quanto é por valor (a consulta não separa); quanto se perdeu em valor com fraude (0,30% é taxa de pedidos).
Dentro do que Produto pode decidir: dentro dos tetos de RN-04 enquanto o risco do HospedaMais for baixo (a classificação vale desde 01/10/2026 e é revista a cada trimestre, EVID-06; se subir, os valores passam a exigir a Prevenção à Fraude). Custo e esforço não informados (TEC-03), a confirmar pela liderança ou pela pessoa de Produto. Valores acima dos tetos ficam fora.
Regra de decisão:
- Meta atingida (3.000 pedidos ou mais) e fraude confirmada em até 0,30%: manter a mudança (DEC-02).
- Meta não atingida (menos de 3.000 pedidos) e fraude confirmada em até 0,30%: melhorar (DEC-02).
- Meta atingida e fraude confirmada acima de 0,30%: desligar e remover a mudança (OBJ-02, [SIMULAÇÃO · nome não informado]).
- Meta não atingida e fraude confirmada acima de 0,30%: desligar e remover a mudança (OBJ-02, [SIMULAÇÃO · nome não informado]).

## Telas de referência (Paper, cópia congelada)
| Tela | SHA-256 |
| --- | --- |
| Escolha (C) | `84afe56e96b5ad76` |
| Carrinho (C), antes do ajuste | `9e119b771d453eda` |
| Carrinho (C), depois do ajuste | `d767a34062bbb330` |

## Origem
| Arquivo do pacote | SHA-256 |
| --- | --- |
| `aposta.md` | `af9820ec71ba6169` |
| `criterios.feature` | `eec30d1922fa6861` |
| `decisoes.md` | `027a078c5be7a035` |
| `proposta.md` | `8fc4905fa9446e21` |

Nomes de pessoas trocados pelo papel, entre colchetes: 5 ocorrências. Não houve outra mudança no texto.
