library ieee;
use ieee.std_logic_1164.all;

entity Forwarding_Unit is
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
end entity Forwarding_Unit;

architecture arch_Forwarding_Unit of Forwarding_Unit is
begin
    process( sourceReg1_ex, sourceReg2_ex, destinyReg_mem, destinyReg_wb, writeReg_mem, writeReg_wb )
    begin
        if (writeReg_mem = '1' and destinyReg_mem /= "00000" and destinyReg_mem = sourceReg1_ex) then
            ForwardA <= "10";
        elsif (writeReg_wb = '1' and destinyReg_wb /= "00000" and destinyReg_wb = sourceReg1_ex) then
            ForwardA <= "01";
        else
            ForwardA <= "00";
        end if;

        if (writeReg_mem = '1' and destinyReg_mem /= "00000" and destinyReg_mem = sourceReg2_ex) then
            ForwardB <= "10";
        elsif (writeReg_wb = '1' and destinyReg_wb /= "00000" and destinyReg_wb = sourceReg2_ex) then
            ForwardB <= "01";
        else
            ForwardB <= "00";
        end if;
    end process;

end architecture arch_Forwarding_Unit;
