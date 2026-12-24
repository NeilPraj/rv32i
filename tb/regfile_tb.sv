`timescale 1ns/1ps

module regfile_tb;
    logic clk;
    logic [4 : 0] ra1;
    logic [4 : 0] ra2;
    logic wren;
    logic [4 : 0] wraddr;
    logic [31 : 0] wrdata;

    logic [31 : 0] rd1;
    logic [31 : 0] rd2;

regfile dut (
    .i_clk    (clk),
    .i_ra1    (ra1),
    .i_ra2    (ra2),
    .i_wren   (wren),
    .i_wraddr (wraddr),
    .i_wrdata (wrdata),
    .o_rd1    (rd1),
    .o_rd2    (rd2)
);

initial clk = 1'b0;
always #5 clk = ~clk;

task automatic write(
    input logic write_enable,
    input logic [4 : 0] write_addr,
    input logic [31 : 0] data,
    input logic [31 : 0] expected);

    @(negedge clk);
    wren = write_enable;
    wraddr = write_addr;
    ra1 = write_addr;
    wrdata = data;

    @(posedge clk);
    @(negedge clk);
       $display("wren = %0d addr = %0d data = %0d got %0d expected %0d",
           wren, wraddr, wrdata, rd1, expected);
    assert(rd1 === expected)
        else $error(
            "wren = %0d addr = %0d data = %0d | got %0d expected %0d",
            wren, write_addr, data, rd1, expected);
endtask

initial begin
    ra1 = '0;
    ra2 = '0;

    //Test normal write to reg 1
    write(1, 5'd1, 32'd32, 32'd32);

    //Test normal write to reg 0
    write(1, 5'd0, 32'd32, 32'd0);

    //Test normal write to reg 1 again
    write(1, 5'd1, 32'd64, 32'd64);

    //Test wren
    write(0, 5'd2, 32'd32, 32'd0);


    $finish;
end
endmodule
