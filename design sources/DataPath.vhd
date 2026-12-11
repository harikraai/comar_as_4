library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity DataPath is
    port (
        clk         : in std_logic;
        rst         : in std_logic; --reset is button, must be debounced
        ALUMULTIPLIER_result  : out std_logic_vector(31 downto 0);
        enable_if_id : std_logic;
        enable_id_ex : std_logic;
        enable_ex_mem : std_logic;
        enable_mem_wb : std_logic
    );
end entity DataPath;

architecture arch_DataPath of DataPath is

    component PC
        port (
            PCIn    : in std_logic_vector(31 downto 0);
            clk     : in std_logic;
            rst     : in std_logic;                                                     
            PCOut   : out std_logic_vector(31 downto 0)
        );
    end component;

    component Instruction_Mem
        port (
            Address     :in std_logic_vector(15 downto 0);
            instruction :out std_logic_vector(31 downto 0)
        );
    end component;

    component Reg_File
        port (
            clk         :in std_logic;
            writeReg    :in std_logic;                          --signal for write in register
            sourceReg1  :in std_logic_vector(4 downto 0);       --address of rs1
            sourceReg2  :in std_logic_vector(4 downto 0);       --address of rs2
            destinyReg  :in std_logic_vector(4 downto 0);       --address of rd
            data        :in std_logic_vector(31 downto 0);      --Data to be written
            readData1   :out std_logic_vector(31 downto 0);     --data in rs1
            readData2   :out std_logic_vector(31 downto 0)      --data in rs2    
        );
    end component;

    component Mux
        port (
            muxIn0      :in std_logic_vector(31 downto 0);
            muxIn1      :in std_logic_vector(31 downto 0);
            selector    :in std_logic;
            muxOut      :out std_logic_vector(31 downto 0)    
    );
    end component;

    component ALU_RV32
        port (
            operator1   :in std_logic_vector(31 downto 0);
            operator2   :in std_logic_vector(31 downto 0);
            ALUOp       :in std_logic_vector(2 downto 0);
            result_ALU      :out std_logic_vector(31 downto 0)
        );
    end component;

    component Data_Mem
        port (
            clk     :in std_logic;
            writeEn :in std_logic;
            storeByte :in std_logic;                        --'1': SB (only the addressed byte is written), '0': SW (4 bytes)
            Address :in std_logic_vector(7 downto 0);
            dataIn  :in std_logic_vector(31 downto 0);
            dataOut :out std_logic_vector(31 downto 0)
        );
    end component;

    component Immediate_Generator
        port (
            instruction     : in std_logic_vector(31 downto 0);
            immediate       : out std_logic_vector(31 downto 0)
        );
    end component;

    component Mux_Store
        port (
            muxIn0      :in std_logic_vector(31 downto 0);  --SB
            muxIn1      :in std_logic_vector(31 downto 0);  --SW
            selector    :in std_logic;
            muxOut      :out std_logic_vector(31 downto 0)
    );
    end component;

    component Mux_ToRegFile
        generic (
            busWidth    :integer := 32
            --selWidth    :integer := 3
        );
        port (
            muxIn0     :in std_logic_vector(busWidth-1 downto 0);       --register
            muxIn1     :in std_logic_vector(busWidth-1 downto 0);       --LB
            muxIn2     :in std_logic_vector(busWidth-1 downto 0);       --LW
            muxIn3     :in std_logic_vector(busWidth-1 downto 0);       --PC
            muxIn4     :in std_logic_vector(busWidth-1 downto 0);       --mult
            muxIn5     :in std_logic_vector(busWidth-1 downto 0);       --PC+4
            muxIn6     :in std_logic_vector(busWidth-1 downto 0);
            selector   :in std_logic_vector(2 downto 0);       --ToRegister
            muxOut     :out std_logic_vector(busWidth-1 downto 0)
        );
    end component;

    component Control
        port (
            opcode      : in std_logic_vector(6 downto 0);
            funct3      : in std_logic_vector(2 downto 0);
            funct7      : in std_logic_vector(6 downto 0);
            ToRegister  : out std_logic_vector(2 downto 0);
            MemWrite    : out std_logic;
            ALUOp       : out std_logic_vector(2 downto 0);
            StoreSel    : out std_logic;
            ALUSrc      : out std_logic;
            WriteReg    : out std_logic;
            MulOp       : out std_logic;
            MemRead     : out std_logic;
            MuxCctrl    : out std_logic;
            Branch      : out std_logic
        );
    end component;

    component multiplier is
    port (
        operator1   : in std_logic_vector(4 downto 0);
        operator2   : in std_logic_vector(4 downto 0);
        product     : out std_logic_vector(31 downto 0);
        MulOp : in STD_LOGIC
    );
    end component multiplier;	

    component if_id is
        port (
            instruction_if_in   :in std_logic_vector(31 downto 0);
            PC_if_in			:in std_logic_vector(31 downto 0);
            clk					:in std_logic;
            rst					:in std_logic;
            enable				:in std_logic;
            flush				:in std_logic;
            instruction_id_out  :out std_logic_vector(31 downto 0);
            PC_id_out			:out std_logic_vector(31 downto 0) 
        );
    end component if_id;

    component id_ex is
        port (
            PC_id_in   			:in std_logic_vector(31 downto 0);
            readData1_id_in		:in std_logic_vector(31 downto 0);
            readData2_id_in		:in std_logic_vector(31 downto 0);
            immidiate_id_in		:in std_logic_vector(31 downto 0);
            toRegister_id_in	:in std_logic_vector(2 downto 0);
            memWrite_id_in		:in std_logic;
            writeReg_id_in		:in std_logic;
            MulOp_id_in			:in std_logic;
            ALUOp_id_in			:in std_logic_vector(2 downto 0);
            ALUSrc_id_in		:in std_logic;
            StoreSel_id_in		:in std_logic;
            MuxCctrl_id_in		:in std_logic;
            sourceReg1_id_in	:in std_logic_vector(4 downto 0);
            sourceReg2_id_in	:in std_logic_vector(4 downto 0);
            destinyReg_id_in	:in std_logic_vector(4 downto 0);
            clk					:in std_logic;
            rst					:in std_logic;
            enable				:in std_logic;
            PC_ex_out  			:out std_logic_vector(31 downto 0);
            readData1_ex_out	:out std_logic_vector(31 downto 0);
            readData2_ex_out	:out std_logic_vector(31 downto 0);
            immidiate_ex_out	:out std_logic_vector(31 downto 0);
            toRegister_ex_out	:out std_logic_vector(2 downto 0);
            memWrite_ex_out		:out std_logic;
            writeReg_ex_out		:out std_logic;
            MulOp_ex_out		:out std_logic;
            ALUOp_ex_out		:out std_logic_vector(2 downto 0);
            ALUSrc_ex_out		:out std_logic;
            StoreSel_ex_out		:out std_logic;
            MuxCctrl_ex_out		:out std_logic;
            sourceReg1_ex_out	:out std_logic_vector(4 downto 0);
            sourceReg2_ex_out	:out std_logic_vector(4 downto 0);
            destinyReg_ex_out	:out std_logic_vector(4 downto 0)
        );
    end component id_ex;

    component ex_mem is
        port (
            PC_ex_in            :in std_logic_vector(31 downto 0);
            result_ex_in        :in std_logic_vector(31 downto 0);
            regData2_ex_in      :in std_logic_vector(31 downto 0);
            product_ex_in       :in std_logic_vector(31 downto 0);
            toRegister_ex_in    :in std_logic_vector(2 downto 0);
            memWrite_ex_in      :in std_logic;
            writeReg_ex_in      :in std_logic;
            StoreSel_ex_in      :in std_logic;
            MuxCctrl_ex_in      :in std_logic;
            destinyReg_ex_in    :in std_logic_vector(4 downto 0);
            clk                 :in std_logic;
            rst                 :in std_logic;
            enable              :in std_logic;
            PC_mem_out          :out std_logic_vector(31 downto 0);
            result_mem_out      :out std_logic_vector(31 downto 0);
            regData2_mem_out    :out std_logic_vector(31 downto 0);
            product_mem_out     :out std_logic_vector(31 downto 0);
            toRegister_mem_out  :out std_logic_vector(2 downto 0);
            memWrite_mem_out    :out std_logic;
            writeReg_mem_out    :out std_logic;
            StoreSel_mem_out    :out std_logic;
            MuxCctrl_mem_out    :out std_logic;
            destinyReg_mem_out  :out std_logic_vector(4 downto 0)
        );
    end component ex_mem;

    component mem_wb is
        port (
            PC_mem_in           :in std_logic_vector(31 downto 0);
            result_mem_in       :in std_logic_vector(31 downto 0);
            dataOut_mem_in      :in std_logic_vector(31 downto 0);
            product_mem_in      :in std_logic_vector(31 downto 0);
            toRegister_mem_in   :in std_logic_vector(2 downto 0);
            writeReg_mem_in     :in std_logic;
            destinyReg_mem_in   :in std_logic_vector(4 downto 0);
            clk                 :in std_logic;
            rst                 :in std_logic;
            enable              :in std_logic;
            PC_wb_out           :out std_logic_vector(31 downto 0);
            result_wb_out       :out std_logic_vector(31 downto 0);
            dataOut_wb_out      :out std_logic_vector(31 downto 0);
            product_wb_out      :out std_logic_vector(31 downto 0);
            toRegister_wb_out   :out std_logic_vector(2 downto 0);
            writeReg_wb_out     :out std_logic;
            destinyReg_wb_out   :out std_logic_vector(4 downto 0)
        );
    end component mem_wb;

    component Mux_3to1 is
        port (
            muxIn0      :in std_logic_vector(31 downto 0);
            muxIn1      :in std_logic_vector(31 downto 0);
            muxIn2      :in std_logic_vector(31 downto 0);
            selector    :in std_logic_vector(1 downto 0);
            muxOut      :out std_logic_vector(31 downto 0)
        );
    end component Mux_3to1;

    component Forwarding_Unit is
        port (
            sourceReg1_ex       :in std_logic_vector(4 downto 0);
            sourceReg2_ex       :in std_logic_vector(4 downto 0);
            destinyReg_mem      :in std_logic_vector(4 downto 0);
            destinyReg_wb       :in std_logic_vector(4 downto 0);
            writeReg_mem        :in std_logic;
            writeReg_wb         :in std_logic;
            ForwardA            :out std_logic_vector(1 downto 0);
            ForwardB            :out std_logic_vector(1 downto 0)
        );
    end component Forwarding_Unit;

    component Hazard_Detection_Unit is
        port (
            Branch_id           :in std_logic;
            sourceReg1_id       :in std_logic_vector(4 downto 0);
            sourceReg2_id       :in std_logic_vector(4 downto 0);
            readData1_id        :in std_logic_vector(31 downto 0);
            readData2_id        :in std_logic_vector(31 downto 0);
            destinyReg_mem      :in std_logic_vector(4 downto 0);
            destinyReg_wb       :in std_logic_vector(4 downto 0);
            writeReg_mem        :in std_logic;
            writeReg_wb         :in std_logic;
            fwdData_mem         :in std_logic_vector(31 downto 0);
            fwdData_wb          :in std_logic_vector(31 downto 0);
            if_flush            :out std_logic;
            PCSrc               :out std_logic
        );
    end component Hazard_Detection_Unit;


    signal PCOut, PCOutPlus    : std_logic_vector(31 downto 0);    --data out from PC register
    signal instruction          : std_logic_vector(31 downto 0);    --instruction from ROM mem
    signal PCIn                 : std_logic_vector(31 downto 0);    --PC updated
    signal regData1,regData2    : std_logic_vector(31 downto 0);    --data readed from register file
    signal result, dataIn       : std_logic_vector(31 downto 0);    --alu result and data in to memory
    signal product              : std_logic_vector(31 downto 0);    --product
    signal MulOp                : std_logic;                        --signal to select ALU or multiplier
    signal immediate            : std_logic_vector(31 downto 0);    --immediate generated
    signal dataOut              : std_logic_vector(31 downto 0);    --data from memory
    signal memWrite       : std_logic;
    signal StoreSel, ALUSrc     : std_logic;
    signal writeReg, PCSrc      : std_logic;
    signal toRegister, ALUOp : std_logic_vector(2 downto 0);
    signal fwdData_wb           : std_logic_vector(31 downto 0);    --data to be written in register File
    signal op2                  : std_logic_vector(31 downto 0);    --operator for ALU(output from mux)
    signal branchTarget         : std_logic_vector(31 downto 0);    --PC + (immediate << 1): branches and JAL
    signal jalrTarget           : std_logic_vector(31 downto 0);    --(rs1 + immediate) and 0xFFFFFFFE: JALR
    signal newAddress           : std_logic_vector(31 downto 0);    --target of a taken branch/jump
    signal shifted              : std_logic_vector(31 downto 0);
    signal MemRead              : std_logic;
    signal MuxCctrl             : std_logic;
    signal Branch               : std_logic;

    signal instruction_if_in    : std_logic_vector(31 downto 0);
    signal PC_if_in             : std_logic_vector(31 downto 0);
    signal instruction_id_out   : std_logic_vector(31 downto 0);
    signal PC_id_out            : std_logic_vector(31 downto 0);

    signal PCPlus4_ex           : std_logic_vector(31 downto 0); -- pc+4 

    signal PC_id_in             : std_logic_vector(31 downto 0);
    signal readData1_id_in		: std_logic_vector(31 downto 0);
    signal readData2_id_in		: std_logic_vector(31 downto 0);
    signal immidiate_id_in		: std_logic_vector(31 downto 0);
    signal toRegister_id_in     : std_logic_vector(2 downto 0);
    signal memWrite_id_in       : std_logic;
    signal writeReg_id_in       : std_logic;
    signal MulOp_id_in          : std_logic;
    signal ALUOp_id_in          : std_logic_vector(2 downto 0);
    signal ALUSrc_id_in         : std_logic;
    signal StoreSel_id_in       : std_logic;
    signal MuxCctrl_id_in       : std_logic;
    signal sourceReg1_id_in     : std_logic_vector(4 downto 0);
    signal sourceReg2_id_in     : std_logic_vector(4 downto 0);
    signal destinyReg_id_in     : std_logic_vector(4 downto 0);
    signal PC_ex_out            : std_logic_vector(31 downto 0);
    signal readData1_ex_out	    : std_logic_vector(31 downto 0);
    signal readData2_ex_out	    : std_logic_vector(31 downto 0);
    signal immidiate_ex_out	    : std_logic_vector(31 downto 0);
    signal toRegister_ex_out    : std_logic_vector(2 downto 0);
    signal memWrite_ex_out      : std_logic;
    signal writeReg_ex_out      : std_logic;
    signal MulOp_ex_out         : std_logic;
    signal ALUOp_ex_out         : std_logic_vector(2 downto 0);
    signal ALUSrc_ex_out        : std_logic;
    signal StoreSel_ex_out      : std_logic;
    signal MuxCctrl_ex_out      : std_logic;
    signal sourceReg1_ex_out    : std_logic_vector(4 downto 0);
    signal sourceReg2_ex_out    : std_logic_vector(4 downto 0);
    signal destinyReg_ex_out    : std_logic_vector(4 downto 0);

    signal PC_ex_in             : std_logic_vector(31 downto 0);
    signal result_ex_in         : std_logic_vector(31 downto 0);
    signal regData2_ex_in       : std_logic_vector(31 downto 0);
    signal product_ex_in        : std_logic_vector(31 downto 0);
    signal toRegister_ex_in     : std_logic_vector(2 downto 0);
    signal memWrite_ex_in       : std_logic;
    signal writeReg_ex_in       : std_logic;
    signal StoreSel_ex_in       : std_logic;
    signal MuxCctrl_ex_in       : std_logic;
    signal destinyReg_ex_in     : std_logic_vector(4 downto 0);
    signal PC_mem_out           : std_logic_vector(31 downto 0);
    signal result_mem_out       : std_logic_vector(31 downto 0);
    signal regData2_mem_out     : std_logic_vector(31 downto 0);
    signal product_mem_out      : std_logic_vector(31 downto 0);
    signal toRegister_mem_out   : std_logic_vector(2 downto 0);
    signal memWrite_mem_out     : std_logic;
    signal writeReg_mem_out     : std_logic;
    signal StoreSel_mem_out     : std_logic;
    signal MuxCctrl_mem_out     : std_logic;
    signal destinyReg_mem_out   : std_logic_vector(4 downto 0);

    signal PC_mem_in            : std_logic_vector(31 downto 0);
    signal result_mem_in        : std_logic_vector(31 downto 0);
    signal dataOut_mem_in       : std_logic_vector(31 downto 0);
    signal product_mem_in       : std_logic_vector(31 downto 0);
    signal toRegister_mem_in    : std_logic_vector(2 downto 0);
    signal writeReg_mem_in      : std_logic;
    signal destinyReg_mem_in    : std_logic_vector(4 downto 0);
    signal PC_wb_out            : std_logic_vector(31 downto 0);
    signal PCPlus4_wb           : std_logic_vector(31 downto 0);
    signal result_wb_out        : std_logic_vector(31 downto 0);
    signal dataOut_wb_out       : std_logic_vector(31 downto 0);
    signal product_wb_out       : std_logic_vector(31 downto 0);
    signal toRegister_wb_out    : std_logic_vector(2 downto 0);
    signal writeReg_wb_out      : std_logic;
    signal destinyReg_wb_out    : std_logic_vector(4 downto 0);

    signal ForwardA, ForwardB   : std_logic_vector(1 downto 0);
    signal fwdData1, fwdData2   : std_logic_vector(31 downto 0);
    signal fwdData_mem           : std_logic_vector(31 downto 0);

    signal sourceReg1_id               : std_logic_vector(4 downto 0);
    signal sourceReg2_id               : std_logic_vector(4 downto 0);
    signal if_flush                    : std_logic;
begin


    HDU: Hazard_Detection_Unit port map (Branch_id => Branch, sourceReg1_id => instruction_id_out(19 downto 15),
                                         sourceReg2_id => instruction_id_out(24 downto 20), readData1_id => regData1,
                                         readData2_id => regData2, destinyReg_mem => destinyReg_mem_out, destinyReg_wb => destinyReg_wb_out,
                                         writeReg_mem => writeReg_mem_out, writeReg_wb => writeReg_wb_out, fwdData_mem => fwdData_mem,
                                         fwdData_wb => fwdData_wb, if_flush => if_flush, PCSrc => PCSrc);

    if_id_reg: if_id port map (instruction_if_in => instruction, PC_if_in => PCOut, clk => clk, rst => rst, enable => enable_if_id,
                               flush => if_flush, instruction_id_out => instruction_id_out, PC_id_out => PC_id_out);
    
    id_ex_reg: id_ex port map (PC_id_in => PC_id_out, readData1_id_in => regData1, readData2_id_in => regData2,
                                immidiate_id_in => immediate, toRegister_id_in => toRegister,
                                memWrite_id_in => memWrite, writeReg_id_in => writeReg, MulOp_id_in => MulOp,
                                ALUOp_id_in => ALUOp, ALUSrc_id_in => ALUSrc,
                                StoreSel_id_in => StoreSel, MuxCctrl_id_in => MuxCctrl,
                                sourceReg1_id_in => instruction_id_out(19 downto 15),
                                sourceReg2_id_in => instruction_id_out(24 downto 20),
                                destinyReg_id_in => instruction_id_out(11 downto 7),
                                clk => clk, rst => rst, enable => enable_id_ex,
                                PC_ex_out => PC_ex_out, readData1_ex_out => readData1_ex_out,
                                readData2_ex_out => readData2_ex_out, immidiate_ex_out => immidiate_ex_out,
                                toRegister_ex_out => toRegister_ex_out,
                                memWrite_ex_out => memWrite_ex_out, writeReg_ex_out => writeReg_ex_out,
                                MulOp_ex_out => MulOp_ex_out,
                                ALUOp_ex_out => ALUOp_ex_out, ALUSrc_ex_out => ALUSrc_ex_out,
                                StoreSel_ex_out => StoreSel_ex_out, MuxCctrl_ex_out => MuxCctrl_ex_out,
                                sourceReg1_ex_out => sourceReg1_ex_out,
                                sourceReg2_ex_out => sourceReg2_ex_out, destinyReg_ex_out => destinyReg_ex_out);

    ex_mem_reg: ex_mem port map (PC_ex_in => PCPlus4_ex, result_ex_in => result, regData2_ex_in => fwdData2, 
                                    product_ex_in => product, toRegister_ex_in => toRegister_ex_out,
                                    memWrite_ex_in => memWrite_ex_out, writeReg_ex_in => writeReg_ex_out,
                                    StoreSel_ex_in => StoreSel_ex_out, MuxCctrl_ex_in => MuxCctrl_ex_out,
                                    destinyReg_ex_in => destinyReg_ex_out,
                                    clk => clk, rst => rst, enable => enable_ex_mem,
                                    PC_mem_out => PC_mem_out, result_mem_out => result_mem_out,
                                    regData2_mem_out => regData2_mem_out, product_mem_out => product_mem_out,
                                    toRegister_mem_out => toRegister_mem_out, memWrite_mem_out => memWrite_mem_out,
                                    writeReg_mem_out => writeReg_mem_out,
                                    StoreSel_mem_out => StoreSel_mem_out, MuxCctrl_mem_out => MuxCctrl_mem_out,
                                    destinyReg_mem_out => destinyReg_mem_out);

    mem_wb_reg: mem_wb port map (PC_mem_in => PC_mem_out, result_mem_in => result_mem_out, dataOut_mem_in => dataOut, product_mem_in => product_mem_out,
                                    toRegister_mem_in => toRegister_mem_out, writeReg_mem_in => writeReg_mem_out,
                                    destinyReg_mem_in => destinyReg_mem_out,
                                    clk => clk, rst => rst, enable => enable_mem_wb,
                                    PC_wb_out => PC_wb_out, result_wb_out => result_wb_out, dataOut_wb_out => dataOut_wb_out,
                                    product_wb_out => product_wb_out, toRegister_wb_out => toRegister_wb_out,
                                    writeReg_wb_out => writeReg_wb_out, destinyReg_wb_out => destinyReg_wb_out);

    FwdUnit: Forwarding_Unit port map (sourceReg1_ex => sourceReg1_ex_out, sourceReg2_ex => sourceReg2_ex_out,
                                        destinyReg_mem => destinyReg_mem_out, destinyReg_wb => destinyReg_wb_out,
                                        writeReg_mem => writeReg_mem_out, writeReg_wb => writeReg_wb_out,
                                        ForwardA => ForwardA, ForwardB => ForwardB);

    MuxC: Mux port map (muxIn0 => result_mem_out, muxIn1 => product_mem_out, selector => MuxCctrl_mem_out, muxOut => fwdData_mem);

    MuxA: Mux_3to1 port map (muxIn0 => readData1_ex_out, muxIn1 => fwdData_wb, muxIn2 => fwdData_mem, selector => ForwardA, muxOut => fwdData1);

    MuxB: Mux_3to1 port map (muxIn0 => readData2_ex_out, muxIn1 => fwdData_wb, muxIn2 => fwdData_mem, selector => ForwardB, muxOut => fwdData2);

    PCount: PC port map (clk => clk, rst => rst, PCIn => PCIn, PCOut => PCOut);

    ROM: Instruction_Mem port map (Address => PCOut(15 downto 0), instruction => instruction);

    RFILE: Reg_File port map (clk => clk, writeReg => writeReg_wb_out, sourceReg1 => instruction_id_out(19 downto 15),
    sourceReg2 => instruction_id_out(24 downto 20), destinyReg => destinyReg_wb_out, data => fwdData_wb,
    readData1 => regData1, readData2 => regData2);

    Mux0: Mux port map (muxIn0 => immidiate_ex_out, muxIn1 => fwdData2, selector => ALUSrc_ex_out, muxOut => op2);
    
    ALU: ALU_RV32 port map (operator1 => fwdData1, operator2 => op2, ALUOp => ALUOp_ex_out, 
    result_ALU => result);

    RAM: Data_Mem port map (clk => clk, writeEn => memWrite_mem_out, storeByte => StoreSel_mem_out, Address => result_mem_out(7 downto 0), dataIn => regData2_mem_out, dataOut => dataOut);

    MuxReg: Mux_ToRegFile port map (muxIn0 => result_wb_out, muxIn1 => dataOut_wb_out, muxIn2 => dataOut_wb_out, muxIn3 => PC_wb_out,
    muxIn4 => (others => '0'), muxIn5 => PC_wb_out, muxIn6 => product_wb_out, selector => toRegister_wb_out, muxOut => fwdData_wb);

    Ctrl: Control port map (opcode => instruction_id_out(6 downto 0), funct3 => instruction_id_out(14 downto 12), funct7 => instruction_id_out(31 downto 25),
    MemWrite => memWrite, ALUOp => ALUOp, StoreSel => StoreSel, ALUSrc => ALUSrc, 
    WriteReg => WriteReg, ToRegister => toRegister, MulOp => MulOp, MemRead => MemRead,
    MuxCctrl => MuxCctrl, Branch => Branch);

    Mux3: Mux port map (muxIn0 => PCOutPlus, muxIn1 => branchTarget, selector => PCSrc, muxOut => PCIn);
    
    Imm: Immediate_Generator port map (instruction => instruction_id_out, immediate => immediate);

    mul: multiplier port map (
        operator1 => fwdData1(4 downto 0),
        operator2 => fwdData2(4 downto 0),
        product => product,
        MulOp => MulOp_ex_out
    );
    
    PCOutPlus <= PCOut + 4;
    PCPlus4_ex <= PC_ex_out + 4;
    shifted <= immediate(30 downto 0) & '0';
    branchTarget <= PC_id_out + shifted;
    jalrTarget <= result(31 downto 1) & '0';                        --clear bit 0 of rs1 + imm
    
    ALUMULTIPLIER_result <= result;

end architecture arch_DataPath;
