`timescale 1ns/1ps

module controller #(
    parameter DWIDTH                            = 32,
    parameter WAWIDTH                           = 7,
    parameter RAWIDTH                           = 3,
    parameter MAWIDTH                           = 4,
    parameter VAWIDTH                           = 2
)(
    input wire                                  CLK,
    input wire                                  RST,

    // From arbiter
    input wire                                  load_flag_i,
    input wire                                  start_flag_i,
    input wire                                  done_flag_i,

    // To arbiter
    output wire                                 complete_o,
    output wire [1:0]                           state_o,

    // To datapath
    output wire                                 execute_o,

    // To matrix bank memory
    output wire [1:0]                           CTRL_MBM_raddr_o,
    output wire                                 CTRL_MBM_rd_en_o,

    // To Vector input bank memory
    output wire                                 CTRL_VIBM_rd_en_o

);

    //=======================================//
    //                Localparam             //
    //=======================================//

    // State
    localparam s_IDLE                           = 0;
    localparam s_LOAD                           = 1;
    localparam s_EXEC                           = 2;
    localparam s_READ                           = 3;

    //=======================================//
    //                Wire                   //
    //=======================================//

    wire                                        last_row_w;
    //=======================================//
    //                Register               //
    //=======================================//

    reg [1:0]                                   current_state;
    reg [1:0]                                   next_state;
    reg [1:0]                                   CTRL_MBM_raddr_r;   
    //=======================================//
    //                  FSM                  //
    //=======================================//

    // State register
    always @(posedge CLK or posedge RST) begin
        if (!RST) begin
            current_state <= s_IDLE;
        end else begin
            current_state <= next_state;
        end
    end

    // Next state logic
    always @(*) begin
        case (current_state)
            s_IDLE: begin
                if (load_flag_i) begin
                    next_state = s_LOAD;
                end else begin
                    next_state = s_IDLE;
                end
            end
            s_LOAD: begin
                if (start_flag_i) begin
                    next_state = s_EXEC;
                end else begin
                    next_state = s_LOAD;
                end
            end
            s_EXEC: begin
                if (last_row_w) begin
                    next_state = s_READ;
                end else begin
                    next_state = s_EXEC;
                end
            end
            s_READ: begin
                if (done_flag_i) begin
                    next_state = s_IDLE;
                end else begin
                    next_state = s_READ;
                end
            end
            default: begin
                next_state = s_IDLE;
            end
        endcase
    end
    // To Arbiter
    assign state_o = current_state;

    //=======================================//
    //                  EXEC                 //
    //=======================================//
    
    assign last_row_w = (current_state == s_EXEC && CTRL_MBM_raddr_r == 2'b11) ? 1'b1 : 1'b0;

    always @(posedge CLK or posedge RST) begin
        if (!RST) begin
            CTRL_MBM_raddr_r <= 2'b00;
        end else begin
            if(current_state == s_EXEC) begin
                CTRL_MBM_raddr_r <= CTRL_MBM_raddr_r + 1'b1;
            end
            else begin
                CTRL_MBM_raddr_r <= 2'b00;
            end
        end
    end

    // To Matrix Bank Memory
    assign CTRL_MBM_raddr_o = (current_state == s_EXEC) ? CTRL_MBM_raddr_r : 2'b00;
    assign CTRL_MBM_rd_en_o = (current_state == s_EXEC) ? 1'b1 : 1'b0;

    // To Vector Input Bank Memory
    assign CTRL_VIBM_rd_en_o = (current_state == s_EXEC) ? 1'b1 : 1'b0;

    // To Datapath
    assign execute_o = (current_state == s_EXEC) ? 1'b1 : 1'b0;

    //=======================================//
    //                  READ                 //
    //=======================================//
    
    // To Arbiter
    assign complete_o = (current_state == s_READ) ? 1'b1 : 1'b0;
endmodule