library ieee;
use ieee.std_logic_1164.all;   

entity id_ex is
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
end entity id_ex;

architecture arch_id_ex of id_ex is		   
begin	
	process(clk)
	begin
		if rising_edge(clk) then 	
			if rst = '0' then
            	PC_ex_out <= X"00000000"; 
				readData1_ex_out <= X"00000000"; 
				readData2_ex_out <= X"00000000"; 
				immidiate_ex_out <= X"00000000"; 
				toRegister_ex_out <= "000";
				memWrite_ex_out <= '0';
				writeReg_ex_out <= '0';
				MulOp_ex_out <= '0';
				ALUOp_ex_out <= "000";
				ALUSrc_ex_out <= '0';
				StoreSel_ex_out <= '0';
				MuxCctrl_ex_out <= '0';
				sourceReg1_ex_out <= "00000";
				sourceReg2_ex_out <= "00000";
				destinyReg_ex_out <= "00000";
        		else
				if enable = '1' then	
					PC_ex_out <= PC_id_in;  								  
					readData1_ex_out <= readData1_id_in;
					readData2_ex_out <= readData2_id_in;
					immidiate_ex_out <= immidiate_id_in;
					toRegister_ex_out <= toRegister_id_in;
					memWrite_ex_out <= memWrite_id_in;
					writeReg_ex_out <= writeReg_id_in;
					MulOp_ex_out <= MulOp_id_in;
					ALUOp_ex_out <= ALUOp_id_in;
					ALUSrc_ex_out <= ALUSrc_id_in;
					StoreSel_ex_out <= StoreSel_id_in;
					MuxCctrl_ex_out <= MuxCctrl_id_in;
					sourceReg1_ex_out <= sourceReg1_id_in;
					sourceReg2_ex_out <= sourceReg2_id_in;
					destinyReg_ex_out <= destinyReg_id_in;
						end if;
				end if;		
		end if;
    end process;

end architecture arch_id_ex;		   