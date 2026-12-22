library ieee; 
use ieee.std_logic_1164.all; 
use work.rv32i_pkg.all; 

entity alu is
    port(
        i_opA : in std_logic_vector(31 downto 0); 
        i_opB : in std_logic_vector(31 downto 0);
        i_sel : in std_logic_vector(3 downto 0);
        o_res : out std_logic_vector(31 downto 0)
    ); 
end entity; 

architecture rtl of alu is
begin
    op_sel : process(all)
    begin
        case i_sel is
            when ALU_ADD => o_res := i_opA + i_opB; 
            when ALU_SUB => o_res := i_opA - i_opB; 
        end case; 
    end process op_sel; 
end architecture rtl; 
