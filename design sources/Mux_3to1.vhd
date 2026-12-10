library ieee;
use ieee.std_logic_1164.all;

entity Mux_3to1 is
    port (
        muxIn0      :in std_logic_vector(31 downto 0);
        muxIn1      :in std_logic_vector(31 downto 0);
        muxIn2      :in std_logic_vector(31 downto 0);
        selector    :in std_logic_vector(1 downto 0);
        muxOut      :out std_logic_vector(31 downto 0)
    );
end entity Mux_3to1;

architecture arch_Mux_3to1 of Mux_3to1 is
    signal selected : std_logic_vector(31 downto 0);
begin
    process( muxIn0, muxIn1, muxIn2, selector )
    begin
        case selector is
            when "00" => selected <= muxIn0;
            when "01" => selected <= muxIn1;
            when "10" => selected <= muxIn2;
            when others => selected <= muxIn0;
        end case;
    end process;

    muxOut <= selected;

end architecture arch_Mux_3to1;
