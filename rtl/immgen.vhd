library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.rv32i_pkg.all; 

entity immgen is 
    port(
        i_instr : in std_logic_vector(31 downto 0);
        i_instr_type : in std_logic_vector(2 downto 0);
        o_imm : out std_logic_vector(31 downto 0)
    );
end entity immgen;

architecture rtl of immgen is
begin
    gen_imm : process(all)
    begin
        case i_instr_type is
            when IMM_I => o_imm <= std_logic_vector(resize(signed(i_instr(31 downto 20)),32));  
            when IMM_S => o_imm <= std_logic_vector(resize(signed(i_instr(31 downto 25) & i_instr(11 downto 7)),32));
            when IMM_U => o_imm <= std_logic_vector(i_instr(31 downto 12) & x"000"); 
            when IMM_B => o_imm <= std_logic_vector(resize(signed(i_instr(31) & i_instr(7) & i_instr(30 downto 25) & i_instr(11 downto 8) & "0"), 32)); 
            when IMM_J => o_imm <= std_logic_vector(resize(signed(i_instr(31) & i_instr(19 downto 12) & i_instr(20) & i_instr(30 downto 21) & "0"),32));
            when others => o_imm <= (others => '0'); 
        end case; 

    end process gen_imm;
    --i_type_shifted <= resize(shift_right(signed(i_instr), 20), 12); 
    --o_imm <= std_logic_vector(resize(i_type_shifted, 32)); 

end architecture rtl; 
