`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/11/2025 06:00:50 AM
// Design Name: 
// Module Name: fifo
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


module fifo #( parameter width = 8 , // data width 
               parameter depth = 1024 // fifo depth 
               )
(
    input clk,
    input reset,
    input write_en,
    input read_en,
    input [width -1 : 0] din,
    output [width -1 : 0] dout,
    output  full,empty
    );
    reg [width-1 : 0] memory [0: depth -1] ; //storage memory
    reg [$clog2(depth)-1:0] write_pointer = 0 , read_pointer = 0; // read and write pointers
    reg [$clog2(depth):0] data_count = 0 ;       // a counter to count the data entered (counts up to "depth" )
    
    always@(posedge clk)
    begin
        if (!reset)
          begin
          write_pointer <= 0;
          read_pointer <= 0;
          data_count <= 0;
          end
        else
          begin
          
          
            if (write_en && !full) // writing
            begin
            
            memory[write_pointer] <= din;
            write_pointer <=write_pointer+1 ;
            data_count<=data_count+1;
            
            end
            if (read_en && !empty ) // reading
            begin
            read_pointer=read_pointer+1;
            data_count<=data_count-1;
            end
            
            
         end
    end
    
    // flag logic
    assign empty = (data_count== 0);
    assign full  = (data_count == depth);
    
    // output logic
   assign dout=memory[read_pointer];//so that the first word fall through
  
endmodule
