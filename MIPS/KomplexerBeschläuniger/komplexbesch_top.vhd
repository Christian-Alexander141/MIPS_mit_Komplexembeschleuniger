library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity beschleuniger is
    generic (
        BASE_ADDR : std_logic_vector(31 downto 0) := x"00000400"
    );
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;
        write     : in  std_logic;
        read      : in  std_logic;
        address   : in  std_logic_vector(31 downto 0);
        data_in   : in  std_logic_vector(31 downto 0);
        data_out  : out std_logic_vector(31 downto 0);
        statusbit : out std_logic
    );
end entity beschleuniger;

architecture structural of beschleuniger is
    signal z3       : std_logic_vector(7 downto 0);   -- Ergebnis Rechenwerk
    signal reg_d    : std_logic_vector(31 downto 0);
    signal reg_q    : std_logic_vector(31 downto 0);
    signal reg_load : std_logic;
    signal out_en   : std_logic;
    signal status   : std_logic;
    -- interne Speicheradresse vom Steuerwerk; in Variante 1 nicht benoetigt
    -- (Register hat nur einen Platz), in Variante 2 -> sram.address
    signal speicher_addr : unsigned(31 downto 0);
begin

    -- Steuerwerk ------------------------------------------------------
    u_steuerwerk : entity work.steuerwerk
        generic map (
            BASE_ADDR => BASE_ADDR
        )
        port map (
            clk       => clk,
            reset     => reset,
            write     => write,
            read      => read,
            address   => address,
            speicher_addr => speicher_addr,
            reg_load  => reg_load,
            out_en    => out_en,
            statusbit => status
        );

    -- Rechenwerk (vorhandenes complexmult, unveraendert) ---------------
    u_rechenwerk : entity work.complexmult
        port map (
            a => data_in(7 downto 4),   -- z1
            b => data_in(3 downto 0),   -- z2
            c => z3                     -- z3 = z1 * z2
        );

    -- Register --------------------------------------------------------
    reg_d <= x"000000" & z3;

    u_register : entity work.ergebnisregister
        generic map (
            BREITE => 32
        )
        port map (
            clk   => clk,
            reset => reset,
            load  => reg_load,
            d     => reg_d,
            q     => reg_q
        );

    -- Ausgabe auf den Datenbus (kombinatorisch, im selben Takt wie lw) --
    data_out <= status & reg_q(30 downto 0) when out_en = '1'
                else (others => '0');

    statusbit <= status;

end architecture structural;