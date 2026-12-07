# Plano de release (G4) · uow-loja-2026-0209 · fatia 3 (carrinho misto)

Um plano para os dois componentes, só deploy. **Nenhuma flag muda:** `limite-proprio-hospedamais` continua ligada nos
dois. Gerado com `aipdlc plano` para cada componente, e as ações reunidas abaixo.

| Componente | Ação | Artefato | Commit de origem | Classe |
| --- | --- | --- | --- | --- |
| checkout-api | deploy | `ghcr.io/loja-demo-aipdlc/loja-checkout-api@sha256:d9ffae83…` | `31c6f0c` (loja-checkout-api#24) | R2 |
| loja-web | deploy | `ghcr.io/loja-demo-aipdlc/loja-web@sha256:bbe5c8d2…` | `297c3b6` (loja-web#7) | R2 |

## Delta de deploy (entra em produção), calculado pelo motor

| Componente | UoW | Classe | Flag |
| --- | --- | --- | --- |
| checkout-api | uow-loja-2026-0209 | R2 | — |
| loja-web | uow-loja-2026-0209 | R2 | — |

Nos G3 da fatia 3, nenhum aprovador declarou a flag. No nível essencial, isso é recomendação e não exigência. Por isso o
delta sai sem flag e o G4 fica em R2, a classe da UoW.

## Flags que mudam

Nenhuma.

Aprovar este plano é aprovar todas as ações dele (CORE-36). A autorização vale para este ambiente, enquanto a
produção for a esperada abaixo, e acaba quando o plano é aplicado. Depois disso, voltar a um artefato anterior
ou religar uma flag exige um G4 novo. Durante o deploy, o pipeline volta sozinho à versão anterior se o teste
falhar.

```yaml
deployments:
- component: checkout-api
  environment: production
  action: deploy
  digest: sha256:d9ffae839711160832f26e7b68d330c7d98d116cd5b40ba135917e6a12ac61e6
  delta:
  - uow: uow-loja-2026-0209
    riskClass: R2
- component: loja-web
  environment: production
  action: deploy
  digest: sha256:bbe5c8d232fcc7dd9e4e423b3e5cc35d8f71ddeee1780625576993cc049d0393
  delta:
  - uow: uow-loja-2026-0209
    riskClass: R2
preconditions:
- component: checkout-api
  environment: production
  digest: sha256:9f974bedd6f9fe29eb1ad131bf3863ffbdf8dba7b06293fe903d9e9ee019483c
  flags:
    cupom-primeira-compra: true
    limite-proprio-hospedamais: true
- component: loja-web
  environment: production
  digest: sha256:18c70db711b6e92e2b17cfd33f0f6d8da42f7969915571f54261781ada23d9f8
  flags:
    limite-proprio-hospedamais: true
```
