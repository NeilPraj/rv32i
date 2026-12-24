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

task automatic write_reg(input logic [4 : 0] addr, input logic[31 : 0] data);
    @(negedge clk);
    wren = 1'b1;
    wraddr = addr;
    wrdata = data;

    @(posedge clk);
    @(negedge clk);
    wren = 1'b0;
endtask


task automatic check_read(input logic [4:0] addr1, input logic [31:0] expected1,
                          input logic [4:0] addr2, input logic [31:0] expected2);
    ra1 = addr1;
    ra2 = addr2;
    #1;

    assert(rd1 === expected1)
        else $error(
            "rd1 mismatch: addr1 = %0d | got %0d expected %0d",
            addr1, rd1, expected1);

    assert(rd2 === expected2)
        else $error(
            "rd2 mismatch: addr2 = %0d | got %0d expected %0d",
            addr2, rd2, expected2);
endtask

initial begin
    ra1 = '0;
    ra2 = '0;

    //Write to reg 1
    write_reg(5'd1, 32'd32);
    //Write to reg 2
    write_reg(5'd2, 32'd32);
    //Check values
    check_read(5'd1, 32'd32, 5'd2, 32'd32);

    //Check that each register actually writes to the correct reg
    for(int i = 0; i < 32; i++) begin
        write_reg(i, i);
        $display("Writing value %0d to register %0d", i, i);
    end

    for(int i = 0; i < 32; i++) begin
        check_read(5'd0, 32'd0, i, i);
        $display("Checking register %0d", i);
    end


    //Ensure reads are combinational
    write_reg(5'd1, 32'hDEADBEEF);
    #1 //Pause
    check_read(5'd1, 32'hDEADBEEF, 5'd1, 32'hDEADBEEF);


    //Check that x0 can't be overwritten
    write_reg(5'd0, 32'hDEADBEEF);
    check_read(5'd0, 32'd0, 5'd0, 32'd0);

    //Check wren
    write_reg(5'd5, 32'hFFFFFFFF);
    @(negedge clk);
    wraddr = 5'd5;
    wrdata = 32'd0;
    wren = 1'b0;

    @(posedge clk);
    @(negedge clk);
    check_read(5'd5, 32'hFFFFFFFF, 5'd5, 32'hFFFFFFFF);


    write_reg(5'd6, 32'd0);
    @(negedge clk);
    wraddr = 5'd6;
    wrdata = 32'hFFFFFFFF;
    wren = 1'b1;
    check_read(5'd6, 32'd0, 5'd6, 32'd0);
    @(posedge clk);
    check_read(5'd6, 32'hFFFFFFFF, 5'd6, 32'hFFFFFFFF);








    $finish;
end
endmodule
