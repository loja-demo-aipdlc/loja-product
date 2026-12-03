# Plano de release (G4) · uow-loja-2026-0209 · fatia 2 (tela de limites)

Um plano só para os dois componentes da fatia 2 (DEC-11): a flag `limite-proprio-hospedamais` liga junto na API e na
tela. O motor recusa ligar a flag num componente sem a mudança dela no outro. Gerado com `aipdlc plano` para cada
componente, e as ações reunidas abaixo.

Ordem dos deploys: primeiro o `loja-checkout-api` (o CORS da tela precisa estar no ar), depois o `loja-web`.

| Componente | Ação | Artefato | Commit de origem | Estado esperado | Classe |
| --- | --- | --- | --- | --- | --- |
| checkout-api | deploy | `ghcr.io/loja-demo-aipdlc/loja-checkout-api@sha256:f42b2af7…` | `33e889f` (loja-checkout-api#22) | digest `sha256:28216534…` · flags: cupom-primeira-compra | R2 |
| loja-web | deploy (primeiro do site) | `ghcr.io/loja-demo-aipdlc/loja-web@sha256:5917614b…` | `d2f91c3` (loja-web#4) | nada no ar · flags: nenhuma | R2 |

## Delta de deploy (entra em produção), calculado pelo motor

| Componente | UoW | Classe | Flag |
| --- | --- | --- | --- |
| checkout-api | uow-loja-2026-0209 | R2 | limite-proprio-hospedamais |
| loja-web | uow-loja-2026-0209 | R2 | limite-proprio-hospedamais |

- loja-web: 4ef5dd9f67f2208032514f07ab28b815231d5a7d (uow-loja-2026-0210) só toca caminhos fora do runtime e não entra no delta (spec 12)

## Flags que mudam

- `limite-proprio-hospedamais` no checkout-api: desligada → ligada
- `limite-proprio-hospedamais` no loja-web: desligada → ligada

Aprovar este plano é aprovar todas as ações dele (CORE-36). A autorização vale para este ambiente, enquanto a
produção for a esperada acima, e acaba quando o plano é aplicado. Depois disso, voltar a um artefato anterior
ou religar uma flag exige um G4 novo. Durante o deploy, o pipeline volta sozinho à versão anterior se o teste
falhar.

```yaml
deployments:
- component: checkout-api
  environment: production
  action: deploy
  digest: sha256:f42b2af759751b0052980be9904a4565886122548710b4b4f99f5f1dee75f2db
  delta:
  - uow: uow-loja-2026-0209
    riskClass: R2
    behindFlag: limite-proprio-hospedamais
- component: loja-web
  environment: production
  action: deploy
  digest: sha256:5917614becfc79cc24cd7fe576e28395fc2af9ac990a1e017df89229cccf64a2
  delta:
  - uow: uow-loja-2026-0209
    riskClass: R2
    behindFlag: limite-proprio-hospedamais
flagChanges:
- component: checkout-api
  environment: production
  flag: limite-proprio-hospedamais
  from: false
  to: true
  digest: sha256:f42b2af759751b0052980be9904a4565886122548710b4b4f99f5f1dee75f2db
- component: loja-web
  environment: production
  flag: limite-proprio-hospedamais
  from: false
  to: true
  digest: sha256:5917614becfc79cc24cd7fe576e28395fc2af9ac990a1e017df89229cccf64a2
preconditions:
- component: checkout-api
  environment: production
  digest: sha256:28216534b8de8e34a0b57a6a3565d5b8520b3285d40563fee2d2cad8540d1cf8
  flags:
    cupom-primeira-compra: true
- component: loja-web
  environment: production
  digest: null
  flags: {}
```
