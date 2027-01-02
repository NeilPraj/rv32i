library ieee;
use ieee.std_logic_1164.all;
use ieee.NUMERIC_STD.all;
use work.rv32i_pkg.all;

entity branch_comparator is
    port(
        i_rs1 : in std_logic_vector(31 downto 0);
        i_rs2 : in std_logic_vector(31 downto 0);
        i_branch_op : in std_logic_vector(2 downto 0);
        
        o_taken : out std_ulogic
    );
end entity branch_comparator;

architecture rtl of branch_comparator is
    signal rs1_u, rs2_u : unsigned(31 downto 0);
    signal rs1_s, rs2_s : signed(31 downto 0);
begin
    rs1_u <= unsigned(i_rs1);
    rs1_s <= signed(i_rs1);

    rs2_u <= unsigned(i_rs2);
    rs2_s <= signed(i_rs2);


    branch : process(all)
    begin
        o_taken <= '0';
        case i_branch_op is
            when BOP_BEQ =>
                if rs1_s = rs2_s then
                    o_taken <= '1';
                end if;
            when BOP_BNE =>
                if rs1_s /= rs2_s then
                    o_taken <= '1';
                end if;
            when BOP_BLT =>
                if rs1_s < rs2_s then
                    o_taken <= '1';
                end if;
            when BOP_BGE =>
                if rs1_s >= rs2_s then
                    o_taken <= '1';
                end if;
            when BOP_BLTU =>
                if rs1_u < rs2_u then
                    o_taken <= '1';
                end if;
            when BOP_BGEU =>
                if rs1_u >= rs2_u then
                    o_taken <= '1';
                end if;
            when others => null;
        end case; 
    end process branch;
end architecture rtl;
