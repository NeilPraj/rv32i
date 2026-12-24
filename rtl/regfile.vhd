library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all; 

entity regfile is
    port(
        i_clk : in std_logic; 
        i_ra1 : in std_logic_vector(4 downto 0);
        i_ra2 : in std_logic_vector(4 downto 0); 
        i_wren : in std_logic;
        i_wraddr : in std_logic_vector(4 downto 0);
        i_wrdata : in std_logic_vector(31 downto 0); 
        
        o_rd1 : out std_logic_vector(31 downto 0);
        o_rd2 : out std_logic_vector(31 downto 0)
        );
end entity regfile; 

architecture rtl of regfile is
    type mem_array is array (0 to 31) of std_logic_vector(31 downto 0); 
    signal regs : mem_array := (others => (others => '0')); 
    
begin
    write : process(i_clk)
    begin
        if rising_edge(i_clk) then
            if i_wren = '1' then
                regs(to_integer(unsigned(i_wraddr))) <= i_wrdata; 
                if unsigned(i_wraddr) = 0 then 
                    regs(0) <= (others => '0');
                end if; 
            end if;  
        end if; 
    end process write; 

    o_rd1 <= regs(to_integer(unsigned(i_ra1))); 
    o_rd2 <= regs(to_integer(unsigned(i_ra2))); 

end architecture rtl; 
