`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/11/2025 12:28:58 PM
// Design Name: 
// Module Name: tx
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


module tx #(parameter bits = 8, // data bits 
            parameter sb_pulses = 16 // stop bit pulses
)(
    input clk,reset,baud_pulse,start_tx,parity_en,parity_type,
    input [bits-1:0] din,
    output reg done,tx
    );
    
    localparam idle =0 ,start = 1 ,transfer = 2 , stop = 3;
    reg [1:0] current_state ,next_state;
    reg [3:0] p_current , p_next; // pulse counter
    reg [$clog2(bits)+1:0] n_current , n_next; // count the bits to be sent (+1 accounts for parity)
    reg [bits:0] data_current,data_next; // stores the data to be sent + parity
    
    //state transition
    always@(posedge clk,negedge reset)
    begin
        if (!reset)
            begin
            current_state<=idle;
            p_current<=0;
            n_current<=0;
            data_current<=0;
            end
        else
            begin
            current_state<=next_state;
            p_current<=p_next;
            n_current<=n_next;
            data_current<=data_next;
            end
    end
    
    // next state logic
    always@(*)
    begin
    next_state=current_state;
    p_next= p_current;
    n_next=n_current;
    data_next=data_current;
    done= 1'b0;
    
    case(current_state)
    idle :
    begin
    
    tx<= 1'b1 ;
     if (start_tx)
            begin
            p_next = 0;
                data_next[bits-1:0] = din; // its already loaded since the fifo is fwft                   
                if (parity_en)
               data_next[bits] =parity_type ^ (^din) ;
                else
               data_next[bits] = 1'b0;
              
            
            next_state = start; 
            end
    end
    start : 
    begin
   
    tx<=1'b0;

    if (baud_pulse)
            begin
                if (p_current == 15)
                begin
                p_next=0;
                n_next=0;
                next_state = transfer;
                end
                else
                p_next=p_current +1;
            end
    end
    transfer : 
    begin
    
    tx<= data_current[0];
    if (baud_pulse)
               begin
                    if (p_current==15)
                        begin
                        p_next=0;
                        data_next = {1'b0,data_current[bits:1]};
                            if (parity_en)
                            begin
                                if(n_current==(bits))
                                    next_state=stop;
                                else
                                    n_next=n_current+1;
                            end
                            else
                            begin
                                if(n_current==(bits-1))
                                    next_state=stop;
                                else
                                    n_next=n_current+1;
                            end        
                        end 
                    else
                        p_next=p_current+1;
               end
    end
    stop:
    begin 
    
    tx<=1'b1;
    if (baud_pulse)
          begin
            if(p_current==(sb_pulses-1))
                begin
                done = 1'b1;
                next_state = idle;
                end
            else
                p_next=p_current+1;          
          end
    end
    default : next_state =idle;
    endcase
    end
    
    
endmodule

