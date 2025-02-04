 
----------------------------------------------------------------------------------
-- Azmi Beyrouti --
----------------------------------------------------------------------------------
LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE work.const_pckg.ALL;

ENTITY decoder_src IS
    Port(
        clk             : in STD_LOGIC;
        instr           : in STD_LOGIC_VECTOR(15 downto 0);  -- 16-Bit Instruction from Instruction Memory
        opcode_out      : out STD_LOGIC_VECTOR(4 downto 0);

        -- Outputs to Alu
        alu_op_out          : out STD_LOGIC_VECTOR(3 downto 0); 
        immediate_val       : OUT STD_LOGIC_VECTOR(15 downto 0); 
        
        -- Outputs to Register File
        read_select_A   : out STD_LOGIC_VECTOR(2 downto 0);  -- Register Source 1 for ALU
        read_select_B   : out STD_LOGIC_VECTOR(2 downto 0);  -- Register Source 2 for ALU
        write_select    : out STD_LOGIC_VECTOR(2 downto 0);  -- Register Destination for ALU result
        
        end_program : out STD_LOGIC
    );
END decoder_src;

ARCHITECTURE Behavioral OF decoder_src IS
    SIGNAL opcode : std_logic_vector(4 downto 0) := (OTHERS => '0');
    SIGNAL imm : STD_LOGIC_VECTOR(15 DOWNTO 0) := (OTHERS => 'Z');
    SIGNAL rd_add : STD_LOGIC_VECTOR(2 DOWNTO 0) := "000";
    SIGNAL ra_add : STD_LOGIC_VECTOR(2 DOWNTO 0) := "000";
    SIGNAL rb_add : STD_LOGIC_VECTOR(2 DOWNTO 0) := "ZZZ"; -- AZMI : Updated initial values

BEGIN

    PROCESS (clk)
    BEGIN
        IF rising_edge(clk) THEN
                -- Decode based on the instruction Format
                case instr(15 downto 11) is
                    -- Register Instructions 
                    when OPCODE_ADD | OPCODE_SUB | OPCODE_OR | OPCODE_XOR | OPCODE_AND | OPCODE_NOT | OPCODE_SLL | OPCODE_SRL | OPCODE_SLT  =>
                    rd_add <= instr(10 DOWNTO 8);
                    ra_add <= instr(7 DOWNTO 5);
                    rb_add <= instr(4 DOWNTO 2);
                    imm <= (OTHERS => 'Z');
        
                    -- BEQ, BNE & SW INSTRUCTIONS
                    when  OPCODE_BEQ | OPCODE_BNE | OPCODE_SW  => 
                    rd_add <= (OTHERS => 'Z');
                    ra_add <= instr(7 DOWNTO 5);
                    rb_add <= instr(10 DOWNTO 8);
                    imm <= x"00" & "000" & instr(4 DOWNTO 0); -- AZMI : fixed immediate bit mapping
                    
                    -- lw 
                    when OPCODE_LW  =>
                    rd_add <= instr(10 DOWNTO 8);
                    ra_add <= instr(7 DOWNTO 5);
                    rb_add <= (OTHERS => 'Z');
                    imm <= x"00" & "000" & instr(4 DOWNTO 0);
        
                    -- Immediate Instruction
                    when others  => 
                    rd_add <= instr(10 DOWNTO 8);
                    ra_add <= instr(10 DOWNTO 8);
                    rb_add <= (OTHERS => 'Z');
                    imm <= x"00" & instr(7 DOWNTO 0);

                end case;
                    opcode <= instr(15 downto 11);
                    opcode_out <= instr(15 DOWNTO 11); -- AZMI : put this inside the process so it updates on rising_edge
            END IF;
    END PROCESS;

    immediate_val <= imm;
    write_select <= rd_add; 
    read_select_A <= ra_add;
    read_select_B <= rb_add;

    end_program <= '1' when opcode = OPCODE_END else '0';

    -- Azmi : moved output logic outside the process
    WITH opcode SELECT
        alu_op_out <= alu_op_ADD WHEN OPCODE_ADD | OPCODE_LW | OPCODE_SW | OPCODE_ADDI,
        alu_op_SUB WHEN OPCODE_SUB | OPCODE_BEQ | OPCODE_BNE | OPCODE_SUBI | OPCODE_SLT,
        alu_op_AND WHEN OPCODE_AND,
        alu_op_OR  WHEN OPCODE_OR,
        alu_op_XOR WHEN OPCODE_XOR,
        alu_op_NOT WHEN OPCODE_NOT,
        alu_op_SRL WHEN OPCODE_SRL,
        alu_op_SLL WHEN OPCODE_SLL,
        alu_op_NOP WHEN OPCODE_NOP,
        "XXXX" WHEN OTHERS;

END Behavioral;