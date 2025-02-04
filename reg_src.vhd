------------------------------------------------------------------------------------
-- SEBASTIAN MERK --
------------------------------------------------------------------------------------  
LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE work.const_pckg.ALL;

ENTITY regfile_src IS
    PORT (
        clk : IN STD_LOGIC; -- AZMI : added clk
        register_read_select_A : IN STD_LOGIC_VECTOR(2 DOWNTO 0);
        register_read_select_B : IN STD_LOGIC_VECTOR(2 DOWNTO 0);
        register_write_select : IN STD_LOGIC_VECTOR(2 DOWNTO 0);
        register_write_enable : IN STD_LOGIC;
        register_read_enable : IN STD_LOGIC;
        register_data_out_A : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);
        register_data_out_B : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);
        register_data_in : IN STD_LOGIC_VECTOR(15 DOWNTO 0);
        com_reg_out : OUT STD_LOGIC_VECTOR(15 DOWNTO 0)
    );

END regfile_src;

ARCHITECTURE Behavioral OF regfile_src IS
    TYPE reg_array IS ARRAY(0 TO 7) OF STD_LOGIC_VECTOR(15 DOWNTO 0);
    SIGNAL registers : reg_array := (OTHERS => x"0000");
    SIGNAL register_data_A : STD_LOGIC_VECTOR(15 DOWNTO 0) := (OTHERS => '0'); -- AZMI : added signals to have defined initial values
    SIGNAL register_data_B : STD_LOGIC_VECTOR(15 DOWNTO 0) := (OTHERS => '0'); -- :END AZMI

BEGIN

    PROCESS (clk) -- AZMI : changed sensitivity list to only inclue clk : END AZMI
    BEGIN

        IF rising_edge(clk) THEN -- AZMI : added rising edge detection : END AZMI       
            --when read enable
            IF register_read_enable = '1' THEN
                register_data_A <= registers(to_integer(unsigned(register_read_select_A)));
                register_data_B <= registers(to_integer(unsigned(register_read_select_B)));
                
                --always output zero for zero register, even if there was a wrong write access to it
                IF register_read_select_A = REG_0 then 
                    register_data_A <= (OTHERS => '0');
                END IF;
                IF register_read_select_B = REG_0 then 
                    register_data_B <= (OTHERS => '0');     
                END IF;        
            END IF;

            --when write enable
            IF register_write_enable = '1' THEN
                IF register_write_select = REG_0 THEN -- AZMI : make error obvious if try to write to REG_0 :END AZMI
                    registers(to_integer(unsigned(register_write_select))) <= (OTHERS => 'X');
                ELSE
                    registers(to_integer(unsigned(register_write_select))) <= register_data_in;
                END IF;
            END IF;
        END IF;
    END PROCESS;
    
    -- Azmi : put output assignment outside of process
    register_data_out_A <= register_data_A;
    register_data_out_b <= register_data_b;
    
    com_reg_out <= registers(to_integer(unsigned(REG_COM)));

END Behavioral;