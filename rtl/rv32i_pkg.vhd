library ieee;
use ieee.std_logic_1164.all;

package rv32i_pkg is 
   constant ALU_ADD  : std_logic_vector(3 downto 0) := "0000";
   constant ALU_SUB  : std_logic_vector(3 downto 0) := "0001";
   constant ALU_SLL  : std_logic_vector(3 downto 0) := "0010";
   constant ALU_SLT  : std_logic_vector(3 downto 0) := "0011";
   constant ALU_SLTU : std_logic_vector(3 downto 0) := "0100";
   constant ALU_XOR  : std_logic_vector(3 downto 0) := "0101";
   constant ALU_SRL  : std_logic_vector(3 downto 0) := "0110";
   constant ALU_SRA  : std_logic_vector(3 downto 0) := "0111";
   constant ALU_OR   : std_logic_vector(3 downto 0) := "1000";
   constant ALU_AND  : std_logic_vector(3 downto 0) := "1001";

   constant IMM_I : std_logic_vector(2 downto 0) := "000"; -- I-type (ADDI, LW, JALR, etc.)
   constant IMM_S : std_logic_vector(2 downto 0) := "001"; -- S-type (SB, SH, SW)
   constant IMM_B : std_logic_vector(2 downto 0) := "010"; -- B-type (BEQ, BNE, BLT, BGE, etc.)
   constant IMM_U : std_logic_vector(2 downto 0) := "011"; -- U-type (LUI, AUIPC)
   constant IMM_J : std_logic_vector(2 downto 0) := "100"; -- J-type (JAL)

   constant OP_REG   : std_logic_vector(6 downto 0) := "0110011";
   constant OP_IMM   : std_logic_vector(6 downto 0) := "0010011";
   constant OP_LOAD  : std_logic_vector(6 downto 0) := "0000011";
   constant OP_STORE : std_logic_vector(6 downto 0) := "0100011"; 
   constant OP_BRANCH: std_logic_vector(6 downto 0) := "1100011";
   constant OP_JAL   : std_logic_vector(6 downto 0) := "1101111";
   constant OP_JALR  : std_logic_vector(6 downto 0) := "1100111";
   constant OP_LUI   : std_logic_vector(6 downto 0) := "0110111";
   constant OP_AUIPC : std_logic_vector(6 downto 0) := "0010111";
   constant OP_FENCE : std_logic_vector(6 downto 0) := "0001111";

   constant WB_ALU : std_logic_vector(1 downto 0) := "00";
   constant WB_MEM : std_logic_vector(1 downto 0) := "01";
   constant WB_PC4 : std_logic_vector(1 downto 0) := "10";

   constant BOP_BEQ  : std_logic_vector(2 downto 0) := "000";
   constant BOP_BNE  : std_logic_vector(2 downto 0) := "001";
   constant BOP_BLT  : std_logic_vector(2 downto 0) := "100";
   constant BOP_BGE  : std_logic_vector(2 downto 0) := "101";
   constant BOP_BLTU : std_logic_vector(2 downto 0) := "110";
   constant BOP_BGEU : std_logic_vector(2 downto 0) := "111";

   constant MEM_B  : std_logic_vector(2 downto 0) := "000"; -- byte, signed
   constant MEM_H  : std_logic_vector(2 downto 0) := "001"; -- halfword, signed
   constant MEM_W  : std_logic_vector(2 downto 0) := "010"; -- word
   constant MEM_BU : std_logic_vector(2 downto 0) := "100"; -- byte, unsigned
   constant MEM_HU : std_logic_vector(2 downto 0) := "101"; -- halfword, unsigned


end package; 
