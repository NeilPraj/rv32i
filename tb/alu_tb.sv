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


    task automatic check(input logic [31 : 0] a, input logic [31 : 0] b,
            input logic [3:0] op,
            input logic [31 : 0] expected);

        i_opA = a;
        i_opB = b;
        i_alu_op = op;
        #1
        assert(o_res === expected)
            else $error("a = %0d b = %0d op = %0b | got %0d, expected %0d",
                a, b, op, o_res, expected);
    endtask



initial begin
    check(32'd32, 32'd32, ALU_ADD, 32'd64);
    check(32'hFFFFFFFF, 32'h00000001, ALU_ADD, 32'd0);
    check(32'h7FFFFFFF, 32'h00000001, ALU_ADD, 32'h80000000);

    check(32'd32, 32'd32, ALU_SUB, 32'd0);
    check(32'd3, 32'd5, ALU_SUB, 32'hFFFFFFFE);
    check(32'd0, 32'hFFFFFFFF, ALU_SUB, 32'hFFFFFFFF);

    check(32'd0, 32'd1, ALU_SLL, 32'd1);
    check(32'd1, 32'd31, ALU_SLL, 32'h80000000);
    check(32'd1, 32'd33, ALU_SLL, 32'd2);

    check(32'h80000000, 32'd33, ALU_SRL, 32'h40000000);
    $display("Finished running tasks");


    $finish;

end
endmodule
