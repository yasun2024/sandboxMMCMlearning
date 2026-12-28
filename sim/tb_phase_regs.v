`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/28/2026 
// Design Name: 
// Module Name: tb_phase_regs
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: // we need to simulate register read/write during various stages of phase control
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module tb_phase_regs;

   // Input signals to the DUT
    reg clk;
    reg reset;
    reg locked;
    
    reg busy;
    reg done;
    
    reg wr_en;
    reg[7:0]   reg_address;
    reg[31:0]  reg_writedata;
    
    reg [31:0]  reg_readdata;
    
    reg         phase_start;
    reg         phase_direction;
    reg [15:0]  phase_steps;   
    
    
    // Device Under Test
    phase_reg dut(
        .clk(clk),
        .reset(reset),
        .locked(locked),
        .busy(busy),
        .done(done),
        .wr_en(wr_en),
        .reg_address(reg_address),
        .reg_writedata(reg_writedata),
        .reg_readdata(reg_readdata),
        .phase_start(phase_start),
        .phase_direction(phase_direction),
        .phase_steps(phase_direction)
    );

endmodule