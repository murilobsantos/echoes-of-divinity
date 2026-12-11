#!/usr/bin/env bash
# run_tests.sh — roda todos os testes headless do Echoes of Divinity e
# resume o resultado com código de saída real (0 = tudo passou).
#
# Uso:
#   tools/run_tests.sh              # roda todos os testes em godot/tests/
#   tools/run_tests.sh <filtro>     # roda só os testes cujo nome contém <filtro>
#   GODOT_BIN=/caminho/do/godot tools/run_tests.sh
#
# Cada teste é um script SceneTree (extends SceneTree) que termina com
# quit(0) ao passar e quit(1) ao falhar (padrão da skill
# godot-gdscript-headless-testing). O runner impõe um timeout por teste
# para que um teste travado não trave a suíte inteira.
#
# Pré-requisito: Godot 4.7.2 headless em ~/workspace/tools/godot/ (ou
# informe GODOT_BIN). Rode --import uma vez num checkout novo.

set -u
cd "$(dirname "$0")/.." || exit 2

GODOT_BIN="${GODOT_BIN:-$HOME/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64}"
TEST_TIMEOUT="${TEST_TIMEOUT:-120}"
FILTER="${1:-}"

if [ ! -x "$GODOT_BIN" ]; then
	echo "ERRO: binário do Godot não encontrado em $GODOT_BIN (informe GODOT_BIN)"
	exit 2
fi

passed=0
failed=0
timed_out=0
failed_names=()

for test_file in godot/tests/*_test.gd; do
	name="$(basename "$test_file" .gd)"
	if [ -n "$FILTER" ] && [[ "$name" != *"$FILTER"* ]]; then
		continue
	fi
	# shellcheck disable=SC2086
	if output=$(timeout "$TEST_TIMEOUT" "$GODOT_BIN" --headless --path . -s "res://$test_file" 2>&1); then
		status=0
	else
		status=$?
	fi
	if [ "$status" -eq 124 ]; then
		echo "TIMEOUT $name (>${TEST_TIMEOUT}s)"
		timed_out=$((timed_out + 1))
		failed_names+=("$name (timeout)")
	elif [ "$status" -eq 0 ]; then
		echo "PASS    $name"
		passed=$((passed + 1))
	else
		echo "FAIL    $name (exit $status)"
		echo "$output" | grep -E "FAIL|SCRIPT ERROR|^ERROR" | head -5 | sed 's/^/        /'
		failed=$((failed + 1))
		failed_names+=("$name")
	fi
done

total=$((passed + failed + timed_out))
echo "----------------------------------------"
echo "RESULTADO: $passed passou, $failed falhou, $timed_out travou (total $total)"
if [ "${#failed_names[@]}" -gt 0 ]; then
	echo "Com falha: ${failed_names[*]}"
fi

if [ "$failed" -gt 0 ] || [ "$timed_out" -gt 0 ]; then
	exit 1
fi
exit 0
