----------------------------------------------------------------------------------
-- Azmi Beyrouti -- 
---------------------------------------------------------------------------------- 

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
ENTITY pc_src IS
    PORT (
    -- enable signal is not needed in pipelining
    -- pc shall count every rising edge
        clk    : IN  STD_LOGIC;                     -- clk input
        pc_ld  : IN  STD_LOGIC;                     -- enable loading in
        pc_in  : IN  STD_LOGIC_VECTOR(4 DOWNTO 0);  -- pc input (used for adding to the current counter value)
        pc_out : OUT STD_LOGIC_VECTOR(15 DOWNTO 0)  -- pc output; puts out counter signal
    );
END pc_src;

----------------------------------------------------------------------------------

ARCHITECTURE Behavioral OF pc_src IS
    -- internal counter variable
    SIGNAL counter : INTEGER := 0; -- initialized to 0
BEGIN

    PROCESS (clk)                  -- trigger process on change of clk input
    BEGIN
        IF rising_edge(clk) THEN   -- only do something on the rising edge
            -- modify clk when pc_ld is set
            IF pc_ld = '1' THEN
                -- add pc_in to counter, a typecast is needed (pc_in is a vector)
                -- typecast to signed so negative values can be added as well
                -- for example in loops (see memory)
                -- need to substract 4 because pc will be incremented 4 times before
                -- branch takes place
                counter <= counter + to_integer(SIGNED(pc_in)) - 4;
            
            ELSE
            -- increase counter
                counter <= counter + 1;
            END IF;
        END IF;
    END PROCESS;

    -- put counter onto the output
    -- a typecast is needed (pc_out is a vector)
    pc_out <= STD_LOGIC_VECTOR(TO_UNSIGNED(counter, pc_out'length));

END Behavioral;