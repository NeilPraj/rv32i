`timescale 1ns / 1ps

module alu_tb;
    logic [31 : 0] i_opA;
    logic [31 : 0] i_opB;
    logic [ 3 : 0] i_alu_op;
    logic [31 : 0] o_res;

alu dut (
    .i_opA (i_opA),
    .i_opB (i_opB),
    .i_alu_op (i_alu_op),
    .o_res (o_res)
);


   localparam logic [3:0] ALU_ADD  = 4'b0000;
   localparam logic [3:0] ALU_SUB  = 4'b0001;
   localparam logic [3:0] ALU_SLL  = 4'b0010;
   localparam logic [3:0] ALU_SLT  = 4'b0011;
   localparam logic [3:0] ALU_SLTU = 4'b0100;
   localparam logic [3:0] ALU_XOR  = 4'b0101;
   localparam logic [3:0] ALU_SRL  = 4'b0110;
   localparam logic [3:0] ALU_SRA  = 4'b0111;
   localparam logic [3:0] ALU_OR   = 4'b1000;
   localparam logic [3:0] ALU_AND  = 4'b1001;

initial begin
    i_alu_op = ALU_ADD;
    i_opA = 32'd32;
    i_opB = 32'd32;
    #10
    $display("aluOP = %0b | opA = %0x | opB = %0x || res = %0x", i_alu_op, i_opA, i_opB, o_res);
    assert (o_res == 32'd64)
        else $error("Basic addition failure. Expected 64 got %0d", o_res);

    $finish;

end
endmodule
