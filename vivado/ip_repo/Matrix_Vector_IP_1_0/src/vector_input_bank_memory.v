module vector_input_bank_memory #(
    parameter AWIDTH                            = 2, // Address width
    parameter DWIDTH                            = 32 // Data width
)
(
    input wire                                  CLK,

    // From Arbiter
    input wire [AWIDTH - 1:0]                   arbiter_VIBM_waddr_i,
    input wire                                  arbiter_VIBM_awvalid_i,
    input wire [DWIDTH - 1:0]                   arbiter_VIBM_wdata_i,
    
    // From Controller
    input wire                                  CTRL_VIBM_rd_en_i,

    // To Datapath
    output wire signed [DWIDTH - 1:0]           VI_data0_o,
    output wire signed [DWIDTH - 1:0]           VI_data1_o,
    output wire signed [DWIDTH - 1:0]           VI_data2_o,
    output wire signed [DWIDTH - 1:0]           VI_data3_o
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

    //=======================================//
    //                  Reg                  //
    //=======================================//

    reg [DWIDTH -1:0]                           mem_bank_0_r;
    reg [DWIDTH -1:0]                           mem_bank_1_r;
    reg [DWIDTH -1:0]                           mem_bank_2_r;
    reg [DWIDTH -1:0]                           mem_bank_3_r;

    //=======================================//
    //         Combinational Circuits        //
    //=======================================//

    assign bank_select_w                        = arbiter_VIBM_waddr_i[1:0];

    //=======================================//
    //         Sequential Circuits           //
    //=======================================//

    always @(posedge CLK) begin
        if(arbiter_VIBM_awvalid_i && bank_select_w == MEM_BANK_0_SELECT) begin
            mem_bank_0_r       <= arbiter_VIBM_wdata_i;
        end
        if(arbiter_VIBM_awvalid_i && bank_select_w == MEM_BANK_1_SELECT) begin
            mem_bank_1_r       <= arbiter_VIBM_wdata_i;
        end
        if(arbiter_VIBM_awvalid_i && bank_select_w == MEM_BANK_2_SELECT) begin
            mem_bank_2_r       <= arbiter_VIBM_wdata_i;
        end
        if(arbiter_VIBM_awvalid_i && bank_select_w == MEM_BANK_3_SELECT) begin
            mem_bank_3_r       <= arbiter_VIBM_wdata_i;
        end
    end

    //=======================================//
    //                Readout                //
    //=======================================//

    assign VI_data0_o                           = (CTRL_VIBM_rd_en_i) ? mem_bank_0_r : {DWIDTH{1'b0}};
    assign VI_data1_o                           = (CTRL_VIBM_rd_en_i) ? mem_bank_1_r : {DWIDTH{1'b0}};
    assign VI_data2_o                           = (CTRL_VIBM_rd_en_i) ? mem_bank_2_r : {DWIDTH{1'b0}};
    assign VI_data3_o                           = (CTRL_VIBM_rd_en_i) ? mem_bank_3_r : {DWIDTH{1'b0}};

endmodule