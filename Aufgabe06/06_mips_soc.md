Erweitere in VHDL-2008 die vorgegebene Single-Cycle-MIPS-CPU (cristian1604) zu einem kleinen System-on-Chip für das Arty S7-50. An einen gemeinsamen Bus kommen ein Datenspeicher (RAM), ein Beschleuniger für die Multiplikation komplexer Zahlen (CMUL) und eine UART-Schnittstelle zum PC. Das Testprogramm steht bereits im Befehlsspeicher der CPU.

Vorgabe (liegt im Projekt, nicht verändern):
- Die CPU unter src/cpu/ mit der Entity MIPS (Datei DataPath.vhd). Ports: clk (in), reset (in, asynchron, active high, setzt den PC auf 0), memwrite (out), readdata (in std_logic_vector(31 downto 0)), address (out std_logic_vector(31 downto 0)), writedata (out std_logic_vector(31 downto 0)).
- Instruction_Memory.vhd enthält das Testprogramm (98 Befehle, siehe unten).
- Eigenschaften der CPU, die das SoC beachten muss:
  - Ein Befehl pro Takt. sw schreibt mit der steigenden Flanke, an der memwrite = '1' ist.
  - Ein lw braucht readdata im selben Takt: Lesen muss kombinatorisch (asynchron) sein.
  - address führt bei jedem Befehl das ALU-Ergebnis, nicht nur bei lw und sw. Die CPU hat kein Lesesignal. Lesen darf deshalb in keinem Gerät etwas verändern.
  - Für die Simulation mit GHDL braucht die CPU die Optionen -fsynopsys und --ieee-asserts=disable (Instruction_Memory.vhd ruft conv_integer mit 32 Bit auf).

Ports der Top-Level-Entity soc_top:
- clk (in std_logic): 12-MHz-Takt des Boards (Pin F14).
- rst (in std_logic): Taster BTN0 (Pin G15), active high. Solange rst = '1', sind CPU (PC = 0) und alle Geräte im Grundzustand. rst darf einsynchronisiert werden.
- uart_rx (in std_logic): Empfangsleitung der USB-UART (Daten vom PC, Pin V12).
- uart_tx (out std_logic): Sendeleitung der USB-UART (Daten zum PC, Pin R12).
- Generics sind erlaubt (z. B. CLOCK_FREQ_HZ, BAUD_RATE), ihre Standardwerte müssen aber zu 12 MHz und 115 200 Baud passen: Die Referenz-Testbench setzt keine Generics.

Bus und Speicherbelegung (Byte-Adressen, Zugriffe immer wortweise):
- 0x00000000 – 0x00000FFF: RAM, 1024 Wörter × 32 Bit. Wortadresse = address(11 downto 2). Lesen asynchron, Schreiben synchron.
- 0x00007F00 – 0x00007F1F: CMUL, 8 Register, Auswahl über address(4 downto 2).
- 0x00007F20 – 0x00007F2F: UART-I/O, 4 Register, Auswahl über address(3 downto 2).
- Ein Adressdekoder bildet aus address je ein Auswahlsignal (cs) pro Gerät; höchstens eines ist '1'. Er ist rein kombinatorisch und enthält keine Latches.
- Ein Gerät wird nur beschrieben, wenn memwrite = '1' und sein cs = '1' ist.
- readdata wird über einen Multiplexer gebildet (keine Tri-State-Treiber): Daten des ausgewählten Geräts, sonst 0.

CMUL – Register (Offset, Name, Zugriff):
- 0x00 A_RE (R/W), 0x04 A_IM (R/W), 0x08 B_RE (R/W), 0x0C B_IM (R/W): Operanden, 32 Bit mit Vorzeichen (Zweierkomplement).
- 0x10 CTRL (W): Schreiben mit Bit 0 = '1' startet die Berechnung mit den aktuellen Operanden. Liest 0.
- 0x14 STATUS (R): Bit 0 = '1', wenn das Ergebnis gültig ist, sonst 0; Bit 31..1 = 0. Nach dem Reset 0.
- 0x18 RES_RE (R), 0x1C RES_IM (R): Ergebnis.
- Berechnung: RES_RE = A_RE·B_RE − A_IM·B_IM, RES_IM = A_RE·B_IM + A_IM·B_RE. Produkte in voller Breite, Ergebnis sind die unteren 32 Bit (Überlauf läuft über, keine Sättigung). Beispiel: alle vier Operanden −32768 ergibt RES_RE = 0 und RES_IM = 0x80000000.
- Latenz frei wählbar, mindestens ein Takt. Liest das Programm nach einem Start STATUS = 1, müssen RES_RE und RES_IM bereits das Ergebnis dieses Starts enthalten (kein veraltetes Ergebnis mit STATUS = 1).
- Schreiben auf nur lesbare Register hat keine Wirkung.

UART-I/O – Register (Offset, Name, Zugriff):
- 0x00 RX_FLAG (R/W): Lesen: Bit 0 = '1', wenn ein Byte empfangen wurde, sonst 0. Schreiben (beliebiger Wert) löscht das Flag.
- 0x04 RX_DATA (R): zuletzt empfangenes Byte in Bit 7..0, Bit 31..8 = 0.
- 0x08 TX_READY (R): Bit 0 = '1', wenn der Sender frei ist, sonst 0.
- 0x0C TX_DATA (W): Schreiben sendet Bit 7..0, wenn TX_READY = '1'; sonst wird der Schreibzugriff ignoriert. Liest 0.
- Ein vollständig empfangenes Byte (gültiges Stoppbit) setzt RX_FLAG und überschreibt RX_DATA, auch wenn RX_FLAG noch gesetzt ist. Lesen verändert nichts, auch nicht das Flag.
- Spätestens zwei Takte nach dem Schreibzugriff auf TX_DATA liest TX_READY 0, bis das Byte samt Stoppbit gesendet ist.
- Seriell: 8 Datenbits, kein Paritätsbit, 1 Stoppbit, niederwertigstes Bit zuerst, CLOCK_FREQ_HZ / BAUD_RATE Takte pro Bit (ganzzahlig, 104 bei 12 MHz und 115 200 Baud). Ruhepegel '1'; nach dem Reset ist uart_tx = '1'.
- uart_rx ist asynchron zum Takt und wird mit zwei Flipflops einsynchronisiert (Startwert '1').
- Für den seriellen Teil darf die UART-Vorlage des Systems (uart.vhd) unverändert verwendet werden.

Testprogramm im Befehlsspeicher (Ablauf):
1. Warten, bis RX_FLAG = 1 ist (beliebiges Startbyte vom PC), RX_DATA lesen, RX_FLAG löschen.
2. Das Startbyte als erstes Wort zurücksenden.
3. Vier Testfälle auf dem CMUL rechnen und die Ergebnisse im RAM ab Adresse 0x100 ablegen:
   (3 + 4j)·(5 − 2j) = 23 + 14j; (−7 + 2j)·(3 + 6j) = −33 − 36j; (100000 − 20000j)·(15000 + 7000j) = 1640000000 + 400000000j; (−32768 − 32768j)·(−32768 − 32768j) = 0 + 0x80000000 j.
4. Alle 9 Wörter aus dem RAM über die UART senden, je 4 Bytes, niederwertigstes Byte zuerst (36 Bytes).
5. Anhalten (Sprung auf sich selbst). Ein neuer Durchlauf beginnt nur nach einem Reset.

Erwartete Antwort auf das Startbyte 53 (36 Bytes, hexadezimal):
53000000 17000000 0e000000 dfffffff dcffffff 006ac061 0084d717 00000000 00000080

Module, je Entity eine Datei src/<entity>.vhd:
- adressdecoder: Auswahlsignale cs_ram, cs_cmul, cs_uart aus address.
- lese_mux: readdata aus den Auswahlsignalen und den Lesedaten der drei Geräte.
- ram: 1024 × 32 Bit, Lesen asynchron, Schreiben synchron.
- cmul: Register und Rechenwerk des Beschleunigers.
- uart_io: Register der UART-I/O, Einsynchronisierung von uart_rx und serieller Teil (eigene Entities oder die Vorlage uart.vhd).
- soc_top: Top-Level; Verdrahtung von CPU und Geräten.

Testbench tests/soc_top_tb.vhd: sendet nach dem Reset das Startbyte 53 über uart_rx (115 200 Baud) und prüft die 36 Antwortbytes auf uart_tx in Reihenfolge und Inhalt sowie dass danach kein weiteres Byte kommt.

Hardwaretest über die UART (Typ uart_exchange, gesendete und erwartete Bytes hexadezimal):
- soc_test: senden 53, Antwort 53000000170000000e000000dfffffffdcffffff006ac0610084d7170000000000000080

Am Board: Nach dem Laden des Bitstreams oder nach BTN0 wartet das Programm auf ein Byte über die USB-UART (115 200 Baud, 8N1). Auf ein beliebiges Byte antwortet das SoC mit dem Echo und den Ergebnissen der vier Testfälle (36 Bytes) und hält dann an.
