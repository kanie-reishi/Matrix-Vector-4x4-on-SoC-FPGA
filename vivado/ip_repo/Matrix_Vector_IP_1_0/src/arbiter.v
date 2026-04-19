`timescale 1ns/1ps

module arbiter #(
    parameter DWIDTH                            = 32, // Data width
    parameter WAWIDTH                           = 7,
    parameter RAWIDTH                           = 3,
    parameter MAWIDTH                           = 4,
    parameter VAWIDTH                           = 2
)(
    input wire                                  CLK,
    input wire                                  RST,

    // Write channel
    input wire                                  awvalid_i,
    input wire  [WAWIDTH - 1:0]                 waddr_i,
    input wire  [DWIDTH - 1:0]                  wdata_i,

    // Read channel
    input wire                                  arvalid_i,
    input wire  [RAWIDTH - 1:0]                 raddr_i,
    output wire [DWIDTH - 1:0]                  rdata_o,

    // To controller
    output wire                                 load_flag_o,
    output wire                                 start_flag_o,
    output wire                                 done_flag_o,

    // From controller
    input wire                                  complete_i,
    input wire [1:0]                            state_i,

    // To matrix bank memory
    output wire [MAWIDTH - 1:0]                 MBM_waddr_o,
    output wire                                 MBM_awvalid_o,
    output wire [DWIDTH - 1:0]                  MBM_wdata_o,

    // To vector input bank memory
    output wire [VAWIDTH - 1:0]                 VIBM_waddr_o,
    output wire                                 VIBM_awvalid_o,
    output wire [DWIDTH - 1:0]                  VIBM_wdata_o,

    // To vector output memory
    output wire [VAWIDTH - 1:0]                 VOM_raddr_o,
    output wire                                 VOM_arvalid_o,
    input  wire [DWIDTH - 1:0]                  VOM_rdata_i
);
    //=======================================//
    //                Localparam             //
    //=======================================//

    // State
    localparam s_IDLE                           = 0;
    localparam s_LOAD                           = 1;
    localparam s_EXEC                           = 2;
    localparam s_READ                           = 3;

    // Write channel
    localparam LOAD_BASE_ADDR                   = 0;
    localparam START_BASE_ADDR                  = 1;
    localparam DONE_BASE_ADDR                   = 2;
    localparam MATRIX_MEM_BASE_ADDR             = 3;
    localparam VI_MEM_BASE_ADDR                 = 4;

    // Read channel
    localparam COMPLETE_BASE_ADDR               = 0;
    localparam VO_MEM_BASE_ADDR                 = 1;

    //=======================================//
    //                Register               //
    //=======================================//

    reg                                         arvalid_r;
    reg [RAWIDTH - 1:0]                         raddr_r;
    
    //=======================================//
    //         Combinational Circuits        //
    //=======================================//

    // To Controller
    assign load_flag_o                          = (awvalid_i && (waddr_i[WAWIDTH-1:4] == LOAD_BASE_ADDR)) ? wdata_i[0:0] : 1'b0;
    assign start_flag_o                         = (awvalid_i && (waddr_i[WAWIDTH-1:4] == START_BASE_ADDR)) ? wdata_i[0:0] : 1'b0;
    assign done_flag_o                          = (awvalid_i && (waddr_i[WAWIDTH-1:4] == DONE_BASE_ADDR)) ? wdata_i[0:0] : 1'b0;
    
    // To matrix bank memory
    assign MBM_awvalid_o                        = (awvalid_i && (state_i == s_LOAD) && (waddr_i[WAWIDTH-1:4] == MATRIX_MEM_BASE_ADDR)) ? awvalid_i : 1'b0;
    assign MBM_waddr_o                          = (MBM_awvalid_o) ? waddr_i[MAWIDTH-1:0] : 0;
    assign MBM_wdata_o                          = (MBM_awvalid_o) ? wdata_i : 0;

    // To vector input bank memory
    assign VIBM_awvalid_o                       = (awvalid_i && (state_i == s_LOAD) && (waddr_i[WAWIDTH-1:4] == VI_MEM_BASE_ADDR)) ? awvalid_i : 1'b0;
    assign VIBM_waddr_o                         = (VIBM_awvalid_o) ? waddr_i[VAWIDTH-1:0] : 0;
    assign VIBM_wdata_o                         = (VIBM_awvalid_o) ? wdata_i : 0;

    // To vector output memory
    assign VOM_arvalid_o                        = (arvalid_i && (state_i == s_READ) && (raddr_i[RAWIDTH-1:2] == VO_MEM_BASE_ADDR)) ? arvalid_i : 1'b0;
    assign VOM_raddr_o                          = raddr_i[1:0];
    assign rdata_o                              = (arvalid_r && (raddr_r[RAWIDTH-1:2] == COMPLETE_BASE_ADDR)) ? complete_i : 
                                                (arvalid_r && (raddr_r[RAWIDTH-1:2] == VO_MEM_BASE_ADDR)) ? VOM_rdata_i : 0;

    //=======================================//
    //         Sequential Circuits           //
    //=======================================//
    
    // Delay read address and valid by 1 cycle
    always @(posedge CLK or negedge RST) begin
        if(!RST) begin
            arvalid_r <= 1'b0;
            raddr_r   <= 'd0;
        end else begin
            arvalid_r <= arvalid_i;
            raddr_r   <= raddr_i;
        end
    end
endmodule