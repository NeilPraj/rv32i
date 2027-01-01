library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity program_counter is 
    port(
        i_clk           : in std_logic;
        i_rst_n         : in std_logic;
        i_take_target   : in std_logic;
        i_target        : in std_logic_vector(31 downto 0);

        o_pc            : out std_logic_vector(31 downto 0);
        o_pc4           : out std_logic_vector(31 downto 0)
    );
end entity program_counter;

architecture rtl of program_counter is
    signal pc : std_logic_vector(31 downto 0);
    signal pc4: std_logic_vector(31 downto 0);
begin
    main : process(i_clk)
    begin
        if rising_edge(i_clk) then
            if i_rst_n = '0' then
                pc <= (others => '0');
            else 
                if i_take_target = '1' then
                    pc <= i_target; 
                else
                    pc4 <= std_logic_vector(unsigned(pc) + integer(4));
                end if;
            end if;
        end if;
    end process main;
    o_pc <= pc;
    o_pc4 <= pc4;
end architecture rtl;
