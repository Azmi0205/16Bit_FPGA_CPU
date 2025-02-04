----------------------------------------------------------------------------------
-- Azmi Beyrouti --
-- This file is used to create constants and defines
-- this makes writing and understanding the code a lot easier
----------------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;

PACKAGE const_pckg IS
    ------------------------------------------------------------------------------
    CONSTANT MEM_SIZE    : INTEGER := 128; -- MAX_SIZE = 65.536 (16 bit adress range)
    
    CONSTANT Z_FLAG      : INTEGER := 0;
    CONSTANT N_FLAG      : INTEGER := 1;
    
    CONSTANT FETCH       : INTEGER := 0;
    CONSTANT DECODE      : INTEGER := 1;
    CONSTANT REGREAD     : INTEGER := 2;
    CONSTANT ALUEX       : INTEGER := 3;
    CONSTANT MEMACC      : INTEGER := 4;
    CONSTANT WRITEB      : INTEGER := 5;

    ------------------------------------------------------------------------------
    CONSTANT OPCODE_NOP  : STD_LOGIC_VECTOR(4 DOWNTO 0) := "00000";
    CONSTANT OPCODE_ADD  : STD_LOGIC_VECTOR(4 DOWNTO 0) := "00001";
    CONSTANT OPCODE_SUB  : STD_LOGIC_VECTOR(4 DOWNTO 0) := "00010";
    CONSTANT OPCODE_OR   : STD_LOGIC_VECTOR(4 DOWNTO 0) := "00011";
    CONSTANT OPCODE_XOR  : STD_LOGIC_VECTOR(4 DOWNTO 0) := "00100";
    CONSTANT OPCODE_AND  : STD_LOGIC_VECTOR(4 DOWNTO 0) := "00101";
    CONSTANT OPCODE_NOT  : STD_LOGIC_VECTOR(4 DOWNTO 0) := "00110";
    CONSTANT OPCODE_SLL  : STD_LOGIC_VECTOR(4 DOWNTO 0) := "00111";
    CONSTANT OPCODE_SRL  : STD_LOGIC_VECTOR(4 DOWNTO 0) := "01000";
    CONSTANT OPCODE_SLT  : STD_LOGIC_VECTOR(4 DOWNTO 0) := "01001";

    CONSTANT OPCODE_BEQ  : STD_LOGIC_VECTOR(4 DOWNTO 0) := "01010";
    CONSTANT OPCODE_BNE  : STD_LOGIC_VECTOR(4 DOWNTO 0) := "01011";
    CONSTANT OPCODE_LW   : STD_LOGIC_VECTOR(4 DOWNTO 0) := "01100";
    CONSTANT OPCODE_SW   : STD_LOGIC_VECTOR(4 DOWNTO 0) := "01101";
    
    CONSTANT OPCODE_ADDI : STD_LOGIC_VECTOR(4 DOWNTO 0) := "01110";
    CONSTANT OPCODE_SUBI : STD_LOGIC_VECTOR(4 DOWNTO 0) := "01111";
    
    CONSTANT OPCODE_END  : STD_LOGIC_VECTOR(4 downto 0) := "10000";
    ------------------------------------------------------------------------------
    CONSTANT REG_0       : STD_LOGIC_VECTOR(2 DOWNTO 0) := "000";
    CONSTANT REG_r1      : STD_LOGIC_VECTOR(2 DOWNTO 0) := "001";
    CONSTANT REG_r2      : STD_LOGIC_VECTOR(2 DOWNTO 0) := "010";
    CONSTANT REG_r3      : STD_LOGIC_VECTOR(2 DOWNTO 0) := "011";
    CONSTANT REG_r4      : STD_LOGIC_VECTOR(2 DOWNTO 0) := "100";
    CONSTANT REG_t1      : STD_LOGIC_VECTOR(2 DOWNTO 0) := "101";
    CONSTANT REG_t2      : STD_LOGIC_VECTOR(2 DOWNTO 0) := "110";
    CONSTANT REG_com     : STD_LOGIC_VECTOR(2 DOWNTO 0) := "111";
    ------------------------------------------------------------------------------
    CONSTANT ALU_OP_ADD  : STD_LOGIC_VECTOR(3 DOWNTO 0) := "0000";
    CONSTANT ALU_OP_SUB  : STD_LOGIC_VECTOR(3 DOWNTO 0) := "0001";
    CONSTANT ALU_OP_OR   : STD_LOGIC_VECTOR(3 DOWNTO 0) := "0010";
    CONSTANT ALU_OP_XOR  : STD_LOGIC_VECTOR(3 DOWNTO 0) := "0011";
    CONSTANT ALU_OP_AND  : STD_LOGIC_VECTOR(3 DOWNTO 0) := "0100";
    CONSTANT ALU_OP_NOT  : STD_LOGIC_VECTOR(3 DOWNTO 0) := "0101";
    CONSTANT ALU_OP_SLL  : STD_LOGIC_VECTOR(3 DOWNTO 0) := "0110";
    CONSTANT ALU_OP_SRL  : STD_LOGIC_VECTOR(3 DOWNTO 0) := "0111";
    CONSTANT ALU_OP_LW   : STD_LOGIC_VECTOR(3 DOWNTO 0) := "1000";
    CONSTANT ALU_OP_SW   : STD_LOGIC_VECTOR(3 DOWNTO 0) := "1001";
    CONSTANT ALU_OP_NOP  : STD_LOGIC_VECTOR(3 DOWNTO 0) := "1111";
    ------------------------------------------------------------------------------
END const_pckg;