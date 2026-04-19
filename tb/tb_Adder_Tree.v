`timescale 1ns/1ps

module tb_Adder_Tree;

    parameter DWIDTH    = 32;
    parameter NUM_TESTS = 100;

    reg  signed [DWIDTH-1:0] In1_i;
    reg  signed [DWIDTH-1:0] In2_i;
    reg  signed [DWIDTH-1:0] In3_i;
    reg  signed [DWIDTH-1:0] In4_i;
    wire signed [DWIDTH-1:0] AT_o;

    integer i;
    integer pass_count;
    integer fail_count;

    reg signed [DWIDTH-1:0] expected;

    // DUT
    Adder_Tree #(
        .DWIDTH(DWIDTH)
    ) dut (
        .In1_i(In1_i),
        .In2_i(In2_i),
        .In3_i(In3_i),
        .In4_i(In4_i),
        .AT_o(AT_o)
    );

    // Golden model: match exact DUT behavior with 32-bit truncation at each stage
    function signed [DWIDTH-1:0] golden_adder_tree;
        input signed [DWIDTH-1:0] a;
        input signed [DWIDTH-1:0] b;
        input signed [DWIDTH-1:0] c;
        input signed [DWIDTH-1:0] d;
        reg   signed [DWIDTH-1:0] s1;
        reg   signed [DWIDTH-1:0] s2;
        reg   signed [DWIDTH-1:0] s3;
        begin
            s1 = a + b;
            s2 = c + d;
            s3 = s1 + s2;
            golden_adder_tree = s3;
        end
    endfunction

    initial begin
        pass_count = 0;
        fail_count = 0;

        $display("==========================================");
        $display(" Start Adder_Tree self-check testbench");
        $display(" DWIDTH    = %0d", DWIDTH);
        $display(" NUM_TESTS = %0d", NUM_TESTS);
        $display("==========================================");

        for (i = 0; i < NUM_TESTS; i = i + 1) begin
            In1_i = $random;
            In2_i = $random;
            In3_i = $random;
            In4_i = $random;

            #1;

            expected = golden_adder_tree(In1_i, In2_i, In3_i, In4_i);

            if (AT_o === expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] TC=%0d In1=%0d In2=%0d In3=%0d In4=%0d OUT=%0d",
                         i, In1_i, In2_i, In3_i, In4_i, AT_o);
            end
            else begin
                fail_count = fail_count + 1;
                $display("[FAIL] TC=%0d In1=%0d In2=%0d In3=%0d In4=%0d DUT=%0d EXP=%0d",
                         i, In1_i, In2_i, In3_i, In4_i, AT_o, expected);
                $display("       In1=0x%08h In2=0x%08h In3=0x%08h In4=0x%08h DUT=0x%08h EXP=0x%08h",
                         In1_i, In2_i, In3_i, In4_i, AT_o, expected);
            end
        end

        $display("==========================================");
        $display(" Test done");
        $display(" PASS = %0d", pass_count);
        $display(" FAIL = %0d", fail_count);
        $display("==========================================");

        if (fail_count == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILED");

        $finish;
    end

endmodule