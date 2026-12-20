# 005 — Validação de paridade (interpretador x nativo)

Medição local, máquina de 2 CPUs. Nada disto foi commitado nem enviado.

## Como foi rodado

Mesmo passo do CI (`.github/workflows/build.yml`, job `parity`):

```sh
clang -Wno-override-module -O2 -c ofs/dist/magma.ll -o selfhost/magma.o
clang -Wno-override-module -Wl,--allow-multiple-definition -no-pie -rdynamic -O2 \
      ofs/dist/ofscc.ll selfhost/magma.o -lm -o selfhost/ofscc
OFSCC_BIN=selfhost/ofscc MAGMA_O=selfhost/magma.o bash tests/parity/run.sh
```

clang 23.1.5. Os binários ficaram num diretório de rascunho, fora do repositório.

## Resultado

Matriz gerada em `tests/parity/MATRIZ.md` (392 casos, exit 0):

| Classe | Quantidade |
|---|---|
| igual | 239 |
| erro esperado | 82 |
| pulado | 62 |
| nenhum compila | 9 |
| difere | 0 |

## Divergência

Na primeira rodada, `ofs/examples/gpu/cubo.ofs` deu nativo rc=124 (timeout) e interpretador rc=0. Na segunda rodada, com o mesmo código, não houve divergência. Conclusão: falha de tempo, não de paridade. O caso é instável sob carga e vale ter timeout maior no runner.

## Nenhum compila (9)

- Falha de linker em `ofs/tests/nolibc/*` (argv, arquivo, fmt_g15_diff, fmt_strtod_diff, fs_nolibc, math_diff): `clang: error: linker command failed`.
- `ofs/tests/fmt/semi/bind_chamada.ofs`: funcao 'bind' nao existe (erro semântico).
- `ofs/tests/nolibc/dl/dl_test.ofs`: 'as' com valor de vein fora de contexto.
- `ofs/tests/regress/type_err_field_missing.ofs`: monolith 'Ponto' nao tem o campo 'z'.

Os casos de erro de tipo e semântica são esperados por serem testes de erro. Os de linker em `nolibc` não foram analisados.

## Pendências

- Não investigado: falha de linker dos casos `nolibc`.
- Não investigado: timeout nativo de `cubo.ofs`.
- Esta rodada usou o `ofscc` gerado a partir de `ofs/dist/ofscc.ll`, não o bootstrap completo (`test_bootstrap.sh`).
