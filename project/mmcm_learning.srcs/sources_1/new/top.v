`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/14/2026 12:48:29 PM
// Design Name: 
// Module Name: top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

module top(
    input wire clk_125mhz,
    input wire reset,
    output wire clk_fixed,
    output wire clk_shifted,
    output wire led_locked
    );
    
    // Internal clock signals 
    wire clk_0deg;
    wire clk_90deg;
    wire mmcm_locked;
    
    wire clk_125mhz_ibuf;
    wire clk_125mhz_global;
    
    // Receive the external 125MHz clock
    IBUF u_clk_ibuf(
        .I(clk_125mhz),
        .O(clk_125mhz_ibuf)
    );
    
    // Distribute the clock using the global clock network
    BUFG u_clk_bufg(
        .I(clk_125mhz_ibuf),
        .O(clk_125mhz_global)
    );
    
    // Generate two 10 MHz clocks using MMCM
    
    mmcm_clock u_mmcm (
        .clk_in1  (clk_125mhz_global),
        .reset    (reset),
        .clk_out1 (clk_0deg),
        .clk_out2 (clk_90deg),
        .locked   (mmcm_locked)
    );
    
    // Forward the reference clock to an output pin
    ODDR #(
       .DDR_CLK_EDGE("SAME_EDGE"),
       .INIT(1'b0),
       .SRTYPE("SYNC")
    ) u_fixed (
      .Q (clk_fixed),
      .C (clk_0deg),
      .CE (1'b1),
      .D1 (1'b1),
      .D2 (1'b0),    
      .R (1'b0),  
      .S (1'b0)  
    );
    
     ODDR #(
       .DDR_CLK_EDGE("SAME_EDGE"),
       .INIT(1'b0),
       .SRTYPE("SYNC")
    ) u_shifted(
      .Q (clk_shifted),
      .C (clk_90deg),
      .CE (1'b1),
      .D1 (1'b1),
      .D2 (1'b0),    
      .R (1'b0),  
      .S (1'b0)        
    );    
    
    // turn on LED when MMCM is locked
    assign led_locked = mmcm_locked;

endmodule
