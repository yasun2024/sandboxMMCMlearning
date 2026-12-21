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
    
    wire           phase_start;
    wire           phase_direction;
    wire[15:0]     phase_steps;
    wire           phase_busy;
    wire           phase_done;
    
    wire           psen;
    wire           psincdec;
    wire           psdone;
    
    // Using reg instead of wire bcz we will assign it inside a clocked always block
    reg           started_phase;
    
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
        .clk_in1    (clk_125mhz_global),
        .reset      (reset),
        
        // Output clocks
        .clk_out1   (clk_0deg),
        .clk_out2   (clk_90deg),
        .locked     (mmcm_locked),
        
        // Dynamic phase shift interface
        .psclk       (clk_125mhz_global),
        .psen        (psen),
        .psincdec    (psincdec),
        .psdone      (psdone)
    );
    
    mmcm_phase_ctrl u_phase_ctrl(
       // Input signals
       .clk         (clk_125mhz_global),
       .reset       (reset),
       .locked      (mmcm_locked),
       
       // Command interface
       .start       (phase_start),
       .direction   (phase_direction),
       .steps       (phase_steps),
       
       // Status interface
       .busy        (phase_busy),
       .done        (phase_done),
       
       //MMCM interface
       .psen        (psen),
       .psincdec    (psincdec),
       .psdone      (psdone)
    );
    
    // next , temporary automatic phase adjustment command
    
    assign phase_start  = !started_phase;
    assign phase_direction = 1'b1;
    assign phase_steps = 16'd1400;
    
    // Remember that the phase controller has accepted
    // the command, preventing repeated phase adjustments.
    
    always @(posedge clk_125mhz_global or posedge reset) begin
        if(reset)
            started_phase <= 1'b0;
        else if (phase_busy)
            started_phase <= 1'b1;
    end

    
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
