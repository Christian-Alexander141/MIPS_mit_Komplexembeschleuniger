--synthese läuft seit 13.12
-- sollte korrekt sein 

library ieee; 
use ieee.std_logic_1164.all;

entity LeseMux is
    port(
        cs_ram          : in std_logic;
        cs_komplex      : in std_logic;
        cs_uart         : in std_logic;
        rdata_ram       : in std_logic_vector(31 downto 0);
        rdate_komplex   : in std_logic_vector(31 downto 0);
        rdata_uart      : in std_logic_vector(31 downto 0);
        read_data       : out std_logic_vector(31 downto 0)
    );
end entity LeseMux;


architecture rtl of LeseMux is
    signal cs_vektor : std_logic_vector(2 downto 0);
begin   
    
    -- 100 cs_ram
    -- 010 cs_komplex
    -- 001 cs_uart

    cs_vektor <= cs_ram & cs_komplex & cs_uart;

        process(cs_vektor, rdata_ram, rdate_komplex, rdata_uart)
        begin
            case cs_vektor is
                when "100" =>
                    read_data <= rdata_ram;
                when "010" =>
                    read_data <= rdate_komplex;
                when "001" =>
                    read_data <= rdata_uart;
                when others =>
                    read_data <= (others => '0');
            end case;
        end process;
end architecture rtl;   
  