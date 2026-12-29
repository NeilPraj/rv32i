`timescale 1ns/1ps

module decoder_tb;
    import rv32i_tb_pkg::*;

    logic [31:0] instruction;

    logic [6:0]  opcode;
    logic [3:0]  alu_op;
    logic [4:0]  rs1;
    logic [4:0]  rs2;
    logic [4:0]  rd;
    logic [2:0]  imm_type;
    logic        wren;
    logic        invalid_instruction;
    logic        alu_source_a;
    logic        alu_source_b;
    logic        mem_wren;
    logic [1:0]  wb_sel;
    logic        branch;
    logic [2:0]  branch_op;
    logic        jump;
    logic [2:0]  mem_size;

    decoder dut (
        .i_instr         (instruction),
        .o_opcode        (opcode),
        .o_alu_op        (alu_op),
        .o_alu_rs1       (rs1),
        .o_alu_rs2       (rs2),
        .o_rd            (rd),
        .o_wren          (wren),
        .o_imm_type      (imm_type),
        .o_invalid_instr (invalid_instruction),
        .o_alu_src_a     (alu_source_a),
        .o_alu_src_b     (alu_source_b),
        .o_mem_wren      (mem_wren),
        .o_wb_sel        (wb_sel),
        .o_branch        (branch),
        .o_branch_op     (branch_op),
        .o_jump          (jump),
        .o_mem_size      (mem_size)
    );

    int errors = 0;

    task automatic check_op_reg(
            input string       name,
            input logic [31:0] instr,
            input logic [4:0]  exp_rs1,
            input logic [4:0]  exp_rs2,
            input logic [4:0]  exp_rd,
            input logic [3:0]  exp_alu_op
    );
        instruction = instr;
        #1;

        assert (opcode              === 7'b0110011 &&
                rs1                 === exp_rs1    &&
                rs2                 === exp_rs2    &&
                rd                  === exp_rd     &&
                alu_op              === exp_alu_op &&
                alu_source_a        === 1'b0       &&
                alu_source_b        === 1'b0       &&
                wren                === 1'b1       &&
                mem_wren            === 1'b0       &&
                wb_sel              === WB_ALU     &&
                branch              === 1'b0       &&
                jump                === 1'b0       &&
                invalid_instruction === 1'b0)
        else begin
            errors++;
            $error(
                "[%s] Failed for instr=0x%08h | ", name, instr,
                "opcode: exp=0110011 got=%b | ",   opcode,
                "rs1: exp=%0d got=%0d | ",         exp_rs1, rs1,
                "rs2: exp=%0d got=%0d | ",         exp_rs2, rs2,
                "rd: exp=%0d got=%0d | ",          exp_rd, rd,
                "alu_op: exp=%b got=%b | ",        exp_alu_op, alu_op,
                "src_a: exp=0 got=%b | ",          alu_source_a,
                "src_b: exp=0 got=%b | ",          alu_source_b,
                "wren: exp=1 got=%b | ",           wren,
                "mem_wren: exp=0 got=%b | ",       mem_wren,
                "wb_sel: exp=%b got=%b | ",        WB_ALU, wb_sel,
                "branch: exp=0 got=%b | ",         branch,
                "jump: exp=0 got=%b | ",           jump,
                "invalid: exp=0 got=%b",           invalid_instruction
            );
        end
    endtask

    task automatic check_op_imm(
            input string       name,
            input logic [31:0] instr,
            input logic [4:0]  exp_rd,
            input logic [4:0]  exp_rs1,
            input logic [3:0]  exp_alu_op
    );
        instruction = instr;
        #1;

        assert (opcode              === 7'b0010011 &&
                rd                  === exp_rd     &&
                rs1                 === exp_rs1    &&
                alu_op              === exp_alu_op &&
                alu_source_a        === 1'b0       &&
                alu_source_b        === 1'b1       &&
                wren                === 1'b1       &&
                mem_wren            === 1'b0       &&
                wb_sel              === WB_ALU     &&
                imm_type            === IMM_I      &&
                branch              === 1'b0       &&
                jump                === 1'b0       &&
                invalid_instruction === 1'b0)
        else begin
            errors++;
            $error(
                "[%s] Failed for instr=0x%08h | ", name, instr,
                "opcode: exp=0010011 got=%b | ",   opcode,
                "rd: exp=%0d got=%0d | ",          exp_rd, rd,
                "rs1: exp=%0d got=%0d | ",         exp_rs1, rs1,
                "alu_op: exp=%b got=%b | ",        exp_alu_op, alu_op,
                "src_a: exp=0 got=%b | ",          alu_source_a,
                "src_b: exp=1 got=%b | ",          alu_source_b,
                "wren: exp=1 got=%b | ",           wren,
                "mem_wren: exp=0 got=%b | ",       mem_wren,
                "wb_sel: exp=%b got=%b | ",        WB_ALU, wb_sel,
                "imm_type: exp=%b got=%b | ",      IMM_I, imm_type,
                "branch: exp=0 got=%b | ",         branch,
                "jump: exp=0 got=%b | ",           jump,
                "invalid: exp=0 got=%b",           invalid_instruction
            );
        end
    endtask

    task automatic check_load(
            input string       name,
            input logic [31:0] instr,
            input logic [4:0]  exp_rd,
            input logic [4:0]  exp_rs1,
            input logic [2:0]  exp_mem_size
    );
        instruction = instr;
        #1;

        assert (opcode              === OP_LOAD      &&
                rd                  === exp_rd       &&
                rs1                 === exp_rs1      &&
                alu_op              === ALU_ADD      &&
                alu_source_a        === 1'b0         &&
                alu_source_b        === 1'b1         &&
                wren                === 1'b1         &&
                mem_wren            === 1'b0         &&
                mem_size            === exp_mem_size &&
                wb_sel              === WB_MEM       &&
                imm_type            === IMM_I        &&
                branch              === 1'b0         &&
                jump                === 1'b0         &&
                invalid_instruction === 1'b0)
        else begin
            errors++;
            $error(
                "[%s] Failed for instr=0x%08h | ", name, instr,
                "opcode: exp=%b got=%b | ",        OP_LOAD, opcode,
                "rd: exp=%0d got=%0d | ",          exp_rd, rd,
                "rs1: exp=%0d got=%0d | ",         exp_rs1, rs1,
                "alu_op: exp=%b got=%b | ",        ALU_ADD, alu_op,
                "src_a: exp=0 got=%b | ",          alu_source_a,
                "src_b: exp=1 got=%b | ",          alu_source_b,
                "wren: exp=1 got=%b | ",           wren,
                "mem_wren: exp=0 got=%b | ",       mem_wren,
                "mem_size: exp=%b got=%b | ",      exp_mem_size, mem_size,
                "wb_sel: exp=%b got=%b | ",        WB_MEM, wb_sel,
                "imm_type: exp=%b got=%b | ",      IMM_I, imm_type,
                "branch: exp=0 got=%b | ",         branch,
                "jump: exp=0 got=%b | ",           jump,
                "invalid: exp=0 got=%b",           invalid_instruction
            );
        end
    endtask

    task automatic check_store(
            input string       name,
            input logic [31:0] instr,
            input logic [4:0]  exp_rs1,
            input logic [4:0]  exp_rs2,
            input logic [2:0]  exp_mem_size
    );
        instruction = instr;
        #1;

        assert (opcode              === OP_STORE     &&
                rs1                 === exp_rs1      &&
                rs2                 === exp_rs2      &&
                alu_op              === ALU_ADD      &&
                alu_source_a        === 1'b0         &&
                alu_source_b        === 1'b1         &&
                wren                === 1'b0         &&
                mem_wren            === 1'b1         &&
                mem_size            === exp_mem_size &&
                imm_type            === IMM_S        &&
                branch              === 1'b0         &&
                jump                === 1'b0         &&
                invalid_instruction === 1'b0)
        else begin
            errors++;
            $error(
                "[%s] Failed for instr=0x%08h | ", name, instr,
                "opcode: exp=%b got=%b | ",        OP_STORE, opcode,
                "rs1: exp=%0d got=%0d | ",         exp_rs1, rs1,
                "rs2: exp=%0d got=%0d | ",         exp_rs2, rs2,
                "alu_op: exp=%b got=%b | ",        ALU_ADD, alu_op,
                "src_a: exp=0 got=%b | ",          alu_source_a,
                "src_b: exp=1 got=%b | ",          alu_source_b,
                "wren: exp=0 got=%b | ",           wren,
                "mem_wren: exp=1 got=%b | ",       mem_wren,
                "mem_size: exp=%b got=%b | ",      exp_mem_size, mem_size,
                "imm_type: exp=%b got=%b | ",      IMM_S, imm_type,
                "branch: exp=0 got=%b | ",         branch,
                "jump: exp=0 got=%b | ",           jump,
                "invalid: exp=0 got=%b",           invalid_instruction
            );
        end
    endtask

    task automatic check_branch(
            input string       name,
            input logic [31:0] instr,
            input logic [4:0]  exp_rs1,
            input logic [4:0]  exp_rs2,
            input logic [2:0]  exp_branch_op
    );
        instruction = instr;
        #1;

        assert (opcode              === OP_BRANCH     &&
                rs1                 === exp_rs1       &&
                rs2                 === exp_rs2       &&
                alu_op              === ALU_ADD       &&
                alu_source_a        === 1'b1          &&
                alu_source_b        === 1'b1          &&
                wren                === 1'b0          &&
                mem_wren            === 1'b0          &&
                imm_type            === IMM_B         &&
                branch              === 1'b1          &&
                branch_op           === exp_branch_op &&
                jump                === 1'b0          &&
                invalid_instruction === 1'b0)
        else begin
            errors++;
            $error(
                "[%s] Failed for instr=0x%08h | ", name, instr,
                "opcode: exp=%b got=%b | ",        OP_BRANCH, opcode,
                "rs1: exp=%0d got=%0d | ",         exp_rs1, rs1,
                "rs2: exp=%0d got=%0d | ",         exp_rs2, rs2,
                "alu_op: exp=%b got=%b | ",        ALU_ADD, alu_op,
                "src_a: exp=1 got=%b | ",          alu_source_a,
                "src_b: exp=1 got=%b | ",          alu_source_b,
                "wren: exp=0 got=%b | ",           wren,
                "mem_wren: exp=0 got=%b | ",       mem_wren,
                "imm_type: exp=%b got=%b | ",      IMM_B, imm_type,
                "branch: exp=1 got=%b | ",         branch,
                "branch_op: exp=%b got=%b | ",     exp_branch_op, branch_op,
                "jump: exp=0 got=%b | ",           jump,
                "invalid: exp=0 got=%b",           invalid_instruction
            );
        end
    endtask

    task automatic check_jump(
            input string       name,
            input logic [31:0] instr,
            input logic [6:0]  exp_opcode,
            input logic [4:0]  exp_rd,
            input logic [4:0]  exp_rs1,
            input logic        exp_src_a,
            input logic [2:0]  exp_imm_type
    );
        instruction = instr;
        #1;

        assert (opcode              === exp_opcode   &&
                rd                  === exp_rd       &&
                rs1                 === exp_rs1      &&
                alu_op              === ALU_ADD      &&
                alu_source_a        === exp_src_a    &&
                alu_source_b        === 1'b1         &&
                wren                === 1'b1         &&
                mem_wren            === 1'b0         &&
                wb_sel              === WB_PC4       &&
                imm_type            === exp_imm_type &&
                branch              === 1'b0         &&
                jump                === 1'b1         &&
                invalid_instruction === 1'b0)
        else begin
            errors++;
            $error(
                "[%s] Failed for instr=0x%08h | ", name, instr,
                "opcode: exp=%b got=%b | ",        exp_opcode, opcode,
                "rd: exp=%0d got=%0d | ",          exp_rd, rd,
                "rs1: exp=%0d got=%0d | ",         exp_rs1, rs1,
                "alu_op: exp=%b got=%b | ",        ALU_ADD, alu_op,
                "src_a: exp=%b got=%b | ",         exp_src_a, alu_source_a,
                "src_b: exp=1 got=%b | ",          alu_source_b,
                "wren: exp=1 got=%b | ",           wren,
                "mem_wren: exp=0 got=%b | ",       mem_wren,
                "wb_sel: exp=%b got=%b | ",        WB_PC4, wb_sel,
                "imm_type: exp=%b got=%b | ",      exp_imm_type, imm_type,
                "branch: exp=0 got=%b | ",         branch,
                "jump: exp=1 got=%b | ",           jump,
                "invalid: exp=0 got=%b",           invalid_instruction
            );
        end
    endtask

    task automatic check_lui(
            input string       name,
            input logic [31:0] instr,
            input logic [4:0]  exp_rd
    );
        instruction = instr;
        #1;

        assert (opcode              === OP_LUI  &&
                rd                  === exp_rd  &&
                rs1                 === 5'd0    &&
                alu_op              === ALU_ADD &&
                alu_source_a        === 1'b0    &&
                alu_source_b        === 1'b1    &&
                wren                === 1'b1    &&
                mem_wren            === 1'b0    &&
                wb_sel              === WB_ALU  &&
                imm_type            === IMM_U   &&
                branch              === 1'b0    &&
                jump                === 1'b0    &&
                invalid_instruction === 1'b0)
        else begin
            errors++;
            $error(
                "[%s] Failed for instr=0x%08h | ", name, instr,
                "opcode: exp=%b got=%b | ",        OP_LUI, opcode,
                "rd: exp=%0d got=%0d | ",          exp_rd, rd,
                "rs1: exp=0 got=%0d | ",           rs1,
                "alu_op: exp=%b got=%b | ",        ALU_ADD, alu_op,
                "src_a: exp=0 got=%b | ",          alu_source_a,
                "src_b: exp=1 got=%b | ",          alu_source_b,
                "wren: exp=1 got=%b | ",           wren,
                "mem_wren: exp=0 got=%b | ",       mem_wren,
                "wb_sel: exp=%b got=%b | ",        WB_ALU, wb_sel,
                "imm_type: exp=%b got=%b | ",      IMM_U, imm_type,
                "branch: exp=0 got=%b | ",         branch,
                "jump: exp=0 got=%b | ",           jump,
                "invalid: exp=0 got=%b",           invalid_instruction
            );
        end
    endtask

    task automatic check_auipc(
            input string       name,
            input logic [31:0] instr,
            input logic [4:0]  exp_rd
    );
        instruction = instr;
        #1;

        assert (opcode              === OP_AUIPC &&
                rd                  === exp_rd   &&
                alu_op              === ALU_ADD  &&
                alu_source_a        === 1'b1     &&
                alu_source_b        === 1'b1     &&
                wren                === 1'b1     &&
                mem_wren            === 1'b0     &&
                wb_sel              === WB_ALU   &&
                imm_type            === IMM_U    &&
                branch              === 1'b0     &&
                jump                === 1'b0     &&
                invalid_instruction === 1'b0)
        else begin
            errors++;
            $error(
                "[%s] Failed for instr=0x%08h | ", name, instr,
                "opcode: exp=%b got=%b | ",        OP_AUIPC, opcode,
                "rd: exp=%0d got=%0d | ",          exp_rd, rd,
                "alu_op: exp=%b got=%b | ",        ALU_ADD, alu_op,
                "src_a: exp=1 got=%b | ",          alu_source_a,
                "src_b: exp=1 got=%b | ",          alu_source_b,
                "wren: exp=1 got=%b | ",           wren,
                "mem_wren: exp=0 got=%b | ",       mem_wren,
                "wb_sel: exp=%b got=%b | ",        WB_ALU, wb_sel,
                "imm_type: exp=%b got=%b | ",      IMM_U, imm_type,
                "branch: exp=0 got=%b | ",         branch,
                "jump: exp=0 got=%b | ",           jump,
                "invalid: exp=0 got=%b",           invalid_instruction
            );
        end
    endtask

    task automatic check_invalid(
            input logic [31:0] instr,
            input logic        exp_invalid_instr
    );
        instruction = instr;
        #1;

        assert (exp_invalid_instr === invalid_instruction &&
                wren              === 1'b0                &&
                mem_wren          === 1'b0                &&
                branch            === 1'b0                &&
                jump              === 1'b0)
        else begin
            errors++;
            $error(
                "[INVALID CHECK] Failed for instr=0x%08h | ", instr,
                "invalid: exp=%b got=%b | ",                  exp_invalid_instr, invalid_instruction,
                "wren: exp=0 got=%b | ",                      wren,
                "mem_wren: exp=0 got=%b | ",                  mem_wren,
                "branch: exp=0 got=%b | ",                    branch,
                "jump: exp=0 got=%b",                         jump
            );
        end
    endtask

    task automatic test_op_reg();
        // ADD x3, x1, x2      (funct7=0000000, funct3=000)
        check_op_reg("ADD",  32'h0020_81B3, 5'd1,  5'd2,  5'd3,  ALU_ADD);

        // SUB x7, x5, x6      (funct7=0100000, funct3=000)
        check_op_reg("SUB",  32'h4062_83B3, 5'd5,  5'd6,  5'd7,  ALU_SUB);

        // SLL x10, x8, x9     (funct7=0000000, funct3=001)
        check_op_reg("SLL",  32'h0094_1533, 5'd8,  5'd9,  5'd10, ALU_SLL);

        // SLT x13, x11, x12   (funct7=0000000, funct3=010)
        check_op_reg("SLT",  32'h00C5_A6B3, 5'd11, 5'd12, 5'd13, ALU_SLT);

        // SLTU x16, x14, x15  (funct7=0000000, funct3=011)
        check_op_reg("SLTU", 32'h00F7_3833, 5'd14, 5'd15, 5'd16, ALU_SLTU);

        // XOR x19, x17, x18   (funct7=0000000, funct3=100)
        check_op_reg("XOR",  32'h0128_C9B3, 5'd17, 5'd18, 5'd19, ALU_XOR);

        // SRL x22, x20, x21   (funct7=0000000, funct3=101)
        check_op_reg("SRL",  32'h015A_5B33, 5'd20, 5'd21, 5'd22, ALU_SRL);

        // SRA x25, x23, x24   (funct7=0100000, funct3=101)
        check_op_reg("SRA",  32'h418B_DCB3, 5'd23, 5'd24, 5'd25, ALU_SRA);

        // OR x28, x26, x27    (funct7=0000000, funct3=110)
        check_op_reg("OR",   32'h01BD_6E33, 5'd26, 5'd27, 5'd28, ALU_OR);

        // AND x31, x29, x30   (funct7=0000000, funct3=111)
        check_op_reg("AND",  32'h01EE_FFB3, 5'd29, 5'd30, 5'd31, ALU_AND);
    endtask

    task automatic test_op_imm();
        // ADDI x2, x1, 10         (funct3=000)
        check_op_imm("ADDI",     32'h00A0_8113, 5'd2,  5'd1,  ALU_ADD);

        // XORI x4, x3, -1         (funct3=100)
        check_op_imm("XORI",     32'hFFF1_C213, 5'd4,  5'd3,  ALU_XOR);

        // ORI x6, x5, 0x0F0       (funct3=110)
        check_op_imm("ORI",      32'h0F02_E313, 5'd6,  5'd5,  ALU_OR);

        // ANDI x8, x7, 0x0FF      (funct3=111)
        check_op_imm("ANDI",     32'h0FF3_F413, 5'd8,  5'd7,  ALU_AND);

        // SLLI x10, x9, 4         (funct3=001, imm[11:5]=0000000)
        check_op_imm("SLLI",     32'h0044_9513, 5'd10, 5'd9,  ALU_SLL);

        // SRLI x12, x11, 5        (funct3=101, imm[11:5]=0000000)
        check_op_imm("SRLI",     32'h0055_D613, 5'd12, 5'd11, ALU_SRL);

        // SRAI x14, x13, 6        (funct3=101, imm[11:5]=0100000)
        check_op_imm("SRAI",     32'h4066_D713, 5'd14, 5'd13, ALU_SRA);

        // SLTI x16, x15, 20       (funct3=010)
        check_op_imm("SLTI",     32'h0147_A813, 5'd16, 5'd15, ALU_SLT);

        // SLTIU x18, x17, 30      (funct3=011)
        check_op_imm("SLTIU",    32'h01E8_B913, 5'd18, 5'd17, ALU_SLTU);

        // ADDI x1, x2, -5         (funct3=000, negative imm)
        check_op_imm("ADDI_NEG", 32'hFFB1_0093, 5'd1,  5'd2,  ALU_ADD);
    endtask

    task automatic test_load();
        // LB x3, 4(x1)        (funct3=000)
        check_load("LB",      32'h0040_8183, 5'd3,  5'd1, MEM_B);

        // LH x6, -8(x4)       (funct3=001)
        check_load("LH",      32'hFF82_1303, 5'd6,  5'd4, MEM_H);

        // LW x5, 16(x2)       (funct3=010)
        check_load("LW_POS",  32'h0101_2283, 5'd5,  5'd2, MEM_W);

        // LW x10, -4(x1)      (funct3=010)
        check_load("LW_NEG",  32'hFFC0_A503, 5'd10, 5'd1, MEM_W);

        // LW x31, 0(x0)       (funct3=010)
        check_load("LW_ZERO", 32'h0000_2F83, 5'd31, 5'd0, MEM_W);

        // LBU x8, 12(x7)      (funct3=100)
        check_load("LBU",     32'h00C3_C403, 5'd8,  5'd7, MEM_BU);

        // LHU x12, 2(x9)      (funct3=101)
        check_load("LHU",     32'h0024_D603, 5'd12, 5'd9, MEM_HU);
    endtask

    task automatic test_store();
        // SB x3, 4(x1)        (funct3=000)
        check_store("SB",      32'h0030_8223, 5'd1, 5'd3,  MEM_B);

        // SH x8, -2(x5)       (funct3=001)
        check_store("SH",      32'hFE82_9F23, 5'd5, 5'd8,  MEM_H);

        // SW x6, 8(x2)        (funct3=010)
        check_store("SW_POS",  32'h0061_2423, 5'd2, 5'd6,  MEM_W);

        // SW x12, -16(x4)     (funct3=010)
        check_store("SW_NEG",  32'hFEC2_2823, 5'd4, 5'd12, MEM_W);

        // SW x31, 0(x0)       (funct3=010)
        check_store("SW_ZERO", 32'h01F0_2023, 5'd0, 5'd31, MEM_W);
    endtask

    task automatic test_branch();
        // BEQ x1, x2, 8       (funct3=000)
        check_branch("BEQ",  32'h0020_8463, 5'd1,  5'd2,  BOP_BEQ);

        // BNE x3, x4, 16      (funct3=001)
        check_branch("BNE",  32'h0041_9863, 5'd3,  5'd4,  BOP_BNE);

        // BLT x5, x6, -8      (funct3=100)
        check_branch("BLT",  32'hFE62_CCE3, 5'd5,  5'd6,  BOP_BLT);

        // BGE x7, x8, 32      (funct3=101)
        check_branch("BGE",  32'h0283_D063, 5'd7,  5'd8,  BOP_BGE);

        // BLTU x9, x10, 12    (funct3=110)
        check_branch("BLTU", 32'h00A4_E663, 5'd9,  5'd10, BOP_BLTU);

        // BGEU x11, x12, -16  (funct3=111)
        check_branch("BGEU", 32'hFEC5_F8E3, 5'd11, 5'd12, BOP_BGEU);
    endtask

    task automatic test_jump();
        // JAL x1, 16          (positive offset)
        check_jump("JAL_POS",  32'h0100_00EF, OP_JAL,  5'd1, 5'd0, 1'b1, IMM_J);

        // JAL x0, -8          (negative offset, discard link)
        check_jump("JAL_NEG",  32'hFF9F_F06F, OP_JAL,  5'd0, 5'd0, 1'b1, IMM_J);

        // JALR x1, 0(x5)      (funct3=000, zero offset)
        check_jump("JALR_POS", 32'h0002_80E7, OP_JALR, 5'd1, 5'd5, 1'b0, IMM_I);

        // JALR x0, -4(x1)     (funct3=000, negative offset)
        check_jump("JALR_NEG", 32'hFFC0_8067, OP_JALR, 5'd0, 5'd1, 1'b0, IMM_I);
    endtask

    task automatic test_lui();
        // LUI x5, 0x12345
        check_lui("LUI_BASIC", 32'h1234_52B7, 5'd5);

        // LUI x31, 0xFFFFF    (non-zero bits in [19:15] to verify rs1 stays x0)
        check_lui("LUI_ONES",  32'hFFFF_FFB7, 5'd31);

        // LUI x0, 0x00000
        check_lui("LUI_ZERO",  32'h0000_0037, 5'd0);
    endtask

    task automatic test_auipc();
        // AUIPC x2, 0x10000
        check_auipc("AUIPC_BASIC", 32'h1000_0117, 5'd2);

        // AUIPC x15, 0xABCDE
        check_auipc("AUIPC_MIXED", 32'hABCD_E797, 5'd15);

        // AUIPC x0, 0x00000
        check_auipc("AUIPC_ZERO",  32'h0000_0017, 5'd0);
    endtask

    task automatic test_invalid();
        check_invalid(32'hFE20_81B3, 1'b1); // Valid R-type opcode, illegal funct7
        check_invalid(32'h0000_0000, 1'b1); // All zeros (illegal)
        check_invalid(32'hFFFF_FFFF, 1'b1); // All ones (illegal)
        // SLLI x10, x9, 4         (funct3=001, illegal imm[11:5]=0100000)
        check_invalid(32'h4044_9513, 1'b1);
        check_invalid(32'h0081_3283, 1'b1); // Load with illegal funct3=011
        check_invalid(32'hFE51_3E23, 1'b1); // Store with illegal funct3=011
        check_invalid(32'hFE20_ACE3, 1'b1); // Branch with illegal funct3=010
        check_invalid(32'hFE20_BCE3, 1'b1); // Branch with illegal funct3=011
        check_invalid(32'h0081_10E7, 1'b1); // JALR with illegal funct3=001

        check_invalid(32'h0081_6283, 1'b1); // Load with illegal funct3=110
        check_invalid(32'h0081_7283, 1'b1); // Load with illegal funct3=111
        check_invalid(32'hFE51_4E23, 1'b1); // Store with illegal funct3=100
        check_invalid(32'hFE51_5E23, 1'b1); // Store with illegal funct3=101

        check_invalid(32'h0000_100F, 1'b1); // FENCE.I, an extension we don't have
        check_invalid(32'h0000_0073, 1'b1); // ECALL, invalid until we have traps
        check_invalid(32'h0010_0073, 1'b1); // EBREAK, invalid until we have traps
        check_invalid(32'h0FF0_000F, 1'b0); // FENCE: valid, but does nothing
    endtask

    initial begin
        test_op_reg();
        test_op_imm();
        test_load();
        test_store();
        test_branch();
        test_jump();
        test_lui();
        test_auipc();
        test_invalid();

        if (errors == 0) $display("decoder_tb: PASS");
        else             $display("decoder_tb: FAIL, %0d check(s) failed", errors);
        $finish;
    end

endmodule
