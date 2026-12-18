library ieee;
use ieee.std_logic_1164.all;

-- Ergebnisregister: haelt immer das zuletzt berechnete Ergebnis.
-- Uebernahme bei steigender Flanke, wenn load = '1'.

entity ergebnisregister is
    generic (
        BREITE : integer := 32
    );
    port (
        clk   : in  std_logic;
        reset : in  std_logic;                            -- synchron, '1' aktiv
        load  : in  std_logic;                            -- vom Steuerwerk
        d     : in  std_logic_vector(BREITE-1 downto 0);  -- vom Rechenwerk
        q     : out std_logic_vector(BREITE-1 downto 0)
    );
end entity ergebnisregister;

architecture rtl of ergebnisregister is
begin

    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                q <= (others => '0');
            elsif load = '1' then
                q <= d;
            end if;
        end if;
    end process;

end architecture rtl;