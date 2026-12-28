`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/23/2026 
// Design Name: 
// Module Name: phase_reg
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: register interface that talks to mmcm_phase_ctrl
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// register map:           Addr 0x00 : CONTROL         BIT 0: START, BIT 1: DIRECTION

//                         Addr 0x04 : STEPS           BITS 15:0 Number of phase steps

//                         Addr 0x08 : STATUS          BIT 0: Locked, BIT 1 : Busy, Bit 2 : Done (sticky)


// 
//////////////////////////////////////////////////////////////////////////////////

module phase_reg (

    // Clock and reset
    input wire         clk,
    input wire         reset,
    
    // Phase controller status 
    input wire         locked,
    input wire         busy,
    input wire         done,

    // Output signals to control the mmcm_phase_ctrl
    output reg         phase_start,
    output reg         phase_direction,
    output reg [15:0]  phase_steps,
    
    // input wire for register read and write
    input wire         wr_en,
    input wire [7:0]   reg_address,
    input wire [31:0]  reg_writedata,
    output reg [31:0]  reg_readdata
    
);

    // Register address definitions
    localparam [7:0] REG_CONTROL = 8'h00;
    localparam [7:0] REG_STEPS   = 8'h04;
    localparam [7:0] REG_STATUS  = 8'h08;
    
    // Internal completion status
    reg done_sticky;

    // following code will take user input register write and generate command to mmcm_phase_ctrl
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            phase_start     <= 1'b0;
            phase_direction <= 1'b0;
            phase_steps     <= 16'b0;
            done_sticky     <= 1'b0;
        end
        
        else begin
            // Default: START is a one clock cycle pulse
            phase_start <= 1'b0;
            
            // phase adjustment completion, sticky
            if (done) begin
                done_sticky  <= 1'b1;
            end
            
            if(wr_en) begin
                case (reg_address)
                    REG_CONTROL: begin
                        if(locked && !busy && !phase_start) begin
                            phase_direction <= reg_writedata[1];
                            //phase_start     <= reg_writedata[0];
                            
                            if(1 == reg_writedata[0]) begin
                                phase_start     <= 1'b1;
                                // clear previous completion statua
                                done_sticky     <= 1'b0;
                            end
                        end
                    end
                    
                    REG_STEPS: begin
                        if(!busy && !phase_start)
                            phase_steps <=  reg_writedata[15:0];
                    end
                    
                    // we don't do anything to REG_STATUS as it is an read register
                    default: begin
                    // do nothing
                    end
                    
                endcase
            end
        end  
    end
    
    always @(*) begin
         case (reg_address)
             REG_CONTROL: 
                //reg_readdata[0] <= phase_start;
                //reg_readdata[1] <= phase_direction;
                reg_readdata = {30'b0, phase_direction,1'b0};

             REG_STEPS: 
                reg_readdata = {16'b0, phase_steps};

             REG_STATUS: 
                reg_readdata = {29'b0, done_sticky,busy,locked};
             default:
                reg_readdata = 32'b0;

         endcase 
     end 




endmodule