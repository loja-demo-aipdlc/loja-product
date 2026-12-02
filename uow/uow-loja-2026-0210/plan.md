# Plano (G2) · uow-loja-2026-0210 · Deploy do loja-web em S3 + CloudFront pelo G4

UoW `maintenance`, aberta pela triagem g1-t da issue loja-web#2. Classe R3: a fatia cria `.github/workflows/deploy.yml`,
caminho sensível da Platform. Não muda o site.

## O que muda

| Fatia | Repositório | Caminhos | Classe |
| --- | --- | --- | --- |
| Deploy do site pelo G4 | loja-web | `.github/workflows/deploy.yml` | R3 |

Mesmo modelo do `deploy.yml` do loja-checkout-api (uow-loja-2026-0208), trocando o alias do Lambda pelo origin path do
CloudFront:

1. **Liberação:** o job `liberar` chama o `liberar.yml` do `aipdlc-checks`, com o motor fixado. Só um G4 aprovado, ainda
   não usado e com o artefato verificado libera o digest. As flags e o estado esperado vêm do registro do G4.
2. **Estado na hora de aplicar:** o deploy lê o origin path e o `config.json` da release no ar e compara com o estado
   esperado. Sem release no ar (primeiro deploy), o esperado é vazio. Qualquer diferença para o deploy antes de mudar
   algo na AWS.
3. **Release imutável:** o pacote é baixado do GHCR pelo digest (o `oras` confere o conteúdo) e gravado em
   `releases/<hex do digest>/<id das flags>/`, com o `config.json` por último. Uma pasta existente só é reaproveitada se
   tiver o mesmo digest e as mesmas flags; senão, o deploy para.
4. **Troca e volta:** o origin path muda com `--if-match` (o `ETag` da comparação). Depois: espera a distribuição,
   invalida `/*` e testa o `config.json` e a raiz pelo CloudFront. Se falhar, o origin path volta ao anterior, com
   `--if-match` do `ETag` da troca, e o cache é invalidado de novo.

A role `loja-web-deploy` só grava em `releases/` e só mexe nesta distribuição (stack `loja-web`). Ela não apaga nada.

## Verificação

| Critério da issue | Como é conferido |
| --- | --- |
| Produção diferente do esperado: nada muda | Passo "Produção igual ao estado esperado", antes de qualquer escrita |
| Distribuição mudou entre a comparação e a troca | `--if-match`: a AWS recusa, e o deploy falha sem trocar |
| `config.json` servido diferente do plano: volta | Passo de teste, com a volta pelo `ETag` da troca |
| Pasta de release nunca sobrescrita | Comparação do `config.json` existente antes de gravar |

**Limite honesto:** diferente da 0208, este workflow não tem teste com uma AWS simulada. O primeiro deploy real (a fatia 2
da `uow-loja-2026-0209`) confere o caminho de sucesso. A volta automática não será provocada em produção nesta UoW.

## Ordem

1. Este G2 entra.
2. O G3 com o `deploy.yml` entra. Antes do primeiro deploy, o `loja-web` precisa ter acesso ao segredo
   `AIPDLC_ENGINE_TOKEN` (segredo da organização).
3. O primeiro deploy vem com o G4 da fatia 2 da `uow-loja-2026-0209`.

## Riscos e reversão

- **`liberar.yml` indisponível ou com erro:** o deploy não começa, e a produção não muda (falha fechada).
- **Propagação do CloudFront:** a troca e a invalidação levam minutos. O que vale como "em produção" nesse intervalo é
  uma pergunta aberta para a spec (etapa-web/DESENHO.md).
- **Falha na volta:** se a AWS recusar a volta porque a distribuição mudou depois da troca, o deploy falha e avisa.
  Uma pessoa precisa conferir a produção.
- **Reverter:** apagar o `deploy.yml` deixa o site sem deploy pelo G4; a distribuição e o bucket não mudam.

## Aprovação

G2 pelo TL (missiodev), que também é a Platform, com justificativa escrita (R3). G3 com duas pessoas além do autor,
uma delas Platform, com justificativa escrita.
