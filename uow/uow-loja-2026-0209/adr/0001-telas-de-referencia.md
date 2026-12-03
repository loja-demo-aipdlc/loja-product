# ADR-0001 · A tela segue as telas de referência do G1

**Estado:** proposta no G2 incremental da fatia 2c · **UoW:** uow-loja-2026-0209

## Contexto

O PRD aprovado no G1 traz as "Telas de referência (Paper, cópia congelada)" só pelo código SHA-256 de cada imagem. As
imagens não estavam neste repositório, e o pedido de trabalho da fatia 2a não as levou ao agente. A tela publicada
funciona (CA-01 a CA-09 conferidos na produção), mas não se parece com o que o PO aprovou.

## Decisão

1. As imagens da cópia congelada entram aqui, com o mesmo código SHA-256 do PRD:

   | Tela do PRD | Arquivo | SHA-256 (início) | Papel |
   | --- | --- | --- | --- |
   | Escolha (C) | `telas/escolha.jpg` | `84afe56e96b5ad76` | **alvo** da tela de escolha |
   | Carrinho (C), depois do ajuste | `telas/carrinho.jpg` | `d767a34062bbb330` | **alvo** do carrinho |
   | Carrinho (C), antes do ajuste | `telas/carrinho-hoje.jpg` | `9e119b771d453eda` | só contexto: é o carrinho de hoje, sem os limites |

2. A tela do `loja-web` segue as telas-alvo: estrutura, ordem, cores, hierarquia de texto e componentes. O que não está
   nelas não entra, com as exceções do plano (seletor do cliente de demonstração e o pagamento fora desta fatia).
3. As imagens são referência, não recurso: a ilustração do cartão é desenhada no próprio site (SVG ou CSS), e a barra de
   status do celular (9:41) não é reproduzida.
4. A revisão da fatia compara uma captura da tela publicada localmente, em 390 × 844, com cada tela-alvo.

## Consequências

- O pedido de trabalho de uma fatia de tela leva as telas de referência (achado na rodada de 2026-12-03).
- Os textos de limite continuam vindo da API (CA-05, CA-06). Nas telas, só os rótulos e os números vêm do site.
