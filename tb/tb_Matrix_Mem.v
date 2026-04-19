`timescale 1ns/1ps

module tb_Matrix_Mem;

    parameter AWIDTH = 4;
    parameter DWIDTH = 32;

    reg                         CLK;
    reg                         wvalid_i;
    reg      [AWIDTH-1:0]       waddr_i;
    reg signed [DWIDTH-1:0]     wdata_i;
    reg      [1:0]              raddr_i;

    wire signed [DWIDTH-1:0]    M_In1_o;
    wire signed [DWIDTH-1:0]    M_In2_o;
    wire signed [DWIDTH-1:0]    M_In3_o;
    wire signed [DWIDTH-1:0]    M_In4_o;

    integer i;

    // DUT
    Matrix_Mem #(
        .AWIDTH(AWIDTH),
        .DWIDTH(DWIDTH)
    ) dut (
        .CLK(CLK),
        .wvalid_i(wvalid_i),
        .waddr_i(waddr_i),
        .wdata_i(wdata_i),
        .raddr_i(raddr_i),
        .M_In1_o(M_In1_o),
        .M_In2_o(M_In2_o),
        .M_In3_o(M_In3_o),
        .M_In4_o(M_In4_o)
    );

    // Clock
    initial begin
        CLK = 0;
        forever #5 CLK = ~CLK;
    end

    // Read helper
    task read_row;
        input [1:0] addr;
        begin
            raddr_i = addr;
            #1;
            $display("raddr=%0d -> %0d %0d %0d %0d",
                     raddr_i, M_In1_o, M_In2_o, M_In3_o, M_In4_o);
        end
    endtask

    initial begin
        wvalid_i = 0;
        waddr_i  = 0;
        wdata_i  = 0;
        raddr_i  = 0;

        $display("========================================");
        $display(" Sequential write test (waddr 0->15)");
        $display("========================================");

        // Write sequentially
        for (i = 0; i < 16; i = i + 1) begin
            @(negedge CLK);
            wvalid_i = 1'b1;
            waddr_i  = i;
            wdata_i  = i + 1;   // data = 1..16 cho dễ debug
        end

        @(negedge CLK);
        wvalid_i = 0;

        #10;

        $display("========================================");
        $display(" Read results");
        $display("========================================");

        read_row(2'd0);
        read_row(2'd1);
        read_row(2'd2);
        read_row(2'd3);

        #10;
        $finish;
    end

endmodule