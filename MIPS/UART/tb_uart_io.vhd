----------------------------------------------------------------
-- Testbench für uart_io (Claude, 19.12.2026)
-- uart_io_tx ist auf uart_io_rx zurückgeführt (Loopback). Schnelle Baudrate
-- (12 Takte pro Bit), damit die Simulation kurz bleibt.
-- Prüft: Startzustand, TX_READY fällt sofort nach dem Schreiben, Byte kommt
-- zurück (RX_FLAG, RX_DATA), RX_FLAG löschen, obere Bits sind 0.
----------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

entity tb_uart_io is
end entity;

architecture sim of tb_uart_io is
    constant T : time := 1 sec / 12_000_000;
    signal clk      : std_logic := '0';
    signal reset    : std_logic := '1';
    signal write    : std_logic := '0';
    signal cs_uart  : std_logic := '0';
    signal address  : std_logic_vector(31 downto 0) := x"00007F20";
    signal data_in  : std_logic_vector(31 downto 0) := (others => '0');
    signal data_out : std_logic_vector(31 downto 0);
    signal leitung  : std_logic;
begin
    clk <= not clk after T / 2;

    dut : entity work.uart_io
        generic map (CLOCK_FREQ_HZ => 12_000_000, BAUD_RATE => 1_000_000)
        port map (clk => clk, reset => reset, write => write, cs_uart => cs_uart,
                  address => address, data_in => data_in, data_out => data_out,
                  uart_io_rx => leitung, uart_io_tx => leitung);

    p_test : process
        -- Lesen: Adresse anlegen, kurz warten (kombinatorischer Lesepfad)
        procedure lese(adr : std_logic_vector(31 downto 0); erwartet : std_logic_vector(31 downto 0);
                       text : string) is
        begin
            address <= adr; cs_uart <= '1'; write <= '0';
            wait for 1 ns;
            assert data_out = erwartet
                report text & ": erwartet " & to_hstring(erwartet) & ", gelesen " & to_hstring(data_out)
                severity failure;
        end procedure;
        -- Schreiben: wie sw der CPU, ein Takt mit write = 1
        procedure schreibe(adr : std_logic_vector(31 downto 0); wert : std_logic_vector(31 downto 0)) is
        begin
            wait until falling_edge(clk);
            address <= adr; data_in <= wert; cs_uart <= '1'; write <= '1';
            wait until rising_edge(clk);
            wait for 1 ns;
            write <= '0';
        end procedure;
        variable n : natural;
    begin
        wait for 5 * T;
        reset <= '0';
        wait for 5 * T;
        assert leitung = '1' report "uart_tx nach Reset nicht '1'" severity failure;
        lese(x"00007F20", x"00000000", "RX_FLAG nach Reset");
        lese(x"00007F28", x"00000001", "TX_READY nach Reset");

        -- obere Datenbits müssen ignoriert werden
        schreibe(x"00007F2C", x"FFFFFFA5");
        lese(x"00007F28", x"00000000", "TX_READY im Takt nach dem Schreiben");
        wait until rising_edge(clk); wait for 1 ns;
        lese(x"00007F28", x"00000000", "TX_READY zwei Takte nach dem Schreiben");

        -- auf das zurückgeführte Byte warten (10 Bit × 12 Takte + Synchronizer)
        n := 0;
        loop
            wait until rising_edge(clk); wait for 1 ns;
            address <= x"00007F20"; wait for 1 ns;
            exit when data_out(0) = '1';
            n := n + 1;
            assert n < 400 report "kein Byte empfangen" severity failure;
        end loop;
        lese(x"00007F20", x"00000001", "RX_FLAG nach Empfang");
        lese(x"00007F24", x"000000A5", "RX_DATA");
        lese(x"00007F2C", x"00000000", "TX_DATA liest sich als 0");

        -- Lesen darf nichts verändern
        lese(x"00007F20", x"00000001", "RX_FLAG nach mehrfachem Lesen");

        -- Flag löschen (Wert egal)
        schreibe(x"00007F20", x"12345678");
        lese(x"00007F20", x"00000000", "RX_FLAG nach Löschen");
        lese(x"00007F24", x"000000A5", "RX_DATA bleibt nach Löschen");

        -- Sender wird wieder frei
        n := 0;
        loop
            wait until rising_edge(clk); wait for 1 ns;
            address <= x"00007F28"; wait for 1 ns;
            exit when data_out(0) = '1';
            n := n + 1;
            assert n < 400 report "TX_READY wird nicht wieder 1" severity failure;
        end loop;

        -- ohne cs_uart darf ein Schreibzugriff nichts auslösen
        wait until falling_edge(clk);
        address <= x"00007F2C"; data_in <= x"0000003C"; cs_uart <= '0'; write <= '1';
        wait until rising_edge(clk); wait for 1 ns;
        write <= '0';
        lese(x"00007F28", x"00000001", "TX_READY nach Schreiben ohne cs_uart");

        report "tb_uart_io BESTANDEN" severity note;
        finish;
    end process;
end architecture;
