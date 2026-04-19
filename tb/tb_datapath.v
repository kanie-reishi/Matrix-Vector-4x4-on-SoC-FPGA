`timescale 1ns/1ps

module tb_datapath;

    parameter DWIDTH = 32;
    parameter TEST_COUNT = 100;

    reg                         CLK;
    reg                         RST;
    reg                         execute_i;

    reg signed [DWIDTH-1:0]     M_data0_i, M_data1_i, M_data2_i, M_data3_i;
    reg signed [DWIDTH-1:0]     VI_data0_i, VI_data1_i, VI_data2_i, VI_data3_i;

    wire signed [DWIDTH-1:0]    VO_data_o;
    wire                        VO_data_valid_o;

    // Memory
    reg [31:0] input_mem  [0:TEST_COUNT*20-1];
    reg [31:0] golden_mem [0:TEST_COUNT*4-1];

    integer tc;
    integer base_in;
    integer base_golden;

    // DUT
    datapath #(.DWIDTH(DWIDTH)) dut (
        .CLK(CLK),
        .RST(RST),
        .execute_i(execute_i),

        .M_data0_i(M_data0_i),
        .M_data1_i(M_data1_i),
        .M_data2_i(M_data2_i),
        .M_data3_i(M_data3_i),

        .VI_data0_i(VI_data0_i),
        .VI_data1_i(VI_data1_i),
        .VI_data2_i(VI_data2_i),
        .VI_data3_i(VI_data3_i),

        .VO_data_o(VO_data_o),
        .VO_data_valid_o(VO_data_valid_o)
    );

    // Clock
    always #5 CLK = ~CLK;

    initial begin
        CLK = 0;
        RST = 0;
        execute_i = 0;

        // Load data
        $readmemh("input.txt", input_mem);
        $readmemh("golden.txt", golden_mem);

        // Reset
        #20;
        RST = 1;

        // Run test
        for (tc = 0; tc < TEST_COUNT; tc = tc + 1) begin
            base_in = tc * 20;
            base_golden = tc * 4;

            // 👉 test row 0 (bạn có thể mở rộng loop cho 4 row)
            M_data0_i = input_mem[base_in + 0];
            M_data1_i = input_mem[base_in + 1];
            M_data2_i = input_mem[base_in + 2];
            M_data3_i = input_mem[base_in + 3];

            VI_data0_i = input_mem[base_in + 16];
            VI_data1_i = input_mem[base_in + 17];
            VI_data2_i = input_mem[base_in + 18];
            VI_data3_i = input_mem[base_in + 19];

            // Trigger
            @(posedge CLK);
            execute_i = 1;



            // Wait for valid
            @(posedge CLK);
            if (VO_data_valid_o) begin
                if (VO_data_o !== golden_mem[base_golden + 0]) begin
                    $display("❌ FAIL tc=%0d: expected=%h, got=%h",
                             tc, golden_mem[base_golden + 0], VO_data_o);
                end else begin
                    $display("✅ PASS tc=%0d", tc);
                end
            end
            @(posedge CLK);
            execute_i = 0;
            #10;
        end

        $display("Simulation DONE");
        $finish;
    end

endmodule