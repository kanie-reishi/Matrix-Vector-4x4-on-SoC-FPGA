`timescale 1ns/1ps

module tb_Datapath_file;

    parameter DWIDTH = 32;
    parameter MATRIX_TESTS = 100;
    parameter DP_TESTS = MATRIX_TESTS * 4;

    parameter INPUT_WORDS_PER_MATRIX  = 20;
    parameter GOLDEN_WORDS_PER_MATRIX = 4;

    reg                         CLK;
    reg                         RST;
    reg                         enable_i;

    reg  signed [DWIDTH-1:0]    M_In1_i;
    reg  signed [DWIDTH-1:0]    M_In2_i;
    reg  signed [DWIDTH-1:0]    M_In3_i;
    reg  signed [DWIDTH-1:0]    M_In4_i;

    reg  signed [DWIDTH-1:0]    V_In1_i;
    reg  signed [DWIDTH-1:0]    V_In2_i;
    reg  signed [DWIDTH-1:0]    V_In3_i;
    reg  signed [DWIDTH-1:0]    V_In4_i;

    wire signed [DWIDTH-1:0]    V_OUT_o;
    wire                        V_OUT_valid_o;

    reg [31:0] input_mem  [0:MATRIX_TESTS*INPUT_WORDS_PER_MATRIX-1];
    reg [31:0] golden_mem [0:MATRIX_TESTS*GOLDEN_WORDS_PER_MATRIX-1];

    integer matrix_tc;
    integer row_idx;
    integer base_in;
    integer base_golden;
    integer pass_count;
    integer fail_count;

    reg signed [DWIDTH-1:0] expected_out;

    // DUT
    Datapath #(
        .DWIDTH(DWIDTH)
    ) dut (
        .CLK(CLK),
        .RST(RST),
        .enable_i(enable_i),

        .M_In1_i(M_In1_i),
        .M_In2_i(M_In2_i),
        .M_In3_i(M_In3_i),
        .M_In4_i(M_In4_i),

        .V_In1_i(V_In1_i),
        .V_In2_i(V_In2_i),
        .V_In3_i(V_In3_i),
        .V_In4_i(V_In4_i),

        .V_OUT_o(V_OUT_o),
        .V_OUT_valid_o(V_OUT_valid_o)
    );

    // Clock
    initial begin
        CLK = 1'b0;
        forever #5 CLK = ~CLK;
    end

    // Optional waveform dump
    initial begin
        $dumpfile("tb_Datapath_file.vcd");
        $dumpvars(0, tb_Datapath_file);
    end

    initial begin
        pass_count = 0;
        fail_count = 0;

        enable_i = 0;
        M_In1_i = 0; M_In2_i = 0; M_In3_i = 0; M_In4_i = 0;
        V_In1_i = 0; V_In2_i = 0; V_In3_i = 0; V_In4_i = 0;

        // Read memory files
        $readmemh("/home/ubuntu/SoC_Can_Ban/Luan/Class_2/Buoi_8/Code_C/input.txt",  input_mem);
        $readmemh("/home/ubuntu/SoC_Can_Ban/Luan/Class_2/Buoi_8/Code_C/golden.txt", golden_mem);

        // Reset
        RST = 1'b0;
        repeat (2) @(posedge CLK);
        RST = 1'b1;
        @(posedge CLK);

        $display("==============================================");
        $display(" Datapath file-based self-check testbench");
        $display(" MATRIX_TESTS = %0d", MATRIX_TESTS);
        $display(" DP_TESTS     = %0d", DP_TESTS);
        $display("==============================================");

        for (matrix_tc = 0; matrix_tc < MATRIX_TESTS; matrix_tc = matrix_tc + 1) begin
            base_in     = matrix_tc * INPUT_WORDS_PER_MATRIX;
            base_golden = matrix_tc * GOLDEN_WORDS_PER_MATRIX;

            // Vector is shared for all 4 rows of one matrix testcase
            V_In1_i = input_mem[base_in + 16];
            V_In2_i = input_mem[base_in + 17];
            V_In3_i = input_mem[base_in + 18];
            V_In4_i = input_mem[base_in + 19];

            for (row_idx = 0; row_idx < 4; row_idx = row_idx + 1) begin
                // Select one row of the matrix
                M_In1_i = input_mem[base_in + row_idx*4 + 0];
                M_In2_i = input_mem[base_in + row_idx*4 + 1];
                M_In3_i = input_mem[base_in + row_idx*4 + 2];
                M_In4_i = input_mem[base_in + row_idx*4 + 3];

                expected_out = golden_mem[base_golden + row_idx];

                enable_i = 1'b1;
                @(posedge CLK);
                #1;

                if ((V_OUT_valid_o === 1'b1) && (V_OUT_o === expected_out)) begin
                    pass_count = pass_count + 1;
                    $display("[PASS] MATRIX_TC=%0d ROW=%0d OUT=%0d EXP=%0d",
                             matrix_tc, row_idx, V_OUT_o, expected_out);
                end
                else begin
                    fail_count = fail_count + 1;
                    $display("[FAIL] MATRIX_TC=%0d ROW=%0d DUT_OUT=%0d EXP_OUT=%0d VALID=%0d",
                             matrix_tc, row_idx, V_OUT_o, expected_out, V_OUT_valid_o);
                    $display("       M_ROW = [%0d %0d %0d %0d]",
                             M_In1_i, M_In2_i, M_In3_i, M_In4_i);
                    $display("       VEC   = [%0d %0d %0d %0d]",
                             V_In1_i, V_In2_i, V_In3_i, V_In4_i);
                    $display("       HEX   = M[%08h %08h %08h %08h] V[%08h %08h %08h %08h] DUT=%08h EXP=%08h",
                             M_In1_i, M_In2_i, M_In3_i, M_In4_i,
                             V_In1_i, V_In2_i, V_In3_i, V_In4_i,
                             V_OUT_o, expected_out);
                end
            end

            // Optional idle cycle between matrix testcases
            enable_i = 1'b0;
            @(posedge CLK);
            #1;
        end

        $display("==============================================");
        $display(" TEST DONE");
        $display(" PASS = %0d", pass_count);
        $display(" FAIL = %0d", fail_count);
        $display("==============================================");

        if (fail_count == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILED");

        $finish;
    end

endmodule