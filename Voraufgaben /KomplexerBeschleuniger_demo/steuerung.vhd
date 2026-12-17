library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- =====================================================================
-- Steuerwerk des Beschleunigers fuer komplexe Multiplikation
-- Variante 1: genau ein 32-Bit-Ergebnisregister
-- VHDL-Uebersetzung von steuerung.py
--
-- Zuordnung Python -> VHDL:
--   steuerung(clk) / if clk == 1    -> process(clk) / if rising_edge(clk)
--   if write == 1: berechnung()     -> write='1' und eigene Adresse: reg_load='1'.
--                                      Das Rechenwerk (complexmult) ist rein
--                                      kombinatorisch, das Ergebnis z3 steht also
--                                      schon im selben Takt an und wird mit der
--                                      steigenden Flanke ins Register uebernommen.
--                                      time.sleep(2) / "warten" entfaellt.
--   elif read == 1: read_mem()      -> read='1' und eigene Adresse: out_en='1'.
--                                      Der Registerinhalt liegt kombinatorisch im
--                                      selben Takt auf data_out (noetig fuer lw
--                                      der Single-Cycle-MIPS).
--   else: "ERROR: undefined state"  -> kein Fehler: "nicht angesprochen" ist in
--                                      Hardware der Normalfall (CPU spricht RAM/UART an).
--   Statusbit                       -> Zustand GUELTIG: das Register enthaelt ein
--                                      gueltiges Ergebnis (wird durch write gesetzt).
--
-- Adressen:
--   address (Bus)   -> nur Chip-Select: "ist der Beschleuniger gemeint?"
--   speicher_addr   -> internes Signal vom Steuerwerk an den Ergebnisspeicher.
--                      Variante 1: ein Register mit genau einem Platz, daher
--                      konstant 0. Variante 2: Adresse fuer das sram
--                      (gleicher Typ wie dessen Port address).
-- =====================================================================

entity steuerwerk is
    generic (
        -- Busadresse des Beschleunigers (Byteadresse, wortausgerichtet)
        BASE_ADDR : std_logic_vector(31 downto 0) := x"00000400"
    );
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;                      -- synchron, '1' aktiv
        write     : in  std_logic;                      -- vom Bus (memwrite)
        read      : in  std_logic;                      -- vom Bus (lesen)
        address   : in  std_logic_vector(31 downto 0);  -- Adressbus ADA
        speicher_addr : out unsigned(31 downto 0);      -- interne Speicheradresse
        reg_load  : out std_logic;                      -- Register uebernimmt z3
        out_en    : out std_logic;                      -- Register auf data_out legen
        statusbit : out std_logic                       -- '1' = Ergebnis gueltig
    );
end entity steuerwerk;

architecture rtl of steuerwerk is
    type zustand_t is (LEER, GUELTIG);
    signal zustand : zustand_t := LEER;
    signal sel     : std_logic;   -- Beschleuniger ist adressiert (Chip-Select)
begin

    -- Adressdekodierung: die unteren 2 Bit sind der Byte-Offset und werden
    -- (wie im sram) ignoriert.
    sel <= '1' when address(31 downto 2) = BASE_ADDR(31 downto 2) else '0';

    -- Variante 1: nur ein Speicherplatz -> interne Adresse immer 0
    speicher_addr <= (others => '0');

    -- Steuersignale (Mealy-Ausgaenge, kombinatorisch)
    reg_load <= sel and write;
    out_en   <= sel and read and not write;

    -- Zustandsautomat: merkt sich, ob schon ein Ergebnis berechnet wurde
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                zustand <= LEER;
            else
                case zustand is
                    when LEER =>
                        if sel = '1' and write = '1' then
                            zustand <= GUELTIG;
                        end if;
                    when GUELTIG =>
                        null;  -- jedes weitere write ueberschreibt nur das Ergebnis
                end case;
            end if;
        end if;
    end process;

    statusbit <= '1' when zustand = GUELTIG else '0';

end architecture rtl;