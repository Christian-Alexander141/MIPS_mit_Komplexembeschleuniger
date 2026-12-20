#!/usr/bin/env bash
# Standprüfung für den Zeitplan (zeitplan_soc.md). Erstellt von Claude am 19.12.2026.
# Prüft nur, ändert keine Datei im Projekt. Aufruf: Doku/Tutorchat/stand_pruefen.sh
#
# Je Block: GHDL-Analyse (Syntax, Typen) und GHDL-Synthese jeder Entity (findet Latches).
# Danach: eigene Testbenches (tb_*.vhd, *_tb.vhd), soc_top gesamt, Golden Testbench, XDC.
set -u
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
MIPS="$ROOT/MIPS"
command -v ghdl >/dev/null 2>&1 || export PATH="$HOME/.apio/packages/oss-cad-suite/bin:$PATH"
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
cd "$W"   # ghdl -m/-r legen Dateien im aktuellen Ordner ab

zeile() { printf '%-8s %-16s %s\n' "$1" "$2" "$3"; }
kurz()  { grep -iE 'error|latch|fehl|failure|assert' | sed "s|$ROOT/||g" | head -n "${1:-2}" | tr '\n' ' ' | cut -c1-160; }
istb()  { case "$(basename "$1")" in tb_*|*_tb.vhd) return 0;; esac; return 1; }
geaendert() { find "$@" -name '*.vhd' -printf '%TY-%Tm-%Td %TH:%TM\n' 2>/dev/null | sort | tail -1; }

pruefe_block() {  # $1 Name, $2.. Ordner
  local name=$1; shift
  local wd="$W/w_$(echo "$name" | tr -cd 'A-Za-z0-9_')"; mkdir -p "$wd"
  local files=() f
  for f in $(find "$@" -maxdepth 1 -name '*.vhd' | sort); do istb "$f" || files+=("$f"); done
  if [ ${#files[@]} -eq 0 ]; then zeile "[FEHLT]" "$name" "keine VHDL-Datei"; return 1; fi
  local o="--std=08 -fsynopsys --workdir=$wd"
  if ! ghdl -i $o "${files[@]}" >"$wd/log" 2>&1; then
    zeile "[FEHLER]" "$name" "Import: $(kurz 2 <"$wd/log")"; return 1; fi
  local ents ok=1 e
  ents=$(grep -hioE '^\s*entity\s+\w+\s+is' "${files[@]}" | awk '{print tolower($2)}' | sort)
  local dup; dup=$(echo "$ents" | uniq -d | tr '\n' ' ')
  [ -n "$dup" ] && { zeile "[FEHLER]" "$name" "Entity doppelt definiert: $dup"; ok=0; }
  for e in $(echo "$ents" | uniq); do
    if ! ghdl -m $o "$e" >"$wd/log" 2>&1; then
      zeile "[FEHLER]" "$name" "$e: $(kurz 2 <"$wd/log")"; ok=0; continue; fi
    if ! ghdl --synth $o "$e" >/dev/null 2>"$wd/log"; then
      zeile "[FEHLER]" "$name" "$e Synthese: $(kurz 2 <"$wd/log")"; ok=0; fi
  done
  [ $ok -eq 1 ] && zeile "[OK]" "$name" "kompiliert, synthetisierbar, keine Latches ($(echo $ents | wc -w) Entities, zuletzt geändert $(geaendert "$@"))"
  # eigene Testbenches im Ordner
  for f in $(find "$@" -maxdepth 1 -name '*.vhd' | sort); do
    istb "$f" || continue
    local tb; tb=$(grep -ioE '^\s*entity\s+\w+' "$f" | head -1 | awk '{print $2}')
    if ghdl -a $o "$f" >"$wd/log" 2>&1 && ghdl -m $o "$tb" >>"$wd/log" 2>&1 \
       && timeout 120 ghdl -r $o "$tb" --stop-time=50ms --ieee-asserts=disable >>"$wd/log" 2>&1; then
      zeile "  [TB OK]" "" "$(basename "$f")"
    else
      zeile "  [TB !!]" "" "$(basename "$f"): $(kurz 2 <"$wd/log")"
    fi
  done
  [ $ok -eq 1 ]
}

echo "=== Standprüfung $(date '+%a %d.%m. %H:%M') ==="
pruefe_block "CPU (Vorgabe)" "$MIPS/CPU"
pruefe_block "Adressdecoder" "$MIPS/Adressdecoder"
pruefe_block "LeseMux"       "$MIPS/LeseMultiplexer"
pruefe_block "RAM"           "$MIPS/RAM"
pruefe_block "CMUL"          "$MIPS"/Komplex*
pruefe_block "uart_io"       "$MIPS/UART"

# soc_top mit allem
wd="$W/soc"; mkdir -p "$wd"; o="--std=08 -fsynopsys --workdir=$wd"
mapfile -t ALLE < <(find "$MIPS" -name '*.vhd' | sort | while read -r f; do istb "$f" || echo "$f"; done)
soc_ok=0
if ghdl -i $o "${ALLE[@]}" >"$wd/log" 2>&1 && ghdl -m $o soc_top >>"$wd/log" 2>&1; then
  if ghdl --synth $o soc_top >/dev/null 2>"$wd/log"; then
    zeile "[OK]" "soc_top" "elaboriert und synthetisierbar mit allen Blöcken"; soc_ok=1
  else
    zeile "[FEHLER]" "soc_top" "Synthese: $(kurz 2 <"$wd/log")"; soc_ok=1
  fi
  ports=$(sed -n '/entity\s\+soc_top/I,/end/Ip' "$MIPS/soc_top.vhd" | grep -ioE '\b(clk|rst|uart_rx|uart_tx)\b' | tr 'A-Z' 'a-z' | sort -u | tr '\n' ' ')
  [ "$ports" = "clk rst uart_rx uart_tx " ] || zeile "[FEHLER]" "soc_top" "Ports nicht wie verlangt (clk, rst, uart_rx, uart_tx), gefunden: $ports"
else
  zeile "[FEHLER]" "soc_top" "$(kurz 2 <"$wd/log")"
fi

# Golden Testbench
if [ $soc_ok -eq 1 ]; then
  if timeout 300 "$ROOT/Aufgabe06/run_golden_tb.sh" >"$W/golden.log" 2>&1; then
    zeile "[OK]" "Golden TB" "$(grep -m1 'BESTANDEN' "$W/golden.log" | sed 's/.*(note)://' | cut -c1-100)"
  else
    zeile "[FEHLER]" "Golden TB" "$(grep -iE 'failure|error|timeout|erwartet' "$W/golden.log" | sed "s|$ROOT/||g" | head -2 | tr '\n' ' ' | cut -c1-160)"
  fi
else
  zeile "[--]" "Golden TB" "übersprungen, soc_top elaboriert noch nicht"
fi

# XDC
mapfile -t XDC < <(find "$ROOT" -name '*.xdc' -not -path '*/.git/*' -not -path '*/Voraufgaben*')
if [ ${#XDC[@]} -eq 0 ]; then
  zeile "[FEHLT]" "XDC" "keine .xdc-Datei"
else
  fehlt=""
  for p in clk rst uart_rx uart_tx; do grep -qiE "get_ports\s*\{?\s*$p\b" "${XDC[@]}" || fehlt+="$p "; done
  for p in F14 G15 V12 R12; do grep -qi "$p" "${XDC[@]}" || fehlt+="$p "; done
  grep -qi 'create_clock' "${XDC[@]}" || fehlt+="create_clock "
  if [ -z "$fehlt" ]; then zeile "[OK]" "XDC" "${XDC[*]#$ROOT/}: Ports, Pins und Takt vorhanden"
  else zeile "[FEHLER]" "XDC" "${XDC[*]#$ROOT/}: fehlt $fehlt"; fi
fi
