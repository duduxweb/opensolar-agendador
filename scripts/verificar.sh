#!/usr/bin/env bash
# Pede ao OpenSolar Monitor a verificação de alertas, CHECAGENS vezes, com INTERVALO segundos entre elas.
# O monitor só avisa depois de 2 leituras seguidas com problema; por isso as duas ficam na mesma execução.
# Mostra só o código HTTP: o registro deste repositório é público.
set -uo pipefail
: "${URL:?segredo OSM_URL ausente}" "${TOKEN:?segredo OSM_TOKEN_CRON ausente}"
checagens=${CHECAGENS:-2}
intervalo=${INTERVALO:-900}
falhas=0
for ((n = 1; n <= checagens; n++)); do
  if ((n > 1)); then sleep "$intervalo"; fi
  codigo=$(curl -sS --max-time 90 -o /dev/null -w '%{http_code}' -X POST \
    -H "Authorization: Bearer $TOKEN" "$URL/api/alertas?acao=verificar" 2>/dev/null) || codigo=${codigo:-000}
  echo "Verificação $n de $checagens: HTTP $codigo"
  [[ $codigo == 200 ]] || falhas=$((falhas + 1))
done
((falhas == 0))
