# memory.md – Arbeitsstand MIPS mit Komplex-Beschleuniger

Stand: **19.12.2026, 23:15**. Hier steht alles, was bisher besprochen und entschieden wurde, damit die nächste
Sitzung direkt weitermachen kann. Gesamtbild des SoC: [SoC_Gesamtuebersicht.svg](../Grafiken/SoC_Gesamtuebersicht.svg),
Ablauf in der CPU: [CPU_Ablauf.svg](../Grafiken/CPU_Ablauf.svg). Protokoll der Sitzung vom 13.12.: Abschnitt 10,
vom 17.12. (Arbeitsteilung beim UART korrigiert): Abschnitt 11. Standaufnahme 19.12.: Abschnitt 12,
Infrastruktur: Abschnitt 13. **Aktueller Zeitplan bis So 20.12. und Stand der Prüfungen: Abschnitt 14.**

---

## 0. Rahmen

- **Bachelorarbeit:** Agent (Multi-Agenten-System) für die durchgängige VHDL-Hardwareentwicklung mit kleinen
  Sprachmodellen. Evaluation mit VHDL-Bench und dem Ansatz „Mensch gegen Maschine“.
- **Dieses Projekt** ist die Fallstudie **7.6.2 „Handarbeit gegen Automatik“** und beantwortet Teilfrage 5.
  Laut Abschnitt 1.3 gilt: Sind beide Lösungen korrekt, ist die **Entwicklungszeit** der Maßstab.
- **Abnahme:** Mensch und Agent bekommen dieselbe Aufgabe. Beide Lösungen müssen dieselbe Golden Testbench bestehen
  und auf dem Arty S7-50 synthetisierbar sein.
- **Abgabe: Mittwoch, 23.12.2026, 23:00 Uhr** (fest, von dir am 19.12. nachgesehen). Neben der Arbeit; durch Krankheitstage im Rückstand (Stand 13.12.).
- **Arbeitsteilung NEU (19.12.2026, 23:09, deine Entscheidung, siehe Entscheidung 9):** Claude schreibt **RAM und
  UART-I/O komplett** (erledigt). **Du baust Adressdekoder, Lese-Multiplexer, CMUL, `soc_top` und die XDC.** Für
  diese Teile bleibt Claude Tutor (kein Code, Leitfragen). Die folgende Aufteilung ist damit für RAM und UART-I/O überholt.
- **Arbeitsteilung (ab 13.12.2026, korrigiert am 17.12.):**
  - **Du baust den SoC-Kern.** Das ist der gemessene Teil, den auch der Agent baut. Hier bleibt Claude Tutor:
    kein VHDL-Code, keine fertigen Lösungen, nur Konzepte, Fallstricke, Leitfragen.
  - **Du baust auch den UART-I/O-Baustein.** Hier hilft Claude ausführlicher: Konzepte und Timing im Detail,
    Durchsicht deines Codes mit Hinweisen auf Datei und Zeile, Erklärung von Fehlermeldungen, Vorschläge für
    Testfälle. Entwurfsfragen darf Claude hier auch direkt beantworten, immer mit Begründung (18.12.). **Den Code schreibst du**, du willst den Baustein vollständig verstehen.
  - **Claude baut „den Rest“** der vorgegebenen Infrastruktur (Umfang noch zu bestätigen, siehe Abschnitt 3).
    Er ist für Mensch und Agent gleich, wird nicht gemessen und im KI-Verzeichnis angegeben, wie Spezifikation und
    Emulator bei den Aufgaben 04/05.

---

## 1. Getroffene Entscheidungen

| # | Entscheidung | Begründung |
|---|---|---|
| 1 | Wir sind noch in der **Spezifikationsphase**. Ausführbare Spezifikation und Golden Model ist `~/Dokumente/Github/MIPS_Emulator` (Java, mit KI erstellt). Ändert sich die Spezifikation, passt eine KI den Emulator an. | Der Agent soll aus Spezifikationen arbeiten, wie sie in Firmen vorliegen. Gemessen wird der Schritt „Spezifikation → RTL“. |
| 2 | Die **vorgegebene CPU** (cristian1604, `MIPS/CPU/`) bleibt so weit wie möglich **unverändert**. | Gleiche Basis für Mensch und Agent. |
| 3 | Das **Programm kommt fest in den ROM**: Der Emulator exportiert `Instruction_Memory.vhd`, sie ersetzt die Originaldatei. Höchstens 128 Befehle. Kein UART-Lader. | Das ist die vorgesehene Nutzung (`-- Load here your software`). Ein Lader bräuchte einen beschreibbaren Befehlsspeicher, also eine CPU-Änderung. |
| 4 | **Ausgabe über UART**, nicht über LEDs. | LEDs zeigen nur 1 Bit und helfen nicht bei der Fehlersuche. 7.6.2 kündigt die UART-Prüfung an, und der automatische Hardwaretest des Agenten braucht UART. |
| 5 | **UART-Variante A:** Das Programm wartet auf ein beliebiges **Startbyte**, rechnet **feste Testfälle** aus dem ROM, sendet die **Ergebnisbytes** und hält mit `halt` an. Hardwaretest vom Typ `uart_exchange`. *(Empfohlen und nach Erklärung angenommen; kurz bestätigen.)* | Die Simulation prüft die Breite (viele Operanden, volle 32 Bit). Der Board-Test muss nur zeigen, dass die synthetisierte Hardware funktioniert. |
| 6 | Als UART-Baustein dient die **`uart.vhd`-Vorlage aus vhdl-agent**: vorgegeben, unverändert, für beide gleich. **Bestätigt am 17.12.:** Vorlage unverändert, deinen Registerblock (UART-I/O) baust du drumherum. Die Vorlage gehen wir gemeinsam durch, damit du sie vollständig verstehst. | Kein eigener UART nötig. |
| 7 | **Arbeitsteilung (13.12.):** Mensch = Agent = **SoC-Kern**. Die übrige Infrastruktur baut Claude; sie ist für beide vorgegeben. **Korrektur 17.12.:** Den UART-I/O-Baustein baust du selbst, Claude hilft dabei ausführlicher als beim Kern, schreibt aber keinen Code. **Entschieden 17.12.:** Der UART-I/O gehört zur gemessenen Aufgabe, **auch der Agent baut ihn**. Vorgabe für den Agenten ist **nur die CPU**. Die `uart.vhd`-Vorlage hat der Agent ohnehin in seinen Templates; dass du dieselbe Vorlage nutzt, in der Arbeit erwähnen. | Abgabe am 23.12. ist fest. Ursprünglich war ohnehin nur das SoC als Aufgabe gedacht. |
| 8 | **Vergleich geändert (19.12.):** Verglichen wird nur noch **Mensch mit VivaClaw gegen den Agenten**. Der reine Vergleich Mensch gegen Agent entfällt. **Du** schreibst VHDL, simulierst und schreibst die **Constraints (XDC)**; VivaClaw bringt deinen Code bis aufs Board und optimiert das Timing. Die XDC ist damit nicht mehr Claudes Infrastruktur. | Zeit; passt zu Punkt 3 in `eval.odt` („Mensch mit Unterstützung (VivaClaw)“). |
| 9 | **Arbeitsteilung geändert (19.12., 23:09):** Zurück zum ursprünglichen Plan. **Claude schreibt RAM und UART-I/O**, du baust Adressdekoder, Lese-Multiplexer, CMUL, `soc_top` und XDC. In der Arbeit angeben: RAM und UART-I/O der menschlichen Lösung sind KI-erstellt (KI-Verzeichnis); der gemessene menschliche Anteil ist damit kleiner als die Aufgabe des Agenten. | Rückstand am 19.12. abends (≈ 4,25 h); so bleibt das Ziel So 20:00 mit ≈ 1–2 h Puffer machbar. |

**Verworfen:** Variante B, bei der der PC die Operanden über UART schickt. Ohne Schiebebefehl kostet das Zusammensetzen
von Bytes zu Zahlen grob 30 Befehle je Operand, die Grenze von 128 Befehlen wird eng, und das Protokoll lässt viel
Spielraum für Mehrdeutigkeit (siehe die Unschärfe beim Laderahmen in Aufgabe 05).
**Zwischenweg für später:** Der Wert des Startbytes wählt den Testfall. Erst angehen, wenn A läuft.

---

## 2. Empfehlungen, noch zu bestätigen

| Punkt | Empfehlung | Warum |
|---|---|---|
| Aufgabenumfang (Mensch = Agent) **– bestätigt am 17.12.** | alles außer der CPU: `soc_top`, Takt/Reset, Adressdekoder, Lese-Multiplexer, RAM, CMUL, UART-I/O (im Schaubild blau). Alternative: nur CMUL. | passt zur README und zu 7.6.2 („in Prozessorsystem integrieren“); prüft auch die Integration |
| Zahlenformat | Ganzzahl, `fracBits = 0` | kein Schieben, kein Runden |
| Golden Testbench | prüft das **Endergebnis** (UART-Antwort, RAM), **nicht** den Bus-Trace Takt für Takt | Die Latenz kann man dann frei wählen, und es gibt keinen Streit um einen Takt früher oder später |
| Takt | 12 MHz direkt (Pin F14), kein Taktteiler | Eine Single-Cycle-CPU schafft 100 MHz kaum |
| RAM | 4 KiB, **asynchron lesen** (LUT-RAM) | Ein `lw` braucht das Datum im selben Takt; der Übersetzer nutzt 0x0C00–0x0FFF |
| 32-Bit-Ergebnis → Bytes | Testfälle wählen, deren Ergebnisse in ein Byte passen; die volle Breite prüft die Simulation. Alternative: Die Hardware sendet ein Wort als 4 Bytes. | Die CPU hat keinen Schiebebefehl |
| Form der Fallstudie | als **„Aufgabe 06“** im Format von 04/05: Aufgabentext in `Schaltungsagent/benchmark/prompts/`, Referenz-Testbench in `benchmark/reference/`, Doku-PDF | Die vorhandene Infrastruktur lässt sich wiederverwenden |

---

## 3. Offene Punkte für die nächste Sitzung

1. ~~**Variante A und Aufgabenumfang** bestätigen.~~ Erledigt am 13.12.: Entscheidung 7, UART bleibt (Variante A).
2. **Erledigt 19.12., 23:11 (Claude, Entscheidung 9):** `MIPS/UART/uart_io.vhd` + `tb_uart_io.vhd`. Früher: **UART-I/O bauen (du, Claude als Tutor):** Die Registerkarte steht (Vorschlag aus 10.4, Adresse `0x7F20–0x7F2F` im Dekoder). Entschieden: Vorlage (`templates.py`, `UART_VHDL_T`, Zeilen 719–872) plus dein Registerblock (Entscheidung 6). Siehe Abschnitt 11.
3. **Generics durch `soc_top` führen:** `CLOCK_FREQ_HZ` und `BAUD_RATE` der Vorlage, damit die Simulation mit hoher Baudrate läuft. Ihre Namen gehören in die Spezifikation. **Stand 19.12.:** Der Aufgabentext erlaubt die Generics mit
   Standardwerten 12 MHz / 115 200 Baud. Die Golden TB setzt keine, sie simuliert mit echter Baudrate (≈ 3,5 ms, läuft schnell genug).
4. **Entity- und Portnamen von `soc_top`** fest vorgeben. 13 von 20 Fehlschlägen des Multi-Agenten-Systems kamen von umbenannten Entities (7.5.6). **Erledigt 19.12.:** `soc_top(clk, rst, uart_rx, uart_tx)`, festgelegt im
   Aufgabentext 06 und in der Golden TB. Dein `soc_top` muss genau diese Ports haben.
5. **Werkzeugkette klären:**
   - Die Agentenläufe in Kapitel 7 nutzten Vivado 2026.1, aber `/home/alex/Xilinx` ist auf diesem Rechner leer.
   - Mensch und Agent brauchen dieselbe Werkzeugkette.
   - Danach Place & Route und Timing der unveränderten CPU prüfen, **vor** Beginn der Zeitmessung.
6. **Emulator per KI anpassen:** **Stand 19.12.:** UART-Modell fertig (Abschnitt 13). Offen: Selbsttest-Absturz bei den
   Python-Beispielen, Commit + Tag.
   - UART-Modell ergänzen, damit der Emulator die erwarteten Antwortbytes liefert.
   - Absturz des Selbsttests beheben lassen (siehe 6).
   - Stand einfrieren (Commit + Tag).
7. **Testprogramm schreiben** (Python, feste Testfälle, Ausgabe per UART): **Erledigt 19.12.** (als Assembler,
   `aufgabe06_soc_test.asm`; GHDL-CPU und Emulator stimmen Takt für Takt überein).
   - Im Emulator prüfen.
   - Einmal GHDL gegen Emulator vergleichen, wegen des Fehlers im Register_File (siehe 7).
8. **Aufgabentext und Golden Testbench** erstellen, dann die Spezifikation **einfrieren**. Erst danach beginnt die Zeitmessung. **Stand 19.12.:** Entwurf fertig in
   `Aufgabe06/`. Offen: deine Durchsicht des Aufgabentexts (Pfad `src/cpu/`, Modulnamen), dann einfrieren.
9. **Bachelorarbeit:**
   - Den Platzhalter in 7.6.2 an den aktuellen Plan anpassen. Er beschreibt noch Übung 10: Multiplizierer mit 2 SRAM-Blöcken, Abb. 13.
   - Teilfrage 5 in 8.1 ergänzen.
10. **README bereinigen:**
    - Was zu entwickeln ist, widerspricht sich: Laut README sind es Beschleuniger, Bus, UART und RAM, laut Legende im Busschaubild nur der Beschleuniger, und in Phase 2 soll die KI UART und Speicher bauen.
    - Der Beginn der Zeitmessung am 09.11.26 gehört eigentlich zur Lern- und Spezifikationsphase.

---

## 4. Zeitplan

**Überholt (19.12.):** Abgabe ist am 23.12. um **23:00**. Aktueller Plan: Abschnitt 14 und
[zeitplan_soc.md](zeitplan_soc.md).

Neu geplant am 13.12. wegen der festen Abgabe am **23.12., 11:59 Uhr** (Vorschlag, noch nicht ausdrücklich bestätigt):

| Wann | Was |
|---|---|
| Mo 14.12. | Schnittstellen festzurren (`uart_io`, `soc_top`-Ports); Titelfreigabe im Campusboard klären |
| bis Di 15.12. | Spezifikation und Golden Testbench einfrieren |
| Mi 16. – Sa 19.12. | eigene Umsetzung des SoC-Kerns mit Zeitprotokoll; parallel die Agentenläufe |
| **So 20.12.** | **Code-Stopp**, auch wenn nicht alles fertig ist |
| Mo 21. – Di 22.12. | Fallstudie und 8.1 schreiben, Kurzfassungen DE/EN, unterschriebene Erklärung, PDF |
| Mi 23.12. | nur noch hochladen |

Der alte Plan (Wochen bis 13./20./27.12.) ist überholt: Der 27.12. lag nach der Abgabe.

---

## 5. Architektur (Stand 06.12.2026)

Siehe [SoC_Gesamtuebersicht.svg](../Grafiken/SoC_Gesamtuebersicht.svg). Der ältere Grobentwurf liegt in `Busstruktur_logisch(1).svg`.

**Bus:**
- **Master:** nur die CPU.
- **Signale der CPU:**
  - `address` ist das ALU-Ergebnis und liegt **bei jedem Befehl** an.
  - Dazu kommen `writedata` und `memwrite`.
  - `readdata` kommt über einen Lese-Multiplexer zurück. Im FPGA gibt es keinen Tristate-Bus.
- **Schreiben:** nur bei `memwrite` = 1 und passendem Chip-Select.
- **Kein MemRead:** Ein Lesezugriff darf nichts verändern.
- **Kein Wait/Ready:** Der Zustand wird per Polling abgefragt.

**Speicherabbildung** (aus `MIPS_Emulator/src/bus/MemoryMap.java`):

| Bereich | Gerät |
|---|---|
| `0x00000000 – 0x00000FFF` | RAM, 4 KiB |
| `0x00007F00 – 0x00007F1F` | CMUL, 8 Register |
| `0x00007F20 – 0x00007F2F` | UART-I/O, 4 Register (Vorschlag in 10.4, baust du) |

Alle Adressen liegen unter `0x8000`. Die CPU hat kein `lui`/`ori`, also bildet `addi` die Adressen mit einem
vorzeichenerweiterten 16-Bit-Immediate.

**Registerkarte CMUL** (aus `MIPS_Emulator/src/accelerator/ComplexMultiplier.java`):

| Offset | Name | Zugriff | Bedeutung |
|---|---|---|---|
| 0x00 | A_RE | R/W | Realteil Operand A |
| 0x04 | A_IM | R/W | Imaginärteil Operand A |
| 0x08 | B_RE | R/W | Realteil Operand B |
| 0x0C | B_IM | R/W | Imaginärteil Operand B |
| 0x10 | CTRL | W | Bit 0 = 1 startet die Rechnung (liest 0) |
| 0x14 | STATUS | R | 1 = Ergebnis gültig, sonst 0 |
| 0x18 | RES_RE | R | Realteil Ergebnis |
| 0x1C | RES_IM | R | Imaginärteil Ergebnis |

**Verhalten laut Emulator:**
- **Start:** Schreiben auf `CTRL` übernimmt die Operanden und setzt `STATUS` auf 0.
- **Ende:** Nach der Latenz ist `STATUS` = 1. Bis dahin behalten `RES_*` ihren alten Wert.
- **Neustart:** Ein Start während einer laufenden Rechnung startet neu.
- **Achtung:** Manches steht nur im Code und muss in die schriftliche Spezifikation:
  - Resetwerte
  - Verhalten bei Schreibzugriffen auf nur lesbare Register
  - Operanden werden beim Start eingefroren

**Befehlssatz der CPU:** `add, sub, and, or, slt, addi, lw, sw, beq, j`. Es fehlen `lui, ori, andi, sll, bne, mult, jal, jr`.
- Der Emulator bildet Pseudobefehle ab: `nop, move, li, b, bne, halt`.
- Programmende ist `halt` (Sprung auf sich selbst).
- `nop` = `0x00000020`. `0x00000000` kennt der ALUdecoder nicht.

---

## 6. Geprüfte Fakten (06.12.2026)

- **CPU-Synthese:** Die CPU synthetisiert **unverändert** mit GHDL + yosys (`synth_xilinx`). Ergebnis: etwa 480 LUTs, 32 Flipflops und
  12 RAM32M; das Registerfile wird als LUT-RAM erkannt. **Place & Route und Timing sind noch nicht geprüft.**
- **Selbsttest des Emulators:**
  - Alle Tests bestehen, **wenn** die `.py`-Dateien in `src/Programm/` liegen.
  - Im Moment liegen sie in `src/Programm/python/`, der Loader findet sie dort nicht → `NullPointerException`.
  - `src/compiler/` und `src/Programm/python/` sind nicht eingecheckt.
- **Exportierte `Instruction_Memory.vhd`:** Sie unterscheidet sich vom Original **nur** im Kopfkommentar und in der Konstante `code`.
- **Hardwaretest des Agenten** (`vhdl-agent/Schaltungsagent/src/agents/hardware_test.py`, ab Zeile 174):
  - `uart_exchange`: Bytes senden, Antwort exakt oder per „contains“ vergleichen.
  - `cpu_program`: Laderahmen und `START`.
- **`uart.vhd`-Vorlage** (`vhdl-agent/Schaltungsagent/src/domain_plugins/vhdl/templates.py`, `UART_VHDL_T`):
  - Ports `clk, rst, uart_rx, uart_tx, rx_data, rx_valid, tx_data, tx_valid, tx_ready`.
  - Generics `CLOCK_FREQ_HZ, BAUD_RATE`.
- **Demo-Beschleuniger** (`Voraufgaben /KomplexerBeschleuniger_demo/`):
  - Kompiliert im Moment **nicht**: `complexmult.vhd` wurde auf 32 Bit umgestellt, die Slices passen nicht mehr.
  - Widerspricht der Emulator-Spezifikation: Adresse 0x400, 2-Bit-Operanden gepackt, Status in Bit 31.
  - Er ist nur noch eine Übung, keine Grundlage.
- **Bachelorarbeit:**
  - Am 06.12. war die neueste Fassung `~/Downloads/Bachelorarbeit_ueberarbeitet10.pdf` (27.10., 76 Seiten).
    **Am 13.12. ist sie dort nicht mehr auffindbar.**
  - In `Doku/` liegt `Bachelorarbeit_ueberarbeitet(1).pdf` (19.10., 62 Seiten). Dort heißt die Fallstudie
    **7.7 „Automatik gegen Handarbeit“**, und es gibt nur ein „Abstract“, keine deutsche Kurzfassung.
  - Offen: Welche Fassung ist aktuell?

---

## 7. Fallstricke (Merkliste)

- **Synchroner RAM:** Die Single-Cycle-CPU zusammen mit einem getaktet lesenden RAM (`Voraufgaben /sram`) liefert das `lw`-Datum einen Takt zu spät. → Asynchron lesen.
- **Phantom-Lesezugriffe:** Der Adressbus trägt bei jedem Befehl das ALU-Ergebnis. → Lesen ohne Seiteneffekte.
- **Aliasing:** `sram.vhd` wertet nur die unteren Adressbits aus. Ohne Dekoder trifft ein `sw` auf 0x400 auch RAM-Wort 0.
- **Sensitivitätsliste:** `MIPS/CPU/Register_File.vhd:42` hat `process(a1,a2)` ohne `ram`. In der Simulation geht das schief, wenn der
  nächste Befehl über denselben Leseport ein gerade geschriebenes Register liest. Die Synthese ist nicht betroffen.
  → Testprogramm einmal in GHDL und im Emulator vergleichen.
- **MARS** ist direkt ungeeignet: Der Programmcode beginnt dort bei 0x00400000, wodurch `j` falsch kodiert wird; dazu kommen Pseudobefehle. → Emulator nutzen.
- **Takt:** 100 MHz mit einer Single-Cycle-CPU ist riskant. Selbstgebaute Taktteiler vermeiden.
- **UART-Pins:** V12 = `uart_rx` (Eingang), R12 = `uart_tx` (Ausgang). Einen Richtungsfehler gab es im Projekt schon einmal (7.6.1).
- **XDC-Vorlage des Agenten:** `ARTY_S7_50_XDC_T` in `vhdl-agent/.../templates.py` hat die falschen Pins E3, H17 und K15. Die Board-Beschreibung
  `SKILL.md` ist korrekt. → Prüfen, welche der beiden die Pipeline für Aufgabe 06 nutzt.
- **Zeitmessung:** Erst ab dem Einfrieren der Spezifikation messen. Dein Vorwissen aus der Spezifikationsphase als Einschränkung nennen.
- **Gleiche Werkzeuge:** Entweder bekommen Mensch und Agent beide den Emulator, oder keiner von beiden.

---

## 8. Relevante Dateien

| Was | Wo |
|---|---|
| Gesamtschaubild | [SoC_Gesamtuebersicht.svg](../Grafiken/SoC_Gesamtuebersicht.svg) |
| Busschaubild (älterer Entwurf) | `Busstruktur_logisch(1).svg` |
| CPU-Ablauf (Datenpfad, Takt, Steuersignale) | [CPU_Ablauf.svg](../Grafiken/CPU_Ablauf.svg) |
| Vorgegebene CPU | [MIPS/CPU/](../../MIPS/CPU/) (Entity `MIPS` in `DataPath.vhd`) |
| Toplevel (noch Democode) | [MIPS/soc_top.vhd](../../MIPS/soc_top.vhd) |
| Adressdekoder (deine Umsetzung, in Arbeit) | [MIPS/Adressdecoder/adressdecoder.vhd](../../MIPS/Adressdecoder/adressdecoder.vhd) |
| Lese-Multiplexer (deine Umsetzung, in Arbeit) | [MIPS/LeseMultiplexer/LeseMux.vhd](../../MIPS/LeseMultiplexer/LeseMux.vhd) |
| RAM (Claude, 19.12.; alte Dateien `generic_sram.vhd`, `SRAM.vhd` gelöscht, in git Commit `8ca587d`) | [MIPS/RAM/ram.vhd](../../MIPS/RAM/ram.vhd), Testbench `tb_ram.vhd` |
| UART-I/O (Claude, 19.12.; dein Entwurf vom 18.12.: `Doku/Tutorchat/sicherung/`) | [MIPS/UART/uart_io.vhd](../../MIPS/UART/uart_io.vhd), Testbench `tb_uart_io.vhd` |
| UART-Kern = Vorlage, auf deinen Wunsch am 18.12. von Claude eingefügt; Code unverändert, nur Herkunftskommentare `-- [Vorlage]` ergänzt (dein alter Sender-Entwurf: Commit `8ca587d`) | [MIPS/UART/UART.vhd](../../MIPS/UART/UART.vhd) |
| UART-Vorlage des Agenten | `vhdl-agent/Schaltungsagent/src/domain_plugins/vhdl/templates.py`, Konstante `UART_VHDL_T` |
| Abgabe-Leitfaden der Hochschule | `~/Downloads/Leitfaden für Ihre Abgabe.pdf` |
| Emulator | `~/Dokumente/Github/MIPS_Emulator` (README, `src/bus/MemoryMap.java`, `src/accelerator/ComplexMultiplier.java`, `export/`) |
| Agent | `~/Dokumente/Github/vhdl-agent` (`docs/Aufgabe04_Mini-CPU.pdf`, `docs/Aufgabe05_Ben-Eater-8Bit.pdf`, `Schaltungsagent/src/agents/hardware_test.py`, `Schaltungsagent/src/domain_plugins/vhdl/templates.py`, `Schaltungsagent/src/knowledge/skills/arty-s7-50-board/SKILL.md`) |
| Infrastruktur Aufgabe 06 (Aufgabentext, Golden TB, Testprogramm, Skript) | [Aufgabe06/](../../Aufgabe06/) (Übersicht: `README.md`) |
| Zeitplan mit Meilensteinen und Prüfprotokoll | [zeitplan_soc.md](zeitplan_soc.md) |
| Standprüfung (Claude, prüft nur) | [stand_pruefen.sh](stand_pruefen.sh) |
| Anschlussbild UART-I/O | [UART_IO_Anschluesse.svg](../Grafiken/UART_IO_Anschluesse.svg) |
| Bachelorarbeit | [Bachelorarbeit_ueberarbeitet(1).pdf](<../Bachelor/Bachelorarbeit_ueberarbeitet(1).pdf>) (19.10., 62 S.; ob aktuell, ist offen) |

---

## 9. Verlauf

- **06.12.2026:**
  - Busschaubild und Code gesichtet.
  - Emulator geprüft und Selbsttest laufen lassen.
  - CPU mit yosys synthetisiert.
  - Bachelorarbeit gelesen.
  - Entscheidungen 1–6 getroffen.
  - Gesamtschaubild erstellt und auf UART-Variante A aktualisiert.
- **13.12.2026** (Details in Abschnitt 10):
  - Abgabetermin 23.12., 11:59 Uhr; Rückstand durch Krankheitstage; Zeitplan neu.
  - Entscheidung 7 (Arbeitsteilung) getroffen.
  - Vorschlag für die `uart_io`-Schnittstelle gemacht.
  - Tutor-Sitzung zu Lese-Multiplexer, `readdata`, Chip Select und Adressdekoder.
  - `CPU_Ablauf.svg` erstellt.
  - `memory.md` und die Schaubilder liegen jetzt in `Doku/`.
- **17.12.2026** (Details in Abschnitt 11):
  - Claude hat den UART-I/O fälschlich selbst gebaut. Du hast die Dateien gelöscht; Schaubild und Notizen sind zurückgesetzt.
  - Arbeitsteilung korrigiert: Den UART-I/O baust du, Claude hilft als Tutor (Entscheidung 7).
- **18.12.2026:**
  - `memory.md` liegt jetzt in `Doku/Tutorchat/`, Schaubilder in `Doku/Grafiken/`, Arbeit in `Doku/Bachelor/`; Links angepasst.
  - Entschieden: Vorlage als UART-Kern; Agent baut den UART-I/O auch, Vorgabe nur die CPU.
  - Vorlage in `MIPS/UART/UART.vhd` eingefügt (Code identisch zur Vorlage, per diff geprüft; GHDL-Analyse ok).
  - Anschlussbild des Registerblocks: [UART_IO_Anschluesse.svg](../Grafiken/UART_IO_Anschluesse.svg). Dein Registerblock: `MIPS/UART/uart_io.vhd` (Entity in Arbeit).
- **19.12.2026** (Details in Abschnitt 12–14):
  - Standaufnahme; Umfang gekürzt auf „Mensch mit VivaClaw gegen Agent“ (Entscheidung 8); Abgabe 23.12., 23:00.
  - Infrastruktur von Claude gebaut und geprüft: UART im Emulator, Testprogramm, Golden TB, Aufgabentext 06 (Abschnitt 13).
  - Zeitplan bis So 20:00 mit Prüfungen alle 3 h eingerichtet (Abschnitt 14).
  - Tutor: Latch im Adressdekoder besprochen (Leitfragen in Abschnitt 14).
  - Bis 22:47 keine gespeicherte Änderung am Code seit 16:57; Rückstand ≈ 4,25 h.
  - 23:09 Arbeitsteilung geändert (Entscheidung 9): Claude hat RAM und UART-I/O geschrieben und geprüft (Abschnitt 15).
    Zeitplan für Sonntag neu aufgesetzt; die Varianten A/B/C sind damit überholt.

---

## 10. Chatprotokoll 13.12.2026

### 10.1 Lage und Abgabe

- Die memory.md war eine Woche alt. Du bist durch **Krankheitstage im Rückstand**.
- **Abgabe: Mittwoch, 23.12.2026, 11:59 Uhr.** Du hältst den Termin, eine Verlängerung willst du nicht beantragen.
- **Abgabe-Leitfaden** (`~/Downloads/Leitfaden für Ihre Abgabe.pdf`):
  - Elektronische Abgabe als PDF über das Campusboard, höchstens 10 MB.
  - Laut Leitfaden endet die Frist um **23:59 Uhr**, du hast 11:59 Uhr genannt. → Im Campusboard prüfen, bis dahin gilt 11:59 Uhr.
  - Das Deckblatt erzeugt das Campusboard. Den Titel trägst du dort auf Deutsch und Englisch ein. Weicht er vom
    angemeldeten Titel ab, müssen Betreuer und Prüfungsausschussvorsitz ihn **freigeben** → früh anstoßen.
  - Direkt hinter dem Deckblatt: Kurzfassung **Deutsch und Englisch**, dazu die **handschriftlich unterschriebene**
    ehrenwörtliche Erklärung, auch in der PDF.
  - Ein gebundenes Exemplar für das Archiv, spätestens **1 Woche nach** der Abgabe, identisch mit der PDF.
- **Fassung der Arbeit:** siehe Abschnitt 6, noch offen.

### 10.2 Stand im Code (gesichtet)

- `MIPS/RAM/generic_sram.vhd` hat `clk` und `read`. → Fallstricke „synchroner RAM“ und „kein MemRead“ beachten.
- `MIPS/UART/UART.vhd`: eigener UART nach einem Video, 100 MHz, mit Programmlader. Er widerspricht den Entscheidungen 3 und 6
  und ist durch Entscheidung 7 überholt.
- `MIPS/LeseMultiplexer/LeseMux.vhd` und `MIPS/Adressdecoder/adressdecoder.vhd` sind in Arbeit.
- Du setzt schon um, bevor die Spezifikation eingefroren ist. → **Ab jetzt die Zeit pro Baustein mitschreiben** und
  die Überschneidung in der Arbeit als Einschränkung nennen.

### 10.3 Umfang und Arbeitsteilung

- Optionen besprochen: nur CMUL / SoC ohne UART / alles wie geplant.
- **Korrektur von Claude:** Eine Golden Testbench sieht nur die Ports von `soc_top`, nicht den RAM im Inneren.
  Ohne UART bräuchte man also einen anderen Ausgang, zum Beispiel ein Ausgaberegister.
- **Deine Entscheidung (Entscheidung 7):** Du baust den SoC-Kern (`soc_top`, Adressdekoder, Lese-Multiplexer, RAM, CMUL).
  Claude baut die Infrastruktur, die für Mensch und Agent gleich ist. Die UART bleibt (Variante A).
- **Reihenfolge:** Zuerst die Teile, die du umsetzt. Für die ist Claude Tutor.
- Was Claude zum „Rest“ zählt (noch zu bestätigen): `uart_io`, Testprogramm, UART-Modell im Emulator
  (Änderung am Emulator bisher ausgeschlossen, braucht deine Freigabe), Golden Testbench, XDC, Entwurf des Aufgabentexts.

### 10.4 Vorschlag `uart_io` (noch zu bestätigen)

- **Adresse:** `0x7F20 – 0x7F2F`.
- **Generics:** `CLOCK_FREQ_HZ`, `BAUD_RATE`.
- **Ports:** `clk`, `rst`, `cs` (vom Dekoder), `we` (= `memwrite`), `addr(1 downto 0)` (= `address(3 downto 2)`),
  `wdata(31:0)`, `rdata(31:0)`, `uart_rx`, `uart_tx`.

| Offset | Name | Lesen | Schreiben |
|---|---|---|---|
| 0x00 | RX_FLAG | 1 = Byte empfangen, sonst 0 | beliebiger Wert löscht das Flag |
| 0x04 | RX_DATA | Byte in Bits 7..0, Rest 0 | – |
| 0x08 | TX_READY | 1 = Sender frei, sonst 0 | – |
| 0x0C | TX_DATA | 0 | sendet Bits 7..0 |

- **Begründung:**
  - Getrennte 0/1-Register, weil die CPU weder `andi` noch einen Schiebebefehl hat und `beq` gegen `$zero` dann reicht.
  - Lesen hat keine Seiteneffekte.
  - `rdata` wird asynchron gelesen.
- **`soc_top` fest vorgeben:** Entity `soc_top`, Generics `CLOCK_FREQ_HZ` und `BAUD_RATE`, Ports `clk`, `rst` (High-aktiv,
  passt zu BTN0 und zum CPU-`reset`), `uart_rx`, `uart_tx`.
- **Hinweis für den Aufgabentext:** Der XDC-Generator des Agenten legt `clk` standardmäßig auf R2 mit 100 MHz. Für
  12 MHz an F14 muss das ausdrücklich im Aufgabentext stehen.

### 10.5 Tutor-Sitzung: Lese-Multiplexer, `readdata`, Chip Select

- **Kein Tristate im FPGA:** Tristate-Treiber gibt es nur an den Pins. Innen hat jedes Signal genau eine Quelle. Jedes
  Gerät hat deshalb sein eigenes `rdata`, und der Lese-Multiplexer wählt eines davon als `readdata` aus.
- **Dein erster Entwurf** wählte ein Byte aus einem Wort. Gebraucht wird ein Wort aus mehreren Geräten. Inzwischen
  hast du auf 32 Bit umgestellt. Deine Antwort: RAM, CMUL und UART liefern Daten.
- **`readdata` erklärt:** Es ist der einzige Dateneingang der CPU (`DataPath.vhd:265-268`). Der MemtoReg-Mux wählt
  zwischen `alu_result` und `readdata`, das Ergebnis geht an WD3 des Register_File. Ein `lw` läuft in **einem**
  Takt durch, deshalb muss der Lesepfad ohne Takt arbeiten. Bei allen anderen Befehlen ignoriert die CPU `readdata`,
  `address` trägt aber trotzdem einen Wert (Phantom-Lesezugriff).
- **Chip Select erklärt:** ein Bit pro Gerät, erzeugt vom Adressdekoder aus den **oberen** Adressbits. Die mittleren
  Bits wählen das Wort im Gerät, die untersten zwei das Byte. `cs` wird für das Schreiben (nur bei `memwrite` = 1 und
  `cs` = 1) und für die Auswahl im Lese-Multiplexer gebraucht.
- **Diagramm erstellt:** [CPU_Ablauf.svg](../Grafiken/CPU_Ablauf.svg) mit drei Teilen:
  - A: Datenpfad, `lw`-Weg orange hinterlegt.
  - B: Zeitverlauf eines `lw` von Flanke zu Flanke.
  - C: Steuersignale je Befehl aus `MainDecoder.vhd`.

### 10.6 Tutor-Sitzung: Geräte ansprechen, Adressdekoder

- **Memory-Mapped I/O:** Die CPU kennt nur `lw` und `sw` auf Adressen. Ein Gerät ansprechen heißt, eine Adresse zu
  benutzen, die ihm gehört. Welche das ist, legt der Adressdekoder nach der Speicherabbildung fest.
- **Adressraum und Speicher sind zweierlei:** Der Adressraum umfasst 4 GiB, der RAM hat nur 1024 Wörter. Der CMUL nimmt dem RAM keine
  Speicherzelle weg, nur ungenutzte Adressen. Zwischen `0x1000` und `0x7EFF` ist alles frei. Die Geräte liegen bei
  `0x7Fxx`, weil Adressen ohne `lui` unter `0x8000` liegen müssen.
- **Bereiche als Zweierpotenzen**, passend ausgerichtet: Dann genügt es, die oberen Bits auf Gleichheit zu prüfen.
- **Aliasing-Beispiel:** Der RAM sieht nur die Bits 11..2. Ohne `cs` würde ein `sw` auf `0x7F00` auch RAM-Wort 960
  (`0x0F00`) überschreiben, also mitten im Bereich, den der Übersetzer nutzt.
- **Leitfrage 4, Überlappung:** Deine Antwort war „Resolution Function“. Die regelt aber mehrere Treiber auf einem
  Signal, also das Tristate-Modell. Innen im FPGA ist sie nicht synthetisierbar und entscheidet auch nichts (`'X'`).
  Die eigentliche Antwort ist die **Priorität**: In `if/elsif` gewinnt die erste wahre Bedingung. Trotzdem schließt man
  Überlappungen besser schon in der Speicherabbildung aus. Dann ist höchstens ein `cs` aktiv (one-hot), und die
  Spezifikation bleibt eindeutig, sodass Mensch und Agent sich nicht verschieden verhalten.
- **Dein Dekoder** (`adressdecoder.vhd`, Stand 18:49): Er analysiert fehlerfrei in GHDL. Alle Zweige setzen aber dieselben
  Ausgänge `read_enable` und `write_enable`.
- **Deine Idee:** pro Gerät ein `cs` als Ausgang, der nur in seinem Zweig `'1'` wird. → Richtig, aber Vorsicht vor der
  **Latch-Falle**: Jeder `cs` braucht in **jedem** Zweig einen Wert. Dafür gibt es zwei Wege: alle `cs` in jedem Zweig
  zuweisen, oder Standardwerte am Anfang des Prozesses setzen. Alternativ drei unabhängige Zuweisungen ohne Prozess,
  das geht, weil die Bereiche sich nicht überlappen.

### 10.7 Offen nach dieser Sitzung

**Deine Leitfragen:**
- **Lese-Multiplexer:**
  - Wo kommen die drei Dateneingänge herein?
  - Was dient als Auswahl statt der vollen Adresse?
  - Welcher Wert liegt an, wenn kein `cs` aktiv ist? Latch vermeiden.
  - Was gehört in die Sensitivitätsliste?
  - Zeile 9: Semikolon nach dem letzten Port.
- **Adressdekoder:**
  - Welche oberen Bits gehören zu welchem Bereich, auch für den UART?
  - Wird `read_enable` noch gebraucht?
  - Wo wird `memwrite` mit `cs` verknüpft, im Dekoder oder im Gerät? In `uart_io` ist das Gerät vorgesehen.
  - Ein Vergleich mit `>=` auf `std_logic_vector` funktioniert nur, weil beide Seiten 32 Bit lang sind.

**Zu bestätigen:**
- Adresse und Register von `uart_io`.
- Umfang des „Rests“, inklusive Freigabe, den Emulator zu ändern.
- Welche Fassung der Bachelorarbeit aktuell ist.
- Den neuen Zeitplan (Abschnitt 4).

**Formales:**
- ~~Abgabezeit im Campusboard prüfen~~ Erledigt 19.12.: 23.12., 23:00 Uhr.
- Titelfreigabe klären.
- Deutsche Kurzfassung ergänzen.
- Unterschriebene Erklärung einscannen.

---

## 11. Sitzung 17.12.2026: Arbeitsteilung beim UART korrigiert

- **Was passiert ist:** Claude hat den UART-I/O-Baustein nach der Notiz vom 13.12. selbst gebaut. Das war falsch.
  Du hast die Dateien gelöscht, Claude hat Schaubild und diese Notizen zurückgesetzt.
- **Neue Regel:** Den UART-I/O baust du selbst und willst ihn vollständig verstehen. Claude hilft ausführlicher als
  beim SoC-Kern (Konzepte, Timing, Code-Durchsicht mit Zeilenhinweisen, Fehlermeldungen, Testideen), schreibt aber
  keinen Code. Siehe Abschnitt 0 und Entscheidung 7.
- **Befund für die Arbeit (betrifft die Vorlage des Agenten, nicht deine Lösung):** Die `uart.vhd`-Vorlage führt
  `uart_rx` ohne Synchronisierstufe in ihre Steuerlogik. Am Board ist dann Metastabilität möglich, in der Simulation
  sieht man das nicht. Das betrifft auch Aufgabe 05. → Unter Einschränkungen nennen.

### 11.1 Nächste Schritte

**Für dich (Claude als Tutor):**
- ~~**Entscheidung 6:** Vorlage oder eigener UART-Kern?~~ Vorlage (17.12.).
- ~~**Entscheidung 7, offen:** Baut der Agent den UART-I/O auch?~~ Ja, Teil von Aufgabe 06; Vorgabe nur die CPU (17.12.).
- **UART-I/O bauen** nach der Registerkarte aus 10.4.
- **Adressdekoder:** Latch-Falle aus 10.6 beachten.

**Für Claude (Infrastruktur, Umfang noch zu bestätigen):**
- **Testprogramm** (Python, Variante A). Es braucht ein UART-Modell im Emulator; deine Freigabe zur Emulator-Änderung steht noch aus.
- **XDC:** 12 MHz an F14, BTN0, V12/R12.
- **Golden Testbench** auf `soc_top`-Ebene.
- **Entwurf des Aufgabentexts** für den Agenten.

---

## 12. Standaufnahme 19.12.2026 (Sa)

Geprüft mit GHDL (`--std=08`) und yosys. Schätzung: **SoC-Hardware etwa 25–30 %, Fallstudie gesamt (mit Agentenlauf und Schreiben) etwa 20–25 %.**

| Teil | Stand | Befund | Rest (Schätzung) |
|---|---|---|---|
| CPU | 100 % | vorgegeben, kompiliert | – |
| Adressdekoder | 80 % | Bereiche stimmen; yosys bricht ab: Latch auf `cs_ram`, `cs_komplex`, `cs_uart` | 15 min |
| Lese-Multiplexer | 95 % | kompiliert, one-hot-Auswahl | – |
| UART-I/O | 35 % | Entity + Vorlage eingebunden; Syntaxfehler (Z. 17 `;`, Prozess unvollständig); fehlt: Generic-Map, Synchronisierer, RX_FLAG, Lesepfad | 2–3 h |
| RAM | 10 % | `MIPS/RAM/` liest synchron, 8 Bit, 'Z', Entity `sram` doppelt; nötig: 32 Bit, asynchron lesen | 1 h |
| CMUL | 15 % | Dateien sind noch die alte Demo (0x400, 2-Bit-Operanden, `complexmult` mit falschen Slices); nötig: 8 Register nach Emulator. Latenz 1 ist laut Emulator erlaubt (`latency >= 1`) | 3–4 h |
| `soc_top` | 0 % | Democode, kompiliert nicht | 1–2 h |
| Integration, Simulation mit Programm | 0 % | – | 2–4 h |
| Synthese, Bitstream, Board | 0 % | Werkzeugkette offen; Vivado nicht auf diesem Rechner | 1–3 h |
| Infrastruktur (Claude, nach Freigabe) | 0 % | UART-Modell im Emulator, Testprogramm, Golden TB, XDC, Aufgabentext 06 | ~1 Sitzungstag + deine Durchsicht |
| Agentenlauf Aufgabe 06 | 0 % | braucht Aufgabentext + Golden TB; Werkzeugkette klären | Laufzeit offen + 1–2 h Auswertung |
| Schreiben 7.6.2 / 8.1, Formales | ? | `eval.odt` hat ~400 Wörter | 6–10 h |

**Einschätzung:** voller Umfang inkl. Board-Test in 3 Tagen mit Job: unrealistisch. Mit Kürzungen knapp machbar:
Abnahme = Golden TB in Simulation + Synthese; CMUL mit Latenz 1; Board-Test nur, wenn Zeit bleibt;
Agentenlauf so früh wie möglich starten (läuft parallel). Ein gescheiterter Agentenlauf ist auch ein Ergebnis für Teilfrage 5.

**Nachtrag 19.12. (Umfang gekürzt, Entscheidung 8):** Dein Teil ist nur noch VHDL, Simulation und XDC, etwa 10–15 h.
Synthese, Board und Timing übernimmt VivaClaw. Zeitbudget laut dir: 3 volle Tage + 7 Tage neben dem Job.
**Abgabe: 23.12., 23:00 Uhr** (geklärt 19.12.). Budget bis zur Abgabe (19.–23.12.): 3 volle Tage + 2 Teilzeittage mit je etwa 5 freien Stunden, zusammen etwa 34 h. Die Arbeit ist laut dir bis auf das Kapitel „VivaClaw gegen VHDL-Agent“ fertig geschrieben (19.12.); es wird nur noch eingefügt. Bedarf damit etwa 14–22 h (VHDL/Sim/XDC 10–15, Kapitel 3–5, Auswertung 1–2). Infrastruktur für Claude
(nach Freigabe): UART-Modell im Emulator, Testprogramm, Golden TB, Aufgabentext 06 – ohne XDC.
In `eval.odt` noch angleichen: „UART zum Nachladen von Programmen“ und „läuft in einer Schleife“ widersprechen Entscheidung 3 und 5.

---

## 13. Infrastruktur gebaut (19.12.2026, Claude, nach deiner Freigabe)

Alles liegt in [Aufgabe06/](../../Aufgabe06/) (Übersicht: `Aufgabe06/README.md`). Nicht committet.

- **Emulator** (`~/Dokumente/Github/MIPS_Emulator`, nicht committet): UART-Modell `src/uart/UartDevice.java`
  an 0x7F20 (Registerkarte wie 10.4), Optionen `--uart-rx`, `--uart-rx-delay`, `--uart-cycles-per-bit`,
  Export `<name>_uart.txt` und `<name>_uart_erwartet_pkg.vhd`, Selbsttest um 16 UART-Prüfungen ergänzt (alle ok),
  README ergänzt. Der alte Absturz des Selbsttests bei den Python-Beispielen besteht weiter (nicht angefasst).
- **Testprogramm** `aufgabe06_soc_test.asm` (98 Befehle): wartet auf Startbyte, Echo als Wort, 4 Testfälle,
  sendet 36 Bytes, `halt`. Antwort auf `53`:
  `53000000 17000000 0e000000 dfffffff dcffffff 006ac061 0084d717 00000000 00000080`.
  Steht jetzt in `MIPS/CPU/Instruction_Memory.vhd` (Original in git).
- **Golden Testbench** `Aufgabe06/golden_tb/tb_soc_top.vhd` + `uart_erwartet_pkg.vhd`, Start mit
  `Aufgabe06/run_golden_tb.sh [Design-Ordner]`. Schnittstelle: `soc_top(clk, rst, uart_rx, uart_tx)`,
  keine Generics gesetzt (Standardwerte 12 MHz / 115 200 Baud).
- **Aufgabentext** `Aufgabe06/06_mips_soc.md` (Entwurf, Format wie Prompt 05; Hardwaretest `uart_exchange`).
- **Geprüft:** VHDL-CPU Takt für Takt gegen Emulator-Trace (36 738 Takte, 17 235 Zugriffe, 0 Abweichungen);
  Golden TB mit Ersatzmodellen (korrekt besteht, falsches Byte / keine Antwort / Byte zu viel fallen durch).
- **Befunde zur vorgegebenen CPU** (für Einschränkungen in der Arbeit):
  - GHDL braucht `--ieee-asserts=disable`: `Instruction_Memory.vhd` ruft `conv_integer` mit 32 Bit auf.
  - `Register_File.vhd`: Sensitivitätsliste nur `a1, a2` – gleiche Leseregister in zwei Befehlen hintereinander
    liefern in der Simulation den alten Wert. Testprogramm vermeidet das.
- **Offen für dich:** Aufgabentext durchsehen (Modulnamen, Pfad `src/cpu/` an den Agenten anpassen),
  dann Agentenlauf starten. Deine eigenen Modulnamen müssen nicht zum Aufgabentext passen – die Golden TB
  braucht nur `soc_top`.

## 14. Zeitplan bis So 20.12.2026, 20:00 (eingerichtet Sa 19.12., 16:49)

Dein Wunsch: SoC bis So 20:00 fertig, Claude prüft alle 3 Stunden, ob du vor, im oder hinter dem Plan liegst.

- **Ziel „SoC durch“:** Golden TB besteht mit deinem `MIPS/`-Ordner, und die XDC ist fertig.
- **Plan, Bewertungsregeln, Prüfprotokoll:** [zeitplan_soc.md](zeitplan_soc.md).
- **Prüfskript:** [stand_pruefen.sh](stand_pruefen.sh) (Claude, prüft nur, ≈ 2 s). Je Block GHDL-Analyse und
  GHDL-Synthese (findet Latches), dazu eigene Testbenches (`tb_*.vhd`), Ports von `soc_top`, Golden TB und XDC.
- **Prüftermine:** Sa 19:47 ✔, Sa 22:47 ✔, So 10:07, 13:07, 16:07, 19:07, 20:03 (Abschluss). Sie gelten nur, solange
  die Claude-Sitzung in VS Code offen ist. In einer neuen Sitzung „Zeitplan-Check“ sagen; Claude richtet sie neu ein.

### Meilensteine (Stand des Plans)

| # | Fällig | Meilenstein | Aufwand |
|---|---|---|---|
| M1 | Sa 18:20 (vorher 17:30) | Adressdekoder ohne Latches | 0,5 h |
| M2 | Sa 20:30 | uart_io vollständig | 2,25 h |
| M3 | Sa 22:00 | eigene TB für uart_io | 1,5 h |
| M4 | Sa 23:00 | RAM 1024 × 32, asynchron lesen, eine Entity | 1 h |
| M5 | So 11:00 | CMUL nach Registerkarte | 2 h |
| M6 | So 12:30 | eigene TB für CMUL | 1,5 h |
| M7 | So 15:00 | `soc_top` verdrahtet, Ports `clk, rst, uart_rx, uart_tx` | 1,75 h |
| M8 | So 18:00 | Golden TB bestanden | 3 h |
| M9 | So 19:00 | XDC (4 Pins, IOSTANDARD, Takt 12 MHz) | 1 h |

Kürzungsreihenfolge laut Plan: 1. M6 streichen, 2. M3 nur Senden, 3. Puffer. M8 und M9 werden nicht gekürzt.

### Ergebnisse der Prüfungen

| Zeit | Stand | Bewertung |
|---|---|---|
| Sa 16:49 | CPU und LeseMux OK. Dekoder: Latches auf `cs_ram`, `cs_komplex`, `cs_uart`. RAM: Entity `sram` doppelt. CMUL: alte Demo. uart_io: Syntaxfehler Z. 17 und 79. `soc_top` kompiliert nicht, XDC fehlt | Start |
| Sa 17:12 | Abendessen vorgezogen (17:15–18:00), M1 auf 18:20; ab M2 unverändert | – |
| Sa 19:47 | seit 16:57 keine gespeicherte Änderung (16:57 nur Einrückung im Dekoder) | **hinter Plan**, ≈ 1,5 h |
| Sa 22:47 | unverändert | **hinter Plan**, ≈ 4,25 h (ab 23:00 mit M4 ≈ 5,25 h) |

**Folge für Sonntag:** Selbst ohne M3 und M6 bleiben ≈ 11,5 h Arbeit. Von 09 bis 20 Uhr (abzüglich Mittag) sind es
nur ≈ 10,25 h. Das Ziel 20:00 hält im alten Rahmen nicht mehr.

**Überholt um 23:09 durch Entscheidung 9** (Claude baut RAM und UART-I/O). Aktueller Plan: Abschnitt 15 und
[zeitplan_soc.md](zeitplan_soc.md). Das Folgende bleibt nur als Verlauf stehen.

### Offene Entscheidung (So früh): A, B oder C

| Variante | Ende | Preis |
|---|---|---|
| **A** | So 20:00 | Start 08:00, kein Puffer |
| **B** | So 21:00 | Start 09:00, XDC zum Schluss, kein Puffer |
| **C** | Mo Vormittag | etwas Puffer am So; kostet 2–3 h am Montag für VivaClaw und Agentenlauf |

Claude empfiehlt **A oder B**, weil der Montag schon knapp ist und es ab dann nur Teilzeit gibt. Noch nicht bestätigt
sind auch die Kürzungen: M3 und M6 streichen (die Golden TB prüft UART und CMUL mit). Nach deiner Antwort trägt
Claude die neuen Fälligkeiten in `zeitplan_soc.md` ein und passt die Prüftermine an.

**Tagesplan Sonntag nach Variante B** (bei A alles eine Stunde früher):

| Zeit | Was |
|---|---|
| 09:00–09:20 | M1 Adressdekoder |
| 09:20–11:30 | M2 uart_io |
| 11:30–12:30 | M4 RAM |
| 12:30–13:15 | Mittag |
| 13:15–15:15 | M5 CMUL |
| 15:15–17:00 | M7 `soc_top` |
| 17:00–20:00 | M8 Golden TB |
| 20:00–21:00 | M9 XDC |

### Offene Leitfragen (Tutor)

- **Adressdekoder, Latch (M1):**
  - Welche `cs_`-Signale bekommen im RAM-Zweig keinen Wert, und was bleibt dann in ihnen stehen?
  - Beispiel: Die CPU greift erst auf `0x7F04` zu, dann auf `0x0010`. Welchen Wert hat `cs_komplex` beim zweiten Zugriff?
  - Hinweis von GHDL: `read_enable` und `write_enable` meldet es nicht. Sie bekommen in jedem Zweig einen Wert.
  - Regel: In einem kombinatorischen Prozess braucht jedes Ausgangssignal in jedem Weg einen Wert. Dass alle
    Adressen abgedeckt sind, reicht nicht. Bei mehreren Zuweisungen an dasselbe Signal gilt die letzte.
  - Deine Überlegung vom 19.12.: Das `else` deckt alle übrigen Adressen ab. Das stimmt; der Latch kommt aber von den
    Zweigen, in denen nicht jedes Signal zugewiesen wird.
- **Adressdekoder, später:** `write_enable` hängt nur von der Adresse ab. Was passiert bei einem `lw` auf eine
  RAM-Adresse? Woher weiß der Dekoder, ob die CPU liest oder schreibt?
- **uart_io (M2):**
  - Z. 17: Wie endet die letzte Zeile einer Port-Liste, und wie enden die Zeilen davor?
  - Z. 79: GHDL vermisst ein `end if`. Welches `if` weiter oben ist noch offen?
  - Außerdem fehlen: Generic Map der Vorlage, 2-FF-Synchronizer für `uart_rx` (Reset `'1'`), RX_FLAG,
    Start des Senders (`tx_valid`), Lesepfad; nur `address(3:2)` auswerten.

---

## 15. RAM und UART-I/O von Claude (19.12.2026, 23:11) und Plan für Sonntag

Auf deinen Wunsch (Entscheidung 9). Beide Dateien tragen im Kopf den Hinweis „Erstellt von Claude (KI)“.

**RAM** – [MIPS/RAM/ram.vhd](../../MIPS/RAM/ram.vhd), Entity `ram`:
- Ports: `clk`, `write`, `cs_ram`, `address(31:0)`, `data_in(31:0)`, `data_out(31:0)`.
- 1024 × 32 Bit, Wortadresse `address(11 downto 2)`, Startwert 0.
- Lesen asynchron (für `lw` im selben Takt, wird LUT-RAM). Schreiben mit der Flanke, wenn `write = 1` und `cs_ram = 1`.
- Die alten Dateien `generic_sram.vhd` und `SRAM.vhd` sind gelöscht (`git rm`, wiederherstellbar aus Commit `8ca587d`).

**UART-I/O** – [MIPS/UART/uart_io.vhd](../../MIPS/UART/uart_io.vhd), Entity `uart_io`:
- Generics `CLOCK_FREQ_HZ` (12 000 000) und `BAUD_RATE` (115 200), an die Vorlage durchgereicht.
- Ports nach deinem Entwurf: `clk`, `reset`, `write`, `cs_uart`, `address(31:0)`, `data_in`, `data_out`,
  `uart_io_rx`, `uart_io_tx`. **Entfallen ist `read`**, weil Lesen ohne Seiteneffekte ist und der Lesepfad kombinatorisch läuft.
- 2-FF-Synchronizer auf `uart_io_rx` (Reset `'1'`), dann in die Vorlage.
- RX_FLAG wird von `rx_valid` gesetzt und durch Schreiben auf 0x00 gelöscht; kommt im selben Takt ein neues Byte, hat das Setzen Vorrang.
- TX_DATA: Ein Schreibzugriff übernimmt Bit 7..0 und gibt der Vorlage einen Takt lang `tx_valid`.
- TX_READY = `tx_ready and not tx_valid`. So liest die CPU schon im Takt nach dem Schreiben „belegt“.
- Lesen: RX_DATA hat Bit 7..0, die übrigen Bits sind 0; TX_DATA liest sich als 0.
- Dein Entwurf vom 18.12. ist gesichert unter [sicherung/uart_io_entwurf_18-12.vhd](sicherung/uart_io_entwurf_18-12.vhd).

**Geprüft:**
- `stand_pruefen.sh`: RAM `[OK]` und uart_io `[OK]` (kompiliert, synthetisierbar, keine Latches), beide Testbenches `[TB OK]`.
- `tb_uart_io` (Loopback) prüft:
  - Startzustand.
  - TX_READY = 0 im 1. und 2. Takt nach dem Schreiben.
  - Byte kommt an: RX_FLAG und RX_DATA = A5.
  - Lesen ändert nichts; Löschen des Flags.
  - Sender wird wieder frei; ohne `cs_uart` passiert nichts.
- Gegenprobe: Ohne die TX_READY-Maske fällt `tb_uart_io` durch.
- `tb_ram` prüft: Startwert, Schreiben/Lesen, letztes Wort 0xFFC, kein Schreiben ohne `cs_ram`, Lesen ohne Takt.
- Nicht geprüft: das Zusammenspiel mit CPU und Programm. Das zeigt erst die Golden TB, sobald dein `soc_top` steht.
- Korrektur am Prüfskript: Ein Arbeitsordner hieß wie die Entity `uart_io`, der Linker scheiterte. Behoben durch das Präfix `w_`.

**Hinweis für deinen Teil:** RAM und UART-I/O verknüpfen `write` und `cs_` selbst. In `soc_top` bekommen beide
`memwrite` der CPU als `write` und ihr `cs_` vom Dekoder. Überleg, ob `read_enable` und `write_enable` deines
Dekoders dann noch gebraucht werden, und was `write_enable` heute bei einem `lw` auf eine RAM-Adresse tun würde.

**Plan Sonntag** (Details und Prüfprotokoll: [zeitplan_soc.md](zeitplan_soc.md)):

| Fällig | Was (du) |
|---|---|
| 09:30 | M1 Adressdekoder ohne Latches |
| 11:30 | M5 CMUL nach Registerkarte |
| 12:30 | M6 eigene CMUL-TB (optional, als Erstes streichen) |
| 15:00 | M7 `soc_top` |
| 18:00 | M8 Golden TB bestanden |
| 19:00 | M9 XDC |
| 20:00 | Ziel, ≈ 1 h Puffer (mit gestrichenem M6 ≈ 2 h) |

Prüftermine unverändert: So 10:07, 13:07, 16:07, 19:07, 20:03. Sie gelten nur, solange diese Sitzung offen ist;
in einer neuen Sitzung „Zeitplan-Check“ sagen.

## 16. CMUL-Planung im Schaubild (So 20.12.2026, bis ca. 15:55)

Schaubild: [../Grafiken/Beschleuniger_Plan.svg](../Grafiken/Beschleuniger_Plan.svg). Grün heißt dort, dass du es entschieden hast.
Dein alter Entwurf ist als Ist-Stand in `Beschleuniger_Anschluesse.svg` gezeichnet.

**Entschieden (von dir):**
- `cs_komplex` ist ein neuer Port. Der Vergleich mit BASE_ADDR und das Generic entfallen.
- Alle Register setzen **asynchron** zurück.
- **Latenz 1**: Das Ergebnis steht einen Takt nach dem Start bereit.
- **MMIO**: Die CPU liest und schreibt die 8 Register per `lw`/`sw`. Gemeint ist **nicht** das Register File der CPU.
  Die Ports `read` und `statusbit` entfallen.
- Die Registerkarte bleibt wie vorgegeben: 4 Operanden, CTRL, STATUS, RES_RE, RES_IM.
  Deine Idee „2 Operanden, 1 Ergebnis“ hast du verworfen, weil ROM-Programm, Golden TB und Agent-Spezifikation an der Karte hängen.
- CTRL heißt im Plan „CTRL (Start)“, nicht „Controllunit“, weil der Name sonst mit der ControlUnit der CPU kollidiert.
- **Ⓐ Registerauswahl: `address(4 downto 2)`**. Für 8 Einträge brauchst du 3 Bits.
  Bit 1..0 sind immer 00, weil jedes Register 4 Bytes breit ist (Wortadressen). Sie werden ignoriert.
- **Aufbau innen:**
  - **Registerdecoder (neu)**: rein kombinatorisch, ohne clk und reset. Aus `cs_komplex`, `write` und `address(4:2)`
    erzeugt er 4 Ladesignale für die Operanden und `start`, wenn CTRL geschrieben wird.
  - **Operanden Ⓑ**: 4 × 32-Bit-Register. Sie übernehmen `data_in` mit der Flanke, wenn ihr Ladesignal 1 ist.
  - **Steuerwerk**: nur noch das **STATUS-Flipflop**, mit clk und reset. Es ist 0 nach Reset und wird 1 bei `start`.
    Das Lesen läuft ohne Steuerwerk.
  - **Rechenwerk**: kombinatorisch.
  - **Ergebnisregister Ⓕ**: RES_RE und RES_IM, je 32 Bit. Sie laden bei `start`, an derselben Flanke wie STATUS.
  - **Lesepfad Ⓖ**: ein Multiplexer. Er bekommt `address(4:2)` **direkt** und legt das adressierte Register auf `data_out`.
    Der Beschleuniger kann die Ergebnisse nicht selbst nacheinander ausgeben, denn die CPU bestimmt per Adresse, was sie liest.

**Noch offen, klären wir beim Code:**
- Ⓒ: Prüft der Start Bit 0 von `data_in`?
- Ⓓ: Wird STATUS je wieder 0?
- Ⓔ: Wie breit sind die Produkte, und welche Bits kommen ins Ergebnis?
- Ⓖ: Was liefert der Lesepfad bei CTRL? (Vorgabe: 0)

**Zeit:** Check So 13:07 ergab „hinter ≈ 3 h“. Vorschlag: M6 streichen, CMUL bis 15:30, soc_top bis 17:00,
Golden TB bis 19:30, XDC bis 20:30. Planung beendet gegen 15:55, als Nächstes M1 (Dekoder) und der CMUL-Code.

**Nachtrag So 20.12., nachmittags (Registerdecoder):** `MIPS/KomplexerBeschläuniger/Registerdecoder.vhd` ist **fertig** (du).
Er ist kombinatorisch, die Sensitivitätsliste vollständig, `start` nur bei Code `100` (CTRL), ohne Latch und ohne Rückkopplung.
Ⓒ entschieden: Start bei **jedem** Schreibzugriff auf CTRL, Bit 0 wird nicht geprüft. Ⓓ entschieden: STATUS bleibt nach dem Start 1
(Moore-Automat mit 2 Zuständen). Gelernt: Die Reihenfolge der Zeilen in einem Prozess ist keine zeitliche Reihenfolge, es gewinnt die letzte
Zuweisung. Die Synthese ignoriert die Sensitivitätsliste. „Behalte alten Wert“ ohne Takt ergibt ein Latch, auch wenn GHDL es nicht „latch“ nennt.

## 17. Arbeitsteilung zurück zum Ursprungsplan (So 20.12.2026, 19:15)

**Deine Entscheidung:** „wir gehen ganz zum ursprünglichen Plan zurück, ich schreibe nur den Beschleuniger, Adressdecoder und
Lese-Multiplexer, den Rest machst du“.

**Claude hat geschrieben (19:20, im KI-Verzeichnis der Arbeit angeben):**
- `MIPS/soc_top.vhd`:
  - Ports `clk, rst, uart_rx, uart_tx`.
  - Reset-Synchronizer: asynchron setzen, synchron loslassen.
  - Verdrahtet CPU, Adressdecoder, RAM, `beschleuniger`, uart_io und LeseMux. Jedes Gerät bekommt `memwrite` als `write` und sein `cs_`.
  - `read_enable` und `write_enable` des Dekoders bleiben `open`.
- `MIPS/soc_top.xdc`:
  - Pins F14 (clk), G15 (rst), V12 (uart_rx), R12 (uart_tx), alle LVCMOS33.
  - `create_clock` 83,333 ns (12 MHz), CONFIG_VOLTAGE und CFGBVS wie im Master-XDC.

**Geprüft:** Golden TB **bestanden** (36/36 Bytes), mit privaten Platzhaltern für Dekoder und CMUL (nur im Scratchpad, nicht im Repo).
Damit sind `soc_top`, RAM, uart_io, dein LeseMux und die CPU zusammen nachgewiesen.

**Dein Beschleuniger muss genau diese Schnittstelle haben** (so in `soc_top` eingebunden):
`entity beschleuniger` mit den Ports `clk, reset, cs_komplex, write : in std_logic; address, data_in : in slv(31:0); data_out : out slv(31:0)`.
Generic `BASE_ADDR`, `read` und `statusbit` entfallen.

**Rest (du):** M1 Adressdekoder ohne Latches. M5 Beschleuniger: Steuerwerk, Operanden, Rechenwerk, Ergebnisregister, Lesepfad, Toplevel.
Danach läuft M8 (Golden TB) mit deinen Blöcken.

**Nachtrag So 20.12., ca. 20:00 (Steuerwerk):** `steuerung.vhd` ist **fertig** (du). Moore-Automat mit Z0 (STATUS 0) und
OVERTAKE (STATUS 1): bei `start = 1` nach OVERTAKE, dort bleibt er bis zum Reset (Ⓓ: STATUS bleibt 1, sonst könnte das Programm die 1 verpassen).
Asynchroner Reset setzt `zustand` und `status`. Private Kurzsimulation: Reset, Start, Halten, zweiter Start, Reset in OVERTAKE sind alle korrekt.
Gelernt: Den Takt zeichnet man nicht in den Graphen, jeder Pfeil gilt „an der nächsten Flanke“. Den asynchronen Reset zeichnet man als einen Pfeil aus dem Nichts.
`zustand <= naechster_zustand` im selben getakteten Prozess erzeugt ein Extra-Register, und der Automat schwingt.
Eine Zuweisung direkt nach `begin` eines getakteten Prozesses wirkt auch an der fallenden Flanke.

**Abschluss-Check So 20.12., 20:03: Ziel „SoC durch bis 20:00“ nicht erreicht.**
- `[OK]`: CPU, LeseMux, RAM (+TB), uart_io (+TB), XDC. `soc_top` ist geschrieben und mit Platzhaltern bestanden, scheitert aber im Skript noch an der leeren `lesepfad.vhd`.
- Fertig von dir: Registerdecoder, Steuerwerk.
- Offen (du):
  - M1 Adressdekoder: Latches, ≈ 0,5 h.
  - CMUL-Rest: Rechenwerk (in Arbeit, Ⓔ Produktbreite), Operanden, Ergebnisregister, Lesepfad, Toplevel `beschleuniger`; ≈ 2–2,5 h.
  - Danach M8 Golden TB, ≈ 0,5–1 h.
- Zusammen ≈ 3–4 h.
- Auswirkung: Ist es heute bis ≈ 23:30 fertig, bleibt Mo–Mi wie geplant (Mo VivaClaw aufs Board, Di Agentenlauf, Mi Kapitel und Abgabe 23:00).
  Sonst gehen Mo früh ≈ 3–4 h davon ab.

**Nachtrag So 20.12., ca. 21:00 (Rechenwerk):** `complexmult.vhd` ist **fertig** (du).
- 4 × 32 Bit rein (`op_RE_1`, `op_IM_1`, `op_RE_2`, `op_IM_2`), 2 × 32 Bit raus (`result_RE`, `result_IM`).
- Rechnet intern mit 64 Bit, ausgegeben werden je die unteren 32 Bit.
- Private Kurzprüfung mit den Programm-Testfällen 1, 3 und 4 (Überlauf 0x80000000) und einem Vorzeichenfall: alles korrekt.

Gelernt:
- Ⓔ: signed 32 × 32 ergibt 64 Bit.
- `real_part` und `imag_part` sind zwei getrennte Zahlen, keine Hälften eines gepackten Worts.
- Abschneiden per Ausschnitt `(31 downto 0)`. Nicht `resize`: Es behält bei `signed` das Vorzeichenbit, und Testfall 4 fiele durch.

## 18. Stand zum Weitermachen (Feierabend So 20.12.2026, ca. 21:00)

**Fertig und geprüft:**

| Teil | Wer | Prüfung |
|---|---|---|
| CPU (Vorgabe), LeseMux | – / du | `[OK]` |
| RAM, uart_io (+TBs) | Claude | `[OK]`, `[TB OK]` |
| `soc_top.vhd`, `soc_top.xdc` | Claude | Golden TB mit Platzhaltern bestanden, XDC `[OK]` |
| CMUL: Registerdecoder, Steuerwerk, Rechenwerk | du | kompiliert, keine Latches, Kurzsimulation korrekt |

**Offen (du), in dieser Reihenfolge:**

1. **Operandenregister** (A_RE, A_IM, B_RE, B_IM):
   - 4 × 32 Bit, getaktet, asynchroner Reset.
   - Übernehmen `data_in`, wenn ihr `load`-Bit 1 ist. Ohne `load` behalten sie ihren Wert.
   - Ausgänge gehen ans Rechenwerk **und** an den Lesepfad (R/W).
2. **Ergebnisregister**: RES_RE und RES_IM, 2 × 32 Bit, getaktet, asynchroner Reset, laden bei `start`.
   Sie übernehmen an derselben Flanke wie STATUS.
3. **Lesepfad** (`lesepfad.vhd` ist noch **leer**, deshalb bricht das Prüfskript gerade beim Import ab):
   - kombinatorischer Mux über `address(4 downto 2)`.
   - Zuordnung: 000 A_RE, 001 A_IM, 010 B_RE, 011 B_IM, 100 CTRL → 0, 101 STATUS (Bit 0, Rest 0), 110 RES_RE, 111 RES_IM.
   - Vollständige Sensitivitätsliste und ein Wert in jedem Zweig.
4. **Toplevel `beschleuniger`** (`komplexbesch_top.vhd` neu verdrahten). Ports **genau** so, wie `soc_top` sie erwartet:
   `clk, reset, cs_komplex, write : in std_logic; address, data_in : in std_logic_vector(31 downto 0); data_out : out std_logic_vector(31 downto 0)`.
   - Generic `BASE_ADDR`, `read` und `statusbit` raus.
   - Achtung: Der Registerdecoder heißt beim cs-Port `cs_komplexer`. Im Toplevel einfach richtig zuordnen.
5. **Alte Dateien:** `ergebnissregister.vhd` (Demo) anpassen oder ersetzen. `tb_beschleuniger.vhd` gehört zur Demo, löschen oder ersetzen
   (sonst `[TB !!]`).
6. **M1 Adressdekoder:** Latches an `cs_ram`, `cs_komplex`, `cs_uart`. Jedes Signal braucht in jedem Zweig einen Wert,
   oder einen Vorgabewert vor dem `if`. Gleiche Regel wie beim Registerdecoder.
7. **M8:** Claude lässt die Golden TB mit deinen Blöcken laufen (`Aufgabe06/run_golden_tb.sh`).

**Aufwand:** etwa 2–3 h. Danach VivaClaw aufs Board, Agentenlauf, Kapitel. Abgabe Mi 23.12., 23:00.

**Einstieg morgen:** In einer neuen Sitzung „Zeitplan-Check“ sagen oder direkt mit den Operandenregistern anfangen.
Das Schaubild [../Grafiken/Beschleuniger_Plan.svg](../Grafiken/Beschleuniger_Plan.svg) zeigt den Stand: grün = fertig.
