----------------------------------------------------------------
-- Testbench für ram (Claude, 19.12.2026)
-- Prüft: Startwert 0, Schreiben mit der Flanke, Lesen ohne Takt (asynchron),
-- kein Schreiben ohne cs_ram, Wortadresse aus Bit 11..2, Randadressen.
----------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

entity tb_ram is
end entity;

architecture sim of tb_ram is
    constant T : time := 1 sec / 12_000_000;
    signal clk      : std_logic := '0';
    signal write    : std_logic := '0';
    signal cs_ram   : std_logic := '0';
    signal address  : std_logic_vector(31 downto 0) := (others => '0');
    signal data_in  : std_logic_vector(31 downto 0) := (others => '0');
    signal data_out : std_logic_vector(31 downto 0);
begin
    clk <= not clk after T / 2;

    dut : entity work.ram
        port map (clk => clk, write => write, cs_ram => cs_ram,
                  address => address, data_in => data_in, data_out => data_out);

    p_test : process
        procedure schreibe(adr, wert : std_logic_vector(31 downto 0); cs : std_logic := '1') is
        begin
            wait until falling_edge(clk);
            address <= adr; data_in <= wert; cs_ram <= cs; write <= '1';
            wait until rising_edge(clk);
            wait for 1 ns;
            write <= '0';
        end procedure;
        procedure lese(adr, erwartet : std_logic_vector(31 downto 0); text : string) is
        begin
            address <= adr; write <= '0';
            wait for 1 ns;                                -- ohne Taktflanke
            assert data_out = erwartet
                report text & ": erwartet " & to_hstring(erwartet) & ", gelesen " & to_hstring(data_out)
                severity failure;
        end procedure;
    begin
        lese(x"00000100", x"00000000", "Startwert");
        schreibe(x"00000100", x"DEADBEEF");
        schreibe(x"00000104", x"00000017");
        schreibe(x"00000000", x"11111111");
        schreibe(x"00000FFC", x"80000000");
        lese(x"00000100", x"DEADBEEF", "0x100");
        lese(x"00000104", x"00000017", "0x104");
        lese(x"00000000", x"11111111", "0x000");
        lese(x"00000FFC", x"80000000", "0xFFC (letztes Wort)");

        -- ohne cs_ram (z. B. sw auf 0x7F04) darf das RAM nichts schreiben
        schreibe(x"00000104", x"FFFFFFFF", '0');
        lese(x"00000104", x"00000017", "Schreiben ohne cs_ram");

        -- Lesen ist asynchron: Adresswechsel ohne Takt liefert sofort das neue Wort
        wait until rising_edge(clk); wait for T / 4;
        lese(x"00000100", x"DEADBEEF", "asynchron 1");
        lese(x"00000000", x"11111111", "asynchron 2");

        report "tb_ram BESTANDEN" severity note;
        finish;
    end process;
end architecture;
