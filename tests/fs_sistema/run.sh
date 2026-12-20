#!/usr/bin/env bash
# Roda test_fs_sistema.ofs com a stdlib deste worktree e confere a saida linha a linha.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
stdlib="$(cd "$here/../../ofs/stdlib" && pwd)"

esperado=(
  "PASS temp_dir cria pasta"
  "PASS join junta com uma barra"
  "PASS mkdir cria pasta"
  "PASS mkdir em pasta existente falha"
  "PASS mkdir sem pai falha"
  "PASS mkdir_all cria caminho inteiro"
  "PASS write cria arquivo"
  "PASS is_file em arquivo"
  "PASS is_dir em pasta"
  "PASS is_dir em caminho ausente"
  "PASS list traz nomes em ordem"
  "PASS list de pasta inexistente vazio"
  "PASS walk traz arquivos completos"
  "PASS rename troca o nome"
  "PASS rename de ausente falha"
  "PASS remove apaga arquivo"
  "PASS remove apaga pasta vazia"
  "PASS remove de ausente falha"
  "PASS remove_all apaga a arvore"
)

saida="$(cd "$here" && bash -c "set -a; . \"\$HOME/.local/bin/ofs.env\"; set +a; OFS_STDLIB='$stdlib' ofs run test_fs_sistema.ofs" 2>&1)"
codigo=$?

esperado_txt="$(printf '%s\n' "${esperado[@]}")"
if [ "$saida" = "$esperado_txt" ] && [ $codigo -eq 0 ]; then
    echo "OK: ${#esperado[@]} checagens conferem"
    exit 0
fi
echo "FALHA (codigo $codigo). Diferencas:"
diff <(printf '%s\n' "$esperado_txt") <(printf '%s\n' "$saida")
exit 1
