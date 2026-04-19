`timescale 1ns/1ps

module matrix_vector_4x4_core #(
    parameter DWIDTH                            = 32,
    parameter WAWIDTH                           = 7,
    parameter RAWIDTH                           = 3,
    parameter MAWIDTH                           = 4,
    parameter VAWIDTH                           = 2
)(
    input wire                                  CLK,
    input wire                                  RST,

    // External write channel
    input wire                                  wvalid_i,
    input wire [WAWIDTH - 1:0]                  waddr_i,
    input wire [DWIDTH - 1:0]                   wdata_i,

    // External read channel
    input wire                                  arvalid_i,
    input wire [RAWIDTH - 1:0]                  raddr_i,
    output wire [DWIDTH - 1:0]                  rdata_o
);
    //======================================//
    //             Internal wires           //
    //======================================//
    
    // Arbiter <-> Controller
    wire                                        load_flag_w;
    wire                                        start_flag_w;
    wire                                        done_flag_w;
    wire                                        complete_w;
    wire [1:0]                                  state_w;   

    // Controller -> Datapath
    wire                                        execute_w;
    
    // Controller -> Matrix Bank Memory
    wire [1:0]                                  CTRL_MBM_raddr_w;
    wire                                        CTRL_MBM_rd_en_w;
    
    // Controller -> Vector Input Bank Memory
    wire                                        CTRL_VIBM_rd_en_w;
    
    // Arbiter -> Matrix Bank Memory
    wire [MAWIDTH - 1:0]                        MBM_waddr_w;
    wire                                        MBM_awvalid_w;
    wire [DWIDTH - 1:0]                         MBM_wdata_w;
    
    // Arbiter -> Vector Input Bank Memory
    wire [VAWIDTH - 1:0]                        VIBM_waddr_w;
    wire                                        VIBM_awvalid_w;
    wire [DWIDTH - 1:0]                         VIBM_wdata_w;
    
    // Arbiter -> Vector Output Memory
    wire [VAWIDTH - 1:0]                        VOM_raddr_w;
    wire                                        VOM_arvalid_w;
    
    // Vector Output Memory -> Arbiter
    wire [DWIDTH - 1:0]                         VOM_rdata_w;

    // Matrix Bank Memory <-> Datapath
    wire signed [DWIDTH - 1:0]                  MBM_data0_w;
    wire signed [DWIDTH - 1:0]                  MBM_data1_w;
    wire signed [DWIDTH - 1:0]                  MBM_data2_w;
    wire signed [DWIDTH - 1:0]                  MBM_data3_w;
    
    // Vector Input Bank Memory <-> Datapath
    wire signed [DWIDTH - 1:0]                  VIBM_data0_w;
    wire signed [DWIDTH - 1:0]                  VIBM_data1_w;
    wire signed [DWIDTH - 1:0]                  VIBM_data2_w;
    wire signed [DWIDTH - 1:0]                  VIBM_data3_w;
    
    // Datapath -> Vector Output Memory
    wire signed [DWIDTH - 1:0]                  VOM_data_w;
    wire                                        VOM_valid_w;
    
    //======================================//
    //           Instantiate Modules        //
    //======================================//
    
    // Arbiter
    arbiter #(
        .DWIDTH(DWIDTH),
        .WAWIDTH(WAWIDTH),
        .RAWIDTH(RAWIDTH),
        .MAWIDTH(MAWIDTH),
        .VAWIDTH(VAWIDTH)
    ) arbiter_inst (
        .CLK(CLK),
        .RST(RST),

        // External write channel
        .awvalid_i(wvalid_i),
        .waddr_i(waddr_i),
        .wdata_i(wdata_i),

        // External read channel
        .arvalid_i(arvalid_i),
        .raddr_i(raddr_i),
        .rdata_o(rdata_o),

        // Internal signals
        // Controller <-> Arbiter
        .load_flag_o(load_flag_w),
        .start_flag_o(start_flag_w),
        .done_flag_o(done_flag_w),
        .complete_i(complete_w),
        .state_i(state_w),

        // Arbiter -> Matrix Bank Memory
        .MBM_waddr_o(MBM_waddr_w),
        .MBM_awvalid_o(MBM_awvalid_w),
        .MBM_wdata_o(MBM_wdata_w),

        // Arbiter -> Vector Input Bank Memory
        .VIBM_waddr_o(VIBM_waddr_w),
        .VIBM_awvalid_o(VIBM_awvalid_w),
        .VIBM_wdata_o(VIBM_wdata_w),

        // Arbiter -> Vector Output Memory
        .VOM_raddr_o(VOM_raddr_w),
        .VOM_arvalid_o(VOM_arvalid_w),
        .VOM_rdata_i(VOM_rdata_w)
    );

    // Controller
    controller #(
        .DWIDTH(DWIDTH),
        .WAWIDTH(WAWIDTH),
        .RAWIDTH(RAWIDTH),
        .MAWIDTH(MAWIDTH),
        .VAWIDTH(VAWIDTH)
    ) controller_inst (
        .CLK(CLK),
        .RST(RST),

        // Controller <-> Arbiter
        .load_flag_i(load_flag_w),
        .start_flag_i(start_flag_w),
        .done_flag_i(done_flag_w),
        .complete_o(complete_w),
        .state_o(state_w),

        // Controller -> Datapath
        .execute_o(execute_w),

        // Controller -> Matrix Bank Memory
        .CTRL_MBM_raddr_o(CTRL_MBM_raddr_w),
        .CTRL_MBM_rd_en_o(CTRL_MBM_rd_en_w),

        // Controller -> Vector Input Bank Memory
        .CTRL_VIBM_rd_en_o(CTRL_VIBM_rd_en_w)
    );

    // Matrix Bank Memory
    matrix_bank_memory #(
        .DWIDTH(DWIDTH),
        .AWIDTH(MAWIDTH)
    ) matrix_bank_memory_inst (
        .CLK(CLK),

        // Arbiter -> Matrix Bank Memory
        .arbiter_MBM_waddr_i(MBM_waddr_w),
        .arbiter_MBM_awvalid_i(MBM_awvalid_w),
        .arbiter_MBM_wdata_i(MBM_wdata_w),

        // Controller -> Matrix Bank Memory
        .CTRL_MBM_raddr_i(CTRL_MBM_raddr_w),
        .CTRL_MBM_rd_en_i(CTRL_MBM_rd_en_w),

        // Matrix Bank Memory -> Datapath
        .M_data0_o(MBM_data0_w),
        .M_data1_o(MBM_data1_w),
        .M_data2_o(MBM_data2_w),
        .M_data3_o(MBM_data3_w)
    );

    // Vector Input Bank Memory
    vector_input_bank_memory #(
        .DWIDTH(DWIDTH),
        .AWIDTH(VAWIDTH)
    ) vector_input_bank_memory_inst (
        .CLK(CLK),

        // Arbiter -> Vector Input Bank Memory
        .arbiter_VIBM_waddr_i(VIBM_waddr_w),
        .arbiter_VIBM_awvalid_i(VIBM_awvalid_w),
        .arbiter_VIBM_wdata_i(VIBM_wdata_w),

        // Controller -> Vector Input Bank Memory
        .CTRL_VIBM_rd_en_i(CTRL_VIBM_rd_en_w),

        // Vector Input Bank Memory -> Datapath
        .VI_data0_o(VIBM_data0_w),
        .VI_data1_o(VIBM_data1_w),
        .VI_data2_o(VIBM_data2_w),
        .VI_data3_o(VIBM_data3_w)
    );

    // Vector Output Memory
    vector_output_memory #(
        .DWIDTH(DWIDTH),
        .AWIDTH(VAWIDTH)
    ) vector_output_memory_inst (
        .CLK(CLK),
        .RST(RST),

        // Arbiter -> Vector Output Memory
        .arbiter_VOM_raddr_i(VOM_raddr_w),
        .arbiter_VOM_arvalid_i(VOM_arvalid_w),
        .arbiter_VOM_rdata_o(VOM_rdata_w),

        // Datapath -> Vector Output Memory
        .VO_data_i(VOM_data_w),
        .VO_data_valid_i(VOM_valid_w)
    );

    // Datapath
    datapath #(
        .DWIDTH(DWIDTH)
    ) datapath_inst (
        .CLK(CLK),
        .RST(RST),

        // Controller -> Datapath
        .execute_i(execute_w),

        // Matrix Bank Memory -> Datapath
        .M_data0_i(MBM_data0_w),
        .M_data1_i(MBM_data1_w),
        .M_data2_i(MBM_data2_w),
        .M_data3_i(MBM_data3_w),

        // Vector Input Bank Memory -> Datapath
        .VI_data0_i(VIBM_data0_w),
        .VI_data1_i(VIBM_data1_w),
        .VI_data2_i(VIBM_data2_w),
        .VI_data3_i(VIBM_data3_w),

        // Datapath -> Vector Output Memory
        .VO_data_o(VOM_data_w),
        .VO_data_valid_o(VOM_valid_w)
    );

endmodule