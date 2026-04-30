`timescale 1ns / 1ps
// FIFO 
// INPUTS: Din, CLK, PUSH, POP
// OUTPUTS: Dout, FULL, EMPTY
// DESCRIPTION: Receives input from Din and assigns data to write pointer location
//              when PUSH is HIGH. Outputs data to Dout from read pointer location when
//              POP is HIGH. A counter is used to keep track of memory location to tell
//              when the memory is full or empty. Memory is of a parametric bit-width
//              and depth. 
module behavioral_FIFO #(parameter WL = 8, N = 16)
                        (input [WL-1 : 0] Din,
                         input CLK, PUSH, POP,
                         output reg [WL-1 : 0] Dout,
                         output FULL, EMPTY);
                         
     reg [WL-1 : 0] memory [0 : N-1];   // INSTANTIATE MEMORY WIDTH & DEPTH
     reg [$clog2(N):0] counter = 0;     // COUNT POSITION IN MEMORY
     reg [$clog2(N) - 1 :0] w_ptr = 0;  // POINTER FOR WRITING DATA
     reg [$clog2(N) - 1 :0] r_ptr = 0;  // POINTER FOR READING DATA
     
     assign FULL = (counter == N);      // CONDITIONAL ASSIGNMENT WHEN COUNTER IS EQUAL TO DEPTH
     assign EMPTY = (counter == 0);     // CONDITIONAL ASSIGNMENT WHEN COUNTER IS ZERO
    
     always @(posedge CLK) begin        // SYNCHRONOUS LOGIC
     
        if (POP && ~EMPTY) begin        // CHECK FOR POP SIGNAL & COUNTER == 0
            Dout <= memory[r_ptr];      // DATA OUTPUT FROM READ POINTER POSITION
            r_ptr <= (r_ptr + 1) % N;   // INCREMENT READ POINTER USING MODULO FOR WRAP AROUND
            counter <= counter - 1;     // DECREMENT COUNTER PER POP
        end
        
        if (PUSH && ~FULL) begin        // CHECK FOR PUSH SIGNAL & COUNTER == DEPTH
            memory[w_ptr] <= Din;       // DATA ASSIGNMENT AT WRITE POINTER POSITION
            w_ptr <= (w_ptr + 1) % N;   // INCREMENT WRITE POINTER USING MODULO FOR WRAP AROUND
            counter <= counter + 1;     // INCREMENT COUNTER PER PUSH
        end             
     end
endmodule



// CODE WRITTEN WITH REFERENCE MATERIAL PROVIDED BY CHATGPT