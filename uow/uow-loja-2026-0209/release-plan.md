# Plano de release (G4) · uow-loja-2026-0209

- **Componente:** loja-web · **ambiente:** production · **ação:** deploy
- **Artefato:** `ghcr.io/loja-demo-aipdlc/loja-web@sha256:ddd5e742febedf253e27bf6ddc551bcee62db8ce1b04aa0eaf533bdcbc1e9c8d`
- **Commit de origem (proveniência):** `af94ec66cad67d1a8a2a20d141a5f45eadd53a33`
- **Estado esperado de produção:** digest `sha256:5917614becfc79cc24cd7fe576e28395fc2af9ac990a1e017df89229cccf64a2` · flags ligadas: limite-proprio-hospedamais
- **Classe do G4:** R2 (a maior entre as ações; uma fatia atrás de flag só conta como R1 com a flag verificada e desligada antes e depois do plano)

## Delta de deploy (entra em produção), calculado pelo motor

| UoW | Classe | Flag |
| --- | --- | --- |
| uow-loja-2026-0209 | R2 | limite-proprio-hospedamais |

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
  digest: sha256:ddd5e742febedf253e27bf6ddc551bcee62db8ce1b04aa0eaf533bdcbc1e9c8d
  delta:
  - uow: uow-loja-2026-0209
    riskClass: R2
    behindFlag: limite-proprio-hospedamais
preconditions:
- component: loja-web
  environment: production
  digest: sha256:5917614becfc79cc24cd7fe576e28395fc2af9ac990a1e017df89229cccf64a2
  flags:
    limite-proprio-hospedamais: true
```

