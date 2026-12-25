`timescale 1ns / 1ps

module immgen_tb;
    logic [31 : 0] instr;
    logic [2 : 0] instr_type;
    logic [31 : 0] imm;

immgen dut (
    .i_instr (instr),
    .i_instr_type (instr_type),
    .o_imm (imm)
);

localparam logic [2:0] IMM_I = 3'b000; // I-type (ADDI, LW, JALR, etc.)
localparam logic [2:0] IMM_S = 3'b001; // S-type (SB, SH, SW)
localparam logic [2:0] IMM_B = 3'b010; // B-type (BEQ, BNE, BLT, BGE, etc.)
localparam logic [2:0] IMM_U = 3'b011; // U-type (LUI, AUIPC)
localparam logic [2:0] IMM_J = 3'b100; // J-type (JAL)

task automatic check(
    input logic [31 : 0] instruction,
    input logic [2 : 0] instruction_type,
    input logic [31 : 0] expected);

    instr_type = instruction_type;
    instr = instruction;
    #1
    $display("instr = %0h instr_type = %0b | imm = %0h, expected %0h",
        instr, instr_type, imm, expected);

    assert(imm === expected)
        else $error("expected %0h got %0h", expected, imm);
endtask

initial begin

    check(32'hFFE08093, IMM_I, 32'hFFFFFFFE);
    check(32'h02512223, IMM_S, 32'h00000024);
    check(32'hFEDC_B2B7, IMM_U, 32'hFEDC_B000);
    check(32'h1234_52B7, IMM_U, 32'h1234_5000);
    check(32'hFE20_8CE3, IMM_B, 32'hFFFF_FFF8);  // beq x1, x2, -8
    check(32'h0020_8AE3, IMM_B, 32'h0000_0814);  // beq x1, x2, 2068

    // instr = 32'hFFE08093;
    // instr_type = 3'b000;
    // #1
    // $display("instr = %0h, imm = %0h, imm = %0d", instr, imm, imm);
    //
    // instr = 32'h02512223;
    // instr_type = 3'b001;
    // #1
    // $display("instr = %0h, imm = %0h, expected 00000024", instr, imm);


    $finish;
end
endmodule
