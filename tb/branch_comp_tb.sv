`timescale 1ns/1ps

module branch_comp_tb;
    logic [31 : 0] rs1;
    logic [31 : 0] rs2;
    logic [ 2 : 0] branch_op;
    logic taken;


    int errors = 0;

    branch_comparator dut (
        .i_rs1 (rs1),
        .i_rs2 (rs2),
        .i_branch_op (branch_op),
        .o_taken (taken)
    );

    task automatic check(
        input string op,
        input logic [31:0] rs1_in,
        input logic [31:0] rs2_in,
        input logic [2 :0] bop_in,
        input logic exp_taken);
    rs1 = rs1_in;
    rs2 = rs2_in;
    branch_op = bop_in;
    #1;

    assert(exp_taken === taken)
    else begin
        errors++;
        $error("%s: rs1=0x%08h rs2=0x%08h BOP=%03b | expected %0d got %0d",
            op, rs1, rs2, branch_op, exp_taken, taken);
    end

    endtask

    initial begin
        // BEQ (3'b000): rs1 == rs2
        check("BEQ equal pos",     32'h0000_0005, 32'h0000_0005, 3'b000, 1'b1);
        check("BEQ equal neg",     32'hFFFF_FFFF, 32'hFFFF_FFFF, 3'b000, 1'b1);
        check("BEQ not equal",     32'h0000_0005, 32'h0000_0006, 3'b000, 1'b0);
        check("BEQ sign bit diff", 32'h0000_0000, 32'h8000_0000, 3'b000, 1'b0);

        // BNE (3'b001): rs1 != rs2
        check("BNE not equal",     32'h0000_0005, 32'h0000_0006, 3'b001, 1'b1);
        check("BNE sign bit diff", 32'h0000_0000, 32'h8000_0000, 3'b001, 1'b1);
        check("BNE equal",         32'hFFFF_FFFF, 32'hFFFF_FFFF, 3'b001, 1'b0);

        // BLT (3'b100): signed rs1 < rs2
        check("BLT neg < pos",     32'hFFFF_FFFF, 32'h0000_0001, 3'b100, 1'b1); // -1 < 1
        check("BLT pos < neg",     32'h0000_0001, 32'hFFFF_FFFF, 3'b100, 1'b0); //  1 < -1
        check("BLT neg < neg",     32'hFFFF_FFFB, 32'hFFFF_FFFF, 3'b100, 1'b1); // -5 < -1
        check("BLT min < max",     32'h8000_0000, 32'h7FFF_FFFF, 3'b100, 1'b1); // -2^31 < 2^31-1
        check("BLT equal",         32'hFFFF_FFFF, 32'hFFFF_FFFF, 3'b100, 1'b0);

        // BGE (3'b101): signed rs1 >= rs2
        check("BGE pos >= neg",    32'h0000_0001, 32'hFFFF_FFFF, 3'b101, 1'b1); //  1 >= -1
        check("BGE neg >= pos",    32'hFFFF_FFFF, 32'h0000_0001, 3'b101, 1'b0); // -1 >= 1
        check("BGE max >= min",    32'h7FFF_FFFF, 32'h8000_0000, 3'b101, 1'b1); // 2^31-1 >= -2^31
        check("BGE equal neg",     32'hFFFF_FFFF, 32'hFFFF_FFFF, 3'b101, 1'b1);

        // BLTU (3'b110): unsigned rs1 < rs2
        check("BLTU small < max",  32'h0000_0001, 32'hFFFF_FFFF, 3'b110, 1'b1); // 1 < 2^32-1
        check("BLTU max < small",  32'hFFFF_FFFF, 32'h0000_0001, 3'b110, 1'b0); // 2^32-1 < 1
        check("BLTU MSB boundary", 32'h7FFF_FFFF, 32'h8000_0000, 3'b110, 1'b1);
        check("BLTU equal",        32'hFFFF_FFFF, 32'hFFFF_FFFF, 3'b110, 1'b0);

        // BGEU (3'b111): unsigned rs1 >= rs2
        check("BGEU max >= small", 32'hFFFF_FFFF, 32'h0000_0001, 3'b111, 1'b1); // 2^32-1 >= 1
        check("BGEU small >= max", 32'h0000_0001, 32'hFFFF_FFFF, 3'b111, 1'b0); // 1 >= 2^32-1
        check("BGEU MSB boundary", 32'h8000_0000, 32'h7FFF_FFFF, 3'b111, 1'b1);
        check("BGEU equal",        32'h8000_0000, 32'h8000_0000, 3'b111, 1'b1);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("FAILED with %0d error(s)", errors);

        $finish;
    end

endmodule;
