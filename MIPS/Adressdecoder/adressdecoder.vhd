library ieee; 
use ieee.std_logic_1164.all;

entity Adressdecoder is
    port(
        adresse     : in std_logic_vector(31 downto 0);
        --chip select signals for the peripherals
        cs_ram      : out std_logic;
        cs_komplex  : out std_logic;
        cs_uart     : out std_logic;
        -- generische read and write enable signals
        read_enable : out std_logic;
        write_enable: out std_logic
    );
end entity Adressdecoder;


architecture rtl of Adressdecoder is
begin
    
    process(adresse)
    begin
            -- bereich des RAM 0x0000 – 0x0FFF
        if adresse >= x"00000000" and adresse <= x"00000FFF" then
            read_enable  <= '1';
            write_enable <= '1';
            cs_ram <= '1';
       
            -- bereich des Komplexbeschleunigers 0x7F00-0x7F1F) (8 Register)
        elsif adresse >= x"00007F00" and adresse <= x"00007F1F" then
            read_enable  <= '1';
            write_enable <= '1';
            cs_komplex <= '1';
        
            -- bereich des UART 0x7F20-0x7F2F) (4 Register)
        elsif adresse >= x"00007F20" and adresse <= x"00007F2F" then
            read_enable  <= '1';
            write_enable <= '1';
            cs_uart <= '1';

            -- default case: keine der Adressen
        else
            read_enable  <= '0';
            write_enable <= '0';
            cs_ram       <= '0';
            cs_komplex   <= '0';
            cs_uart      <= '0';

        end if;
    end process;
end architecture rtl;