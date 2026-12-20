# Aufgabe 06 – Testprogramm für das SoC (UART-Variante A)
#
# Ablauf:
#   1. Warten, bis über UART ein beliebiges Startbyte ankommt (RX_FLAG = 1), Flag löschen.
#   2. Das Startbyte als erstes Wort zurückschicken (testet RX_DATA, Bit 31..8 müssen 0 sein).
#   3. Vier feste Testfälle auf dem Beschleuniger rechnen, Ergebnisse im RAM ablegen.
#   4. Alle Wörter aus dem RAM über UART senden: je 4 Bytes, niederwertigstes Byte zuerst.
#   5. Anhalten (halt). Neustart nur über Reset.
#
# Antwort des SoC: 9 Wörter = 36 Bytes
#   Wort 0      Echo des Startbytes (RX_DATA)
#   Wort 1, 2   Testfall 1: Realteil, Imaginärteil
#   ...
#   Wort 7, 8   Testfall 4: Realteil, Imaginärteil
#
# Hinweise zur Hardware:
# - Die CPU kennt kein Schieben. Die Bytes werden deshalb mit einer wandernden Maske Bit für Bit
#   zusammengesetzt (Maske verdoppeln = eine Stelle nach links).
# - Register_File.vhd liest nur neu, wenn sich A1 oder A2 ändern (Sensitivitätsliste). Zwei
#   aufeinanderfolgende Befehle haben hier deshalb nie dieselben Leseregister rs/rt.
# - Zwischen einem Schreibzugriff auf TX_DATA und der nächsten Abfrage von TX_READY liegen
#   mehr als 40 Takte.

.eqv ACC_BASE    0x7F00     # Beschleuniger (CMUL)
.eqv ACC_A_RE    0x00
.eqv ACC_A_IM    0x04
.eqv ACC_B_RE    0x08
.eqv ACC_B_IM    0x0C
.eqv ACC_CTRL    0x10
.eqv ACC_STATUS  0x14
.eqv ACC_RES_RE  0x18
.eqv ACC_RES_IM  0x1C

.eqv UART_BASE   0x7F20     # UART-I/O
.eqv RX_FLAG     0x00
.eqv RX_DATA     0x04
.eqv TX_READY    0x08
.eqv TX_DATA     0x0C

.eqv PUFFER      0x0100     # Ergebnisse im RAM ab 0x100

        addi $s0, $zero, ACC_BASE   # $s0 = Basis Beschleuniger
        addi $s1, $zero, UART_BASE  # $s1 = Basis UART
        addi $s2, $zero, PUFFER     # $s2 = Schreibzeiger in den RAM
        addi $s7, $zero, 1          # $s7 = 1 (Startwert für CTRL)

# --- 1. Auf Startbyte warten ------------------------------------------------
warte:  lw   $t0, RX_FLAG($s1)
        beq  $t0, $zero, warte
        lw   $t1, RX_DATA($s1)      # Startbyte holen
        sw   $zero, RX_FLAG($s1)    # Flag löschen (Wert egal)

# --- 2. Echo des Startbytes als erstes Wort ---------------------------------
        sw   $t1, 0($s2)
        addi $s2, $s2, 4

# --- 3. Testfälle ------------------------------------------------------------
# Testfall 1: (3 + 4j) * (5 - 2j) = 23 + 14j
        addi $t0, $zero, 3
        addi $t1, $zero, 4
        addi $t2, $zero, 5
        addi $t3, $zero, -2
        sw   $t0, ACC_A_RE($s0)
        sw   $t1, ACC_A_IM($s0)
        sw   $t2, ACC_B_RE($s0)
        sw   $t3, ACC_B_IM($s0)
        sw   $s7, ACC_CTRL($s0)     # Berechnung starten
poll1:  lw   $t4, ACC_STATUS($s0)
        beq  $t4, $zero, poll1
        lw   $t5, ACC_RES_RE($s0)
        lw   $t6, ACC_RES_IM($s0)
        sw   $t5, 0($s2)
        sw   $t6, 4($s2)
        addi $s2, $s2, 8

# Testfall 2: (-7 + 2j) * (3 + 6j) = -33 - 36j   (negative Ergebnisse)
        addi $t0, $zero, -7
        addi $t1, $zero, 2
        addi $t2, $zero, 3
        addi $t3, $zero, 6
        sw   $t0, ACC_A_RE($s0)
        sw   $t1, ACC_A_IM($s0)
        sw   $t2, ACC_B_RE($s0)
        sw   $t3, ACC_B_IM($s0)
        sw   $s7, ACC_CTRL($s0)
poll2:  lw   $t4, ACC_STATUS($s0)
        beq  $t4, $zero, poll2
        lw   $t5, ACC_RES_RE($s0)
        lw   $t6, ACC_RES_IM($s0)
        sw   $t5, 0($s2)
        sw   $t6, 4($s2)
        addi $s2, $s2, 8

# Testfall 3: (100000 - 20000j) * (15000 + 7000j) = 1640000000 + 400000000j
#             (Operand über 16 Bit, Ergebnisse nutzen alle 4 Bytes)
        addi $t0, $zero, 25000
        add  $t1, $t0, $t0          # 50000
        add  $t0, $t1, $t1          # 100000
        addi $t1, $zero, -20000
        addi $t2, $zero, 15000
        addi $t3, $zero, 7000
        sw   $t0, ACC_A_RE($s0)
        sw   $t1, ACC_A_IM($s0)
        sw   $t2, ACC_B_RE($s0)
        sw   $t3, ACC_B_IM($s0)
        sw   $s7, ACC_CTRL($s0)
poll3:  lw   $t4, ACC_STATUS($s0)
        beq  $t4, $zero, poll3
        lw   $t5, ACC_RES_RE($s0)
        lw   $t6, ACC_RES_IM($s0)
        sw   $t5, 0($s2)
        sw   $t6, 4($s2)
        addi $s2, $s2, 8

# Testfall 4: (-32768 - 32768j) * (-32768 - 32768j) = 0 + 2^31 j
#             2^31 passt nicht in 32 Bit mit Vorzeichen: erwartet 0x80000000 (untere 32 Bit)
        addi $t0, $zero, -32768
        sw   $t0, ACC_A_RE($s0)
        sw   $t0, ACC_A_IM($s0)
        sw   $t0, ACC_B_RE($s0)
        sw   $t0, ACC_B_IM($s0)
        sw   $s7, ACC_CTRL($s0)
poll4:  lw   $t4, ACC_STATUS($s0)
        beq  $t4, $zero, poll4
        lw   $t5, ACC_RES_RE($s0)
        lw   $t6, ACC_RES_IM($s0)
        sw   $t5, 0($s2)
        sw   $t6, 4($s2)
        addi $s2, $s2, 8

# --- 4. Alle Wörter senden, je 4 Bytes, niederwertigstes zuerst -------------
        addi $s3, $zero, PUFFER     # $s3 = Lesezeiger
wort:   beq  $s3, $s2, fertig       # alle Wörter gesendet?
        lw   $s4, 0($s3)            # $s4 = aktuelles Wort
        addi $s5, $zero, 1          # $s5 = Maske, wandert durch alle 32 Bit
        addi $s6, $zero, 4          # $s6 = verbleibende Bytes im Wort
byte:   addi $t0, $zero, 0          # $t0 = Byte, das gerade zusammengesetzt wird
        addi $t1, $zero, 1          # $t1 = Wertigkeit des Bits im Byte
        addi $t2, $zero, 8          # $t2 = verbleibende Bits im Byte
bit:    and  $t3, $s4, $s5
        beq  $t3, $zero, bit0
        add  $t0, $t0, $t1          # Bit ist 1: Wertigkeit addieren
bit0:   add  $s5, $s5, $s5          # Maske eine Stelle nach links
        add  $t1, $t1, $t1          # Wertigkeit verdoppeln
        addi $t2, $t2, -1
        beq  $t2, $zero, senden
        j    bit
senden: lw   $t4, TX_READY($s1)     # warten, bis der Sender frei ist
        beq  $t4, $zero, senden
        sw   $t0, TX_DATA($s1)      # Byte senden
        addi $s6, $s6, -1
        beq  $s6, $zero, weiter
        j    byte
weiter: addi $s3, $s3, 4
        j    wort

# --- 5. Ende -----------------------------------------------------------------
fertig: halt
