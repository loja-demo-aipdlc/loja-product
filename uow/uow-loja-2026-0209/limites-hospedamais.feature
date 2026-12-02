# language: pt
Funcionalidade: Saldo de limite do HospedaMais antes de barrar

  @CA-01 @DEC-03
  Cenário: Saldo mensal na escolha
    Dado que o limite mensal próprio do HospedaMais é de R$ 3.000
    E que o cliente já comprou R$ 1.000 de HospedaMais no mês
    Quando o cliente está na escolha do gift card HospedaMais
    Então vê o saldo do mês: R$ 2.000 ainda disponíveis

  @CA-02 @DEC-03 @RN-05
  Cenário: Carrinho mostra quanto ainda cabe, limitado pelo pedido
    Dado que os limites do HospedaMais são 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
    E que o cliente não comprou nada no mês
    E que o carrinho tem 2 unidades de R$ 500, somando R$ 1.000
    Quando o cliente vê o carrinho
    Então vê que ainda cabem R$ 1.000 e 3 unidades
    E o saldo do mês, depois de descontar o carrinho, é de R$ 2.000
    E o limite do mês sozinho permitiria mais R$ 2.000, mas o pedido restringe a R$ 1.000

  @CA-03 @DEC-03 @RN-05
  Cenário: Carrinho mostra quanto ainda cabe, limitado pelo mês
    Dado que os limites do HospedaMais são 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
    E que o cliente já comprou R$ 1.500 de HospedaMais no mês
    E que o carrinho tem 2 unidades de R$ 500, somando R$ 1.000
    Quando o cliente vê o carrinho
    Então vê que ainda cabem R$ 500 e 3 unidades
    E o limite do pedido sozinho permitiria mais R$ 1.000, mas o mês restringe a R$ 500

  @CA-04 @DEC-03 @RN-05
  Cenário: Carrinho mostra quanto ainda cabe, limitado pelas unidades
    Dado que os limites do HospedaMais são 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
    E que o cliente não comprou nada no mês
    E que o carrinho tem 5 unidades de R$ 50, somando R$ 250
    Quando o cliente vê o carrinho
    Então vê que não cabem mais unidades neste pedido
    E o valor restante, R$ 1.750 no pedido, não permite adicionar outra unidade

  @CA-05 @RN-05
  Cenário: Mensagem de saldo não mostra risco nem análise antifraude
    Dado que o cliente vê o saldo na escolha ou no carrinho
    Quando a mensagem é exibida
    Então não mostra a classificação de risco do gift card
    E não mostra o resultado da análise antifraude

  @CA-06 @RN-03 @RN-05
  Cenário: Saldo disponível não promete a compra
    Dado que o cliente tem saldo disponível no pedido e no mês
    Quando a mensagem de saldo é exibida
    Então o texto não promete que a compra será concluída
    E a análise antifraude do checkout ainda pode bloquear o pedido

  @CA-07 @RN-05
  Cenário: Bloqueio por limite do pedido diz qual limite foi atingido
    Dado que os limites do HospedaMais são 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
    E que o cliente não comprou nada no mês
    E que o carrinho tem 3 unidades de R$ 500, somando R$ 1.500
    Quando o cliente tenta adicionar mais 2 unidades de R$ 500, o que levaria o pedido a R$ 2.500
    Então a compra é impedida e a mensagem diz que o limite atingido é o do pedido
    E mostra o limite de R$ 2.000 por pedido e quanto ainda está disponível, R$ 500
    E não mostra a classificação de risco do gift card
    E não mostra o resultado da análise antifraude

  @CA-08 @RN-05
  Cenário: Bloqueio por limite mensal diz qual limite foi atingido
    Dado que os limites do HospedaMais são 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
    E que o cliente já comprou R$ 2.500 de HospedaMais no mês
    E que o pedido tem 2 unidades de R$ 500, somando R$ 1.000, dentro dos limites do pedido
    Quando o limite mensal impede a compra, pois o mês iria a R$ 3.500
    Então a mensagem diz que o limite atingido é o do mês
    E mostra o limite de R$ 3.000 por mês e quanto ainda está disponível, R$ 500
    E não mostra a classificação de risco do gift card
    E não mostra o resultado da análise antifraude

  @CA-09 @RN-05
  Cenário: Bloqueio por unidades diz qual limite foi atingido
    Dado que os limites do HospedaMais são 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
    E que o cliente não comprou nada no mês
    E que o carrinho tem 4 unidades de R$ 50, somando R$ 200
    Quando o cliente tenta adicionar mais 2 unidades de R$ 50, o que levaria o pedido a 6 unidades e R$ 300
    Então a compra é impedida e a mensagem diz que o limite atingido é o de unidades por pedido
    E mostra o limite de 5 unidades por pedido e quanto ainda está disponível, 1 unidade
    E não mostra a classificação de risco do gift card
    E não mostra o resultado da análise antifraude

  @CA-10 @DEC-01
  Cenário: Pedido com exatamente 5 unidades é aceito pelo limite
    Dado que os limites do HospedaMais são 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
    E que o cliente não comprou nada no mês
    Quando o cliente monta um pedido com 5 unidades de R$ 100, somando R$ 500
    Então os limites não impedem a compra

  @CA-11 @DEC-01
  Cenário: Pedido com exatamente R$ 2.000 é aceito pelo limite
    Dado que os limites do HospedaMais são 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
    E que o cliente não comprou nada no mês
    Quando o cliente monta um pedido com 4 unidades de R$ 500, somando R$ 2.000
    Então os limites não impedem a compra

  @CA-12 @DEC-01
  Cenário: Mês chegando a exatamente R$ 3.000 é aceito pelo limite
    Dado que os limites do HospedaMais são 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
    E que o cliente já comprou R$ 2.000 de HospedaMais no mês
    Quando o cliente monta um pedido com 2 unidades de R$ 500, somando R$ 1.000
    Então os limites não impedem a compra, pois o mês chega a R$ 3.000

  @CA-13 @DEC-05 @DEC-06
  Cenário: Carrinho com HospedaMais e RotaJá, cada um no seu limite
    Dado que os limites do HospedaMais são 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
    E que o RotaJá segue o limite comum de 2 unidades e R$ 500 por pedido e R$ 1.000 por mês
    E que o cliente não comprou nada no mês
    E que o carrinho tem 3 unidades de HospedaMais de R$ 500, somando R$ 1.500
    Quando o cliente adiciona 1 unidade de RotaJá de R$ 200
    Então o HospedaMais é conferido só contra o limite próprio e o RotaJá só contra o limite comum
    E os limites não impedem a compra

  @CA-14 @DEC-05 @DEC-06 @RN-05
  Cenário: Limite do RotaJá barra o RotaJá, sem contar o HospedaMais
    Dado que o RotaJá segue o limite comum de 2 unidades e R$ 500 por pedido e R$ 1.000 por mês
    E que o cliente não comprou nada no mês
    E que o carrinho tem 3 unidades de HospedaMais de R$ 500, somando R$ 1.500, dentro do limite próprio
    E que o carrinho tem 2 unidades de RotaJá de R$ 100, somando R$ 200
    Quando o cliente tenta adicionar mais 1 unidade de RotaJá de R$ 100, o que levaria o RotaJá a 3 unidades e R$ 300
    Então a compra é impedida pelo limite comum do RotaJá
    E o HospedaMais não é a causa do bloqueio
    E não mostra a classificação de risco do gift card
    E não mostra o resultado da análise antifraude

  @CA-15 @DEC-07 @RN-05
  Cenário: Orientação quando o limite é do pedido
    Dado que os limites do HospedaMais são 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
    E que o carrinho tem 3 unidades de R$ 500, somando R$ 1.500
    Quando o limite do pedido impede a compra, pois o pedido iria a R$ 2.500
    Então a mensagem diz que a pessoa pode diminuir a quantidade ou o valor
    E não diz para esperar o próximo mês
    E não mostra a classificação de risco do gift card
    E não mostra o resultado da análise antifraude

  @CA-16 @DEC-07 @RN-05
  Cenário: Orientação quando o limite é do mês
    Dado que os limites do HospedaMais são 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
    E que o cliente já comprou R$ 2.500 de HospedaMais no mês
    Quando o limite mensal impede a compra, pois o mês iria a R$ 3.500
    Então a mensagem diz que a pessoa pode esperar o próximo mês
    E não mostra a classificação de risco do gift card
    E não mostra o resultado da análise antifraude

  @CA-17 @RN-03 @RN-05
  Cenário: Bloqueio da análise antifraude não aparece como limite
    Dado que o cliente está dentro de todos os limites
    Quando a análise antifraude do checkout bloqueia o pedido
    Então a mensagem não apresenta o bloqueio como limite atingido
    E não traz orientação de diminuir a quantidade, diminuir o valor ou esperar o próximo mês
    E não mostra o resultado da análise antifraude

  @CA-18 @DEC-09 @RN-05
  Cenário: Dois limites estouram ao mesmo tempo
    Dado que os limites do HospedaMais são 5 unidades e R$ 2.000 por pedido e R$ 3.000 por mês
    E que o cliente já comprou R$ 1.200 de HospedaMais no mês
    E que o carrinho tem 3 unidades de R$ 500 e 1 de R$ 100, somando R$ 1.600
    Quando o cliente tenta adicionar mais 1 unidade de R$ 500
    Então a unidade não é adicionada
    E a mensagem fala do limite do mês, que é o que mais restringe: ainda cabem R$ 200 neste mês
    E a mensagem diz o que fazer: diminuir o valor ou esperar o próximo mês
    E a mensagem não fala do limite por pedido, em que ainda cabem R$ 400
