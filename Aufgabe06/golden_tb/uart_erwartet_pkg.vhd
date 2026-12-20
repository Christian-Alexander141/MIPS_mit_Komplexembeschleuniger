-- Automatisch erzeugt vom MIPS-Emulator - Programm: aufgabe06_soc_test
-- Erwartete UART-Antwort fuer die Golden Testbench (tb_soc_top.vhd).
-- Nicht von Hand aendern: Programm im Emulator neu simulieren und exportieren.

library ieee;
use ieee.std_logic_1164.all;

package uart_erwartet_pkg is

    type byte_array_t is array (natural range <>) of std_logic_vector(7 downto 0);

    constant PROGRAMM : string := "aufgabe06_soc_test";

    -- Bytes, die der PC an das SoC sendet (uart_rx)
    constant PC_SENDET : byte_array_t(0 to 0) := (
        0 => x"53"  -- Byte 0..0
    );

    -- Bytes, die das SoC daraufhin in dieser Reihenfolge senden muss (uart_tx)
    constant SOC_SENDET : byte_array_t(0 to 35) := (
        x"53", x"00", x"00", x"00",   -- Byte 0..3
        x"17", x"00", x"00", x"00",   -- Byte 4..7
        x"0e", x"00", x"00", x"00",   -- Byte 8..11
        x"df", x"ff", x"ff", x"ff",   -- Byte 12..15
        x"dc", x"ff", x"ff", x"ff",   -- Byte 16..19
        x"00", x"6a", x"c0", x"61",   -- Byte 20..23
        x"00", x"84", x"d7", x"17",   -- Byte 24..27
        x"00", x"00", x"00", x"00",   -- Byte 28..31
        x"00", x"00", x"00", x"80"  -- Byte 32..35
    );

end package uart_erwartet_pkg;
