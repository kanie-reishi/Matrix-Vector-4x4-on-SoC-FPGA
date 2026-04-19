module matrix_bank_memory #(
    parameter AWIDTH                            = 4, // Address width
    parameter DWIDTH                            = 32 // Data width
)
(
    input wire                                  CLK,

    // From Arbiter
    input wire [AWIDTH - 1:0]                   arbiter_MBM_waddr_i,
    input wire                                  arbiter_MBM_awvalid_i,
    input wire [DWIDTH - 1:0]                   arbiter_MBM_wdata_i,
    
    // From Controller
    input wire [1:0]                            CTRL_MBM_raddr_i,
    input wire                                  CTRL_MBM_rd_en_i,

    // To Datapath
    output wire signed [DWIDTH - 1:0]           M_data0_o,
    output wire signed [DWIDTH - 1:0]           M_data1_o,
    output wire signed [DWIDTH - 1:0]           M_data2_o,
    output wire signed [DWIDTH - 1:0]           M_data3_o
);
    //=======================================//
    //                Localparam             //
    //=======================================//
    localparam MEM_BANK_0_SELECT               = 0;
    localparam MEM_BANK_1_SELECT               = 1;
    localparam MEM_BANK_2_SELECT               = 2;
    localparam MEM_BANK_3_SELECT               = 3;
    //=======================================//
    //                  Wire                 //
    //=======================================//

    wire [1:0]                                 bank_select_w;
    wire [1:0]                                 mem_bank_addr_w;

    //=======================================//
    //                  Reg                  //
    //=======================================//

    reg [DWIDTH -1:0]                           mem_bank_0_r [0:3];
    reg [DWIDTH -1:0]                           mem_bank_1_r [0:3];
    reg [DWIDTH -1:0]                           mem_bank_2_r [0:3];
    reg [DWIDTH -1:0]                           mem_bank_3_r [0:3];

    //=======================================//
    //         Combinational Circuits        //
    //=======================================//

    assign bank_select_w                        = arbiter_MBM_waddr_i[1:0];
    assign mem_bank_addr_w                      = arbiter_MBM_waddr_i[AWIDTH - 1:2];

    //=======================================//
    //         Sequential Circuits           //
    //=======================================//

    always @(posedge CLK) begin
        if(arbiter_MBM_awvalid_i && bank_select_w == MEM_BANK_0_SELECT) begin
            mem_bank_0_r[mem_bank_addr_w]       <= arbiter_MBM_wdata_i;
        end
        if(arbiter_MBM_awvalid_i && bank_select_w == MEM_BANK_1_SELECT) begin
            mem_bank_1_r[mem_bank_addr_w]       <= arbiter_MBM_wdata_i;
        end
        if(arbiter_MBM_awvalid_i && bank_select_w == MEM_BANK_2_SELECT) begin
            mem_bank_2_r[mem_bank_addr_w]       <= arbiter_MBM_wdata_i;
        end
        if(arbiter_MBM_awvalid_i && bank_select_w == MEM_BANK_3_SELECT) begin
            mem_bank_3_r[mem_bank_addr_w]       <= arbiter_MBM_wdata_i;
        end
    end

    //=======================================//
    //                Readout                //
    //=======================================//

    assign M_data0_o                            = (CTRL_MBM_rd_en_i) ? mem_bank_0_r[CTRL_MBM_raddr_i] : {DWIDTH{1'b0}};
    assign M_data1_o                            = (CTRL_MBM_rd_en_i) ? mem_bank_1_r[CTRL_MBM_raddr_i] : {DWIDTH{1'b0}};
    assign M_data2_o                            = (CTRL_MBM_rd_en_i) ? mem_bank_2_r[CTRL_MBM_raddr_i] : {DWIDTH{1'b0}};
    assign M_data3_o                            = (CTRL_MBM_rd_en_i) ? mem_bank_3_r[CTRL_MBM_raddr_i] : {DWIDTH{1'b0}};

endmodule