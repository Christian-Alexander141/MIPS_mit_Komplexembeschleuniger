--CTRL ist ein reines Schreibregister, eigentlich nur ein „Startknopf“. Beim Schreiben erzeugt der Registerdecoder daraus start. Gespeichert wird dabei nichts, es gibt also gar kein CTRL-Flipflop, dessen Inhalt man lesen könnte.
--Ein Programm kann trotzdem lw … 0x10(basis) ausführen. Dann muss irgendetwas auf data_out liegen. Damit das Verhalten eindeutig ist, legt die Vorgabe fest: 0x00000000.

library ieee; 
use ieee.std_logic_1164.all;

entity lesepfad is 
    port(
        status: in std_logic;
        address: in std_logic_vector(4 downto 2);
        data_in: in std_logic_vector(31 downto 0);
       
        read_enable: in std_logic
        data_out: out std_logic_vector(31 downto 0)

        
    );
end lesepfad;

architecture rtl of lesepfad is
begin
    process(status, address, data_in, read_enable)
    begin
        case address is
            when "000" => data_out <= data_in when read_enable = '1' else (others => 'Z'); -- Register 0
            when "001" => data_out <= data_in when read_enable = '1' else (others => 'Z'); -- Register 1
            when "010" => data_out <= data_in when read_enable = '1' else (others => 'Z'); -- Register 2
            when "011" => data_out <= data_in when read_enable = '1' else (others => 'Z'); -- Register 3
            when "100" => data_out <= "00000000000000000000000000000000" when read_enable = '1' else (others => 'Z'); -- Register 4 CTRL
            when "101" => data_out <= data_in when read_enable = '1' else (others => 'Z'); -- Register 5
            when "110" => data_out <= data_in when read_enable = '1' else (others => 'Z'); -- Register 6
            when "111" => data_out <= data_in when read_enable = '1' else (others => 'Z'); -- Register 7
            when others => data_out <= (others => 'Z');
        end case;
    end process;    







end architecture rtl;