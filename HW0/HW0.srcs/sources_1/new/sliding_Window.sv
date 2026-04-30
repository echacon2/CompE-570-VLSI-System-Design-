// MOVING AVERAGE
// INPUTS: DATA, CLK, RST
// OUTPUTS: DOUT

// DESCRIPTION: Receives integer inputs from DATA and stores them in a WL x DEPTH memory
//              a running sum is taken of the values stored in memory and averaged over
//              the parameterized length of the sliding window.

`timescale 1ns / 1ps

`define WPTR ($clog2(DEPTH)-1)      // WORD REPLACEMENT FOR WRITE POINTER

module sliding_Window #(parameter WL = 8, LENGTH = 8, DEPTH = 8)
                       (input [WL-1:0] DATA,
                        input CLK,
                        input RST,
                        output reg [WL-1:0] DOUT);
       
       reg [WL-1:0] memory [0:DEPTH - 1];   // WL x DEPTH MEMORY
       reg [`WPTR:0] W_ptr;                 // REG TYPE POINTER FOR WRITING DATA INTO MEMORY LOCATIONS
       reg [WL+LENGTH-1:0] sum;             // SUM WITH BITWIDTH LARGE ENOUGH TO HANDLE ALL ADDITIONS IN WINDOW
       integer i;                           // VARIABLE FOR 'FOR - LOOP'
       
       // INITIALIZE MEMORY WITH ALL ZEROS
       initial begin
           for (i = 0; i <= DEPTH-1; i = i +1) begin
                memory[i] = 0;
           end
       end
       
       always @ (posedge CLK or posedge RST) begin
            if (RST) begin                 // RESET POINTER AND SUM REG TYPE VARIABLES
                W_ptr <= {`WPTR{1'b0}};
                sum <= {WL+LENGTH-1{1'b0}};
                for (i = 0; i <= DEPTH-1; i = i +1) begin
                    memory[i] = 0;
                end
            end
            
            else begin
                if (W_ptr <= LENGTH - 1) begin
                    sum <= sum + DATA;
                end
                else begin
                    sum <= sum - memory[W_ptr - LENGTH] + DATA; // RUNNING SUM, SUBTRACTS OLD VALUE AND ADDS NEW VALUE
                end     
                memory[W_ptr] <= DATA;              // DATA IS WRITTEN TO LOCATION POINTED TO BY WRITE POINTER
                W_ptr <= (W_ptr == DEPTH-1) ? {`WPTR{1'b0}} : W_ptr + 1;   // IF POINTER IS EQUAL TO LENGTH OF WINDOW,
                                                                           //   LOOP BACK TO ZERO, ELSE INCREMENT POINTER
                
                DOUT <= sum >> $clog2(LENGTH);       // OUTPUT AVERAGE TO DOUT
            end
       end
endmodule
