library ieee;
use ieee.std_logic_1164.all;
use ieee.NUMERIC_STD.all;

entity counter_up_unsigned is 
    port(
        i_clk : in std_logic;
        i_rst : in std_logic;
        o_cnt : out std_logic_vector(31 downto 0)
    );
end entity;

architecture behavior of counter_up_unsigned is
    signal cnt_sig : unsigned(31 downto 0);
begin
    count_up : process(i_clk)
    begin
        if rising_edge(i_clk) then
            if i_rst = '0' then 
                cnt_sig <= (others => '0'); 
            else
                cnt_sig <= cnt_sig + 1;
            end if; 
        end if; 
    end process; 

    o_cnt <= std_logic_vector(cnt_sig);  
end architecture behavior;
