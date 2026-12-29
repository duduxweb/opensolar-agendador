# opensolar-agendador

Agendador gratuito (GitHub Actions) que pede ao OpenSolar Monitor para verificar os inversores e enviar alertas push.
Não contém código do painel nem dados: o endereço e o token ficam em segredos do repositório.

## Como funciona
- `.github/workflows/verificar.yml` tem início previsto nos minutos 7 e 37 e roda `scripts/verificar.sh`: 2 verificações com 15 minutos entre elas. O monitor só avisa depois de 2 leituras seguidas com problema, então uma única execução basta para confirmar um alerta.
- O registro mostra só o código HTTP. Qualquer resposta diferente de 200 deixa a execução vermelha.
- A cada 50 dias sem commits, um commit vazio evita que o GitHub desligue o agendamento.
- Não há site: este repositório não é publicado na Vercel, e o `vercel.json` desliga os deploys automáticos do projeto ligado a ele. A "publicação" é a branch `main`.

## Limitação conhecida
O GitHub não garante os horários. De 27/11 a 29/12/2026, com 96 inícios previstos por dia, houve de 1 a 6 (intervalo mediano de 6,5 horas, máximo de 26). Todas as execuções terminaram com HTTP 200. Para um ritmo real de 15 minutos é preciso um agendador externo que acione o `workflow_dispatch`.

## Testes
`bash tests/verificar.test.sh` (sem rede e sem segredos); roda em cada PR pelo fluxo `testar`.

## Histórico
- **1.1.0 (29/12/2026):** duas verificações por execução, início fora da hora cheia, testes automáticos.
- **1.0.0 (26/11/2026):** primeira versão, uma verificação por execução.
