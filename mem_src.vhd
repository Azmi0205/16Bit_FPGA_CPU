----------------------------------------------------------------------------------
-- AZMI BEYROUTI --  
---------------------------------------------------------------------------------- 

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

-- include the constant file 
USE work.const_pckg.ALL;


ENTITY mem_src IS
    PORT (
        clk         : IN  STD_LOGIC;                     -- clk input
        mem_read    : IN  STD_LOGIC;                     -- read enable signal
        mem_write   : IN  STD_LOGIC;                     -- write enable signal
        mem_address : IN  STD_LOGIC_VECTOR(15 DOWNTO 0); -- memory location address (used for indexing array)
        data_in     : IN  STD_LOGIC_VECTOR(15 DOWNTO 0); -- input data that is to be written
        data_out    : OUT STD_LOGIC_VECTOR(15 DOWNTO 0); -- output port for reading data
        
        -- signals added to use in pipelining
        -- needed because otherwise data_out can be used by two instructions at the same time
        instr_add   : IN  STD_LOGIC_VECTOR(15 DOWNTO 0); -- instruction location address
        instr_out   : OUT STD_LOGIC_VECTOR(15 DOWNTO 0)  -- instruction output
    );
END mem_src;


ARCHITECTURE Behavioral OF mem_src IS
    -- we use an array of std logic vectors as our memory
    -- define the type
    TYPE typeDef_memory IS ARRAY (NATURAL RANGE <>) OF STD_LOGIC_VECTOR (15 DOWNTO 0);
    
    -- create a signal of our type
    SIGNAL memory : typeDef_memory(MEM_SIZE - 1 DOWNTO 0) := (
    -- now we can write a program by initializing the array 
    
-- Example program : Fibonacci Sequence Calculator
-- This Program calculates the first n values of the fibonacci sequence and
-- stores them into memory starting at address 100
-- !Pipeline Hazard: can not read from the destination register after a LW instruction
-- => Add a NOP or reorde instructions.
        -- initialization of the program
        0  => OPCODE_ADDI & REG_R1  & "00010100",              -- n
        1  => OPCODE_ADDI & REG_COM & "00000001",              --fib(1)        
        2  => OPCODE_ADDI & REG_R2  & "00000000",              --fib(0)        
        3  => OPCODE_ADDI & REG_R3  & "01100100",              --memAdd        
        4  => OPCODE_ADD  & REG_R4  & REG_R1  & REG_R3 & "00", --endAdd
        5  => OPCODE_SW   & REG_COM & REG_R3  & "00000",       --store fib(1)
        -- loop
        6  => OPCODE_ADDI & REG_R3  & "00000001",              -- increase memAdd
        7  => OPCODE_ADD  & REG_T1  & REG_COM & REG_0  & "00", -- move fib(i-1)
        8  => OPCODE_ADD  & REG_COM & REG_COM & REG_R2 & "00", -- compute fib(i)
        9  => OPCODE_SW   & REG_COM & REG_R3  & "00000",       -- store fib(i)
        10 => OPCODE_ADD  & REG_R2  & REG_T1  & REG_0  & "00", -- update fib(i-1)
        11 => OPCODE_BNE  & REG_R4  & REG_R3  & "11011",       -- branch
        -- 4 NOP's should be added after branches because otherwise the program would
        -- keep running before the branch is decided (in pipelining)
        12 => OPCODE_NOP & "00000000000",
        13 => OPCODE_NOP & "00000000000",
        14 => OPCODE_NOP & "00000000000",
        15 => OPCODE_NOP & "00000000000",
        16 => OPCODE_LW & REG_R1 & REG_R4 & "00000",
        -- 3 NOP's should be added below the last instruction because otherwise the program
        -- would end before the data is written back (in pipelining)
        17 => OPCODE_NOP & "00000000000",
        18 => OPCODE_NOP & "00000000000",
        19 => OPCODE_NOP & "00000000000",



----------------------------------------------------------------------------------
-- Example program : HW demonstration counter
-- This Program is just a counter that counts up REG_COM register indefinetly
--       0 => OPCODE_ADDI & REG_COM & "00000001",
--       1 => OPCODE_BEQ  & REG_0   & REG_0 & "11111",
--       2 => OPCODE_END  & "00000000000",
----------------------------------------------------------------------------------
        
        -- initialize all the other std_logic_vectors with the END-Instruction
        OTHERS => OPCODE_END & "UUUUUUUUUUU"
  );
  
  
BEGIN
    PROCESS (clk) -- the Process shall only trigger when the clk input changes
    BEGIN
        IF rising_edge(clk) THEN -- the Process shall only do something on the rising edge
            -- output the current instruction on each rising edge
            instr_out <= memory(TO_INTEGER(unsigned(instr_add)));
            
            -- read a value from memory when mem_read is set
            IF mem_read = '1' THEN
                -- output the memory values in the location/array index specified by mem_address
                -- since mem_address is a std_logic_vector, we need to typecast it
                data_out <= memory(TO_INTEGER(UNSIGNED(mem_address)));
        
            -- write a value to memory when mem_write is set
            ELSIF mem_write = '1' THEN
                -- write data_in to the memory array
                memory(TO_INTEGER(UNSIGNED(mem_address))) <= data_in;        
            END IF;
        END IF;
    END PROCESS;


END Behavioral;