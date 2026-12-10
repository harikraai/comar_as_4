library ieee;
use ieee.std_logic_1164.all;   

entity mem_wb is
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
end entity mem_wb;

architecture arch_mem_wb of mem_wb is		   
begin	
	process(clk)
	begin
		if rising_edge(clk) then 	
			if rst = '0' then
				PC_wb_out <= X"00000000"; 
				result_wb_out <= X"00000000"; 
				dataOut_wb_out <= X"00000000"; 
				product_wb_out <= X"00000000"; 
				toRegister_wb_out <= "000";
				writeReg_wb_out <= '0';
				destinyReg_wb_out <= "00000";
				else
				if enable = '1' then	
					PC_wb_out <= PC_mem_in;
					result_wb_out <= result_mem_in;  								  
					dataOut_wb_out <= dataOut_mem_in;
					product_wb_out <= product_mem_in;
					toRegister_wb_out <= toRegister_mem_in;
					writeReg_wb_out <= writeReg_mem_in;
					destinyReg_wb_out <= destinyReg_mem_in;
						end if;
				end if;		
		end if;
	end process;

end architecture arch_mem_wb;
