module vector_output_memory #(
    parameter AWIDTH                            = 2, // Address width
    parameter DWIDTH                            = 32 // Data width
)
(
    input wire                                  CLK,
    input wire                                  RST,

    // From Arbiter
    input wire [AWIDTH - 1:0]                   arbiter_VOM_raddr_i,
    input wire                                  arbiter_VOM_arvalid_i,
    // To Arbiter
    output reg [DWIDTH - 1:0]                  arbiter_VOM_rdata_o,
    
    // From Datapath
    input wire signed [DWIDTH - 1:0]            VO_data_i,
    input wire                                  VO_data_valid_i
);

    //=======================================//
    //                  Reg                  //
    //=======================================//

    reg [1:0]                           mem_addr_r;

    reg [DWIDTH -1:0]                   mem_r [0:3];

    //=======================================//
    //         Sequential Circuits           //
    //=======================================//
    always @(posedge CLK or negedge RST) begin
        if(!RST) begin
            mem_addr_r                  <= 0;
        end
        else begin
            if(VO_data_valid_i) begin
                mem_addr_r              <= mem_addr_r + 1;    
            end
            else begin
                mem_addr_r              <= mem_addr_r;
            end
        end
    end

    always @(posedge CLK) begin
        if(VO_data_valid_i) begin
            mem_r[mem_addr_r]           <= VO_data_i;
        end
    end

    always @(posedge CLK or negedge RST) begin
        if(!RST) begin
            arbiter_VOM_rdata_o        <= 0;
        end
        else begin
            if(arbiter_VOM_arvalid_i) begin
                arbiter_VOM_rdata_o    <= mem_r[arbiter_VOM_raddr_i];
            end
            else begin
                arbiter_VOM_rdata_o    <= 0;
            end
        end
    end

endmodule