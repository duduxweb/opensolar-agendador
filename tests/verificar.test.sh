#!/usr/bin/env bash
# Testa scripts/verificar.sh com curl e sleep simulados (sem rede e sem segredos).
set -uo pipefail
raiz=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
cat > "$tmp/bin/curl" <<'C'
#!/usr/bin/env bash
echo "curl $*" >> "$REG"
n=$(grep -c '^curl' "$REG")
c=$(cut -d' ' -f"$n" <<< "$CODIGOS")
printf '%s' "$c"
[[ $c != 000 ]] || { echo "erro com $URL" >&2; exit 28; }
C
printf '#!/usr/bin/env bash\necho "sleep $*" >> "$REG"\n' > "$tmp/bin/sleep"
chmod +x "$tmp/bin/"*
erros=0
caso() { # nome, códigos HTTP, saída esperada
  : > "$tmp/reg"
  saida=$(PATH="$tmp/bin:$PATH" REG="$tmp/reg" CODIGOS="$2" URL=https://painel.invalid TOKEN=segredo-teste bash "$raiz/scripts/verificar.sh" 2>&1); rc=$?
  ordem=$(cut -d' ' -f1 "$tmp/reg" | xargs)
  if [[ $rc == "$3" && $ordem == "curl sleep curl" ]] && grep -qx 'sleep 900' "$tmp/reg" \
    && [[ $(grep -c -- '-X POST -H Authorization: Bearer segredo-teste https://painel.invalid/api/alertas?acao=verificar$' "$tmp/reg") == 2 ]] \
    && ! grep -qE 'segredo-teste|painel\.invalid' <<< "$saida"; then echo "ok   $1"
  else echo "ERRO $1 (rc=$rc, ordem=$ordem)"; echo "$saida"; erros=1; fi
}
caso "duas verificações com 200" "200 200" 0
caso "primeira falha, segunda ainda roda" "500 200" 1
caso "segunda falha" "200 401" 1
caso "tempo esgotado conta como falha" "200 000" 1
if TOKEN=x bash "$raiz/scripts/verificar.sh" > /dev/null 2>&1; then echo "ERRO sem URL deveria falhar"; erros=1; else echo "ok   sem URL falha"; fi
exit $erros
