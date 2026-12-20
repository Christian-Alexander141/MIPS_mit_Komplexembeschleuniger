-- =============================================================================
-- soc_top: Toplevel des MIPS-SoC für das Arty S7-50
-- Erstellt von Claude (KI) am 20.12.2026 auf Wunsch des Autors (Arbeitsteilung:
-- der Autor baut Beschleuniger, Adressdekoder und Lese-Multiplexer).
--
-- Bus (Memory-Mapped I/O), gesteuert von der vorgegebenen Single-Cycle-CPU:
--   0x0000 - 0x0FFF   RAM, 1024 x 32 Bit           (cs_ram)
--   0x7F00 - 0x7F1F   Komplex-Beschleuniger (CMUL) (cs_komplex)
--   0x7F20 - 0x7F2F   UART-I/O                     (cs_uart)
--
-- Schreiben: Jedes Gerät bekommt memwrite der CPU als write und sein eigenes cs_
--            und schreibt nur, wenn beide 1 sind.
-- Lesen:     Alle Geräte lesen kombinatorisch; der Lese-Multiplexer wählt per cs_
--            das Datenwort für readdata der CPU aus.
--
-- Takt 12 MHz (Pin F14), Reset BTN0 (Pin G15, aktiv high), UART 115200 Baud.
-- =============================================================================

library ieee;
use ieee.std_logic_1164.all;

entity soc_top is
    port (
        clk     : in  std_logic;   -- 12 MHz, Pin F14
        rst     : in  std_logic;   -- BTN0, Pin G15, aktiv high
        uart_rx : in  std_logic;   -- Pin V12 (vom PC zum FPGA)
        uart_tx : out std_logic    -- Pin R12 (vom FPGA zum PC)
    );
end entity soc_top;

architecture rtl of soc_top is

    -- Reset-Synchronisierung: asynchron setzen, synchron loslassen
    signal rst_sync1 : std_logic := '1';
    signal reset     : std_logic := '1';

    -- Bus der CPU
    signal memwrite  : std_logic;
    signal address   : std_logic_vector(31 downto 0);
    signal writedata : std_logic_vector(31 downto 0);
    signal readdata  : std_logic_vector(31 downto 0);

    -- Chip-Selects vom Adressdekoder
    signal cs_ram     : std_logic;
    signal cs_komplex : std_logic;
    signal cs_uart    : std_logic;

    -- Lesedaten der Geräte zum Lese-Multiplexer
    signal rdata_ram     : std_logic_vector(31 downto 0);
    signal rdata_komplex : std_logic_vector(31 downto 0);
    signal rdata_uart    : std_logic_vector(31 downto 0);

begin

    -- -------------------------------------------------------------------------
    -- Reset-Synchronizer: Der Taster wird sofort wirksam (asynchron), das
    -- Loslassen wirkt erst nach zwei Taktflanken. So verlassen alle Flipflops
    -- den Reset an derselben Flanke.
    -- -------------------------------------------------------------------------
    p_reset : process (clk, rst)
    begin
        if rst = '1' then
            rst_sync1 <= '1';
            reset     <= '1';
        elsif rising_edge(clk) then
            rst_sync1 <= '0';
            reset     <= rst_sync1;
        end if;
    end process;

    -- -------------------------------------------------------------------------
    -- CPU (vorgegeben, unverändert; Testprogramm in Instruction_Memory.vhd)
    -- -------------------------------------------------------------------------
    u_cpu : entity work.MIPS
        port map (
            clk       => clk,
            reset     => reset,
            memwrite  => memwrite,
            readdata  => readdata,
            address   => address,
            writedata => writedata
        );

    -- -------------------------------------------------------------------------
    -- Adressdekoder (Autor). read_enable/write_enable werden nicht gebraucht:
    -- Die Geräte verknüpfen memwrite und ihr cs_ selbst.
    -- -------------------------------------------------------------------------
    u_dekoder : entity work.Adressdecoder
        port map (
            adresse      => address,
            cs_ram       => cs_ram,
            cs_komplex   => cs_komplex,
            cs_uart      => cs_uart,
            read_enable  => open,
            write_enable => open
        );

    -- -------------------------------------------------------------------------
    -- RAM 1024 x 32 Bit (Claude)
    -- -------------------------------------------------------------------------
    u_ram : entity work.ram
        port map (
            clk      => clk,
            write    => memwrite,
            cs_ram   => cs_ram,
            address  => address,
            data_in  => writedata,
            data_out => rdata_ram
        );

    -- -------------------------------------------------------------------------
    -- Komplex-Beschleuniger (Autor). Schnittstelle laut Beschleuniger_Plan.svg.
    -- -------------------------------------------------------------------------
    u_cmul : entity work.beschleuniger
        port map (
            clk        => clk,
            reset      => reset,
            cs_komplex => cs_komplex,
            write      => memwrite,
            address    => address,
            data_in    => writedata,
            data_out   => rdata_komplex
        );

    -- -------------------------------------------------------------------------
    -- UART-I/O (Claude), Generics bleiben auf 12 MHz / 115200 Baud
    -- -------------------------------------------------------------------------
    u_uart : entity work.uart_io
        port map (
            clk        => clk,
            reset      => reset,
            write      => memwrite,
            cs_uart    => cs_uart,
            address    => address,
            data_in    => writedata,
            data_out   => rdata_uart,
            uart_io_rx => uart_rx,
            uart_io_tx => uart_tx
        );

    -- -------------------------------------------------------------------------
    -- Lese-Multiplexer (Autor)
    -- -------------------------------------------------------------------------
    u_lesemux : entity work.LeseMux
        port map (
            cs_ram        => cs_ram,
            cs_komplex    => cs_komplex,
            cs_uart       => cs_uart,
            rdata_ram     => rdata_ram,
            rdate_komplex => rdata_komplex,
            rdata_uart    => rdata_uart,
            read_data     => readdata
        );

end architecture rtl;
