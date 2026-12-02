# Plano de release (G4) · uow-loja-2026-0209

- **Componente:** checkout-api · **ambiente:** production · **ação:** deploy
- **Artefato:** `ghcr.io/loja-demo-aipdlc/loja-checkout-api@sha256:28216534b8de8e34a0b57a6a3565d5b8520b3285d40563fee2d2cad8540d1cf8`
- **Commit de origem (proveniência):** `095c839eb70731823227403fafbcde65d3c32f6a`
- **Estado esperado de produção:** digest `sha256:eb8ea22dabb60d7314e387f3eb646d1556d9e8b79f729dc39989001aabd23631` · flags ligadas: cupom-primeira-compra
- **Classe do G4:** R2 (a maior entre as ações; uma fatia atrás de flag só conta como R1 com a flag verificada e desligada antes e depois do plano)

## Delta de deploy (entra em produção), calculado pelo motor

| UoW | Classe | Flag |
| --- | --- | --- |
| uow-loja-2026-0209 | R2 | limite-proprio-hospedamais |

- 0993076fd69a615894d6a3badc596d1096eed71c (uow-loja-2026-0205) só toca caminhos fora do runtime e não entra no delta (spec 12)
- 0de9668fa855e3237513f4df20c3d6d3e3e3c794 (uow-loja-2026-0206) só toca caminhos fora do runtime e não entra no delta (spec 12)
- 20b4a3c220ad2ed5248320b68fbf5281ae2868ae (uow-loja-2026-0207) só toca caminhos fora do runtime e não entra no delta (spec 12)
- 7f303fa48ee66b44b5edf56de6a2d0fc6387dcda (uow-loja-2026-0208) só toca caminhos fora do runtime e não entra no delta (spec 12)

## Flags que mudam

Nenhuma.

Aprovar este plano é aprovar todas as ações dele (CORE-36). A autorização vale para este ambiente, enquanto a
produção for a esperada acima, e acaba quando o plano é aplicado. Depois disso, voltar a um artefato anterior
ou religar uma flag exige um G4 novo. Durante o deploy, o pipeline volta sozinho à versão anterior se o teste
falhar.

```yaml
deployments:
- component: checkout-api
  environment: production
  action: deploy
  digest: sha256:28216534b8de8e34a0b57a6a3565d5b8520b3285d40563fee2d2cad8540d1cf8
  delta:
  - uow: uow-loja-2026-0209
    riskClass: R2
    behindFlag: limite-proprio-hospedamais
preconditions:
- component: checkout-api
  environment: production
  digest: sha256:eb8ea22dabb60d7314e387f3eb646d1556d9e8b79f729dc39989001aabd23631
  flags:
    cupom-primeira-compra: true
```

