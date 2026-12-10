library ieee;
use ieee.std_logic_1164.all;   

entity ex_mem is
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
end entity ex_mem;

architecture arch_ex_mem of ex_mem is		   
begin	
	process(clk)
	begin
		if rising_edge(clk) then 	
			if rst = '0' then
				PC_mem_out <= X"00000000"; 
				result_mem_out <= X"00000000"; 
				regData2_mem_out <= X"00000000"; 
				product_mem_out <= X"00000000"; 
				toRegister_mem_out <= "000";
				memWrite_mem_out <= '0';
				writeReg_mem_out <= '0';
				StoreSel_mem_out <= '0';
				MuxCctrl_mem_out <= '0';
				destinyReg_mem_out <= "00000";
				else
				if enable = '1' then	
					PC_mem_out <= PC_ex_in;							  
					result_mem_out <= result_ex_in;
					regData2_mem_out <= regData2_ex_in;
					product_mem_out <= product_ex_in;
					toRegister_mem_out <= toRegister_ex_in;
					memWrite_mem_out <= memWrite_ex_in;
					writeReg_mem_out <= writeReg_ex_in;
					StoreSel_mem_out <= StoreSel_ex_in;
					MuxCctrl_mem_out <= MuxCctrl_ex_in;
					destinyReg_mem_out <= destinyReg_ex_in;
						end if;
				end if;		
		end if;
	end process;

end architecture arch_ex_mem;
