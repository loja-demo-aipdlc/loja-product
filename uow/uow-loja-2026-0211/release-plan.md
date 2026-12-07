# Plano de release (G4) · uow-loja-2026-0211

- **Componente:** loja-web · **ambiente:** production · **ação:** deploy
- **Artefato:** `ghcr.io/loja-demo-aipdlc/loja-web@sha256:89c8280feb74756d466015e8ae000303472b5f91084517540c20fce564fffe82`
- **Commit de origem (proveniência):** `e43cd8b3b99bc2fce8518126ece91d586ccae9fa`
- **Estado esperado de produção:** digest `sha256:bbe5c8d232fcc7dd9e4e423b3e5cc35d8f71ddeee1780625576993cc049d0393` · flags ligadas: limite-proprio-hospedamais
- **Classe do G4:** R1 (a maior entre as ações; uma fatia atrás de flag só conta como R1 com a flag verificada e desligada antes e depois do plano)

## Delta de deploy (entra em produção), calculado pelo motor

| UoW | Classe | Flag |
| --- | --- | --- |
| uow-loja-2026-0211 | R1 | — |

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
  digest: sha256:89c8280feb74756d466015e8ae000303472b5f91084517540c20fce564fffe82
  delta:
  - uow: uow-loja-2026-0211
    riskClass: R1
preconditions:
- component: loja-web
  environment: production
  digest: sha256:bbe5c8d232fcc7dd9e4e423b3e5cc35d8f71ddeee1780625576993cc049d0393
  flags:
    limite-proprio-hospedamais: true
```

