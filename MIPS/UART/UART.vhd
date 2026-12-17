library ieee; 
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

----------------------------------------------------------------
-- UART BLock für die Kommunikation mit dem PC (über USB)
-- Der UART Modul ist ein eingenständiger Block auf dem Soc der die testprogramme über USB 
-- von einem PC empfängt und Im ram des SoC ablegt. Die ausführung des Programms
-- wird unmitelbar nach Empfang gestartet.
-- der hier verwendete UART Block basiert auf dem Video :
-- VHDL Tutorial - UART: TX
----------------------------------------------------------------

entity uart_tx is
    generic (
        CLK_FREQ : integer := 100_000_000; -- 100 MHz da das digitalboard mit 100 MHz getaktet ist!
        BAUD_RATE : integer := 115200   
    );    

    port (
        clk      : in  std_logic;
        reset    : in  std_logic;
        tx_start : in  std_logic;
        -- muss später auf 32 Bit erweitert werden, da die CPU 32 Bit Daten schreibt!
        tx_data  : in  std_logic_vector(7 downto 0); 
        tx_busy  : out std_logic;
        tx_serial: out std_logic
    );

end entity uart_tx;

architecture rtl of uart_tx is
    constant CLKS_PER_BIT : integer := CLK_FREQ / BAUD_RATE;

    -- Zustände der State Machine
    type state_type is (idle, start,data,stop);

    -- idle agiert als default state, in dem der UART auf ein Startsignal wartet.
    -- start ist der Zustand in dem das Startbit gesendet wird.
    -- data ist der Zustand in dem die Datenbits gesendet werden.
    -- stop ist der Zustand in dem das Stopbit gesendet wird.
    signal tx_state : state_type := idle;

    signal msg : std_logic_vector(7 downto 0) := (others => '0');
    
    
    signal clk_count : integer range 0 to CLKS_PER_BIT-1 := 0;
    signal idx : integer range 0 to 7 := 0;





