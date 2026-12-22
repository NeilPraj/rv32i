`timescale 1ns / 1ps

module counter_tb;
    logic clk;
    logic rst_n;
    logic [31 : 0] data_out;

counter_up_unsigned dut (
    .i_clk (clk),
    .i_rst (rst_n),
    .o_cnt (data_out)
);

initial clk = 1'b0;
always #5 clk = ~clk;

initial begin
    rst_n = 1'b0;

    rst_n = 0; //Active low reset

    repeat (2) @(posedge clk);

    rst_n = ~rst_n; //Release reset

    repeat (10) @(posedge clk);

    $finish;
end

endmodule

