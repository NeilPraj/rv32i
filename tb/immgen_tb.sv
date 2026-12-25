`timescale 1ns / 1ps

module immgen_tb;

    // Format select values, must match rv32i_pkg.vhd
    localparam logic [2:0] IMM_I = 3'b000;
    localparam logic [2:0] IMM_S = 3'b001;
    localparam logic [2:0] IMM_B = 3'b010;
    localparam logic [2:0] IMM_U = 3'b011;
    localparam logic [2:0] IMM_J = 3'b100;

    logic [31:0] instr;
    logic [2:0]  instr_type;
    logic [31:0] imm;

    int errors = 0;

    immgen dut (
        .i_instr      (instr),
        .i_instr_type (instr_type),
        .o_imm        (imm)
    );

    task automatic check(
        input string       name,
        input logic [31:0] instruction,
        input logic [2:0]  instruction_type,
        input logic [31:0] expected);

        instr      = instruction;
        instr_type = instruction_type;
        #1;

        assert (imm === expected)
        else begin
            errors++;
            $error("%s: instr = %08h | got %08h, expected %08h",
                name, instruction, imm, expected);
        end
    endtask

    initial begin

        // I-type: imm[11:0]
        check("addi x1, x2, -5",    32'hFFB1_0093, IMM_I, 32'hFFFF_FFFB);
        check("addi x1, x0, 1234",  32'h4D20_0093, IMM_I, 32'h0000_04D2);

        // S-type: imm[11:5], imm[4:0]
        check("sw x5, -4(x2)",      32'hFE51_2E23, IMM_S, 32'hFFFF_FFFC);
        check("sw x5, 1234(x2)",    32'h4C51_2923, IMM_S, 32'h0000_04D2);

        // B-type: imm[12|10:5], imm[4:1|11], bit 0 is always 0
        check("beq x1, x2, -8",     32'hFE20_8CE3, IMM_B, 32'hFFFF_FFF8);
        check("beq x1, x2, 2068",   32'h0020_8AE3, IMM_B, 32'h0000_0814);

        // U-type: imm[31:12], low 12 bits are always 0
        check("lui x5, 0xFEDCB",    32'hFEDC_B2B7, IMM_U, 32'hFEDC_B000);
        check("lui x5, 0x12345",    32'h1234_52B7, IMM_U, 32'h1234_5000);

        // J-type: imm[20|10:1|11|19:12], bit 0 is always 0
        check("jal x1, -4",         32'hFFDF_F0EF, IMM_J, 32'hFFFF_FFFC);
        check("jal x1, 0x12A34",    32'h2351_20EF, IMM_J, 32'h0001_2A34);

        // An unused select value gives 0
        check("unused select",      32'hFFFF_FFFF, 3'b111, 32'h0000_0000);

        if (errors == 0) $display("immgen_tb: PASS");
        else             $display("immgen_tb: FAIL, %0d check(s) failed", errors);

        $finish;
    end

endmodule
