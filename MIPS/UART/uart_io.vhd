----------------------------------------------------------------
-- UART-I/O: Registerblock zwischen CPU-Bus und UART-Kern (uart.vhd)
--
-- Erstellt von Claude (KI) am 19.12.2026 auf Wunsch des Autors
-- (Arbeitsteilung geändert, siehe Doku/Tutorchat/memory.md).
-- Entity-Namen und Ports folgen dem Entwurf des Autors vom 18.12.
--
-- Registerkarte (Basis 0x7F20, Auswahl über address(3 downto 2)):
--   0x00 RX_FLAG   lesen: Bit 0 = 1, wenn ein Byte empfangen wurde
--                  schreiben (beliebiger Wert): Flag löschen
--   0x04 RX_DATA   lesen: Bit 7..0 = zuletzt empfangenes Byte
--   0x08 TX_READY  lesen: Bit 0 = 1, wenn der Sender frei ist
--   0x0C TX_DATA   schreiben: Bit 7..0 senden
-- Nicht genutzte Bits lesen sich als 0. Lesen hat keine Seiteneffekte
-- (die CPU legt bei jedem Befehl eine Adresse an, es gibt kein Lesesignal).
----------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity uart_io is
    generic (
        CLOCK_FREQ_HZ : positive := 12_000_000;
        BAUD_RATE     : positive := 115_200
    );
    port (
        clk        : in  std_logic;
        reset      : in  std_logic;                      -- asynchron, aktiv high

        write      : in  std_logic;                      -- memwrite der CPU
        cs_uart    : in  std_logic;                      -- vom Adressdecoder
        address    : in  std_logic_vector(31 downto 0);  -- nur Bit 3..2 genutzt
        data_in    : in  std_logic_vector(31 downto 0);  -- writedata der CPU
        data_out   : out std_logic_vector(31 downto 0);  -- zum Lese-Multiplexer

        uart_io_rx : in  std_logic;                      -- Pin V12 (vom PC)
        uart_io_tx : out std_logic                       -- Pin R12 (zum PC)
    );
end entity uart_io;

architecture rtl of uart_io is

    -- Registerauswahl
    constant REG_RX_FLAG  : std_logic_vector(1 downto 0) := "00";
    constant REG_RX_DATA  : std_logic_vector(1 downto 0) := "01";
    constant REG_TX_READY : std_logic_vector(1 downto 0) := "10";
    constant REG_TX_DATA  : std_logic_vector(1 downto 0) := "11";

    signal reg_sel  : std_logic_vector(1 downto 0);
    signal schreibt : std_logic;                         -- Schreibzugriff auf diesen Block

    -- Einsynchronisierung von uart_io_rx (2 Flipflops, Ruhepegel '1')
    signal rx_sync1, rx_sync2 : std_logic;

    -- Signale zum UART-Kern
    signal rx_data  : std_logic_vector(7 downto 0);
    signal rx_valid : std_logic;                         -- 1 Takt Puls je empfangenem Byte
    signal tx_data  : std_logic_vector(7 downto 0);
    signal tx_valid : std_logic;                         -- 1 Takt Puls je Sendeauftrag
    signal tx_ready : std_logic;                         -- Kern im Zustand TX_IDLE

    -- Statusregister
    signal rx_flag   : std_logic;
    signal tx_frei   : std_logic;                        -- Wert von TX_READY

begin

    reg_sel  <= address(3 downto 2);
    schreibt <= write and cs_uart;

    -- UART-Kern (Vorlage, unverändert)
    uart_inst : entity work.uart
        generic map (
            CLOCK_FREQ_HZ => CLOCK_FREQ_HZ,
            BAUD_RATE     => BAUD_RATE
        )
        port map (
            clk      => clk,
            rst      => reset,
            uart_rx  => rx_sync2,
            uart_tx  => uart_io_tx,
            rx_data  => rx_data,
            rx_valid => rx_valid,
            tx_data  => tx_data,
            tx_valid => tx_valid,
            tx_ready => tx_ready
        );

    -- Einsynchronisierung: uart_io_rx ist asynchron zu clk. Das erste
    -- Flipflop darf metastabil werden, das zweite gibt einen sauberen Wert weiter.
    p_sync : process(clk, reset)
    begin
        if reset = '1' then
            rx_sync1 <= '1';
            rx_sync2 <= '1';
        elsif rising_edge(clk) then
            rx_sync1 <= uart_io_rx;
            rx_sync2 <= rx_sync1;
        end if;
    end process;

    -- Register: RX_FLAG setzen/löschen, Sendeauftrag annehmen
    p_reg : process(clk, reset)
    begin
        if reset = '1' then
            rx_flag  <= '0';
            tx_data  <= (others => '0');
            tx_valid <= '0';
        elsif rising_edge(clk) then
            tx_valid <= '0';                              -- Standard: kein Auftrag

            -- RX_FLAG: Löschen per Schreibzugriff; ein neues Byte hat Vorrang
            if schreibt = '1' and reg_sel = REG_RX_FLAG then
                rx_flag <= '0';
            end if;
            if rx_valid = '1' then
                rx_flag <= '1';
            end if;

            -- TX_DATA: Byte übernehmen und dem Kern einen Takt lang tx_valid geben
            if schreibt = '1' and reg_sel = REG_TX_DATA then
                tx_data  <= data_in(7 downto 0);
                tx_valid <= '1';
            end if;
        end if;
    end process;

    -- TX_READY: Im Takt nach dem Schreibzugriff ist tx_valid = 1, der Kern
    -- meldet aber noch TX_IDLE. Ohne "and not tx_valid" läse ein sofortiges
    -- Abfragen fälschlich "frei", und der nächste Auftrag ginge verloren.
    tx_frei <= tx_ready and not tx_valid;

    -- Lesepfad (kombinatorisch, keine Seiteneffekte)
    p_lesen : process(reg_sel, rx_flag, rx_data, tx_frei)
    begin
        data_out <= (others => '0');
        case reg_sel is
            when REG_RX_FLAG  => data_out(0)          <= rx_flag;
            when REG_RX_DATA  => data_out(7 downto 0) <= rx_data;
            when REG_TX_READY => data_out(0)          <= tx_frei;
            when others       => null;                 -- TX_DATA liest sich als 0
        end case;
    end process;

end architecture rtl;
