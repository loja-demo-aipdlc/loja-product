# Plano de release (G4) · uow-loja-2026-0212

- **Componente:** loja-web · **ambiente:** production · **ação:** deploy
- **Artefato:** `ghcr.io/loja-demo-aipdlc/loja-web@sha256:de9fccbdbef0b538af967fb0b4830fbe74cbb825678c209a5c10927a11bbe325`
- **Commit de origem (proveniência):** `8bb3bec158e9f3ca73763b93c84cab7fb8a2d764`
- **Estado esperado de produção:** digest `sha256:89c8280feb74756d466015e8ae000303472b5f91084517540c20fce564fffe82` · flags ligadas: limite-proprio-hospedamais
- **Classe do G4:** R1 (a maior entre as ações; uma fatia atrás de flag só conta como R1 com a flag verificada e desligada antes e depois do plano)

## Delta de deploy (entra em produção), calculado pelo motor

| UoW | Classe | Flag |
| --- | --- | --- |
| uow-loja-2026-0212 | R1 | fim-de-ano |

## Flags que mudam

Nenhuma.

Aprovar este plano é aprovar todas as ações dele (CORE-36). A autorização vale para este ambiente, enquanto a
produção for a esperada acima, e acaba quando o plano é aplicado. Depois disso, voltar a um artefato anterior
ou religar uma flag exige um G4 novo. Durante o deploy, o pipeline volta sozinho à versão anterior se o teste
falhar.

```yaml
deployments:
- component: loja-web
  environment: production
  action: deploy
  digest: sha256:de9fccbdbef0b538af967fb0b4830fbe74cbb825678c209a5c10927a11bbe325
  delta:
  - uow: uow-loja-2026-0212
    riskClass: R1
    behindFlag: fim-de-ano
preconditions:
- component: loja-web
  environment: production
  digest: sha256:89c8280feb74756d466015e8ae000303472b5f91084517540c20fce564fffe82
  flags:
    limite-proprio-hospedamais: true
```

