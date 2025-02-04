----------------------------------------------------------------------------------
-- Sebastian Merk
----------------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE work.const_pckg.ALL;
ENTITY alu_src IS

     --alu_data_in_a is always the first operator 
     --for sll and srl a is the number and b is the shift ammount
     --for not operation only input a is relevant

     PORT (
          clk : IN STD_LOGIC;
          --operation sent by the decoder
          alu_op : IN STD_LOGIC_VECTOR(3 DOWNTO 0);
          --first data input
          alu_data_in_a : IN STD_LOGIC_VECTOR(15 DOWNTO 0);
          --second data input
          alu_data_in_b : IN STD_LOGIC_VECTOR(15 DOWNTO 0);
          --data output
          alu_data_out : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);
          --flags: zero, negative, overflow
          alu_flags : OUT STD_LOGIC_VECTOR(1 DOWNTO 0)
     );
END alu_src;

ARCHITECTURE Behavioral OF alu_src IS
     --a signal is used to store the result, as flags need to be calculated and inout statements arent best practice
     SIGNAL alu_acc : STD_LOGIC_VECTOR(15 DOWNTO 0) := (OTHERS => '0');

BEGIN
     PROCESS (clk) -- AZMI : needed to make alu clock sensitive for pipelining
     BEGIN
        IF RISING_EDGE(clk) then
          -- calculate alu_data_out
          CASE alu_op IS
               WHEN ALU_OP_NOP =>
                    --used if no operation is needed, mainly in pipelining or if program is done
                    alu_acc <= (OTHERS => 'Z'); -- AZMI : changed to high impedamce : END AZMI
               WHEN ALU_OP_ADD =>
                    --converts logic vector to signed, adds them and converts them back
                    alu_acc <= STD_LOGIC_VECTOR(signed(alu_data_in_a) + signed(alu_data_in_b));
               WHEN ALU_OP_SUB =>
                    --converts logic vector to signed, subtracts them and converts them back
                    alu_acc <= STD_LOGIC_VECTOR(signed(alu_data_in_a) - signed(alu_data_in_b));
               --perform basic bitwise logic operation
               WHEN ALU_OP_OR =>
                    alu_acc <= alu_data_in_a OR alu_data_in_b;
               WHEN ALU_OP_XOR =>
                    alu_acc <= alu_data_in_a XOR alu_data_in_b;
               WHEN ALU_OP_AND =>
                    alu_acc <= alu_data_in_a AND alu_data_in_b;
               WHEN ALU_OP_NOT =>
                    alu_acc <= NOT alu_data_in_a;
               --signed input will perform arithmetic shift which is not wanted
               WHEN ALU_OP_SLL =>
                    --uses the standart logical left shift operation: shift_left(value: unsingned, shift_amount: integer)
                    alu_acc <= STD_LOGIC_VECTOR(shift_left(unsigned(alu_data_in_a), to_integer(signed(alu_data_in_b))));
               WHEN ALU_OP_SRL =>
                    --uses the standart logical right shift operation: shift_right(value: insingned, shift_amount: integer)
                    alu_acc <= STD_LOGIC_VECTOR(shift_right(unsigned(alu_data_in_a), to_integer(signed(alu_data_in_b))));
               --others shouldnt exist so error
               WHEN OTHERS =>
                    alu_acc <= (OTHERS => 'X'); -- AZMI : changed to error : END AZMI
          END CASE;
        END IF;
     END PROCESS; 

     -- AZMI: moved flag logics out of the process and implemented it without using if statements :END AZMI    
     --zero flag is set if alu acc is 0
     alu_flags(Z_FLAG) <= '1' WHEN alu_acc = x"0000" ELSE
     '0';
     
     --negative flag is set to the first MSB of alu acc
     alu_flags(N_FLAG) <= alu_acc(15);
     
     --put the result on the output
     alu_data_out <= alu_acc; -- AZMI : moved this outside of the process :END AZMI
END Behavioral;