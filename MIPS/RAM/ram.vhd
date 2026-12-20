----------------------------------------------------------------
-- RAM: 1024 Wörter × 32 Bit (4 KiB), Adressbereich 0x0000–0x0FFF
--
-- Erstellt von Claude (KI) am 19.12.2026 auf Wunsch des Autors
-- (Arbeitsteilung geändert, siehe Doku/Tutorchat/memory.md).
-- Ersetzt die alten Dateien generic_sram.vhd und SRAM.vhd (in git, Commit 8ca587d).
--
-- Lesen asynchron: Die Single-Cycle-CPU braucht das Datum eines lw noch im
-- selben Takt. Ein getaktet lesender Speicher (Block-RAM) käme einen Takt zu
-- spät. Vivado baut daraus verteilten Speicher (LUT-RAM).
-- Schreiben synchron mit der steigenden Flanke, wenn write = 1 und cs_ram = 1.
-- Wortadresse = address(11 downto 2); die Bits 1..0 sind bei lw/sw immer 0.
----------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ram is
    port (
        clk      : in  std_logic;
        write    : in  std_logic;                      -- memwrite der CPU
        cs_ram   : in  std_logic;                      -- vom Adressdecoder
        address  : in  std_logic_vector(31 downto 0);  -- nur Bit 11..2 genutzt
        data_in  : in  std_logic_vector(31 downto 0);  -- writedata der CPU
        data_out : out std_logic_vector(31 downto 0)   -- zum Lese-Multiplexer
    );
end entity ram;

architecture rtl of ram is
    type speicher_t is array (0 to 1023) of std_logic_vector(31 downto 0);
    signal speicher : speicher_t := (others => (others => '0'));
    signal wort     : unsigned(9 downto 0);
begin

    wort <= unsigned(address(11 downto 2));

    p_schreiben : process(clk)
    begin
        if rising_edge(clk) then
            if write = '1' and cs_ram = '1' then
                speicher(to_integer(wort)) <= data_in;
            end if;
        end if;
    end process;

    data_out <= speicher(to_integer(wort));

end architecture rtl;
