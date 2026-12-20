# 001 - `habit` sem `throw` no programa

## Sintoma

Um programa com `habit`, `impl Habit for T` e chamada de metodo por despacho
dinamico (`forge d: Forma = q;` e `d.area()`) falha no build nativo quando nenhum
`throw` aparece no programa. O IR gerado usa `@__ofs_err_pending` sem declarar
essa global, e o link falha:

```
error: use of undefined value '@__ofs_err_pending'
```

O modo interpretado (`OFSCC_MODE=run`) nao e afetado.

## Causa

Pelo erro, a global `@__ofs_err_pending` so era declarada quando o programa tinha
algum `throw`, mas o despacho dinamico (`{dados, vtable}`) a referencia mesmo sem
`throw`. Essa causa e inferida do erro do clang; nao foi revisada no codigo do
`ofscc`.

## Correcao

A correcao esta no binario `ofscc` de validacao (`/tmp/claude-1000/repro/ofscc_fix`),
que compila e executa o teste. `llvmgen.ofs` nao foi alterado por este trabalho.

## Testes

- `ofs/tests/regress/habit_sem_throw.ofs` com a saida esperada em
  `ofs/tests/regress/habit_sem_throw.expected` (`16.0` e `16.0`). O programa
  tem `habit Forma`, `monolith Quadrado`, `impl Forma for Quadrado`, uma funcao
  `descrever(f: Forma)` e chamadas dinamicas, sem nenhum `throw`.
  - Nativo: compila e roda com `ofscc` corrigido; com o `ofscc` instalado
    (`/usr/lib/ofs/ofscc`) falha no link com `@__ofs_err_pending`.
  - Interpretado: passa nos dois `ofscc`.
  - O `run.sh` do diretorio `regress` roda cada `.expected` nos dois modos,
    entao o teste e pego pela suite pelo modo nativo.
