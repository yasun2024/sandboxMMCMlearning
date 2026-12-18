`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/18/2026 
// Design Name: 
// Module Name: tb_mmcm_phase_ctrl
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

module tb_mmcm_phase_ctrl;

    // Input signals to the DUT
    reg clk;
    reg reset;
    reg locked;
    reg start;
    reg direction;
    reg [15:0] steps;
    reg psdone;
    
    
    // Output signals from the DUT
    wire busy;
    wire done;
    wire psen;
    wire psincdec;
    
    // Device Under Test (DUT)
    mmcm_phase_ctrl dut (
        .clk       (clk),
        .reset     (reset),
        .locked    (locked),
        .start     (start),
        .direction (direction),
        .steps     (steps),
        .busy      (busy),
        .done      (done),
        .psen      (psen),
        .psincdec  (psincdec),
        .psdone    (psdone)
    );
    
    // Generate a 10 MHz clock
    // Period = 100ns
    initial clk = 1'b0;
    
    always #50 clk = ~clk;
    
    // Simulate the MMCM handshake
    initial begin
    
        psdone = 1'b0;
        
        forever begin
        
            // Wait for a phase shift request
            @(posedge clk);
            
            if (psen) begin
            
                // Emulate MMCM processing delay
                repeat (12) @(posedge clk);
                
                // Generate a one-cycle completion pulse
                psdone <= 1'b1;
                
                @(posedge clk);
                psdone <= 1'b0;
                
            end
        
        end
    
    end
    
    // Generate test commands
    
    initial begin
    
        reset   = 1'b1;
        locked  = 1'b0;
        start   = 1'b0;
        direction = 1'b0;
        steps   = 16'd0;
        
        #200;
        
        reset = 1'b0;
        
        #300;
        
        locked = 1'b1;
        
        // Allow LOCKED synchronizer to settle
        repeat (5) @(negedge clk);
        
        // Request three positive phase steps
        steps     = 16'd3;
        direction = 1'b1;
        start     = 1'b1;
        
        @(negedge clk);
        start = 1'b0;
        
        // Wait for operation to finish
        wait (done == 1'b1);
        
        $display("Phase adjustment completed at %t", $time);
        
        #500;
        
        $finish;
    
    end
    
    // Simulation timeout
    
    initial begin
        #20000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule