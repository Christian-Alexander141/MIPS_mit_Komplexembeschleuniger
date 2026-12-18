----------------------------------------------------------------
-- UART-Kern: Senden und Empfangen (8 Datenbits, kein Paritaetsbit, 1 Stoppbit)
--
-- HERKUNFT: Der gesamte VHDL-Code in dieser Datei ist UNVERAENDERT
-- aus der UART-Vorlage des vhdl-agent uebernommen:
--   vhdl-agent/Schaltungsagent/src/domain_plugins/vhdl/templates.py
--   Konstante UART_VHDL_T, Zeilen 719-872
--   UART_TEMPLATE_VERSION 1.0.0 (supervisor.py), Commit 2c50481 (12.10.2026)
-- Ergaenzt wurden nur dieser Kopf und die Kommentarzeilen "-- [Vorlage] ...".
-- Der Agent nutzt in Aufgabe 06 dieselbe Vorlage.
--
-- Nicht Teil der Vorlage: der Registerblock zwischen CPU-Bus und
-- diesem Kern (eigene Arbeit).
----------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- [Vorlage] Entity: Generics und Ports, unveraendert uebernommen
entity uart is
    -- TODO: adapt clock/reset polarity, baud rate, board pins, and design wiring.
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
end entity uart;

-- [Vorlage] Architektur: Konstanten, Zustaende und Signale, unveraendert uebernommen
architecture rtl of uart is
    constant CLKS_PER_BIT : positive := CLOCK_FREQ_HZ / BAUD_RATE;
    constant HALF_BIT : positive := (CLKS_PER_BIT + 1) / 2;
    type rx_state_t is (RX_IDLE, RX_START, RX_RECEIVE, RX_STOP);
    type tx_state_t is (TX_IDLE, TX_START, TX_TRANSMIT, TX_STOP);
    signal rx_state : rx_state_t := RX_IDLE;
    signal tx_state : tx_state_t := TX_IDLE;
    signal rx_counter : natural range 0 to CLKS_PER_BIT - 1 := 0;
    signal tx_counter : natural range 0 to CLKS_PER_BIT - 1 := 0;
    signal rx_bit_index : natural range 0 to 7 := 0;
    signal tx_bit_index : natural range 0 to 7 := 0;
    signal rx_shift : std_logic_vector(7 downto 0) := (others => '0');
    signal tx_shift : std_logic_vector(7 downto 0) := (others => '0');
    signal rx_data_reg : std_logic_vector(7 downto 0) := (others => '0');
    signal rx_valid_reg : std_logic := '0';
    signal tx_line : std_logic := '1';
begin
    -- [Vorlage] Ausgaenge, unveraendert uebernommen
    rx_data <= rx_data_reg;
    rx_valid <= rx_valid_reg;
    uart_tx <= tx_line;
    tx_ready <= '1' when tx_state = TX_IDLE else '0';

    -- [Vorlage] Empfaenger (RX), unveraendert uebernommen
    process(clk, rst)
    begin
        if rst = '1' then
            rx_state <= RX_IDLE;
            rx_counter <= 0;
            rx_bit_index <= 0;
            rx_shift <= (others => '0');
            rx_data_reg <= (others => '0');
            rx_valid_reg <= '0';
        elsif rising_edge(clk) then
            rx_valid_reg <= '0';
            case rx_state is
                when RX_IDLE =>
                    if uart_rx = '0' then
                        rx_counter <= 0;
                        rx_state <= RX_START;
                    end if;
                when RX_START =>
                    if rx_counter = HALF_BIT - 1 then
                        rx_counter <= 0;
                        if uart_rx = '0' then
                            rx_bit_index <= 0;
                            rx_state <= RX_RECEIVE;
                        else
                            rx_state <= RX_IDLE;
                        end if;
                    else
                        rx_counter <= rx_counter + 1;
                    end if;
                when RX_RECEIVE =>
                    if rx_counter = CLKS_PER_BIT - 1 then
                        rx_counter <= 0;
                        rx_shift(rx_bit_index) <= uart_rx;
                        if rx_bit_index = 7 then
                            rx_state <= RX_STOP;
                        else
                            rx_bit_index <= rx_bit_index + 1;
                        end if;
                    else
                        rx_counter <= rx_counter + 1;
                    end if;
                when RX_STOP =>
                    if rx_counter = CLKS_PER_BIT - 1 then
                        rx_counter <= 0;
                        if uart_rx = '1' then
                            rx_data_reg <= rx_shift;
                            rx_valid_reg <= '1';
                        end if;
                        rx_state <= RX_IDLE;
                    else
                        rx_counter <= rx_counter + 1;
                    end if;
            end case;
        end if;
    end process;

    -- [Vorlage] Sender (TX), unveraendert uebernommen
    process(clk, rst)
    begin
        if rst = '1' then
            tx_state <= TX_IDLE;
            tx_counter <= 0;
            tx_bit_index <= 0;
            tx_shift <= (others => '0');
            tx_line <= '1';
        elsif rising_edge(clk) then
            case tx_state is
                when TX_IDLE =>
                    tx_line <= '1';
                    tx_counter <= 0;
                    if tx_valid = '1' then
                        tx_shift <= tx_data;
                        tx_line <= '0';
                        tx_state <= TX_START;
                    end if;
                when TX_START =>
                    if tx_counter = CLKS_PER_BIT - 1 then
                        tx_counter <= 0;
                        tx_line <= tx_shift(0);
                        tx_shift <= '0' & tx_shift(7 downto 1);
                        tx_bit_index <= 0;
                        tx_state <= TX_TRANSMIT;
                    else
                        tx_counter <= tx_counter + 1;
                    end if;
                when TX_TRANSMIT =>
                    if tx_counter = CLKS_PER_BIT - 1 then
                        tx_counter <= 0;
                        if tx_bit_index = 7 then
                            tx_line <= '1';
                            tx_state <= TX_STOP;
                        else
                            tx_line <= tx_shift(0);
                            tx_shift <= '0' & tx_shift(7 downto 1);
                            tx_bit_index <= tx_bit_index + 1;
                        end if;
                    else
                        tx_counter <= tx_counter + 1;
                    end if;
                when TX_STOP =>
                    if tx_counter = CLKS_PER_BIT - 1 then
                        tx_counter <= 0;
                        tx_state <= TX_IDLE;
                    else
                        tx_counter <= tx_counter + 1;
                    end if;
            end case;
        end if;
    end process;
end architecture rtl;
-- [Vorlage] Ende des uebernommenen Codes
