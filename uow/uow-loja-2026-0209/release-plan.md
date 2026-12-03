# Plano de release (G4) · uow-loja-2026-0209 · fatias 2d e 2e (acabamento)

Um plano para os dois componentes, só deploy. **Nenhuma flag muda:** `limite-proprio-hospedamais` continua ligada nos
dois. Gerado com `aipdlc plano` para cada componente, e as ações reunidas abaixo.

| Componente | Ação | Artefato | Commit de origem | Classe |
| --- | --- | --- | --- | --- |
| checkout-api | deploy | `ghcr.io/loja-demo-aipdlc/loja-checkout-api@sha256:9f974bed…` | `99ab2fb` (loja-checkout-api#23) | R2 |
| loja-web | deploy | `ghcr.io/loja-demo-aipdlc/loja-web@sha256:18c70db7…` | `836b126` (loja-web#6) | R2 |

## Delta de deploy (entra em produção), calculado pelo motor

| Componente | UoW | Classe | Flag |
| --- | --- | --- | --- |
| checkout-api | uow-loja-2026-0209 | R2 | limite-proprio-hospedamais |
| loja-web | uow-loja-2026-0209 | R2 | limite-proprio-hospedamais |

## Flags que mudam

Nenhuma.

Aprovar este plano é aprovar todas as ações dele (CORE-36). A autorização vale para este ambiente, enquanto a
produção for a esperada abaixo, e acaba quando o plano é aplicado. Durante o deploy, o pipeline volta sozinho à versão
anterior se o teste falhar.

```yaml
deployments:
- component: checkout-api
  environment: production
  action: deploy
  digest: sha256:9f974bedd6f9fe29eb1ad131bf3863ffbdf8dba7b06293fe903d9e9ee019483c
  delta:
  - uow: uow-loja-2026-0209
    riskClass: R2
    behindFlag: limite-proprio-hospedamais
- component: loja-web
  environment: production
  action: deploy
  digest: sha256:18c70db711b6e92e2b17cfd33f0f6d8da42f7969915571f54261781ada23d9f8
  delta:
  - uow: uow-loja-2026-0209
    riskClass: R2
    behindFlag: limite-proprio-hospedamais
preconditions:
- component: checkout-api
  environment: production
  digest: sha256:f42b2af759751b0052980be9904a4565886122548710b4b4f99f5f1dee75f2db
  flags:
    cupom-primeira-compra: true
    limite-proprio-hospedamais: true
- component: loja-web
  environment: production
  digest: sha256:ddd5e742febedf253e27bf6ddc551bcee62db8ce1b04aa0eaf533bdcbc1e9c8d
  flags:
    limite-proprio-hospedamais: true
```
