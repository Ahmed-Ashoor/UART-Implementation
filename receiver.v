`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/11/2025 08:28:42 AM
// Design Name: 
// Module Name: receiver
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


module rx#(parameter bits = 8, // data bits 
                 parameter sb_pulses = 16 // stop bit pulses

)(
    input clk,reset,baud_pulse,rx,parity_en,parity_type,
    output reg [bits-1:0] dout,
    output reg data_valid
    );
    
    localparam idle =0 ,start = 1 ,transfer = 2 , stop = 3;
    reg [1:0] current_state ,next_state;
    reg [3:0] p_current , p_next; // pulse counter
    reg [$clog2(bits)+1:0] n_current , n_next; // count the received bits +1 accounts for the parity
    reg [bits:0] data_current,data_next; // stores the received data + parity bit
    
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
    data_valid= 1'b0;
    
    case(current_state)
    idle :
    begin
    data_valid= 1'b0;
     if (~rx)
            begin
            p_next = 0;
            next_state = start; 
            end
    end
    start : 
    if (baud_pulse)
            begin
                if (p_current == 7)
                begin
                p_next=0;
                n_next=0;
                next_state = transfer;
                end
                else
                p_next=p_current +1;
            end
    transfer : 
    if (baud_pulse)
               begin
                    if (p_current==15)
                        begin
                        p_next=0;
                        data_next = {rx,data_current[bits:1]};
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
    stop: 
    if (baud_pulse)
          begin
            if(p_current==(sb_pulses-1))
                begin
                if(parity_en)
                    begin
                    dout = data_current[bits-1:0];
                    data_valid = (  data_current[bits]==(parity_type^( ^data_current[bits-1:0] ))  );
                    end
                else
                    begin
                    dout = data_current[bits:1];
                    data_valid = 1'b1;
                    
                    end
                next_state = idle;
                end
            else
            p_next=p_current+1;          
          end
    default : next_state =idle;
    endcase
    end
endmodule
