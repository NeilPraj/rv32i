library ieee;
use ieee.std_logic_1164.all;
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
        o_invalid_instr : out std_logic;
        o_alu_src_a : out std_logic; -- 0 = REG_A 1 = PC
        o_alu_src_b : out std_logic; -- 0 = REG_B 1 = IMM
        o_mem_wren : out std_logic;
        o_wb_sel : out std_logic_vector(1 downto 0);
        o_branch : out std_logic;
        o_branch_op : out std_logic_vector(2 downto 0);
        o_jump : out std_logic;
        o_mem_size : out std_logic_vector(2 downto 0)
        );
end entity decoder;

architecture rtl of decoder is
    signal opcode : std_logic_vector(6 downto 0);
    signal funct7 : std_logic_vector(6 downto 0);
    signal funct3 : std_logic_vector(2 downto 0);
    signal rd : std_logic_vector(4 downto 0);
    signal rs1 : std_logic_vector(4 downto 0);
    signal rs2 : std_logic_vector(4 downto 0);
    signal r_key : std_logic_vector(9 downto 0);
begin
    opcode <= i_instr(6 downto 0);
    funct7 <= i_instr(31 downto 25);
    funct3 <= i_instr(14 downto 12);
    r_key <= funct7 & funct3; 
    rd <= i_instr(11 downto 7);
    rs1 <= i_instr(19 downto 15);
    rs2 <= i_instr(24 downto 20);
    decode_instr : process(all)
    begin
        --defaults
        o_alu_op <= (others => '0');
        o_alu_rs1 <= (others => '0');
        o_alu_rs2 <= (others => '0');
        o_rd <= (others => '0');
        o_wren <= '0';
        o_imm_type <= (others => '0');
        
        o_alu_src_a <= '0';
        o_alu_src_b <= '0';
        
        o_invalid_instr <= '1';

        o_mem_wren <= '0';
        o_wb_sel <= WB_ALU;

        o_branch <= '0';
        o_branch_op <= BOP_BEQ;

        o_jump <= '0';

        o_mem_size <= MEM_W;

        case opcode is 
            when OP_REG => 
                o_rd <= rd;
                o_alu_rs1 <= rs1;
                o_alu_rs2 <= rs2;
               
                --Lets be optimistic
                o_wren <= '1';
                o_invalid_instr <= '0';

                case r_key is 
                    when 7x"00" & 3x"0" => o_alu_op <= ALU_ADD;
                    when 7x"20" & 3x"0" => o_alu_op <= ALU_SUB;
                    when 7x"00" & 3x"1" => o_alu_op <= ALU_SLL;
                    when 7x"00" & 3x"2" => o_alu_op <= ALU_SLT;
                    when 7x"00" & 3x"3" => o_alu_op <= ALU_SLTU;
                    when 7x"00" & 3x"4" => o_alu_op <= ALU_XOR;
                    when 7x"00" & 3x"5" => o_alu_op <= ALU_SRL;
                    when 7x"20" & 3x"5" => o_alu_op <= ALU_SRA;
                    when 7x"00" & 3x"6" => o_alu_op <= ALU_OR;
                    when 7x"00" & 3x"7" => o_alu_op <= ALU_AND;
                    when others =>
                        o_wren <= '0';
                        o_invalid_instr <= '1';
                end case;
            when OP_IMM =>
                o_imm_type <= IMM_I;
                o_alu_rs1 <= rs1;
                o_rd <= rd; 

                o_alu_src_a <= '0';
                o_alu_src_b <= '1';

                o_wren <= '1';
                o_invalid_instr <= '0';

                case funct3 is
                    when 3x"0" => o_alu_op <= ALU_ADD; 
                    when 3x"1" =>
                        if funct7 = 7x"00" then
                            o_alu_op <= ALU_SLL; 
                        else
                            o_wren <= '0';
                            o_invalid_instr <= '1';
                        end if; 
                    when 3x"2" => o_alu_op <= ALU_SLT;
                    when 3x"3" => o_alu_op <= ALU_SLTU;
                    when 3x"4" => o_alu_op <= ALU_XOR;
                    when 3x"5" =>
                        if funct7 = 7x"00" then
                            o_alu_op <= ALU_SRL;
                        elsif funct7 = 7x"20" then
                            o_alu_op <= ALU_SRA;
                        else
                            o_wren <= '0';
                            o_invalid_instr <= '1';
                        end if;
                    when 3x"6" => o_alu_op <= ALU_OR;
                    when 3x"7" => o_alu_op <= ALU_AND;
                    when others =>
                        o_wren <= '0';
                        o_invalid_instr <= '1';
                end case;
            when OP_LOAD =>
                o_alu_op <= ALU_ADD;
                o_alu_rs1 <= rs1;
                o_rd <= rd;
                o_imm_type <= IMM_I;
                o_wb_sel <= WB_MEM;
                o_alu_src_a <= '0';
                o_alu_src_b <= '1';
                
                o_invalid_instr <= '0';
                o_wren <= '1';

                case funct3 is
                    when 3x"0" =>
                        o_mem_size <= MEM_B;
                    when 3x"1" =>
                        o_mem_size <= MEM_H;
                    when 3x"2" => 
                        o_mem_size <= MEM_W; --default lw
                    when 3x"4" =>
                        o_mem_size <= MEM_BU;
                    when 3x"5" =>
                        o_mem_size <= MEM_HU;

                    when others =>
                        o_invalid_instr <= '1';
                        o_wren <= '0';
                end case;
            when OP_STORE =>
                o_alu_op <= ALU_ADD;
                o_alu_rs1 <= rs1;
                o_alu_rs2 <= rs2;
                o_imm_type <= IMM_S;
                o_alu_src_a <= '0';
                o_alu_src_b <= '1';
                
                o_invalid_instr <= '0';
                o_mem_wren <= '1';

                case funct3 is
                    when 3x"0" =>
                        o_mem_size <= MEM_B;
                    when 3x"1" =>
                        o_mem_size <= MEM_H;
                    when 3x"2" =>
                        o_mem_size <= MEM_W; --default sw
                    when others =>
                        o_invalid_instr <= '1';
                        o_mem_wren <= '0';
                end case;
            when OP_BRANCH =>
                o_alu_rs1 <= rs1;
                o_alu_rs2 <= rs2;
                o_imm_type <= IMM_B;
                o_alu_src_a <= '1';               
                o_alu_src_b <= '1';
                o_branch <= '1';
                o_alu_op <= ALU_ADD;
                
                o_invalid_instr <= '0';
                case funct3 is
                    when 3x"0" => o_branch_op <= BOP_BEQ;
                    when 3x"1" => o_branch_op <= BOP_BNE;
                    when 3x"4" => o_branch_op <= BOP_BLT;
                    when 3x"5" => o_branch_op <= BOP_BGE;
                    when 3x"6" => o_branch_op <= BOP_BLTU;
                    when 3x"7" => o_branch_op <= BOP_BGEU;

                    when others =>
                        o_invalid_instr <= '1';
                        o_branch <= '0';
                end case;
            when OP_JAL =>
                o_jump <= '1';
                o_wren <= '1';
                o_wb_sel <= WB_PC4;
                o_rd <= rd;
                o_alu_src_a <= '1';
                o_alu_src_b <= '1';
                o_imm_type <= IMM_J;
                o_invalid_instr <= '0';
            when OP_JALR =>
                o_jump <= '1';
                o_wren <= '1';
                o_wb_sel <= WB_PC4;
                o_rd <= rd;
                o_alu_rs1 <= rs1;
                o_imm_type <= IMM_I;
                o_alu_src_a <= '0';
                o_alu_src_b <= '1';

                case funct3 is 
                    when 3x"0" => o_invalid_instr <= '0';
                    when others => 
                        o_jump <= '0';
                        o_invalid_instr <= '1';
                        o_wren <= '0';
                    end case;
            when OP_LUI =>
                o_rd <= rd;
                o_imm_type <= IMM_U;
                o_alu_src_a <= '0';
                o_alu_src_b <= '1';
                --RS1 shuold be x0 since ALU computes 0 + imm;
                o_wren <= '1';
                o_wb_sel <= WB_ALU;
                o_invalid_instr <= '0';
                o_alu_op <= ALU_ADD;
            when OP_AUIPC =>
                o_rd <= rd;
                o_imm_type <= IMM_U;
                o_alu_src_a <= '1';
                o_alu_src_b <= '1';
                o_wren <= '1';
                o_wb_sel <= WB_ALU;
                o_invalid_instr <= '0';
                o_alu_op <= ALU_ADD;
            when OP_FENCE =>
                if funct3 = 3x"0" then
                    o_invalid_instr <= '0';
                end if;
                

            when others => null;
        end case;
    end process decode_instr;

    o_opcode <= opcode; 

end architecture rtl;
