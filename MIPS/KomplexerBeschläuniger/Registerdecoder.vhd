--fertig
library ieee; 
use ieee.std_logic_1164.all;

entity Registerdecoder is
    port (
       
        cs_komplexer : in std_logic;
        write : in std_logic;
        -- hier werden nur die untersten 3 bits (adress 4 down to 2) genutzt, um die Register auszuwählen
        -- sie werden in der architekture heraus extrahiert. 
        address : in std_logic_vector(31 downto 0);
        start : out std_logic;
        -- die 4 bits werden genutzt, um die Register zu laden.
        load : out std_logic_vector(3 downto 0));
end Registerdecoder;


architecture rtl of Registerdecoder is
begin
    -- Hinweis : 
    -- der alte fehler kahm daher das adress nicht in der
    -- sensitivitätsliste stand. Die Synthese ignoriert die Sensitivitätsliste und baut die Logik so, 
    -- als stünden alle gelesenen Signale drin. Eine unvollständige Liste führt also dazu, dass die Simulation etwas anderes zeigt als später die Hardware.
    -- Darum lautet die Faustregel für kombinatorische Prozesse: Alles, was gelesen wird, gehört in die Liste.

    process(cs_komplexer, write, address)
    begin

        -- 00
        if cs_komplexer = '0' then
            start <= '0';
            load <= "0000";
        
        -- 11
        elsif cs_komplexer = '1' and write = '1' then 
                -- 8 registers, die durch die 3 bits der adresse ausgewählt werden.
                -- da mips in 4bit words arbeitet. 

                case address(4 downto 2) is 
                    when "000" => load <= "0001"; start <= '0';-- Register 0
                    when "001" => load <= "0010"; start <= '0'; -- Register 1
                    when "010" => load <= "0100"; start <= '0'; -- Register 2
                    when "011" => load <= "1000"; start <= '0'; -- Register 3
                    when "100" => load <= "0000"; start <= '1'; -- Register 4
                    when "101" => load <= "0000"; start <= '0'; -- Register 5
                    when "110" => load <= "0000"; start <= '0';-- Register 6
                    when "111" => load <= "0000"; start <= '0'; -- Register 7
                    when others => load <= "0000"; start <= '0';-- default case
                end case;
                
        -- 10 und 01
        else
            start <= '0';
            load <= "0000"; 

        end if;
    end process;

end architecture rtl;





