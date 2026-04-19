`timescale 1ns/1ps

module tb_Mult;

    parameter DWIDTH = 32;
    parameter NUM_TESTS = 100;

    reg  signed [DWIDTH-1:0] A_i;
    reg  signed [DWIDTH-1:0] B_i;
    wire signed [DWIDTH-1:0] C_o;

    integer i;
    integer pass_count;
    integer fail_count;

    reg signed [DWIDTH-1:0] expected;
    reg signed [DWIDTH*2-1:0] product_ref;

    // DUT
    Mult #(
        .DWIDTH(DWIDTH)
    ) dut (
        .A_i(A_i),
        .B_i(B_i),
        .C_o(C_o)
    );

    // Golden model: match exact DUT behavior
    function signed [DWIDTH-1:0] golden_mult;
        input signed [DWIDTH-1:0] a;
        input signed [DWIDTH-1:0] b;
        reg   signed [DWIDTH*2-1:0] tmp;
        begin
            tmp = a * b;
            golden_mult = {tmp[DWIDTH*2-1], tmp[DWIDTH-2:0]};
        end
    endfunction

    initial begin
        pass_count = 0;
        fail_count = 0;

        // Optional seed display
        $display("==========================================");
        $display(" Start Mult self-check testbench");
        $display(" DWIDTH    = %0d", DWIDTH);
        $display(" NUM_TESTS = %0d", NUM_TESTS);
        $display("==========================================");

        for (i = 0; i < NUM_TESTS; i = i + 1) begin
            // Generate random 32-bit signed inputs
            A_i = $random;
            B_i = $random;

            #1;

            product_ref = A_i * B_i;
            expected    = golden_mult(A_i, B_i);

            if (C_o === expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] TC=%0d A=%0d B=%0d PROD=%0d DUT=%0d EXP=%0d",
                         i, A_i, B_i, product_ref, C_o, expected);
            end
            else begin
                fail_count = fail_count + 1;
                $display("[FAIL] TC=%0d A=%0d B=%0d PROD=%0d DUT=%0d EXP=%0d",
                         i, A_i, B_i, product_ref, C_o, expected);
                $display("       A=0x%08h B=0x%08h PROD=0x%016h DUT=0x%08h EXP=0x%08h",
                         A_i, B_i, product_ref, C_o, expected);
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