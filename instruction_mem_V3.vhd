-- if you like to program your own code, just use following website to translate the instruction
-- https://luplab.gitlab.io/rvcodecjs/ 	 	  
-- this site DOES not work for branching!!	
--	https://venus.cs61c.org/ does work!

---- In this file the instruction are hardcoded
---- During the course it showed that this should be saved into SRAM, but to make it easier we hardcode it here

library ieee;
use ieee.std_logic_1164.all;
use IEEE.numeric_std.all;
use ieee.std_logic_unsigned.all;

entity Instruction_Mem is
    port (
        Address     :in std_logic_vector(15 downto 0);
        instruction :out std_logic_vector(31 downto 0) 
    );
end entity Instruction_Mem;

architecture arch_Instruction_Mem of Instruction_Mem is
    
    type ROM_ARRAY is array (0 to 65535) of std_logic_vector(7 downto 0);      --declaring size of memory. 128 elements of 32 bits
    constant ROM : ROM_ARRAY := (  
		X"00",X"00",X"00",X"93",  --addi x1, x0, 0 #i = 0                                PC 00
		X"01",X"40",X"02",X"13",  --addi x4, x0, 20 #matrix 1 ==> 20 elements            PC 04
		X"00",X"F0",X"02",X"93",  --addi x5, x0, 15 #matrix 2 ==> 15 elements            PC 08
		X"00",X"20",X"0F",X"93",  --addi x31, x0, 2 #shift for word address              PC 0C
		
		
		
		------ loopm1
		X"01",X"F0",X"91",X"33",  --sll x2, x1, x31 #i --> word address  (no SSLI)       PC 10
		X"00",X"10",X"80",X"93",  --addi x1,x1,1 #i+1                                    PC 14
		X"00",X"11",X"20",X"23",  --sw x1, 0(x2)                                         PC 18
		X"FE",X"12",X"1A",X"E3",  --bne x4, x1, loop_m1                                  PC 1C
		X"00",X"00",X"03",X"93",  --addi x7, x0, 0 #j                                    PC 20
		------ loop m2
		X"01",X"F0",X"91",X"33",  --sll x2, x1, x31 #i --> word address  (no SSLI)       PC 24
		X"00",X"10",X"80",X"93",  -- addi x1, x1, 1  #i = i+1                            PC 28
		X"40",X"72",X"84",X"33",  -- sub x8, x5, x7                                      PC 2C
		X"00",X"13",X"83",X"93",  -- addi x7, x7, 1  #j=j+1                              PC 30
		X"00",X"81",X"20",X"23",  -- sw x8, 0(x2)                                        PC 34
		X"FE",X"72",X"96",X"E3",  -- bne x5, x7, loop_m2                                 PC 38
		
		X"00",X"04",X"84",X"93",  --addi x9, x9, 0                                       PC 3C
		X"00",X"15",X"05",X"13",  --addi x10, x10, 1                                     PC 40
-- Memory layout of the matrices (all elements are 32-bit words, byte addresses, 4 bytes per element):
--   I (4x5) row-major    : I[b][c] at x20 + 4*(5*b+c)   b=0..3, c=0..4   (x20 = 0)
--   W (5x3) column-major : W[c][k] at x21 + 4*(5*k+c)   c=0..4, k=0..2   (x21 = 80)
--   O (4x3) row-major    : O[b][k] at x22 + 4*(3*b+k)   b=0..3, k=0..2   (x22 = 140)
-- Reference results: O[0][0] = 185 at byte address 140; O[3][2] = 260 at byte address 184 (= 140 + 4*11).
		X"00",X"00",X"0A",X"13",  --addi x20, x0, 0 #I input address starting point      PC 44
		X"05",X"00",X"0A",X"93",  --addi x21, x0, 80 #W input address starting point     PC 48 
		X"08",X"C0",X"0B",X"13",  --addi x22, x0, 140 #O output address starting point     PC 4C
		X"00",X"50",X"02",X"13",  --addi x4, x0, 5 C loop size                           PC 50             
		X"00",X"30",X"02",X"93",  --addi x5, x0, 3 K loop size                           PC 54
		X"00",X"40",X"05",X"93",  --addi x11, x0, 4 B loop size                          PC 58
		X"00",X"00",X"0B",X"93",  --addi x23, x0, 0 C loop index starts with 0           PC 5C
		X"00",X"00",X"0C",X"13",  --addi x24, x0, 0  K loop index starts with 0          PC 60
		X"00",X"00",X"0C",X"93",  --addi x25, x0, 0  B loop index starts with 0          PC 64
		X"00",X"00",X"05",X"13",  --addi x10, x0, 0  #acc result                         PC 68
		X"00",X"10",X"0D",X"93",   --addi x27, x0, 1  ##program start                    PC 6C
		----- START COUNTING CYCLES FROM HERE -----------
		--- INSERT YOUR CODE HERE
		X"00", X"10", X"06", X"13",  -- addi x12, x0, 1
		X"00", X"F0", X"06", X"93",  -- addi x13, x0, 15
		X"00", X"06", X"87", X"93",  -- addi x15, x13, 0
		-- 1 b, 1 k (O[0][0])
		X"00", X"16", X"08", X"13",  -- addi x16, x12, 1
		X"FF", X"F7", X"88", X"93",  -- addi x17, x15, -1
		X"00", X"26", X"09", X"13",  -- addi x18, x12, 2
		X"FF", X"E7", X"89", X"93",  -- addi x19, x15, -2
		X"00", X"36", X"0E", X"13",  -- addi x28, x12, 3
		X"FF", X"D7", X"8E", X"93",  -- addi x29, x15, -3
		X"00", X"46", X"0F", X"13",  -- addi x30, x12, 4
		X"FF", X"C7", X"8F", X"93",  -- addi x31, x15, -4
		X"02", X"F6", X"03", X"33",  -- mul  x6, x12, x15
		X"03", X"18", X"03", X"B3",  -- mul  x7, x16, x17
		X"03", X"39", X"04", X"33",  -- mul  x8, x18, x19
		X"03", X"DE", X"04", X"B3",  -- mul  x9, x28, x29
		X"03", X"FF", X"05", X"33",  -- mul  x10, x30, x31
		X"00", X"73", X"03", X"33",  -- add  x6, x6, x7
		X"00", X"94", X"04", X"33",  -- add  x8, x8, x9
		X"00", X"65", X"05", X"33",  -- add  x10, x10, x6
		X"00", X"85", X"05", X"33",  -- add  x10, x10, x8
		X"00", X"AB", X"20", X"23",  -- sw   x10, 0(x22)
		X"FF", X"B7", X"87", X"93",  -- addi x15, x15, -5
		-- 1 b, 2 k (O[0][1])
		X"00", X"16", X"08", X"13",  -- addi x16, x12, 1
		X"FF", X"F7", X"88", X"93",  -- addi x17, x15, -1
		X"00", X"26", X"09", X"13",  -- addi x18, x12, 2
		X"FF", X"E7", X"89", X"93",  -- addi x19, x15, -2
		X"00", X"36", X"0E", X"13",  -- addi x28, x12, 3
		X"FF", X"D7", X"8E", X"93",  -- addi x29, x15, -3
		X"00", X"46", X"0F", X"13",  -- addi x30, x12, 4
		X"FF", X"C7", X"8F", X"93",  -- addi x31, x15, -4
		X"02", X"F6", X"03", X"33",  -- mul  x6, x12, x15
		X"03", X"18", X"03", X"B3",  -- mul  x7, x16, x17
		X"03", X"39", X"04", X"33",  -- mul  x8, x18, x19
		X"03", X"DE", X"04", X"B3",  -- mul  x9, x28, x29
		X"03", X"FF", X"05", X"33",  -- mul  x10, x30, x31
		X"00", X"73", X"03", X"33",  -- add  x6, x6, x7
		X"00", X"94", X"04", X"33",  -- add  x8, x8, x9
		X"00", X"65", X"05", X"33",  -- add  x10, x10, x6
		X"00", X"85", X"05", X"33",  -- add  x10, x10, x8
		X"00", X"AB", X"22", X"23",  -- sw   x10, 4(x22)
		X"FF", X"B7", X"87", X"93",  -- addi x15, x15, -5
		-- 1 b, 3 k (O[0][2])
		X"00", X"16", X"08", X"13",  -- addi x16, x12, 1
		X"FF", X"F7", X"88", X"93",  -- addi x17, x15, -1
		X"00", X"26", X"09", X"13",  -- addi x18, x12, 2
		X"FF", X"E7", X"89", X"93",  -- addi x19, x15, -2
		X"00", X"36", X"0E", X"13",  -- addi x28, x12, 3
		X"FF", X"D7", X"8E", X"93",  -- addi x29, x15, -3
		X"00", X"46", X"0F", X"13",  -- addi x30, x12, 4
		X"FF", X"C7", X"8F", X"93",  -- addi x31, x15, -4
		X"02", X"F6", X"03", X"33",  -- mul  x6, x12, x15
		X"03", X"18", X"03", X"B3",  -- mul  x7, x16, x17
		X"03", X"39", X"04", X"33",  -- mul  x8, x18, x19
		X"03", X"DE", X"04", X"B3",  -- mul  x9, x28, x29
		X"03", X"FF", X"05", X"33",  -- mul  x10, x30, x31
		X"00", X"73", X"03", X"33",  -- add  x6, x6, x7
		X"00", X"94", X"04", X"33",  -- add  x8, x8, x9
		X"00", X"65", X"05", X"33",  -- add  x10, x10, x6
		X"00", X"85", X"05", X"33",  -- add  x10, x10, x8
		X"00", X"AB", X"24", X"23",  -- sw   x10, 8(x22)
		X"FF", X"B7", X"87", X"93",  -- addi x15, x15, -5
		-- 2 b, 1 k (O[1][0])
		X"00", X"06", X"87", X"93",  -- addi x15, x13, 0
		X"00", X"56", X"06", X"13",  -- addi x12, x12, 5
		X"00", X"16", X"08", X"13",  -- addi x16, x12, 1
		X"FF", X"F7", X"88", X"93",  -- addi x17, x15, -1
		X"00", X"26", X"09", X"13",  -- addi x18, x12, 2
		X"FF", X"E7", X"89", X"93",  -- addi x19, x15, -2
		X"00", X"36", X"0E", X"13",  -- addi x28, x12, 3
		X"FF", X"D7", X"8E", X"93",  -- addi x29, x15, -3
		X"00", X"46", X"0F", X"13",  -- addi x30, x12, 4
		X"FF", X"C7", X"8F", X"93",  -- addi x31, x15, -4
		X"02", X"F6", X"03", X"33",  -- mul  x6, x12, x15
		X"03", X"18", X"03", X"B3",  -- mul  x7, x16, x17
		X"03", X"39", X"04", X"33",  -- mul  x8, x18, x19
		X"03", X"DE", X"04", X"B3",  -- mul  x9, x28, x29
		X"03", X"FF", X"05", X"33",  -- mul  x10, x30, x31
		X"00", X"73", X"03", X"33",  -- add  x6, x6, x7
		X"00", X"94", X"04", X"33",  -- add  x8, x8, x9
		X"00", X"65", X"05", X"33",  -- add  x10, x10, x6
		X"00", X"85", X"05", X"33",  -- add  x10, x10, x8
		X"00", X"AB", X"26", X"23",  -- sw   x10, 12(x22)
		X"FF", X"B7", X"87", X"93",  -- addi x15, x15, -5
		-- 2 b, 2 k (O[1][1])
		X"00", X"16", X"08", X"13",  -- addi x16, x12, 1
		X"FF", X"F7", X"88", X"93",  -- addi x17, x15, -1
		X"00", X"26", X"09", X"13",  -- addi x18, x12, 2
		X"FF", X"E7", X"89", X"93",  -- addi x19, x15, -2
		X"00", X"36", X"0E", X"13",  -- addi x28, x12, 3
		X"FF", X"D7", X"8E", X"93",  -- addi x29, x15, -3
		X"00", X"46", X"0F", X"13",  -- addi x30, x12, 4
		X"FF", X"C7", X"8F", X"93",  -- addi x31, x15, -4
		X"02", X"F6", X"03", X"33",  -- mul  x6, x12, x15
		X"03", X"18", X"03", X"B3",  -- mul  x7, x16, x17
		X"03", X"39", X"04", X"33",  -- mul  x8, x18, x19
		X"03", X"DE", X"04", X"B3",  -- mul  x9, x28, x29
		X"03", X"FF", X"05", X"33",  -- mul  x10, x30, x31
		X"00", X"73", X"03", X"33",  -- add  x6, x6, x7
		X"00", X"94", X"04", X"33",  -- add  x8, x8, x9
		X"00", X"65", X"05", X"33",  -- add  x10, x10, x6
		X"00", X"85", X"05", X"33",  -- add  x10, x10, x8
		X"00", X"AB", X"28", X"23",  -- sw   x10, 16(x22)
		X"FF", X"B7", X"87", X"93",  -- addi x15, x15, -5
		-- 2 b, 3 k (O[1][2])
		X"00", X"16", X"08", X"13",  -- addi x16, x12, 1
		X"FF", X"F7", X"88", X"93",  -- addi x17, x15, -1
		X"00", X"26", X"09", X"13",  -- addi x18, x12, 2
		X"FF", X"E7", X"89", X"93",  -- addi x19, x15, -2
		X"00", X"36", X"0E", X"13",  -- addi x28, x12, 3
		X"FF", X"D7", X"8E", X"93",  -- addi x29, x15, -3
		X"00", X"46", X"0F", X"13",  -- addi x30, x12, 4
		X"FF", X"C7", X"8F", X"93",  -- addi x31, x15, -4
		X"02", X"F6", X"03", X"33",  -- mul  x6, x12, x15
		X"03", X"18", X"03", X"B3",  -- mul  x7, x16, x17
		X"03", X"39", X"04", X"33",  -- mul  x8, x18, x19
		X"03", X"DE", X"04", X"B3",  -- mul  x9, x28, x29
		X"03", X"FF", X"05", X"33",  -- mul  x10, x30, x31
		X"00", X"73", X"03", X"33",  -- add  x6, x6, x7
		X"00", X"94", X"04", X"33",  -- add  x8, x8, x9
		X"00", X"65", X"05", X"33",  -- add  x10, x10, x6
		X"00", X"85", X"05", X"33",  -- add  x10, x10, x8
		X"00", X"AB", X"2A", X"23",  -- sw   x10, 20(x22)
		X"FF", X"B7", X"87", X"93",  -- addi x15, x15, -5
		-- 3 b, 1 k (O[2][0])
		X"00", X"06", X"87", X"93",  -- addi x15, x13, 0
		X"00", X"56", X"06", X"13",  -- addi x12, x12, 5
		X"00", X"16", X"08", X"13",  -- addi x16, x12, 1
		X"FF", X"F7", X"88", X"93",  -- addi x17, x15, -1
		X"00", X"26", X"09", X"13",  -- addi x18, x12, 2
		X"FF", X"E7", X"89", X"93",  -- addi x19, x15, -2
		X"00", X"36", X"0E", X"13",  -- addi x28, x12, 3
		X"FF", X"D7", X"8E", X"93",  -- addi x29, x15, -3
		X"00", X"46", X"0F", X"13",  -- addi x30, x12, 4
		X"FF", X"C7", X"8F", X"93",  -- addi x31, x15, -4
		X"02", X"F6", X"03", X"33",  -- mul  x6, x12, x15
		X"03", X"18", X"03", X"B3",  -- mul  x7, x16, x17
		X"03", X"39", X"04", X"33",  -- mul  x8, x18, x19
		X"03", X"DE", X"04", X"B3",  -- mul  x9, x28, x29
		X"03", X"FF", X"05", X"33",  -- mul  x10, x30, x31
		X"00", X"73", X"03", X"33",  -- add  x6, x6, x7
		X"00", X"94", X"04", X"33",  -- add  x8, x8, x9
		X"00", X"65", X"05", X"33",  -- add  x10, x10, x6
		X"00", X"85", X"05", X"33",  -- add  x10, x10, x8
		X"00", X"AB", X"2C", X"23",  -- sw   x10, 24(x22)
		X"FF", X"B7", X"87", X"93",  -- addi x15, x15, -5
		-- 3 b, 2 k (O[2][1])
		X"00", X"16", X"08", X"13",  -- addi x16, x12, 1
		X"FF", X"F7", X"88", X"93",  -- addi x17, x15, -1
		X"00", X"26", X"09", X"13",  -- addi x18, x12, 2
		X"FF", X"E7", X"89", X"93",  -- addi x19, x15, -2
		X"00", X"36", X"0E", X"13",  -- addi x28, x12, 3
		X"FF", X"D7", X"8E", X"93",  -- addi x29, x15, -3
		X"00", X"46", X"0F", X"13",  -- addi x30, x12, 4
		X"FF", X"C7", X"8F", X"93",  -- addi x31, x15, -4
		X"02", X"F6", X"03", X"33",  -- mul  x6, x12, x15
		X"03", X"18", X"03", X"B3",  -- mul  x7, x16, x17
		X"03", X"39", X"04", X"33",  -- mul  x8, x18, x19
		X"03", X"DE", X"04", X"B3",  -- mul  x9, x28, x29
		X"03", X"FF", X"05", X"33",  -- mul  x10, x30, x31
		X"00", X"73", X"03", X"33",  -- add  x6, x6, x7
		X"00", X"94", X"04", X"33",  -- add  x8, x8, x9
		X"00", X"65", X"05", X"33",  -- add  x10, x10, x6
		X"00", X"85", X"05", X"33",  -- add  x10, x10, x8
		X"00", X"AB", X"2E", X"23",  -- sw   x10, 28(x22)
		X"FF", X"B7", X"87", X"93",  -- addi x15, x15, -5
		-- 3 b, 3 k (O[2][2])
		X"00", X"16", X"08", X"13",  -- addi x16, x12, 1
		X"FF", X"F7", X"88", X"93",  -- addi x17, x15, -1
		X"00", X"26", X"09", X"13",  -- addi x18, x12, 2
		X"FF", X"E7", X"89", X"93",  -- addi x19, x15, -2
		X"00", X"36", X"0E", X"13",  -- addi x28, x12, 3
		X"FF", X"D7", X"8E", X"93",  -- addi x29, x15, -3
		X"00", X"46", X"0F", X"13",  -- addi x30, x12, 4
		X"FF", X"C7", X"8F", X"93",  -- addi x31, x15, -4
		X"02", X"F6", X"03", X"33",  -- mul  x6, x12, x15
		X"03", X"18", X"03", X"B3",  -- mul  x7, x16, x17
		X"03", X"39", X"04", X"33",  -- mul  x8, x18, x19
		X"03", X"DE", X"04", X"B3",  -- mul  x9, x28, x29
		X"03", X"FF", X"05", X"33",  -- mul  x10, x30, x31
		X"00", X"73", X"03", X"33",  -- add  x6, x6, x7
		X"00", X"94", X"04", X"33",  -- add  x8, x8, x9
		X"00", X"65", X"05", X"33",  -- add  x10, x10, x6
		X"00", X"85", X"05", X"33",  -- add  x10, x10, x8
		X"02", X"AB", X"20", X"23",  -- sw   x10, 32(x22)
		X"FF", X"B7", X"87", X"93",  -- addi x15, x15, -5
		-- 4 b, 1 k (O[3][0])
		X"00", X"06", X"87", X"93",  -- addi x15, x13, 0
		X"00", X"56", X"06", X"13",  -- addi x12, x12, 5
		X"00", X"16", X"08", X"13",  -- addi x16, x12, 1
		X"FF", X"F7", X"88", X"93",  -- addi x17, x15, -1
		X"00", X"26", X"09", X"13",  -- addi x18, x12, 2
		X"FF", X"E7", X"89", X"93",  -- addi x19, x15, -2
		X"00", X"36", X"0E", X"13",  -- addi x28, x12, 3
		X"FF", X"D7", X"8E", X"93",  -- addi x29, x15, -3
		X"00", X"46", X"0F", X"13",  -- addi x30, x12, 4
		X"FF", X"C7", X"8F", X"93",  -- addi x31, x15, -4
		X"02", X"F6", X"03", X"33",  -- mul  x6, x12, x15
		X"03", X"18", X"03", X"B3",  -- mul  x7, x16, x17
		X"03", X"39", X"04", X"33",  -- mul  x8, x18, x19
		X"03", X"DE", X"04", X"B3",  -- mul  x9, x28, x29
		X"03", X"FF", X"05", X"33",  -- mul  x10, x30, x31
		X"00", X"73", X"03", X"33",  -- add  x6, x6, x7
		X"00", X"94", X"04", X"33",  -- add  x8, x8, x9
		X"00", X"65", X"05", X"33",  -- add  x10, x10, x6
		X"00", X"85", X"05", X"33",  -- add  x10, x10, x8
		X"02", X"AB", X"22", X"23",  -- sw   x10, 36(x22)
		X"FF", X"B7", X"87", X"93",  -- addi x15, x15, -5
		-- 4 b, 2 k (O[3][1])
		X"00", X"16", X"08", X"13",  -- addi x16, x12, 1
		X"FF", X"F7", X"88", X"93",  -- addi x17, x15, -1
		X"00", X"26", X"09", X"13",  -- addi x18, x12, 2
		X"FF", X"E7", X"89", X"93",  -- addi x19, x15, -2
		X"00", X"36", X"0E", X"13",  -- addi x28, x12, 3
		X"FF", X"D7", X"8E", X"93",  -- addi x29, x15, -3
		X"00", X"46", X"0F", X"13",  -- addi x30, x12, 4
		X"FF", X"C7", X"8F", X"93",  -- addi x31, x15, -4
		X"02", X"F6", X"03", X"33",  -- mul  x6, x12, x15
		X"03", X"18", X"03", X"B3",  -- mul  x7, x16, x17
		X"03", X"39", X"04", X"33",  -- mul  x8, x18, x19
		X"03", X"DE", X"04", X"B3",  -- mul  x9, x28, x29
		X"03", X"FF", X"05", X"33",  -- mul  x10, x30, x31
		X"00", X"73", X"03", X"33",  -- add  x6, x6, x7
		X"00", X"94", X"04", X"33",  -- add  x8, x8, x9
		X"00", X"65", X"05", X"33",  -- add  x10, x10, x6
		X"00", X"85", X"05", X"33",  -- add  x10, x10, x8
		X"02", X"AB", X"24", X"23",  -- sw   x10, 40(x22)
		X"FF", X"B7", X"87", X"93",  -- addi x15, x15, -5
		-- 4 b, 3 k (O[3][2])
		X"00", X"16", X"08", X"13",  -- addi x16, x12, 1
		X"FF", X"F7", X"88", X"93",  -- addi x17, x15, -1
		X"00", X"26", X"09", X"13",  -- addi x18, x12, 2
		X"FF", X"E7", X"89", X"93",  -- addi x19, x15, -2
		X"00", X"36", X"0E", X"13",  -- addi x28, x12, 3
		X"FF", X"D7", X"8E", X"93",  -- addi x29, x15, -3
		X"00", X"46", X"0F", X"13",  -- addi x30, x12, 4
		X"FF", X"C7", X"8F", X"93",  -- addi x31, x15, -4
		X"02", X"F6", X"03", X"33",  -- mul  x6, x12, x15
		X"03", X"18", X"03", X"B3",  -- mul  x7, x16, x17
		X"03", X"39", X"04", X"33",  -- mul  x8, x18, x19
		X"03", X"DE", X"04", X"B3",  -- mul  x9, x28, x29
		X"03", X"FF", X"05", X"33",  -- mul  x10, x30, x31
		X"00", X"73", X"03", X"33",  -- add  x6, x6, x7
		X"00", X"94", X"04", X"33",  -- add  x8, x8, x9
		X"00", X"65", X"05", X"33",  -- add  x10, x10, x6
		X"00", X"85", X"05", X"33",  -- add  x10, x10, x8
		X"02", X"AB", X"26", X"23",  -- sw   x10, 44(x22)
		----- STOP COUNTING CYCLES -----------
		X"00",X"00",X"0D",X"93",   --addi x27, x0, 0  #indication of program end!        PC 
		others => X"00"	
    );
begin
    instruction <= ROM(conv_integer(Address)) & ROM(conv_integer(Address + 1)) &
                   ROM(conv_integer(Address + 2)) & ROM(conv_integer(Address + 3)); 
    --instruction <= ROM(conv_integer(Address + 3)) & ROM(conv_integer(Address + 2))
      --           & ROM(conv_integer(Address + 1)) & ROM(conv_integer(Address));
 

end architecture arch_Instruction_Mem;	
	
	
	 
