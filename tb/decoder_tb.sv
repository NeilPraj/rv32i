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

decoder dut (
        .i_instr         (instruction),
        .o_opcode        (opcode),
        .o_alu_op        (alu_op),
        .o_alu_rs1       (rs1),
        .o_alu_rs2       (rs2),
        .o_rd            (rd),
        .o_wren          (wren),
        .o_imm_type      (imm_type),
        .o_invalid_instr (invalid_instruction)
    );

task automatic check_r_type(
        input string       name,
        input logic [31:0] instr,
        input logic [4:0]  exp_rs1,
        input logic [4:0]  exp_rs2,
        input logic [4:0]  exp_rd,
        input logic [3:0]  exp_alu_op,
        input logic [6:0]  exp_opcode,
        input logic        exp_wren,
        input logic        exp_invalid_instr
);
    instruction = instr;
    #1;

    assert (exp_opcode        === opcode              &&
            exp_rs1           === rs1                 &&
            exp_rs2           === rs2                 &&
            exp_rd            === rd                  &&
            exp_alu_op        === alu_op              &&
            exp_wren          === wren                &&
            exp_invalid_instr === invalid_instruction)
    else $error(
        "[%s] Failed for instr=0x%08h | ", name, instr,
        "opcode: exp=%b got=%b | ",        exp_opcode, opcode,
        "rs1: exp=%0d got=%0d | ",         exp_rs1, rs1,
        "rs2: exp=%0d got=%0d | ",         exp_rs2, rs2,
        "rd: exp=%0d got=%0d | ",          exp_rd, rd,
        "alu_op: exp=%b got=%b | ",        exp_alu_op, alu_op,
        "wren: exp=%b got=%b | ",          exp_wren, wren,
        "invalid: exp=%b got=%b",          exp_invalid_instr, invalid_instruction
    );
endtask

task automatic check_invalid(
        input logic [31:0] instr,
        input logic        exp_invalid_instr
);
    instruction = instr;
    #1;

    assert (exp_invalid_instr === invalid_instruction)
    else $error(
        "[INVALID CHECK] Failed for instr=0x%08h | ", instr,
        "invalid: exp=%b got=%b",                     exp_invalid_instr, invalid_instruction
    );
endtask

initial begin
    // add x3, x1, x2
    check_r_type(
        .name              ("ADD x3, x1, x2"),
        .instr             (32'h0020_81B3),
        .exp_rs1           (5'd1),
        .exp_rs2           (5'd2),
        .exp_rd            (5'd3),
        .exp_alu_op        (ALU_ADD),      // Update to match ADD in your rv32i_pkg
        .exp_opcode        (7'b0110011),
        .exp_wren          (1'b1),
        .exp_invalid_instr (1'b0)
    );

    // sub x7, x5, x6
    check_r_type(
        .name              ("SUB x7, x5, x6"),
        .instr             (32'h4062_83B3),
        .exp_rs1           (5'd5),
        .exp_rs2           (5'd6),
        .exp_rd            (5'd7),
        .exp_alu_op        (ALU_SUB),      // Update to match SUB in your rv32i_pkg
        .exp_opcode        (7'b0110011),
        .exp_wren          (1'b1),
        .exp_invalid_instr (1'b0)
    );

    // 1. All zeros — explicitly reserved as illegal in the RISC-V spec
    check_invalid(32'h0000_0000, 1'b1);

    // 2. All ones — also explicitly reserved as illegal in the RISC-V spec
    check_invalid(32'hFFFF_FFFF, 1'b1);

    // 3. Valid R-type opcode (0110011), but illegal funct7 (1111111)
    //    Catches decoders that only check the opcode and ignore funct7
    check_invalid(32'hFE20_81B3, 1'b1);

    $finish;
end

endmodule
