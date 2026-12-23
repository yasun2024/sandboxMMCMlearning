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
// 
//////////////////////////////////////////////////////////////////////////////////

module phase_reg (

    // Clock and reset
    input wire         clk,
    input wire         reset,

    // Output signals to control the mmcm_phase_ctrl
    output wire         phase_start,
    output wire         phase_direction,
    output wire [15:0]  phase_steps,
    
    // 
);
endmodule