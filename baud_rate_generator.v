`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/11/2025 06:59:18 AM
// Design Name: 
// Module Name: baud_rate_generator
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


module baud_rate_generator #(
    parameter Fclk_hz = 100_000_000  
    )(input clk, 
    input reset,
    input enable,
    input [2:0] baud_sel,
    output pulse
    );
    
    localparam  /* the final value of the counter = [(clk frequency) / 16*baud rate ] - 1 
                    so that it generates a pulse 16 times per bit */
    final0 =(Fclk_hz/(16*1200))-1,
    final1 =(Fclk_hz/(16*2400))-1,
    final2 =(Fclk_hz/(16*4800))-1,
    final3 =(Fclk_hz/(16*9600))-1,
    final4 =(Fclk_hz/(16*19200))-1,
    final5 =(Fclk_hz/(16*38400))-1,
    final6 =(Fclk_hz/(16*57600))-1,
    final7 =(Fclk_hz/(16*115200))-1;
    
    
    reg [$clog2((final0)):0] current_state ,next_state ; //since the max final value for the counter is the slowest rate
    reg [$clog2((final0)):0] final_value;                  // so that its able to store max value for the counter (final0)
    
    always@(baud_sel)
    begin 
        current_state <= 0;
        case(baud_sel)
        3'b000:final_value=final0;
        3'b001:final_value=final1;
        3'b010:final_value=final2;
        3'b011:final_value=final3;
        3'b100:final_value=final4;
        3'b101:final_value=final5;
        3'b110:final_value=final6;
        3'b111:final_value=final7;
        default :final_value=final3; //default = 651 (for 9600 bps and Fclk = 100Mhz)
        endcase
    end
    
    // state transition 
    always@(posedge clk , negedge reset)
    begin
    if (!reset)
    current_state <= 0;
    else if(enable)
    current_state <= next_state;
    else 
    current_state<= current_state;
    end
    
    //next state logic 
    always@(*)
    next_state = (pulse)?  0 :(current_state +1);
    
    //output logic
    assign pulse = (current_state == final_value); 
    
endmodule
