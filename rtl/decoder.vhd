library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all; 
use work.rv32i_pkg.all;

entity decoder is 
    port(
        i_instr : in std_logic_vector(31 downto 0);

        o_opcode : out std_logic_vector(6 downto 0);
        o_alu_op : out std_logic_vector(3 downto 0);
        o_alu_rs1 : out std_logic_vector(4 downto 0);
        o_alu_rs2 : out std_logic_vector(4 downto 0);
        o_rd : out std_logic_vector(4 downto 0);
        o_wren : out std_logic;
        o_imm_type : out std_logic_vector(2 downto 0);
        o_invalid_instr : out std_logic
        );
end entity decoder;

architecture rtl of decoder is
    signal opcode : std_logic_vector(6 downto 0);
    signal funct7 : std_logic_vector(6 downto 0);
    signal funct3 : std_logic_vector(2 downto 0);
    signal rd : std_logic_vector(4 downto 0);
    signal rs1 : std_logic_vector(4 downto 0);
    signal rs2 : std_logic_vector(4 downto 0);
begin
    opcode <= i_instr(6 downto 0);
    funct7 <= i_instr(31 downto 25);
    funct3 <= i_instr(14 downto 12);
    rd <= i_instr(11 downto 7);
    rs1 <= i_instr(19 downto 15);
    rs2 <= i_instr(24 downto 20);
    decode_instr : process(all)
    begin
        o_alu_op <= (others => '0');
        o_alu_rs1 <= (others => '0');
        o_alu_rs2 <= (others => '0');
        o_rd <= (others => '0');
        o_wren <= '0';
        o_imm_type <= (others => '0');
        o_invalid_instr <= '1';

        case opcode is 
            when R_TYPE => 
                o_rd <= rd;
                o_alu_rs1 <= rs1;
                o_alu_rs2 <= rs2;
                o_imm_type <= IMM_I;
                case funct3 is
                    when 3x"0" =>
                        if funct7 = 7x"00" then
                            o_alu_op <= ALU_ADD;
                            o_wren <= '1';
                            o_invalid_instr <= '0';
                        elsif funct7 = 7x"20" then
                            o_alu_op <= ALU_SUB;
                            o_wren <= '1';
                            o_invalid_instr <= '0';
                        end if; 
                    when 3x"1" =>
                        if funct7 = 7x"00" then
                            o_alu_op <= ALU_SLL;
                            o_wren <= '1';
                            o_invalid_instr <= '0';
                        end if;
                    when 3x"2" =>
                        if funct7 = 7x"00" then
                            o_alu_op <= ALU_SLT;
                            o_wren <= '1';
                            o_invalid_instr <= '0';
                        end if;
                    when 3x"3" =>
                        if funct7 = 7x"00" then
                            o_alu_op <= ALU_SLTU;
                            o_wren <= '1';
                            o_invalid_instr <= '0';
                        end if;
                    when 3x"4" =>
                        if funct7 = 7x"00" then
                            o_alu_op <= ALU_XOR;
                            o_wren <= '1';
                            o_invalid_instr <= '0';
                        end if;
                    when 3x"5" =>
                        if funct7 = 7x"00" then
                            o_alu_op <= ALU_SRL;
                            o_wren <= '1';
                            o_invalid_instr <= '0';
                        elsif funct7 = 7x"20" then
                            o_alu_op <= ALU_SRA;
                            o_wren <= '1';
                            o_invalid_instr <= '0';
                        end if;
                    when 3x"6" =>
                        if funct7 = 7x"00" then
                            o_alu_op <= ALU_OR;
                            o_wren <= '1';
                            o_invalid_instr <= '0';
                        end if;
                    when 3x"7" =>
                        if funct7 = 7x"00" then
                            o_alu_op <= ALU_AND;
                            o_wren <= '1';
                            o_invalid_instr <= '0';
                        end if;
                    when others => null;
                end case;
            when others => o_invalid_instr <= '1';
        end case;
    end process decode_instr;

    o_opcode <= opcode; 




    


end architecture rtl;
