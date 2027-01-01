`timescale 1ns/1ps

module program_counter_tb;
    logic clk;
    logic rst_n;
    logic take_target;
    logic [31:1] target;
    logic [31:0] pc;
    logic [31:0] pc4;

program_counter dut (
    .i_clk         (clk),
    .i_rst_n       (rst_n),
    .i_take_target (take_target),
    .i_target      (target),
    .o_pc          (pc),
    .o_pc4         (pc4)
);

initial clk = 1'b0;
always #5 clk = ~clk;

task automatic reset_pc();
    @(negedge clk)
    rst_n = 1'b0;
    take_target = 1'b0;

    @(posedge clk)
    @(negedge clk)
    $display("PC has been reset to 0x%0h", pc);

endtask


task automatic check_reset();
    @(negedge clk);
    rst_n = 1'b0;
    take_target = 1'b0;
    repeat (5) @(posedge clk);

    @(negedge clk);
    assert(pc === 32'h0)
        else $error("After 5 cycles, expected pc = 0, got 0x%0h", pc);
endtask;

task automatic check_reset_beats_target();
    @(negedge clk);
    rst_n = 1'b0;
    take_target = 1'b1;
    target = 31'h7FFF_FFFF;

    @(posedge clk);
    @(negedge clk);
    assert(pc === 32'h0)
        else $error("Reset should beat target, expected pc = 0, got 0x%08h", pc);
    take_target = 1'b0;
endtask;

task automatic check_pc_advances();

    reset_pc();
    @(negedge clk);
    rst_n = 1'b1;

    repeat(5) @(posedge clk);

    @(negedge clk);
    assert(pc === 32'h0000_0014)
        else $error("After 5 cycles expected pc = 0x14, got 0x%0h", pc);
    assert(pc4 === 32'h0000_0018)
        else $error("After 5 cycles expected pc4 = 0x18 got 0x%0h", pc4);
    reset_pc();
endtask

task automatic check_pc_takes_target();
    reset_pc();

    @(negedge clk);
    rst_n = 1'b1;
    target = 31'h7FFF_FFFF;
    take_target = 1'b1;

    @(posedge clk);
    @(negedge clk);
    assert (pc === 32'hFFFF_FFFE)
        else $error("Expected pc = 0xFFFF_FFFE, got 0x%08h", pc);
    assert (pc4 === 32'h0000_0002)
        else $error("Expected wrap around pc4 = 0x0000_0002, got 0x%08h", pc4);

    target = 31'h0000_0080;
    take_target = 1'b1;

    @(posedge clk);
    @(negedge clk);
    assert (pc === 32'h0000_0100)
        else $error("Expected pc = 0x0000_0100, got 0x%08h", pc);
    assert (pc4 === 32'h0000_0104)
        else $error("Expected pc4 = 0x0000_0104, got 0x%08h", pc4);

    take_target = 1'b0;
    @(posedge clk);
    @(negedge clk);
    assert (pc === 32'h0000_0104)
        else $error("Expected pc = 0x0000_0104, got 0x%08h", pc);
    assert (pc4 === 32'h0000_0108)
        else $error("Expected pc4 = 0x0000_0108, got 0x%08h", pc4);

endtask;

initial begin

    //$monitor("t=%0t rst_n=%b pc=%h pc4=%h", $time, rst_n, pc, pc4);
    rst_n = 1'b1;
    take_target = 1'b0;
    target = '0;

    check_reset();
    check_reset_beats_target();
    check_pc_advances();
    check_pc_takes_target();


    $finish;
end

endmodule
