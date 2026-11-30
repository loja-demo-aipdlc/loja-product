# Plano (G2) · uow-loja-2026-0208 · Deploy: volta automática, motor fixado e estado conferido na hora de aplicar

UoW `maintenance`, aberta pela triagem g1-t da issue loja-checkout-api#19. Classe R3: a fatia muda
`.github/workflows/`, caminho sensível da Platform. Não muda o artefato nem a função em produção.

## O que muda

| Fatia | Repositório | Caminhos | Classe |
| --- | --- | --- | --- |
| Corrigir a volta automática e a liberação no deploy | loja-checkout-api | `.github/workflows/deploy.yml` | R3 |

1. **Volta automática (achado A-42).** Hoje, se a versão nova não responde em `/health`, o `cat health.json` falha, e o
   `bash -e` encerra o passo antes de voltar o alias. A versão com defeito continua no ar. O passo novo volta nos dois
   casos: sem resposta e com as flags erradas.
2. **Motor da liberação (achado A-39).** O job `liberar` passa a chamar o `liberar.yml` do `aipdlc-checks`, que fixa a
   versão do motor. Hoje, ele usa a `main` do `ai-pdlc`.
3. **Estado na hora de aplicar (achado A-40).** Antes de mudar qualquer coisa, o deploy compara o digest e as flags do
   alias `production` com o estado esperado pelo G4. A troca usa o `RevisionId` lido nessa comparação: a AWS recusa se o
   alias mudou no meio. A volta usa o `RevisionId` da troca, para não desfazer a mudança de outra pessoa. O digest e as
   flags da versão nova são conferidos antes da troca. O deploy também recusa um alias que divide o tráfego.

## Verificação

Os testes do motor (`test_deploy_workflow.py`, ai-pdlc#41) executam os comandos reais deste workflow com uma AWS
simulada:

| Critério da issue | Teste |
| --- | --- |
| Com o app sem responder, o alias volta | `test_teste_falhou_volta_para_a_versao_anterior` |
| Com digest ou flags diferentes do esperado, nada muda na AWS | `test_producao_diferente_e_recusada` e `test_compara_antes_de_mudar_qualquer_coisa` |
| Se o alias mudar no meio, o deploy falha sem sobrescrever a mudança | `test_alias_mudou_entre_a_comparacao_e_a_troca` e `test_volta_nao_sobrescreve_a_mudanca_de_outra_pessoa` |

O G3 deve usar exatamente o arquivo testado (ai-pdlc `a55d0d7b`). O primeiro deploy real depois do G3 confirma o caminho
de sucesso. A volta automática **não** será provocada em produção.

## Ordem

1. O PR do `aipdlc-checks` com o `liberar.yml` entra, e o deploy do Lambda termina bem.
2. Este G2 entra.
3. O G3 com o `deploy.yml` entra. Nenhum deploy roda antes disso.

## Riscos e reversão

- **`liberar.yml` indisponível ou com erro:** o deploy não começa, e a produção não muda (falha fechada).
- **Produção diferente da esperada:** o deploy é recusado e precisa de um G4 novo.
- **Falha na volta:** se a AWS recusar a volta porque o alias mudou depois da troca, o deploy falha e avisa que o alias
  não voltou. Uma pessoa precisa conferir a produção.
- **Reverter:** reverter o G3 traria de volta o defeito A-42. O caminho preferido é corrigir para frente, sem rodar
  deploy até a correção entrar. Permissões e stack da AWS não mudam.

## Aprovação

G2 pelo TL (missiodev), que também é a Platform, com justificativa escrita (R3). G3 com duas pessoas além do autor,
uma delas Platform, com justificativa escrita.
