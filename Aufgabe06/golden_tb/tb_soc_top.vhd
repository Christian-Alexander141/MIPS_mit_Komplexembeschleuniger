----------------------------------------------------------------------------
-- Golden Testbench - Aufgabe 06: SoC mit MIPS, RAM, Beschleuniger und UART
--
-- Prueft das SoC nur ueber die Ports von soc_top (clk, rst, uart_rx, uart_tx),
-- also unabhaengig davon, wie es innen aufgebaut ist:
--   1. Reset, danach sendet der "PC" das Startbyte ueber uart_rx.
--   2. Das SoC muss die Bytes aus uart_erwartet_pkg.SOC_SENDET in genau dieser
--      Reihenfolge ueber uart_tx zuruecksenden (8 Datenbits, kein Paritaetsbit,
--      1 Stoppbit, 115 200 Baud).
--   3. Danach darf kein weiteres Byte kommen.
--
-- Die erwarteten Bytes erzeugt der MIPS-Emulator aus dem Testprogramm im ROM
-- (Programm/aufgabe06_soc_test.asm). Ergebnis am Ende der Simulation:
--   "GOLDEN TESTBENCH BESTANDEN"     -> Exit-Code 0
--   "GOLDEN TESTBENCH NICHT BESTANDEN" -> Abbruch mit severity failure, Exit-Code ungleich 0
--
-- soc_top wird ohne generic map eingebunden. Hat soc_top Generics, muessen ihre
-- Standardwerte zu 12 MHz und 115 200 Baud passen.
--
-- Ausfuehren: Aufgabe06/run_golden_tb.sh (GHDL, VHDL-2008)
----------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

library std;
use std.env.all;

use work.uart_erwartet_pkg.all;

entity tb_soc_top is
end entity tb_soc_top;

architecture sim of tb_soc_top is

    constant TAKT_FREQ_HZ : positive := 12_000_000;
    constant BAUDRATE     : positive := 115_200;
    constant T_TAKT       : time := 1 sec / TAKT_FREQ_HZ;   -- 83,333 ns
    constant T_BIT        : time := 1 sec / BAUDRATE;       -- 8,681 us

    constant RESET_TAKTE      : positive := 10;
    constant WARTEN_NACH_RESET : time := 100 us;            -- bevor das Startbyte kommt
    constant TIMEOUT_RUHE     : time := 1 ms;               -- uart_tx muss nach Reset auf '1' gehen
    constant TIMEOUT_BYTE     : time := 5 ms;               -- laengste Pause vor jedem Byte
    constant NACHLAUF         : time := 30 * T_BIT;         -- danach darf nichts mehr kommen
    constant MAX_SIMZEIT      : time := 100 ms;

    signal clk      : std_logic := '0';
    signal rst      : std_logic := '1';
    signal uart_rx  : std_logic := '1';   -- PC -> SoC, Ruhepegel '1'
    signal uart_tx  : std_logic;          -- SoC -> PC
    signal sim_ende : boolean := false;

begin

    ------------------------------------------------------------------------
    -- Pruefling: nur die vier vorgeschriebenen Ports
    ------------------------------------------------------------------------
    dut : entity work.soc_top
        port map (
            clk     => clk,
            rst     => rst,
            uart_rx => uart_rx,
            uart_tx => uart_tx
        );

    clk <= not clk after T_TAKT / 2 when not sim_ende;

    ------------------------------------------------------------------------
    -- Reset und Startbyte (Rolle des PCs als Sender)
    ------------------------------------------------------------------------
    p_pc_sendet : process
        procedure uart_senden(b : std_logic_vector(7 downto 0)) is
        begin
            uart_rx <= '0';                         -- Startbit
            wait for T_BIT;
            for i in 0 to 7 loop                    -- niederwertigstes Bit zuerst
                uart_rx <= b(i);
                wait for T_BIT;
            end loop;
            uart_rx <= '1';                         -- Stoppbit
            wait for T_BIT;
        end procedure;
    begin
        rst <= '1';
        wait for RESET_TAKTE * T_TAKT;
        rst <= '0';
        wait for WARTEN_NACH_RESET;
        for i in PC_SENDET'range loop
            report "PC sendet Startbyte 0x" & to_hstring(PC_SENDET(i));
            uart_senden(PC_SENDET(i));
        end loop;
        wait;
    end process;

    ------------------------------------------------------------------------
    -- Empfang und Vergleich (Rolle des PCs als Empfaenger)
    ------------------------------------------------------------------------
    p_pc_empfaengt : process
        variable byte   : std_logic_vector(7 downto 0);
        variable fehler : natural := 0;
    begin
        wait until rst = '0';

        if uart_tx /= '1' then
            wait until uart_tx = '1' for TIMEOUT_RUHE;
        end if;
        assert uart_tx = '1'
            report "GOLDEN TESTBENCH NICHT BESTANDEN: uart_tx liegt nach dem Reset nicht auf '1' (Ruhepegel), "
                 & "sondern auf '" & std_logic'image(uart_tx) & "'"
            severity failure;

        for i in SOC_SENDET'range loop
            -- Startbit: fallende Flanke abwarten
            wait until uart_tx = '0' for TIMEOUT_BYTE;
            assert uart_tx = '0'
                report "GOLDEN TESTBENCH NICHT BESTANDEN: Zeitueberschreitung - Byte " & integer'image(i)
                     & " von " & integer'image(SOC_SENDET'length) & " kam nicht (" & integer'image(i)
                     & " Bytes empfangen, " & integer'image(fehler) & " davon falsch)"
                severity failure;

            -- Mitte des Startbits
            wait for T_BIT / 2;
            if uart_tx /= '0' then
                report "Byte " & integer'image(i) & ": Startbit kuerzer als eine halbe Bitzeit (Stoerimpuls?)"
                    severity error;
                fehler := fehler + 1;
            end if;

            -- 8 Datenbits jeweils in der Bitmitte abtasten
            for b in 0 to 7 loop
                wait for T_BIT;
                byte(b) := uart_tx;
            end loop;

            -- Stoppbit
            wait for T_BIT;
            if uart_tx /= '1' then
                report "Byte " & integer'image(i) & ": Stoppbit fehlt (uart_tx = '"
                     & std_logic'image(uart_tx) & "')" severity error;
                fehler := fehler + 1;
            end if;

            if byte = SOC_SENDET(i) then
                report "Byte " & integer'image(i) & ": 0x" & to_hstring(byte) & " ok";
            else
                report "Byte " & integer'image(i) & ": erwartet 0x" & to_hstring(SOC_SENDET(i))
                     & ", erhalten 0x" & to_hstring(byte) severity error;
                fehler := fehler + 1;
            end if;
        end loop;

        -- Danach darf nichts mehr gesendet werden
        wait until uart_tx = '0' for NACHLAUF;
        if uart_tx = '0' then
            report "Nach dem letzten erwarteten Byte sendet das SoC weiter" severity error;
            fehler := fehler + 1;
        end if;

        sim_ende <= true;
        if fehler = 0 then
            report "GOLDEN TESTBENCH BESTANDEN: alle " & integer'image(SOC_SENDET'length)
                 & " Bytes korrekt (Programm " & PROGRAMM & ")" severity note;
            finish;
        else
            report "GOLDEN TESTBENCH NICHT BESTANDEN: " & integer'image(fehler) & " Fehler (Programm "
                 & PROGRAMM & ")" severity failure;
        end if;
        wait;
    end process;

    ------------------------------------------------------------------------
    -- Notbremse, falls die Simulation haengt
    ------------------------------------------------------------------------
    p_notbremse : process
    begin
        wait for MAX_SIMZEIT;
        report "GOLDEN TESTBENCH NICHT BESTANDEN: Simulation laeuft laenger als "
             & time'image(MAX_SIMZEIT) severity failure;
        wait;
    end process;

end architecture sim;
