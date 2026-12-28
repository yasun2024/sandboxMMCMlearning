
`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/17/2026 
// Design Name: 
// Module Name: mmcm_phase_ctrl
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: the interface for mmcm controlling block
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module mmcm_phase_ctrl (
    // Clock and reset
    input wire         clk,
    input wire         reset,
    input wire         locked,
    
    // Software command interface
    input wire         start,
    input wire         direction,
    input wire [15:0]  steps,
    
    // Status interface
    output reg         busy,
    output reg         done,
    output wire        locked_status,
    
    //MMCM interface
    output reg         psen,
    output reg         psincdec,
    input  wire        psdone


);

    // State definitions:
    localparam IDLE       =   3'd0;
    localparam ISSUE      =   3'd1;
    localparam WAIT_DONE  =   3'd2;
    localparam CHECK      =   3'd3;
    localparam FINISH     =   3'd4;
    
    reg [2:0] state;
    reg [15:0] remaining_steps;
    
    // Synchronize MMCM_LOCKED into our clock domain
    (* ASYNC_REG = "TRUE" *)
    reg [1:0] locked_sync;
    
    assign locked_status = locked_sync[1];
    
    always @(posedge clk or posedge reset) begin
        if (reset)
            locked_sync <= 2'b00;
        else
            locked_sync <= {locked_sync[0], locked};
    end
    
    // Main phase adjustment state machine
    always @(posedge clk or posedge reset) begin
    
        if (reset) 
            begin 
                state           <= IDLE;
                remaining_steps <= 16'd0;
                busy            <= 1'b0;
                done            <= 1'b0;
                psen            <= 1'b0;
                psincdec        <= 1'b0;
            end 
        
        else if (!locked_sync[1]) 
            begin
                // Abort operation if MMCM loses lock
                state           <= IDLE;
                remaining_steps <= 16'd0;
                busy            <= 1'b0;
                done            <= 1'b0;
                psen            <= 1'b0;
                psincdec        <= 1'b0;
            end
        else 
            begin
                // Default: one-cycle pulse outputs
                psen <= 1'b0;
                done <= 1'b0;
                
                case (state)
                
                    IDLE: begin
                                busy <= 1'b0;
                                
                                if (start)begin
                                    // Capture the command
                                    remaining_steps <= steps;
                                    psincdec <= direction;
                                    busy <= 1'b1;
                                    
                                    if (16'd0 == steps)
                                        state <= FINISH;
                                    else
                                        state <= ISSUE;
                                end
                          end
                    ISSUE: begin
                          // Request one phase shift
                          psen  <= 1'b1;
                          state <= WAIT_DONE;
                          end
                    
                    WAIT_DONE: begin
                              // wait until the done wire is set
                              if(psdone) begin
                                  remaining_steps <= remaining_steps - 16'd1;
                                  state <= CHECK;
                              end
                          end
                    CHECK: begin
                             if(16'd0 == remaining_steps)
                                 state <= FINISH;
                             else
                                 state <= ISSUE;
                           end 
                    FINISH: begin
                            busy            <= 1'b0;
                            done            <= 1'b1;
                            state           <= IDLE;
                           end
                    default: begin
                            state           <= IDLE;
                            busy            <= 1'b0;                            
                    end       
                           
                endcase
                
            end

    end
    
    
    
    
endmodule