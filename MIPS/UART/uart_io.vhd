library ieee;
use ieee.std_logic_1164.all;

entity uart_io is 
port(
    clk         : in  std_logic;
    reset       : in  std_logic;

    write       : in  std_logic;
    read        : in  std_logic;
    cs_uart     : in  std_logic;
    address     : in  std_logic_vector(31 downto 0);

    data_in     : in  std_logic_vector(31 downto 0);
    uart_io_rx     : in  std_logic;
    uart_io_tx     : out std_logic;
    data_out    : out std_logic_vector(31 downto 0);
    statusbit   : out std_logic
);
end entity uart_io;


architecture rtl of uart_io is
    
    -- UART-Komponente
    component uart
        generic (
            CLOCK_FREQ_HZ : positive := 12_000_000;
            BAUD_RATE     : positive := 115_200
        );
        port (
            clk      : in  std_logic;
            rst      : in  std_logic;
            uart_rx  : in  std_logic;
            uart_tx  : out std_logic;
            rx_data  : out std_logic_vector(7 downto 0);
            rx_valid : out std_logic;
            tx_data  : in  std_logic_vector(7 downto 0);
            tx_valid : in  std_logic;
            tx_ready : out std_logic
        );
    end component;



    -- Signale fuer UART-Komponente
    signal rx_data  : std_logic_vector(7 downto 0);
    signal rx_valid : std_logic;
    signal tx_data  : std_logic_vector(7 downto 0);
    signal tx_valid : std_logic;
    signal tx_ready : std_logic;


begin
    -- UART-Komponente instanziieren
    uart_inst : uart
        port map (
            clk      => clk,
            rst      => reset,
            uart_rx  => uart_io_rx,
            uart_tx  => uart_io_tx,
            rx_data  => rx_data,
            rx_valid => rx_valid,
            tx_data  => tx_data,
            tx_valid => tx_valid,
            tx_ready => tx_ready
        );  
    
    -- Steuerung der UART-Komponente
    process(clk, reset)
    begin
        if reset = '1' then
            tx_valid <= '0';
            tx_data <= (others => '0');
        elsif rising_edge(clk) then
            if cs_uart = '1' and write = '1' then
                tx_data <= data_in(7 downto 0);

end architecture rtl;
