--------------------------------------------------------------------------------------
-- AZMI BEYROUTI --
-- This is the top module of my pipelined version of the CPU. 
-- Here, the wiring and control logic takes place.
-- It has Ports to connect to the hardware/real world
--
-- This version supports forwarding.
--
-- Remember to add memory and register objects into the simulation, otherwise they will
-- not be visible
--------------------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

-- include constants file
USE work.const_pckg.ALL;


ENTITY CPU_top_module IS
--------------------------------------------------------------------------------------
-- when wanting to run the program on the fpga board, 
-- uncomment clk_in and choose the clock logic you want to use at the bottom of this file
--------------------------------------------------------------------------------------
    PORT (
--      clk_in      : IN  std_logic;                      -- clk in port
        com_reg_out : OUT STD_LOGIC_VECTOR(15 DOWNTO 0)  -- communication register out
    );
END CPU_top_module;



ARCHITECTURE Behavioral OF CPU_top_module IS

        COMPONENT pc_src IS
        PORT (
            clk                    : IN  STD_LOGIC;
            pc_ld                  : IN  STD_LOGIC;
            pc_in                  : IN  STD_LOGIC_VECTOR(4 DOWNTO 0);
            pc_out                 : OUT STD_LOGIC_VECTOR(15 DOWNTO 0)
        );
    END COMPONENT;

    COMPONENT decoder_src IS
        PORT (
            clk                    : IN  STD_LOGIC;
            instr                  : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
            opcode_out             : OUT STD_LOGIC_VECTOR(4 DOWNTO 0);
            alu_op_out             : OUT STD_LOGIC_VECTOR(3 DOWNTO 0);
            immediate_val          : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);
            read_select_A          : OUT STD_LOGIC_VECTOR(2 DOWNTO 0);
            read_select_B          : OUT STD_LOGIC_VECTOR(2 DOWNTO 0);
            write_select           : OUT STD_LOGIC_VECTOR(2 DOWNTO 0);
            
            end_program            : OUT std_logic
        );
    END COMPONENT;

    COMPONENT regfile_src IS
        PORT (
            clk : IN STD_LOGIC;
            register_read_enable   : IN  STD_LOGIC;
            register_write_enable  : IN  STD_LOGIC;
            register_write_select  : IN  STD_LOGIC_VECTOR(2 DOWNTO 0);
            register_read_select_A : IN  STD_LOGIC_VECTOR(2 DOWNTO 0);
            register_read_select_B : IN  STD_LOGIC_VECTOR(2 DOWNTO 0);
            register_data_in       : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
            register_data_out_A    : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);
            register_data_out_B    : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);
            com_reg_out            : OUT STD_LOGIC_VECTOR(15 DOWNTO 0)
        );
    END COMPONENT;

    COMPONENT alu_src IS
        PORT (
            clk                    : IN  STD_LOGIC;
            alu_data_in_A          : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
            alu_data_in_B          : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
            alu_data_out           : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);
            alu_op                 : IN  STD_LOGIC_VECTOR(3 DOWNTO 0);
            alu_flags              : OUT STD_LOGIC_VECTOR(1 DOWNTO 0)
        );
    END COMPONENT;

    COMPONENT mem_src IS
        PORT (
            clk                    : IN  STD_LOGIC;
            mem_read               : IN  STD_LOGIC;
            mem_write              : IN  STD_LOGIC;
            mem_address            : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
            data_in                : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
            data_out               : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);
            
            instr_add              : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
            instr_out              : OUT STD_LOGIC_VECTOR(15 DOWNTO 0)
        );
    END COMPONENT;

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------
    -- cpu_clk used by all components
    SIGNAL cpu_clk        : STD_LOGIC := '0';

    -- signals used for clk simulation 
    SIGNAL divider_cnt    : INTEGER   := 0;
    CONSTANT clk_period   : TIME      := 20ns;
    
    -- end program signal to halt clock
    SIGNAL end_program      : STD_LOGIC := '0';
--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------
  
    -- enable signals
    signal pc_ld          : std_logic;
    signal pc_out         : std_logic_vector(15 downto 0);
    
    signal reg_read       : std_logic;
    signal reg_write      : std_logic;
    signal reg_write_data : std_logic_vector(15 downto 0);
    
    signal alu_in_B       : std_logic_vector(15 downto 0);
    signal reg_dataA      : std_logic_vector(15 downto 0);
    signal reg_dataB      : std_logic_vector(15 downto 0);

    signal mem_read       : std_logic;
    signal mem_write      : std_logic;
    signal mem_data_out   : STD_LOGIC_VECTOR(15 DOWNTO 0);
    
    -- forwarding indicators
    signal fwA : std_logic_vector(2 downto 0) := "000";
    signal fwB : std_logic_vector(2 downto 0) := "000";

    ----------------------------------------------------------------------------------
    -- pipelining registers --
    ----------------------------------------------------------------------------------
    signal ifid_instr   : STD_LOGIC_VECTOR(15 DOWNTO 0);
   
    signal idrr_opcode  : STD_LOGIC_VECTOR(4  DOWNTO 0);
    signal idrr_aluop   : STD_LOGIC_VECTOR(3  DOWNTO 0);
    signal idrr_writeS  : STD_LOGIC_VECTOR(2  DOWNTO 0);
    signal idrr_readSA  : STD_LOGIC_VECTOR(2  DOWNTO 0);
    signal idrr_readSB  : STD_LOGIC_VECTOR(2  DOWNTO 0);
    signal idrr_imm     : STD_LOGIC_VECTOR(15 DOWNTO 0); 
   
    signal rrex_opcode  : STD_LOGIC_VECTOR(4  DOWNTO 0);
    signal rrex_dataA   : STD_LOGIC_VECTOR(15 DOWNTO 0);
    signal rrex_dataB   : STD_LOGIC_VECTOR(15 DOWNTO 0);
    signal rrex_imm     : STD_LOGIC_VECTOR(15 DOWNTO 0); 
    signal rrex_writeS  : STD_LOGIC_VECTOR(2  DOWNTO 0);
    signal rrex_aluop   : STD_LOGIC_VECTOR(3  DOWNTO 0);
    signal rrex_readSA  : STD_LOGIC_VECTOR(2  DOWNTO 0);
    signal rrex_readSB  : STD_LOGIC_VECTOR(2  DOWNTO 0);
   
    signal exma_opcode  : STD_LOGIC_VECTOR(4  DOWNTO 0);
    signal exma_flags   : STD_LOGIC_VECTOR(1  DOWNTO 0);
    signal exma_alures  : STD_LOGIC_VECTOR(15 DOWNTO 0); 
    signal exma_writeS  : STD_LOGIC_VECTOR(2  DOWNTO 0);
    signal exma_dataB   : STD_LOGIC_VECTOR(15 DOWNTO 0);
    signal exma_imm     : STD_LOGIC_VECTOR(15 DOWNTO 0); 
   
    signal marw_opcode  : STD_LOGIC_VECTOR(4  DOWNTO 0);
    signal marw_alures  : STD_LOGIC_VECTOR(15 DOWNTO 0); 
    signal marw_memdata : STD_LOGIC_VECTOR(15 DOWNTO 0);
    signal marw_writeS  : STD_LOGIC_VECTOR(2  DOWNTO 0);
    signal marw_flags   : STD_LOGIC_VECTOR(1  DOWNTO 0);
   
    signal rwid_opcode  : STD_LOGIC_VECTOR(4  DOWNTO 0);
    signal rwid_writeS  : STD_LOGIC_VECTOR(2  DOWNTO 0);
    signal rwid_alures  : STD_LOGIC_VECTOR(15 DOWNTO 0); 
    signal rwid_memdata : STD_LOGIC_VECTOR(15 DOWNTO 0);
    
BEGIN

    program_counter : pc_src PORT MAP(
        clk                    => cpu_clk,
        pc_ld                  => pc_ld,
        pc_in                  => exma_imm(4 downto 0),
        pc_out                 => pc_out
    );

    decoder : decoder_src PORT MAP(
        clk                    => cpu_clk,
        instr                  => ifid_instr,
        immediate_val          => idrr_imm,
        alu_op_out             => idrr_aluop,
        write_select           => idrr_writeS,
        read_select_A          => idrr_readSA,
        read_select_B          => idrr_readSB,
        opcode_out             => idrr_opcode,
        
        end_program            => end_program
    );

    register_file : regfile_src PORT MAP(
        clk => cpu_clk,
        register_read_enable   => reg_read,
        register_write_enable  => reg_write,
        register_write_select  => marw_writeS,
        register_read_select_A => idrr_readSA,
        register_read_select_B => idrr_readSB,
        register_data_in       => reg_write_data,
        register_data_out_A    => reg_dataA,
        register_data_out_B    => reg_dataB,
        com_reg_out            => com_reg_out
    );

    alu : alu_src PORT MAP(
        clk                    => cpu_clk,
        alu_data_in_A          => rrex_dataA,
        alu_data_in_B          => alu_in_B,
        alu_data_out           => exma_alures,
        alu_op                 => rrex_aluop,
        alu_flags              => exma_flags
    );

    memory : mem_src PORT MAP(
        clk                    => cpu_clk,
        mem_read               => mem_read,
        mem_write              => mem_write,
        mem_address            => exma_alures,
        data_in                => exma_dataB,
        data_out               => marw_memdata,
        
        instr_add              => pc_out,
        instr_out              => ifid_instr
    );


    ----------------------------------------------------------------------------------
    -- pipelining --
    ----------------------------------------------------------------------------------
    data_propagation : process(cpu_clk) 
    begin
    -- propagate important data through the Pipelining Registers on each rising edge
        if rising_edge(cpu_clk) then
            rwid_opcode <= marw_opcode;
            marw_opcode <= exma_opcode;
            exma_opcode <= rrex_opcode;
            rrex_opcode <= idrr_opcode;
            
            rwid_writeS <= marw_writeS;
            marw_writeS <= exma_writeS;
            exma_writeS <= rrex_writeS;
            rrex_writeS <= idrr_WriteS;
            
            exma_imm    <= rrex_imm;
            rrex_imm    <= idrr_imm;
            
            rwid_alures <= marw_alures;
            marw_alures <= exma_alures;

            rrex_readSA <= idrr_readSA;
            rrex_readSB <= idrr_readSB;
            
            rrex_aluop  <= idrr_aluop;
            
            exma_dataB  <= rrex_dataB; 
            
            marw_flags  <= exma_flags;
        end if;
    end process;
    
    
----------------------------------------------------------------------------------
-- control signal/multiplexer/forwarding logic --
----------------------------------------------------------------------------------

    ------------------------------------------------------------------------------ 
    -- control signals -----------------------------------------------------------
    
    -- register file --
    -- reg_read has to be set when idrr_opcode is not OPCODE_NOP
    reg_read <= '1' WHEN idrr_opcode /= OPCODE_NOP 
    AND idrr_opcode /= "UUUUU" AND idrr_opcode /= "XXXXX"
    ELSE '0';
    
    -- reg_write hast to be set when marw_opcode is not OPCODE_NOP and OPCODE_SW    
    reg_write <= '1' WHEN marw_opcode /= OPCODE_NOP AND marw_opcode /= OPCODE_SW
    AND marw_opcode /= "UUUUU" AND marw_opcode /= "XXXXX"
    ELSE '0';
    
    
    -- program counter --
    -- pc_ld depending on the type of branch instruction ind exma_opcode and the Z_FLAG
    pc_ld <= '1' WHEN ((exma_opcode = OPCODE_BEQ AND exma_flags(Z_FLAG) = '1') OR (exma_opcode = OPCODE_BNE AND exma_flags(Z_FLAG) = '0')) 
    ELSE '0';
    
    
    -- memory --
    -- set mem_read when exma_opcode is OPCODE_LW
    mem_read <= '1' WHEN exma_opcode = OPCODE_LW ELSE '0';
    
    -- set mem_write when exma_opcode is OPCODE_SW
    mem_write <= '1' WHEN exma_opcode = OPCODE_SW ELSE '0';


    ------------------------------------------------------------------------------ 
    -- multiplexer logic ----------------------------------------------------------- 

    -- alu input --
    -- set as rrex_imm when opcode uses immediate value
    alu_in_B <= rrex_imm WHEN rrex_opcode = OPCODE_ADDI OR rrex_opcode = OPCODE_SUBI OR rrex_opcode = OPCODE_SW OR rrex_opcode = OPCODE_SW
    ELSE rrex_dataB;    
    
    -- register write input --
    -- use data depending on the opcode
    reg_write_data <= marw_memdata WHEN marw_opcode = OPCODE_LW 
    ELSE x"000" & "000" & marw_flags(N_FLAG) WHEN marw_opcode = OPCODE_SLT 
    ELSE marw_alures;
    
    ------------------------------------------------------------------------------ 
    -- forwarding logic ----------------------------------------------------------
    -- compare the read select adresses with each pipeline register write select address
    -- identify which data needs to be forwarded
    fwA <= "001" WHEN exma_writeS = rrex_readSA AND exma_opcode /= OPCODE_NOP AND exma_opcode /= OPCODE_LW 
      ELSE "010" WHEN marw_writeS = rrex_readSA AND marw_opcode /= OPCODE_NOP AND marw_opcode /= OPCODE_LW
      ELSE "101" WHEN marw_writeS = rrex_readSA AND marw_opcode /= OPCODE_NOP
      ELSE "011" WHEN rwid_writeS = rrex_readSA AND rwid_opcode /= OPCODE_NOP AND rwid_opcode /= OPCODE_LW
      ELSE "100" WHEN rwid_writeS = rrex_readSA AND rwid_opcode /= OPCODE_NOP
      ELSE "000";
    fwB <= "001" WHEN exma_writeS = rrex_readSB AND exma_opcode /= OPCODE_NOP AND exma_opcode /= OPCODE_LW 
      ELSE "010" WHEN marw_writeS = rrex_readSB AND marw_opcode /= OPCODE_NOP AND marw_opcode /= OPCODE_LW
      ELSE "101" WHEN marw_writeS = rrex_readSB AND marw_opcode /= OPCODE_NOP
      ELSE "011" WHEN rwid_writeS = rrex_readSB AND rwid_opcode /= OPCODE_NOP AND rwid_opcode /= OPCODE_LW
      ELSE "100" WHEN rwid_writeS = rrex_readSB AND rwid_opcode /= OPCODE_NOP
      ELSE "000";
    
    -- forward the correct data based
    rrex_dataA <= rwid_memdata WHEN fwA = "100" ELSE marw_memdata WHEN fwA = "101" ELSE marw_alures WHEN fwA = "010" 
    ELSE exma_alures WHEN fwA = "001" ELSE rwid_alures WHEN fwA = "011" ELSE reg_dataA;
    rrex_dataB <= rwid_memdata WHEN fwB = "100" ELSE marw_memdata WHEN fwB = "101" ELSE marw_alures WHEN fwB = "010" 
    ELSE exma_alures WHEN fwB = "001" ELSE rwid_alures WHEN fwB = "011" ELSE reg_dataB;


--------------------------------------------------------------------------------------
-- clock Logic --
    -- uncomment the clock you want to use. comment the others.
    -- Use the internal clock divider when using hardware and the internal 100MHz 
    -- clock of the FPGA.
    -- 
    -- Use the external arduino clock when using hardware and a low frequency external
    -- clock (specify pin in the xdc file)
    --
    -- Use the simulation clk for simulation
--------------------------------------------------------------------------------------

    -- internal clock divider--
    -- this is used to half the internal clk frequency of 100MHz to 50 MHz in order to
    -- meet timing constraints
--    process(clk_in)
--    begin
--    if rising_edge(clk_in) then
--        if end_programm /= '1' then
--            if divider_cnt = 1 then
--                cpu_clk <= not cpu_clk;  -- Toggles every 2nd clock cycle
--                divider_cnt <= 0;
--            else
--                divider_cnt <= divider_cnt + 1;
--            end if;
--        else 
--            cpu_clk <= '0';
--        end if;    
--    end if;
--    end process;


    -- external arduino clock
    -- this is used when connecting an external clock like in the schematic in our powerpoint
    -- keep clock low when end_program is set
--  cpu_clk <= clk_in WHEN end_program /= '1' ELSE '0';


--------------------------------------------------------------------------------------
-- simulation --
--------------------------------------------------------------------------------------  
    -- simulation clk
    -- keep clock low when end_program is set
    simulation : PROCESS
    BEGIN
        IF end_program /= '1' THEN
            WAIT FOR clk_period/2;
            cpu_clk <= NOT cpu_clk;
        ELSE
            cpu_clk <= '0';
        END IF;
    END PROCESS;

END Behavioral;