`timescale 1ns / 1ps;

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

initial begin
    instr = 32'hFFE08093;
    instr_type = 3'b000;
    #1
    $display("instr = %0h, imm = %0h, imm = %0d", instr, imm, imm);

    instr = 32'h02512223;
    instr_type = 3'b001;
    #1
    $display("instr = %0h, imm = %0h, expected 00000024", instr, imm);


    $finish;
end
endmodule
