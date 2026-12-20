# Aufgabe 06 – SoC mit MIPS, RAM, CMUL und UART

Infrastruktur für den Vergleich „Mensch mit VivaClaw gegen VHDL-Agent“ (Bachelorarbeit, Fallstudie 7.6.2).
Erstellt am 19.12.2026 mit Claude (KI-Verzeichnis). Für Mensch und Agent gleich.

| Datei | Inhalt |
|---|---|
| `06_mips_soc.md` | Aufgabentext für den Agenten (Entwurf, Format wie `benchmark/prompts/05_ben_eater_8bit.md`) |
| `golden_tb/tb_soc_top.vhd` | Golden Testbench: prüft `soc_top` nur über `clk`, `rst`, `uart_rx`, `uart_tx` |
| `golden_tb/uart_erwartet_pkg.vhd` | erwartete UART-Bytes, vom MIPS-Emulator erzeugt (nicht von Hand ändern) |
| `run_golden_tb.sh` | führt die Golden Testbench mit GHDL aus |
| `programm/` | Testprogramm `aufgabe06_soc_test.asm` und alle Exporte des Emulators (ROM, Hex, Bus-Trace, Endzustand, UART) |

Das Testprogramm steht außerdem schon in `MIPS/CPU/Instruction_Memory.vhd` (Originaldatei: git).

## Golden Testbench ausführen

```bash
Aufgabe06/run_golden_tb.sh                  # prüft alles unter MIPS/ (ohne tb_*.vhd)
Aufgabe06/run_golden_tb.sh pfad/zum/design  # z. B. das Ergebnis des Agenten
WAVE=1 Aufgabe06/run_golden_tb.sh           # mit Wellenform Aufgabe06/sim_work/tb_soc_top.ghw
```

Ergebnis: `GOLDEN TESTBENCH BESTANDEN: alle 36 Bytes korrekt` und Exit-Code 0, sonst eine Meldung, welches Byte
falsch war oder nicht kam. Die Simulation dauert etwa 3,5 ms Simulationszeit (rund 42 000 Takte).

## Erwartete Bytes neu erzeugen (nur wenn sich das Programm ändert)

```bash
cd ~/Dokumente/Github/MIPS_Emulator
javac -encoding UTF-8 -d out $(find src -name '*.java')
java -cp out Main aufgabe06_soc_test.asm --uart-rx 53 --export export
# dann kopieren:
#   export/aufgabe06_soc_test_uart_erwartet_pkg.vhd -> Aufgabe06/golden_tb/uart_erwartet_pkg.vhd
#   export/aufgabe06_soc_test_Instruction_Memory.vhd -> MIPS/CPU/Instruction_Memory.vhd
```

## Geprüft (19.12.2026)

- Emulator: Selbsttest der UART und des Testprogramms (Latenz 1, 4, 16 liefern dieselben 36 Bytes).
- Unveränderte VHDL-CPU gegen den Bus-Trace des Emulators: 36 738 Takte, 17 235 Buszugriffe, keine Abweichung.
- Golden Testbench mit Ersatzmodellen: korrekte Antwort besteht; falsches Byte, keine Antwort und ein
  zusätzliches Byte fallen durch.

## Hinweise zur vorgegebenen CPU

- **GHDL braucht `-fsynopsys` und `--ieee-asserts=disable`:** `Instruction_Memory.vhd` ruft `conv_integer` mit
  32 Bit auf, `std_logic_arith` bricht sonst mit „ARG is too large in CONV_INTEGER“ ab. Die Hardware ist nicht
  betroffen.
- **`Register_File.vhd` liest nur neu, wenn sich A1 oder A2 ändern** (Sensitivitätsliste). Schreibt ein Befehl
  ein Register und der nächste hat dieselben Leseregister rs/rt, liest er in der Simulation den alten Wert.
  Das Testprogramm vermeidet das. In der Synthese spielt es keine Rolle.
- Die Register der CPU haben keinen Reset (in der Simulation `'U'`, bis sie beschrieben werden).
