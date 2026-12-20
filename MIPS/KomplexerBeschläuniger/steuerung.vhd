-- fertig
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity steuerwerk is
  
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;                      
        start     : in  std_logic;          
        status    : out std_logic                         
    );
end entity steuerwerk;

architecture rtl of steuerwerk is
    type Z is (Z0, OVERTAKE);
    signal zustand, naechster_zustand : Z;
begin
    process(clk, reset, start)
    begin
        if reset = '1' then
            zustand <= Z0;
            status <= '0';
        elsif rising_edge(clk) then
            if start = '1' and zustand = Z0 then
                zustand <= OVERTAKE;
                status <= '1';
                
            elsif  start = '0' and zustand = Z0 then
                zustand <= Z0;
                status <= '0';
                
            elsif zustand = OVERTAKE then
                zustand <= OVERTAKE;
                status <= '1';
              
            end if;
            
        end if;
    end process;
end architecture rtl;
