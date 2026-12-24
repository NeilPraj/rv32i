`timescale 1ns / 1ps;

module immgen_tb;
    logic [31 : 0] instr;
    logic [31 : 0] imm;

immgen dut (
    .i_instr (instr),
    .o_imm (imm)
);

initial begin
    instr = 31'h00308093;
    #1
    $display("instr = %0h, imm = %0h, imm = %0d", instr, imm, imm);


    $finish;
end
endmodule
