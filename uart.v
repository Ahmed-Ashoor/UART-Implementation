`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/11/2025 01:00:17 PM
// Design Name: 
// Module Name: uart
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


module uart #( parameter bits = 8 ,sb_pulses = 16,Fclk_hz = 100_000_000
    )(input clk,
    input reset,
    input enable,
    input read_uart,
    input parity_en,
    input parity_type,
    input [2:0] baud_sel,
    input rx,
    input [bits-1:0] t_data,
    input write_uart,
    output [bits-1:0] r_data,
    output r_empty,
    output t_full,
    output tx,rx_done,tx_done
    );
    wire t_empty;
    wire [bits-1:0] t_dout;
    wire pulse;
    wire [bits-1:0] r_dout ;
    wire rd_en;
    wire r_full;
    
    
    baud_rate_generator #(.Fclk_hz(Fclk_hz)) baud_rate_generator (.clk(clk),.reset(reset),.baud_sel(baud_sel),.enable(enable),.pulse(pulse) );
    
    rx #(.bits(bits),.sb_pulses(sb_pulses)) receiver (.clk(clk),.reset(reset),.baud_pulse(pulse),.rx(rx),.parity_en(parity_en),.parity_type(parity_type)
         ,.dout(r_dout),.data_valid(rx_done));
    
    fifo #(.width(bits),.depth(1024)) rx_fifo (.clk(clk) ,.reset(reset),.write_en(rx_done),.read_en(read_uart),.din(r_dout),.dout(r_data),.full(r_full)
           ,.empty(r_empty));
    
    tx #(.bits(bits),.sb_pulses(sb_pulses)) transmitter (.clk(clk),.reset(reset),.baud_pulse(pulse),.start_tx((~t_empty)),.parity_en(parity_en)
         ,.parity_type(parity_type),.din(t_dout),.done(tx_done),.tx(tx));
   
    fifo #(.width(bits),.depth(1024)) tx_fifo (.clk(clk) ,.reset(reset),.write_en(write_uart),.read_en(tx_done),.din(t_data),.dout(t_dout),.full(t_full)
           ,.empty(t_empty));

    

endmodule
