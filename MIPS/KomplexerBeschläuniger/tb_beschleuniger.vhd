library ieee;
use ieee.std_logic_1164.all;

-- =====================================================================
-- Testbench fuer den Beschleuniger
-- Bildet den Ablauf von main() aus steuerung.py nach und prueft die
-- Ergebnisse mit assert. Die CPU wird durch Bus-Prozeduren ersetzt:
--   cpu_sw = "sw" (write)   cpu_lw = "lw" (read)
--
-- ghdl:
--   ghdl -a complexmult.vhd steuerwerk.vhd ergebnisregister.vhd \
--           beschleuniger.vhd tb_beschleuniger.vhd
--   ghdl -e tb_beschleuniger
--   ghdl -r tb_beschleuniger --wave=tb_beschleuniger.ghw
-- =====================================================================

entity tb_beschleuniger is
end entity tb_beschleuniger;

architecture sim of tb_beschleuniger is
    constant T        : time := 10 ns;
    constant ADR_BES  : std_logic_vector(31 downto 0) := x"00000400";
    constant ADR_RAM  : std_logic_vector(31 downto 0) := x"00000010";

    signal clk       : std_logic := '0';
    signal reset     : std_logic := '1';
    signal write     : std_logic := '0';
    signal read      : std_logic := '0';
    signal address   : std_logic_vector(31 downto 0) := (others => '0');
    signal data_in   : std_logic_vector(31 downto 0) := (others => '0');
    signal data_out  : std_logic_vector(31 downto 0);
    signal statusbit : std_logic;
    signal fertig    : boolean := false;
begin

    dut : entity work.beschleuniger
        generic map (
            BASE_ADDR => ADR_BES
        )
        port map (
            clk       => clk,
            reset     => reset,
            write     => write,
            read      => read,
            address   => address,
            data_in   => data_in,
            data_out  => data_out,
            statusbit => statusbit
        );

    takt : process
    begin
        while not fertig loop
            clk <= '0'; wait for T/2;
            clk <= '1'; wait for T/2;
        end loop;
        wait;
    end process;

    stimulus : process

        -- sw: Operanden auf den Bus legen, Uebernahme mit steigender Flanke
        procedure cpu_sw(constant adr  : in std_logic_vector(31 downto 0);
                         constant wert : in std_logic_vector(31 downto 0)) is
        begin
            wait until falling_edge(clk);
            address <= adr;
            data_in <= wert;
            write   <= '1';
            read    <= '0';
            wait until rising_edge(clk);
            wait for 1 ns;
            write   <= '0';
        end procedure;

        -- lw: Daten muessen kombinatorisch im selben Takt anliegen
        procedure cpu_lw(constant adr      : in std_logic_vector(31 downto 0);
                         constant erwartet : in std_logic_vector(31 downto 0);
                         constant meldung  : in string) is
        begin
            wait until falling_edge(clk);
            address <= adr;
            write   <= '0';
            read    <= '1';
            wait for 1 ns;
            assert data_out = erwartet
                report "FEHLER: " & meldung severity error;
            wait until rising_edge(clk);
            wait for 1 ns;
            read    <= '0';
        end procedure;

    begin
        -- Reset
        reset <= '1';
        wait for 2*T;
        wait until falling_edge(clk);
        reset <= '0';

        -- Vor der ersten Berechnung: Statusbit = 0, Register leer
        cpu_lw(ADR_BES, x"00000000", "nach Reset nicht leer");
        assert statusbit = '0' report "FEHLER: Statusbit nach Reset" severity error;

        -- Iteration 1: Berechnung  (1+1i) * (1-1i) = 2+0i
        --   z1 = 01|01, z2 = 01|11  -> data_in = 0x57
        --   z3 = 0010|0000          -> 0x20
        report "--- Iteration 1: Berechnung ---";
        cpu_sw(ADR_BES, x"00000057");
        assert statusbit = '1' report "FEHLER: Statusbit nach write" severity error;

        -- Iteration 2: Ergebnis lesen
        report "--- Iteration 2: Ergebnis lesen ---";
        cpu_lw(ADR_BES, x"80000020", "Iteration 2: erwartet 0x80000020");

        -- Zugriff auf eine andere Adresse darf den Beschleuniger nicht aendern
        cpu_sw(ADR_RAM, x"000000FF");
        cpu_lw(ADR_RAM, x"00000000", "data_out nicht 0 bei fremder Adresse");
        cpu_lw(ADR_BES, x"80000020", "Register durch fremde Adresse veraendert");

        -- Iteration 3: Berechnung  (-2+1i) * (1+1i) = -3-1i
        --   z1 = 10|01, z2 = 01|01  -> data_in = 0x95
        --   z3 = 1101|1111          -> 0xDF
        report "--- Iteration 3: Berechnung ---";
        cpu_sw(ADR_BES, x"00000095");
        cpu_lw(ADR_BES, x"800000DF", "Iteration 3: erwartet 0x800000DF");

        report "Testbench beendet.";
        fertig <= true;
        wait;
    end process;

end architecture sim;
