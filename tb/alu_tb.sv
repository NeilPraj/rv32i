`timescale 1ns / 1ps

module alu_tb;
    logic [31 : 0] i_opA;
    logic [31 : 0] i_opB;
    logic [ 3 : 0] i_alu_op;
    logic [31 : 0] o_res;

initial begin
    i_alu_op = 4'b0000;
    i_opA = 32'd32;
    i_opB = 32'd32;
    #10
    $display("aluOP = %0b | opA = %0x | opB = %0x || res = %0x", i_alu_op, i_opA, i_opB, o_res);
    assert (o_res == 32'd64)
        else $error("Basic addition failure. Expected 64 got %0d", result);

    $finish;

end
endmodule
