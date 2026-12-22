library ieee; 
use ieee.std_logic_1164.all; 
use ieee.numeric_std.all; 
use work.rv32i_pkg.all; 

entity alu is
    port(
        i_opA       : in std_logic_vector(31 downto 0); 
        i_opB       : in std_logic_vector(31 downto 0);
        i_alu_op    : in std_logic_vector(3 downto 0);
        o_res       : out std_logic_vector(31 downto 0)
    ); 
end entity; 

architecture rtl of alu is
begin
    op_sel : process(all)
    begin
        case i_alu_op is
            when ALU_ADD => o_res <= std_logic_vector(signed(i_opA) + signed(i_opB));
            when ALU_SUB => o_res <= std_logic_vector(signed(i_opA) - signed(i_opB));
            when others => o_res <= (others => '0'); 
        end case; 
    end process op_sel; 
end architecture rtl; 
