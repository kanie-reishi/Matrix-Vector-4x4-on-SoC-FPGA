`timescale 1ns/1ps

module tb_Vector_Mem;

    parameter AWIDTH = 2;
    parameter DWIDTH = 32;

    reg                         CLK;
    reg                         wvalid_i;
    reg      [AWIDTH-1:0]       waddr_i;
    reg signed [DWIDTH-1:0]     wdata_i;

    wire signed [DWIDTH-1:0]    V_In1_o;
    wire signed [DWIDTH-1:0]    V_In2_o;
    wire signed [DWIDTH-1:0]    V_In3_o;
    wire signed [DWIDTH-1:0]    V_In4_o;

    integer i;

    // DUT
    Vector_Mem #(
        .AWIDTH(AWIDTH),
        .DWIDTH(DWIDTH)
    ) dut (
        .CLK(CLK),
        .wvalid_i(wvalid_i),
        .waddr_i(waddr_i),
        .wdata_i(wdata_i),
        .V_In1_o(V_In1_o),
        .V_In2_o(V_In2_o),
        .V_In3_o(V_In3_o),
        .V_In4_o(V_In4_o)
    );

    // Clock
    initial begin
        CLK = 0;
        forever #5 CLK = ~CLK;
    end

    initial begin
        wvalid_i = 0;
        waddr_i  = 0;
        wdata_i  = 0;

        $display("========================================");
        $display(" Sequential write test (waddr 0->15)");
        $display("========================================");

        // Write sequentially
        for (i = 0; i < 4; i = i + 1) begin
            @(negedge CLK);
            wvalid_i = 1'b1;
            waddr_i  = i;
            wdata_i  = i + 1;   // data = 1..16 cho dễ debug
        end

        @(negedge CLK);
        wvalid_i = 0;

        #10;
        $finish;
    end

endmodule