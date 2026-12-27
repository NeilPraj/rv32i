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
        input string name,
        input logic [31:0] instr,
        input logic [4:0]  exp_rs1,
        input logic [4:0]  exp_rs2,
        input logic [4:0]  exp_rd,
        input logic [3:0]  exp_alu_op,
        input logic [6:0]  exp_opcode
);
    instruction = instr;
    #1;

    assert (exp_opcode === opcode &&
            exp_rs1    === rs1    &&
            exp_rs2    === rs2    &&
            exp_rd     === rd     &&
            exp_alu_op === alu_op)
    else $error(
        "[%s] Failed for instr=0x%08h | ", name, instr,
        "opcode: exp=%b got=%b | ",        exp_opcode, opcode,
        "rs1: exp=%0d got=%0d | ",         exp_rs1, rs1,
        "rs2: exp=%0d got=%0d | ",         exp_rs2, rs2,
        "rd: exp=%0d got=%0d | ",          exp_rd, rd,
        "alu_op: exp=%b got=%b",           exp_alu_op, alu_op
    );
endtask

initial begin
    // funct7=0000000 | rs2=2 | rs1=1 | funct3=000 | rd=3 | opcode=0110011
    check_r_type(
        .name       ("ADD x3, x1, x2"),
        .instr      (32'h0020_81B3),
        .exp_rs1    (5'd1),
        .exp_rs2    (5'd2),
        .exp_rd     (5'd3),
        .exp_alu_op (ALU_ADD),
        .exp_opcode (7'b0110011)
    );

    // funct7=0100000 | rs2=6 | rs1=5 | funct3=000 | rd=7 | opcode=0110011
    check_r_type(
        .name       ("SUB x7, x5, x6"),
        .instr      (32'h4062_83B3),
        .exp_rs1    (5'd5),
        .exp_rs2    (5'd6),
        .exp_rd     (5'd7),
        .exp_alu_op (ALU_SUB),
        .exp_opcode (7'b0110011)
    );

    $finish;

end

endmodule
