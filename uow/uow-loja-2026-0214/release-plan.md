# Plano de release (G4) · uow-loja-2026-0214

- **Componente:** loja-web · **ambiente:** production · **ação:** deploy
- **Artefato:** `ghcr.io/loja-demo-aipdlc/loja-web@sha256:ebacb11bec7ac25f9962ab06948fe3923d6ff98e588e223e4a60ff14832b6d64`
- **Commit de origem (proveniência):** `d83bba49f5af89f738106997b70cb6a8ebf7dc0f`
- **Estado esperado de produção:** digest `sha256:de9fccbdbef0b538af967fb0b4830fbe74cbb825678c209a5c10927a11bbe325` · flags ligadas: fim-de-ano, limite-proprio-hospedamais
- **Classe do G4:** R1 (a maior entre as ações; uma fatia atrás de flag só conta como R1 com a flag verificada e desligada antes e depois do plano)

## Delta de deploy (entra em produção), calculado pelo motor

| UoW | Classe | Flag |
| --- | --- | --- |
| uow-loja-2026-0213 | R1 | — |
| uow-loja-2026-0214 | R1 | — |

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
  digest: sha256:ebacb11bec7ac25f9962ab06948fe3923d6ff98e588e223e4a60ff14832b6d64
  delta:
  - uow: uow-loja-2026-0213
    riskClass: R1
  - uow: uow-loja-2026-0214
    riskClass: R1
preconditions:
- component: loja-web
  environment: production
  digest: sha256:de9fccbdbef0b538af967fb0b4830fbe74cbb825678c209a5c10927a11bbe325
  flags:
    fim-de-ano: true
    limite-proprio-hospedamais: true
```

