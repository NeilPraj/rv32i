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
    // ADD: basic, wraparound, carry into the sign bit
    check(32'd2,        32'd3,        ALU_ADD,  32'd5);
    check(32'hFFFFFFFF, 32'd1,        ALU_ADD,  32'd0);
    check(32'h7FFFFFFF, 32'd1,        ALU_ADD,  32'h80000000);

    // SUB: operand order, negative result, borrow through all bits
    check(32'd5,        32'd3,        ALU_SUB,  32'd2);
    check(32'd3,        32'd5,        ALU_SUB,  32'hFFFFFFFE);
    check(32'd0,        32'd1,        ALU_SUB,  32'hFFFFFFFF);

    // SLL: smallest shift, largest shift, only the low 5 bits of b count
    check(32'd1,        32'd0,        ALU_SLL,  32'd1);
    check(32'd1,        32'd31,       ALU_SLL,  32'h80000000);
    check(32'd1,        32'd33,       ALU_SLL,  32'd2);

    // SRL fills with zeros, SRA fills with the sign bit
    check(32'h80000000, 32'd4,        ALU_SRL,  32'h08000000);
    check(32'h80000000, 32'd33,       ALU_SRL,  32'h40000000);
    check(32'h80000000, 32'd4,        ALU_SRA,  32'hF8000000);
    check(32'h80000000, 32'd33,       ALU_SRA,  32'hC0000000);
    check(32'h40000000, 32'd4,        ALU_SRA,  32'h04000000);

    // SLT is signed (-1 < 1), SLTU is unsigned (4294967295 > 1)
    check(32'hFFFFFFFF, 32'd1,        ALU_SLT,  32'd1);
    check(32'hFFFFFFFF, 32'd1,        ALU_SLTU, 32'd0);
    check(32'd5,        32'd5,        ALU_SLT,  32'd0);
    check(32'd5,        32'd5,        ALU_SLTU, 32'd0);

    // Bitwise: same inputs, three different answers
    check(32'hFF00FF00, 32'h0F0F0F0F, ALU_AND,  32'h0F000F00);
    check(32'hFF00FF00, 32'h0F0F0F0F, ALU_OR,   32'hFF0FFF0F);
    check(32'hFF00FF00, 32'h0F0F0F0F, ALU_XOR,  32'hF00FF00F);

    // Unused operation code gives 0
    check(32'd5,        32'd3,        4'b1111,  32'd0);

    $display("alu_tb finished");
    $finish;
end
endmodule
