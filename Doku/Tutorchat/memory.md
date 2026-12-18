# memory.md – Arbeitsstand MIPS mit Komplex-Beschleuniger

Stand: **17.12.2026**. Hier steht alles, was bisher besprochen und entschieden wurde, damit die nächste
Sitzung direkt weitermachen kann. Gesamtbild des SoC: [SoC_Gesamtuebersicht.svg](../Grafiken/SoC_Gesamtuebersicht.svg),
Ablauf in der CPU: [CPU_Ablauf.svg](../Grafiken/CPU_Ablauf.svg). Protokoll der Sitzung vom 13.12.: Abschnitt 10,
vom 17.12. (Arbeitsteilung beim UART korrigiert): Abschnitt 11.

---

## 0. Rahmen

- **Bachelorarbeit:** Agent (Multi-Agenten-System) für die durchgängige VHDL-Hardwareentwicklung mit kleinen
  Sprachmodellen. Evaluation mit VHDL-Bench und dem Ansatz „Mensch gegen Maschine“.
- **Dieses Projekt** ist die Fallstudie **7.6.2 „Handarbeit gegen Automatik“** und beantwortet Teilfrage 5.
  Laut Abschnitt 1.3 gilt: Sind beide Lösungen korrekt, ist die **Entwicklungszeit** der Maßstab.
- **Abnahme:** Mensch und Agent bekommen dieselbe Aufgabe. Beide Lösungen müssen dieselbe Golden Testbench bestehen
  und auf dem Arty S7-50 synthetisierbar sein.
- **Abgabe: Mittwoch, 23.12.2026, 11:59 Uhr** (fest). Neben der Arbeit; durch Krankheitstage im Rückstand (Stand 13.12.).
- **Arbeitsteilung (ab 13.12.2026, korrigiert am 17.12.):**
  - **Du baust den SoC-Kern.** Das ist der gemessene Teil, den auch der Agent baut. Hier bleibt Claude Tutor:
    kein VHDL-Code, keine fertigen Lösungen, nur Konzepte, Fallstricke, Leitfragen.
  - **Du baust auch den UART-I/O-Baustein.** Hier hilft Claude ausführlicher: Konzepte und Timing im Detail,
    Durchsicht deines Codes mit Hinweisen auf Datei und Zeile, Erklärung von Fehlermeldungen, Vorschläge für
    Testfälle. **Den Code schreibst du**, du willst den Baustein vollständig verstehen.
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
2. **UART-I/O bauen (du, Claude als Tutor):** Die Registerkarte steht (Vorschlag aus 10.4, Adresse `0x7F20–0x7F2F` im Dekoder). Entschieden: Vorlage (`templates.py`, `UART_VHDL_T`, Zeilen 719–872) plus dein Registerblock (Entscheidung 6). Siehe Abschnitt 11.
3. **Generics durch `soc_top` führen:** `CLOCK_FREQ_HZ` und `BAUD_RATE` der Vorlage, damit die Simulation mit hoher Baudrate läuft. Ihre Namen gehören in die Spezifikation.
4. **Entity- und Portnamen von `soc_top`** fest vorgeben. 13 von 20 Fehlschlägen des Multi-Agenten-Systems kamen von umbenannten Entities (7.5.6).
5. **Werkzeugkette klären:**
   - Die Agentenläufe in Kapitel 7 nutzten Vivado 2026.1, aber `/home/alex/Xilinx` ist auf diesem Rechner leer.
   - Mensch und Agent brauchen dieselbe Werkzeugkette.
   - Danach Place & Route und Timing der unveränderten CPU prüfen, **vor** Beginn der Zeitmessung.
6. **Emulator per KI anpassen:**
   - UART-Modell ergänzen, damit der Emulator die erwarteten Antwortbytes liefert.
   - Absturz des Selbsttests beheben lassen (siehe 6).
   - Stand einfrieren (Commit + Tag).
7. **Testprogramm schreiben** (Python, feste Testfälle, Ausgabe per UART):
   - Im Emulator prüfen.
   - Einmal GHDL gegen Emulator vergleichen, wegen des Fehlers im Register_File (siehe 7).
8. **Aufgabentext und Golden Testbench** erstellen, dann die Spezifikation **einfrieren**. Erst danach beginnt die Zeitmessung.
9. **Bachelorarbeit:**
   - Den Platzhalter in 7.6.2 an den aktuellen Plan anpassen. Er beschreibt noch Übung 10: Multiplizierer mit 2 SRAM-Blöcken, Abb. 13.
   - Teilfrage 5 in 8.1 ergänzen.
10. **README bereinigen:**
    - Was zu entwickeln ist, widerspricht sich: Laut README sind es Beschleuniger, Bus, UART und RAM, laut Legende im Busschaubild nur der Beschleuniger, und in Phase 2 soll die KI UART und Speicher bauen.
    - Der Beginn der Zeitmessung am 09.11.26 gehört eigentlich zur Lern- und Spezifikationsphase.

---

## 4. Zeitplan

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
| RAM (deine Umsetzung, in Arbeit) | [MIPS/RAM/](../../MIPS/RAM/) (`generic_sram.vhd`, `SRAM.vhd`) |
| UART-Kern = Vorlage, auf deinen Wunsch am 18.12. von Claude eingefügt; Code unverändert, nur Herkunftskommentare `-- [Vorlage]` ergänzt (dein alter Sender-Entwurf: Commit `8ca587d`) | [MIPS/UART/UART.vhd](../../MIPS/UART/UART.vhd) |
| UART-Vorlage des Agenten | `vhdl-agent/Schaltungsagent/src/domain_plugins/vhdl/templates.py`, Konstante `UART_VHDL_T` |
| Abgabe-Leitfaden der Hochschule | `~/Downloads/Leitfaden für Ihre Abgabe.pdf` |
| Emulator | `~/Dokumente/Github/MIPS_Emulator` (README, `src/bus/MemoryMap.java`, `src/accelerator/ComplexMultiplier.java`, `export/`) |
| Agent | `~/Dokumente/Github/vhdl-agent` (`docs/Aufgabe04_Mini-CPU.pdf`, `docs/Aufgabe05_Ben-Eater-8Bit.pdf`, `Schaltungsagent/src/agents/hardware_test.py`, `Schaltungsagent/src/domain_plugins/vhdl/templates.py`, `Schaltungsagent/src/knowledge/skills/arty-s7-50-board/SKILL.md`) |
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
- Abgabezeit im Campusboard prüfen (11:59 oder 23:59 Uhr).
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
