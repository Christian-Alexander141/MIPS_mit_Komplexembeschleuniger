-- Automatisch erzeugt vom MIPS-Emulator – Programm: aufgabe06_soc_test
-- 98 Befehle, 392 Byte
-- Ersetzt Instruction_Memory.vhd aus https://github.com/cristian1604/mips
-- Originalentwurf: Bottazzi, Cristian - 2017 (https://github.com/cristian1604/)

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;

entity Instruction_Memory is
    Port ( dir : in  STD_LOGIC_VECTOR (31 downto 0);
           instr : out  STD_LOGIC_VECTOR (31 downto 0));
end Instruction_Memory;

architecture Behavioral of Instruction_Memory is
	type mem is array(0 to 511) of std_logic_vector(7 downto 0);
	constant code : mem:=(

--		Quelltext:
--		addi $s0, $zero, ACC_BASE
--		addi $s1, $zero, UART_BASE
--		addi $s2, $zero, PUFFER
--		addi $s7, $zero, 1
--		warte:  lw   $t0, RX_FLAG($s1)
--		beq  $t0, $zero, warte
--		lw   $t1, RX_DATA($s1)
--		sw   $zero, RX_FLAG($s1)
--		sw   $t1, 0($s2)
--		addi $s2, $s2, 4
--		addi $t0, $zero, 3
--		addi $t1, $zero, 4
--		addi $t2, $zero, 5
--		addi $t3, $zero, -2
--		sw   $t0, ACC_A_RE($s0)
--		sw   $t1, ACC_A_IM($s0)
--		sw   $t2, ACC_B_RE($s0)
--		sw   $t3, ACC_B_IM($s0)
--		sw   $s7, ACC_CTRL($s0)
--		poll1:  lw   $t4, ACC_STATUS($s0)
--		beq  $t4, $zero, poll1
--		lw   $t5, ACC_RES_RE($s0)
--		lw   $t6, ACC_RES_IM($s0)
--		sw   $t5, 0($s2)
--		sw   $t6, 4($s2)
--		addi $s2, $s2, 8
--		addi $t0, $zero, -7
--		addi $t1, $zero, 2
--		addi $t2, $zero, 3
--		addi $t3, $zero, 6
--		sw   $t0, ACC_A_RE($s0)
--		sw   $t1, ACC_A_IM($s0)
--		sw   $t2, ACC_B_RE($s0)
--		sw   $t3, ACC_B_IM($s0)
--		sw   $s7, ACC_CTRL($s0)
--		poll2:  lw   $t4, ACC_STATUS($s0)
--		beq  $t4, $zero, poll2
--		lw   $t5, ACC_RES_RE($s0)
--		lw   $t6, ACC_RES_IM($s0)
--		sw   $t5, 0($s2)
--		sw   $t6, 4($s2)
--		addi $s2, $s2, 8
--		addi $t0, $zero, 25000
--		add  $t1, $t0, $t0
--		add  $t0, $t1, $t1
--		addi $t1, $zero, -20000
--		addi $t2, $zero, 15000
--		addi $t3, $zero, 7000
--		sw   $t0, ACC_A_RE($s0)
--		sw   $t1, ACC_A_IM($s0)
--		sw   $t2, ACC_B_RE($s0)
--		sw   $t3, ACC_B_IM($s0)
--		sw   $s7, ACC_CTRL($s0)
--		poll3:  lw   $t4, ACC_STATUS($s0)
--		beq  $t4, $zero, poll3
--		lw   $t5, ACC_RES_RE($s0)
--		lw   $t6, ACC_RES_IM($s0)
--		sw   $t5, 0($s2)
--		sw   $t6, 4($s2)
--		addi $s2, $s2, 8
--		addi $t0, $zero, -32768
--		sw   $t0, ACC_A_RE($s0)
--		sw   $t0, ACC_A_IM($s0)
--		sw   $t0, ACC_B_RE($s0)
--		sw   $t0, ACC_B_IM($s0)
--		sw   $s7, ACC_CTRL($s0)
--		poll4:  lw   $t4, ACC_STATUS($s0)
--		beq  $t4, $zero, poll4
--		lw   $t5, ACC_RES_RE($s0)
--		lw   $t6, ACC_RES_IM($s0)
--		sw   $t5, 0($s2)
--		sw   $t6, 4($s2)
--		addi $s2, $s2, 8
--		addi $s3, $zero, PUFFER
--		wort:   beq  $s3, $s2, fertig
--		lw   $s4, 0($s3)
--		addi $s5, $zero, 1
--		addi $s6, $zero, 4
--		byte:   addi $t0, $zero, 0
--		addi $t1, $zero, 1
--		addi $t2, $zero, 8
--		bit:    and  $t3, $s4, $s5
--		beq  $t3, $zero, bit0
--		add  $t0, $t0, $t1
--		bit0:   add  $s5, $s5, $s5
--		add  $t1, $t1, $t1
--		addi $t2, $t2, -1
--		beq  $t2, $zero, senden
--		j    bit
--		senden: lw   $t4, TX_READY($s1)
--		beq  $t4, $zero, senden
--		sw   $t0, TX_DATA($s1)
--		addi $s6, $s6, -1
--		beq  $s6, $zero, weiter
--		j    byte
--		weiter: addi $s3, $s3, 4
--		j    wort
--		fertig: halt

		x"20",x"10",x"7f",x"00",  -- 0x0000: addi $s0, $zero, 32512
		x"20",x"11",x"7f",x"20",  -- 0x0004: addi $s1, $zero, 32544
		x"20",x"12",x"01",x"00",  -- 0x0008: addi $s2, $zero, 256
		x"20",x"17",x"00",x"01",  -- 0x000c: addi $s7, $zero, 1
		x"8e",x"28",x"00",x"00",  -- 0x0010: lw $t0, 0($s1)
		x"11",x"00",x"ff",x"fe",  -- 0x0014: beq $t0, $zero, -2
		x"8e",x"29",x"00",x"04",  -- 0x0018: lw $t1, 4($s1)
		x"ae",x"20",x"00",x"00",  -- 0x001c: sw $zero, 0($s1)
		x"ae",x"49",x"00",x"00",  -- 0x0020: sw $t1, 0($s2)
		x"22",x"52",x"00",x"04",  -- 0x0024: addi $s2, $s2, 4
		x"20",x"08",x"00",x"03",  -- 0x0028: addi $t0, $zero, 3
		x"20",x"09",x"00",x"04",  -- 0x002c: addi $t1, $zero, 4
		x"20",x"0a",x"00",x"05",  -- 0x0030: addi $t2, $zero, 5
		x"20",x"0b",x"ff",x"fe",  -- 0x0034: addi $t3, $zero, -2
		x"ae",x"08",x"00",x"00",  -- 0x0038: sw $t0, 0($s0)
		x"ae",x"09",x"00",x"04",  -- 0x003c: sw $t1, 4($s0)
		x"ae",x"0a",x"00",x"08",  -- 0x0040: sw $t2, 8($s0)
		x"ae",x"0b",x"00",x"0c",  -- 0x0044: sw $t3, 12($s0)
		x"ae",x"17",x"00",x"10",  -- 0x0048: sw $s7, 16($s0)
		x"8e",x"0c",x"00",x"14",  -- 0x004c: lw $t4, 20($s0)
		x"11",x"80",x"ff",x"fe",  -- 0x0050: beq $t4, $zero, -2
		x"8e",x"0d",x"00",x"18",  -- 0x0054: lw $t5, 24($s0)
		x"8e",x"0e",x"00",x"1c",  -- 0x0058: lw $t6, 28($s0)
		x"ae",x"4d",x"00",x"00",  -- 0x005c: sw $t5, 0($s2)
		x"ae",x"4e",x"00",x"04",  -- 0x0060: sw $t6, 4($s2)
		x"22",x"52",x"00",x"08",  -- 0x0064: addi $s2, $s2, 8
		x"20",x"08",x"ff",x"f9",  -- 0x0068: addi $t0, $zero, -7
		x"20",x"09",x"00",x"02",  -- 0x006c: addi $t1, $zero, 2
		x"20",x"0a",x"00",x"03",  -- 0x0070: addi $t2, $zero, 3
		x"20",x"0b",x"00",x"06",  -- 0x0074: addi $t3, $zero, 6
		x"ae",x"08",x"00",x"00",  -- 0x0078: sw $t0, 0($s0)
		x"ae",x"09",x"00",x"04",  -- 0x007c: sw $t1, 4($s0)
		x"ae",x"0a",x"00",x"08",  -- 0x0080: sw $t2, 8($s0)
		x"ae",x"0b",x"00",x"0c",  -- 0x0084: sw $t3, 12($s0)
		x"ae",x"17",x"00",x"10",  -- 0x0088: sw $s7, 16($s0)
		x"8e",x"0c",x"00",x"14",  -- 0x008c: lw $t4, 20($s0)
		x"11",x"80",x"ff",x"fe",  -- 0x0090: beq $t4, $zero, -2
		x"8e",x"0d",x"00",x"18",  -- 0x0094: lw $t5, 24($s0)
		x"8e",x"0e",x"00",x"1c",  -- 0x0098: lw $t6, 28($s0)
		x"ae",x"4d",x"00",x"00",  -- 0x009c: sw $t5, 0($s2)
		x"ae",x"4e",x"00",x"04",  -- 0x00a0: sw $t6, 4($s2)
		x"22",x"52",x"00",x"08",  -- 0x00a4: addi $s2, $s2, 8
		x"20",x"08",x"61",x"a8",  -- 0x00a8: addi $t0, $zero, 25000
		x"01",x"08",x"48",x"20",  -- 0x00ac: add $t1, $t0, $t0
		x"01",x"29",x"40",x"20",  -- 0x00b0: add $t0, $t1, $t1
		x"20",x"09",x"b1",x"e0",  -- 0x00b4: addi $t1, $zero, -20000
		x"20",x"0a",x"3a",x"98",  -- 0x00b8: addi $t2, $zero, 15000
		x"20",x"0b",x"1b",x"58",  -- 0x00bc: addi $t3, $zero, 7000
		x"ae",x"08",x"00",x"00",  -- 0x00c0: sw $t0, 0($s0)
		x"ae",x"09",x"00",x"04",  -- 0x00c4: sw $t1, 4($s0)
		x"ae",x"0a",x"00",x"08",  -- 0x00c8: sw $t2, 8($s0)
		x"ae",x"0b",x"00",x"0c",  -- 0x00cc: sw $t3, 12($s0)
		x"ae",x"17",x"00",x"10",  -- 0x00d0: sw $s7, 16($s0)
		x"8e",x"0c",x"00",x"14",  -- 0x00d4: lw $t4, 20($s0)
		x"11",x"80",x"ff",x"fe",  -- 0x00d8: beq $t4, $zero, -2
		x"8e",x"0d",x"00",x"18",  -- 0x00dc: lw $t5, 24($s0)
		x"8e",x"0e",x"00",x"1c",  -- 0x00e0: lw $t6, 28($s0)
		x"ae",x"4d",x"00",x"00",  -- 0x00e4: sw $t5, 0($s2)
		x"ae",x"4e",x"00",x"04",  -- 0x00e8: sw $t6, 4($s2)
		x"22",x"52",x"00",x"08",  -- 0x00ec: addi $s2, $s2, 8
		x"20",x"08",x"80",x"00",  -- 0x00f0: addi $t0, $zero, -32768
		x"ae",x"08",x"00",x"00",  -- 0x00f4: sw $t0, 0($s0)
		x"ae",x"08",x"00",x"04",  -- 0x00f8: sw $t0, 4($s0)
		x"ae",x"08",x"00",x"08",  -- 0x00fc: sw $t0, 8($s0)
		x"ae",x"08",x"00",x"0c",  -- 0x0100: sw $t0, 12($s0)
		x"ae",x"17",x"00",x"10",  -- 0x0104: sw $s7, 16($s0)
		x"8e",x"0c",x"00",x"14",  -- 0x0108: lw $t4, 20($s0)
		x"11",x"80",x"ff",x"fe",  -- 0x010c: beq $t4, $zero, -2
		x"8e",x"0d",x"00",x"18",  -- 0x0110: lw $t5, 24($s0)
		x"8e",x"0e",x"00",x"1c",  -- 0x0114: lw $t6, 28($s0)
		x"ae",x"4d",x"00",x"00",  -- 0x0118: sw $t5, 0($s2)
		x"ae",x"4e",x"00",x"04",  -- 0x011c: sw $t6, 4($s2)
		x"22",x"52",x"00",x"08",  -- 0x0120: addi $s2, $s2, 8
		x"20",x"13",x"01",x"00",  -- 0x0124: addi $s3, $zero, 256
		x"12",x"72",x"00",x"16",  -- 0x0128: beq $s3, $s2, 22
		x"8e",x"74",x"00",x"00",  -- 0x012c: lw $s4, 0($s3)
		x"20",x"15",x"00",x"01",  -- 0x0130: addi $s5, $zero, 1
		x"20",x"16",x"00",x"04",  -- 0x0134: addi $s6, $zero, 4
		x"20",x"08",x"00",x"00",  -- 0x0138: addi $t0, $zero, 0
		x"20",x"09",x"00",x"01",  -- 0x013c: addi $t1, $zero, 1
		x"20",x"0a",x"00",x"08",  -- 0x0140: addi $t2, $zero, 8
		x"02",x"95",x"58",x"24",  -- 0x0144: and $t3, $s4, $s5
		x"11",x"60",x"00",x"01",  -- 0x0148: beq $t3, $zero, 1
		x"01",x"09",x"40",x"20",  -- 0x014c: add $t0, $t0, $t1
		x"02",x"b5",x"a8",x"20",  -- 0x0150: add $s5, $s5, $s5
		x"01",x"29",x"48",x"20",  -- 0x0154: add $t1, $t1, $t1
		x"21",x"4a",x"ff",x"ff",  -- 0x0158: addi $t2, $t2, -1
		x"11",x"40",x"00",x"01",  -- 0x015c: beq $t2, $zero, 1
		x"08",x"00",x"00",x"51",  -- 0x0160: j 0x00000144
		x"8e",x"2c",x"00",x"08",  -- 0x0164: lw $t4, 8($s1)
		x"11",x"80",x"ff",x"fe",  -- 0x0168: beq $t4, $zero, -2
		x"ae",x"28",x"00",x"0c",  -- 0x016c: sw $t0, 12($s1)
		x"22",x"d6",x"ff",x"ff",  -- 0x0170: addi $s6, $s6, -1
		x"12",x"c0",x"00",x"01",  -- 0x0174: beq $s6, $zero, 1
		x"08",x"00",x"00",x"4e",  -- 0x0178: j 0x00000138
		x"22",x"73",x"00",x"04",  -- 0x017c: addi $s3, $s3, 4
		x"08",x"00",x"00",x"4a",  -- 0x0180: j 0x00000128
		x"08",x"00",x"00",x"61",  -- 0x0184: j 0x00000184

	others=> x"00");

begin

	process(dir)
	begin
		instr(31 downto 24)<=code(conv_integer(dir));
		instr(23 downto 16)<=code(conv_integer(dir)+1);
		instr(15 downto 8)<= code(conv_integer(dir)+2);
		instr(7 downto 0)<=code(conv_integer(dir)+3);
	end process;

end Behavioral;
