`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/12/2025 10:05:39 AM
// Design Name: 
// Module Name: uart_tb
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


module uart_tb();
reg clk1,clk2, reset1,reset2,enable1,enable2,read_uart1,read_uart2,write_uart1,write_uart2,parity_en1,parity_en2, parity_type1,parity_type2;
reg [7:0] t_data1,t_data2;
reg [2:0] baud_sel1,baud_sel2;
wire [7:0] r_data1,r_data2;
wire r_empty1,r_empty2, t_full1,t_full2, tx1,rx1;

uart #(8,16,100_000_000) uart1 (clk1,reset1,enable1,read_uart1,parity_en1,parity_type1,baud_sel1,rx1,t_data1,write_uart1,r_data1,r_empty1,t_full1,tx1);

uart #(8,16,20_000_000) uart2 (clk2,reset2,enable2,read_uart2,parity_en2,parity_type2,baud_sel2,tx1,t_data2,write_uart2,r_data2,r_empty2,t_full2,rx1);

always #5 clk1 = ~clk1; // generating clk1 with period 10ns for system 1
always #25 clk2 = ~clk2; // generating clk2 with period 50ns for system 2


initial
fork
clk1 = 1'b0;clk2 = 1'b0;reset1 = 1'b0;reset2 = 1'b0;
enable1=1'b1;enable2=1'b1;
parity_en1=1'b1;parity_en2=1'b1;parity_type1=1'b0;parity_type2=1'b0; //first with even parity

#100 reset1 = 1'bx; #100 reset2 = 1'bx;

baud_sel1=3'b011;baud_sel2=3'b011; //sending at baud rate 9600bps

// back to back writing to stress the throughput
#100 write_uart1 = 1'b1; // writing data for system 1 to send 
#100 t_data1 =8'ha2;     
#110 t_data1 =8'hc3;
#120 t_data1 =8'hff;
#130 t_data1 =8'hd7;
#140 write_uart1 = 1'b0;  // stop writing

#100 write_uart2 = 1'b1; // writing data for system 2 to send 
#100 t_data2 =8'haa;     
#150 t_data2 =8'hbb;
#200 t_data2 =8'hcc;
#250 t_data2 =8'hdd;
#300 write_uart2 = 1'b0;  // stop writing

///////////////////////////at different baud rate + odd parity//////////////////////////////
#6_000_000 parity_en1=1'b1;#6_000_000 parity_en2=1'b1;
#6_000_000 parity_type1=1'b1;#6_000_000 parity_type2=1'b1; //with odd parity
#6_000_000 baud_sel1=3'b110;#6_000_000 baud_sel2=3'b110; //sending at baud rate 57600bps

// back to back writing to stress the throughput
#6_000_100 write_uart1 = 1'b1; // writing data for system 1 to send 
#6_000_100 t_data1 =8'ha2;     
#6_000_110 t_data1 =8'hc3;
#6_000_120 t_data1 =8'hff;
#6_000_130 t_data1 =8'hd7;
#6_000_140 write_uart1 = 1'b0;  // stop writing

#6_000_100 write_uart2 = 1'b1; // writing data for system 2 to send 
#6_000_100 t_data2 =8'haa;     
#6_000_150 t_data2 =8'hbb;
#6_000_200 t_data2 =8'hcc;
#6_000_250 t_data2 =8'hdd;
#6_000_300 write_uart2 = 1'b0;  // stop writing

#10_000_000 $stop; 

join


endmodule
