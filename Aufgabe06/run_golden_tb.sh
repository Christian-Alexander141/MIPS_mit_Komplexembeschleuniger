#!/usr/bin/env bash
# Golden Testbench der Aufgabe 06 mit GHDL (VHDL-2008) ausfuehren.
#
# Aufruf:
#   Aufgabe06/run_golden_tb.sh                 # prueft alles unter MIPS/
#   Aufgabe06/run_golden_tb.sh pfad/zum/design # prueft ein anderes Design (Verzeichnisse oder Dateien)
#   WAVE=1 Aufgabe06/run_golden_tb.sh          # zusaetzlich Wellenform sim_work/tb_soc_top.ghw schreiben
#
# Eingelesen werden alle .vhd-Dateien des Designs ausser Testbenches (tb_*.vhd, *_tb.vhd).
# Das Design muss die CPU (mit dem Testprogramm in Instruction_Memory.vhd) und eine Entity
# soc_top mit den Ports clk, rst, uart_rx, uart_tx enthalten.
#
# Exit-Code 0 = bestanden, sonst nicht bestanden.

set -euo pipefail

HIER="$(cd "$(dirname "$0")" && pwd)"
if [ "$#" -gt 0 ]; then
    DESIGN=("$@")
else
    DESIGN=("$HIER/../MIPS")
fi

if ! command -v ghdl >/dev/null 2>&1 && [ -x "$HOME/.apio/packages/oss-cad-suite/bin/ghdl" ]; then
    export PATH="$HOME/.apio/packages/oss-cad-suite/bin:$PATH"
fi

WORK="$HIER/sim_work"
rm -rf "$WORK"
mkdir -p "$WORK"
OPTS=(--std=08 -fsynopsys --workdir="$WORK")

mapfile -t DATEIEN < <(find "${DESIGN[@]}" -type f -iname '*.vhd' ! -iname 'tb_*' ! -iname '*_tb.vhd' | sort)
if [ "${#DATEIEN[@]}" -eq 0 ]; then
    echo "Keine VHDL-Dateien gefunden in: ${DESIGN[*]}" >&2
    exit 2
fi

echo "== Design-Dateien:"
printf '   %s\n' "${DATEIEN[@]}"

cd "$WORK"
ghdl -i "${OPTS[@]}" "$HIER/golden_tb/uart_erwartet_pkg.vhd" "$HIER/golden_tb/tb_soc_top.vhd" "${DATEIEN[@]}"
ghdl -m "${OPTS[@]}" tb_soc_top

RUN_OPTS=()
if [ "${WAVE:-0}" = "1" ]; then
    RUN_OPTS+=(--wave="$WORK/tb_soc_top.ghw")
fi
# --ieee-asserts=disable: Instruction_Memory.vhd der vorgegebenen CPU ruft conv_integer (std_logic_arith)
# mit 32 Bit auf; das Paket bricht dann mit "ARG is too large in CONV_INTEGER" ab. Die Hardware ist davon
# nicht betroffen, die CPU bleibt unveraendert.
ghdl -r "${OPTS[@]}" tb_soc_top --ieee-asserts=disable "${RUN_OPTS[@]}"
