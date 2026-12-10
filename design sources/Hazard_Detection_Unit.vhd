library ieee;
use ieee.std_logic_1164.all;

entity Hazard_Detection_Unit is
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
end entity Hazard_Detection_Unit;

architecture arch_Hazard_Detection_Unit of Hazard_Detection_Unit is
    signal hazard_detected : std_logic;
    signal bneData1        : std_logic_vector(31 downto 0);
    signal bneData2        : std_logic_vector(31 downto 0);
begin

    process(writeReg_mem, writeReg_wb, destinyReg_mem, destinyReg_wb, sourceReg1_id, fwdData_mem, fwdData_wb, readData1_id)
    begin
        if (writeReg_mem = '1' and destinyReg_mem /= "00000" and destinyReg_mem = sourceReg1_id) then
            bneData1 <= fwdData_mem;
        elsif (writeReg_wb = '1' and destinyReg_wb /= "00000" and destinyReg_wb = sourceReg1_id) then
            bneData1 <= fwdData_wb;
        else
            bneData1 <= readData1_id;
        end if;
    end process;

    process(writeReg_mem, writeReg_wb, destinyReg_mem, destinyReg_wb, sourceReg2_id, fwdData_mem, fwdData_wb, readData2_id)
    begin
        if (writeReg_mem = '1' and destinyReg_mem /= "00000" and destinyReg_mem = sourceReg2_id) then
            bneData2 <= fwdData_mem;
        elsif (writeReg_wb = '1' and destinyReg_wb /= "00000" and destinyReg_wb = sourceReg2_id) then
            bneData2 <= fwdData_wb;
        else
            bneData2 <= readData2_id;
        end if;
    end process;

    process(Branch_id, bneData1, bneData2)
    begin
        if (Branch_id = '1' and bneData1 /= bneData2) then
            hazard_detected <= '1';
        else
            hazard_detected <= '0';
        end if;
    end process;

    if_flush <= hazard_detected;
    PCSrc    <= hazard_detected;

end architecture arch_Hazard_Detection_Unit;