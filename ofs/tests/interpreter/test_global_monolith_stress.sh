#!/usr/bin/env bash
# Estresse: Array global de monolith com campo Array (global_monolith_array),
# sieve.split repetido e sieve.compile em laco. Antes da correcao, a partir do
# 2o run com cache quente (cristalizacao nativa do laco) caia com SIGSEGV.
# Roda cada programa N vezes (OFS_STRESS_N, padrao 30) com um cache temporario
# (o cache do usuario nao e tocado) e exige saida igual ao .expected em todas.
set -euo pipefail
export OFS_SEMI=off NO_COLOR=1 OFS_PROGRESS=plain OFS_STRICT_FAULT=1
R="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
CC="${OFSCC_BIN:-${OFSCC:-$R/ofs/dist/ofscc}}"
N="${OFS_STRESS_N:-30}"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
export OFS_STDLIB_PATH="$R/ofs/stdlib" XDG_CACHE_HOME="$T/cache"
fail=0
for name in global_monolith_array sieve_split_repeat sieve_compile_in_loop; do
    src="$R/ofs/tests/interpreter/$name.ofs"
    ok=0
    for i in $(seq 1 "$N"); do
        rc=0
        OFSCC_MODE=run OFSCC_INPUT="$src" timeout 120 "$CC" >"$T/out" 2>"$T/err" </dev/null || rc=$?
        if [ "$rc" -eq 0 ] && cmp -s "$T/out" "$R/ofs/tests/interpreter/$name.expected"; then
            ok=$((ok + 1))
        else
            fail=$((fail + 1))
            echo "FALHA $name execucao $i: rc=$rc"; head -3 "$T/err"
        fi
    done
    echo "$name: $ok/$N execucoes iguais ao .expected"
done
[ "$fail" -eq 0 ]
