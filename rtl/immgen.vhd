library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity immgen is 
    port(
        i_instr : in std_logic_vector(31 downto 0);
        o_imm : out std_logic_vector(31 downto 0)
    );
end entity immgen;

architecture rtl of immgen is
    signal i_type_shifted : signed(11 downto 0); 
begin
    i_type_shifted <= resize(shift_right(signed(i_instr), 20), 12); 
    o_imm <= std_logic_vector(resize(i_type_shifted, 32)); 

end architecture rtl; 
