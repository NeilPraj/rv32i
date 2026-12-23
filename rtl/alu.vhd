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
    signal shift_operand : std_logic_vector(4 downto 0); 
begin
    op_sel : process(all)
    begin
        shift_operand <= i_opB(4 downto 0); 
        case i_alu_op is
            when ALU_ADD => o_res <= std_logic_vector(signed(i_opA) + signed(i_opB));
            when ALU_SUB => o_res <= std_logic_vector(signed(i_opA) - signed(i_opB));
            when ALU_SLL => o_res <= std_logic_vector(shift_left(unsigned(i_opA), to_integer(unsigned(shift_operand)))); 
            when ALU_SLT => if signed(i_opA) < signed(i_opB) then 
                o_res <= x"00000001";
            else 
                o_res <= (others => '0');
            end if; 
            when ALU_SLTU => if unsigned(i_opA) < unsigned(i_opB) then
                o_res <= x"00000001";
            else
                o_res <= (others => '0');
            end if;
            when ALU_XOR => o_res <= i_opA xor i_opB; 
            when ALU_SRL => o_res <= std_logic_vector(shift_right(unsigned(i_opA), to_integer(unsigned(shift_operand)))); 
            when ALU_SRA => o_res <= std_logic_vector(shift_right(signed(i_opA), to_integer(unsigned(shift_operand)))); 
            when ALU_OR  => o_res <= i_opA or i_opB; 
            when ALU_AND => o_res <= i_opA and i_opb; 
            when others => o_res <= (others => '0'); 
        end case; 
    end process op_sel; 
end architecture rtl; 
