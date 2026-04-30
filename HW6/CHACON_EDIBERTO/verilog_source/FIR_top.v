`timescale 1ns / 1ps

module FIR_top #(
    // Parameters matching Assignment 4 specifications
    parameter DATA_WIDTH = 10,           
    parameter COEFF_WIDTH = 16,          
    parameter OUTPUT_WIDTH = 32,        
    parameter N = 64,                    // Filter order
    parameter M = 4,                     // Number of MAC units to time-multiplex
    parameter SRL_REG = 0,               // 0: regular registers, 1: SRL16
    parameter COEFF_FILE = "coeffs.mem"  // Memory file with coefficients
) (
    input clk,
    input reset_n,                 
    input signed [DATA_WIDTH-1:0] data_in,
    input data_valid,
    output reg signed [OUTPUT_WIDTH-1:0] data_out,
    output reg data_out_valid,
    output reg input_ready               // Signal when ready for next input
);

    // Local parameters
    localparam CYCLES_PER_SAMPLE = (N + M - 1) / M;  // Ceiling division
    localparam ADDR_WIDTH = $clog2(N);
    
    // Coefficient memory (Block RAM)
    reg signed [COEFF_WIDTH-1:0] coeff_mem [0:N-1];
    
    // Data buffer (delay line)
    reg signed [DATA_WIDTH-1:0] data_buffer [0:N-1];
    
    // Control registers
    reg [ADDR_WIDTH-1:0] coeff_addr;
    reg [ADDR_WIDTH-1:0] data_addr;
    reg [7:0] cycle_counter;
    reg [7:0] mac_counter;
    reg processing;
    reg signed [OUTPUT_WIDTH-1:0] accumulator;
    
    // SRL16 implementation signals
    wire [DATA_WIDTH-1:0] srl_data_out;
    reg [DATA_WIDTH-1:0] srl_data_in;
    reg srl_shift_en;
    
    // Initialize coefficient memory from file
    initial begin
        $readmemh(COEFF_FILE, coeff_mem);
    end
    
    // Generate SRL16-based delay line if selected
    generate
        if (SRL_REG == 1) begin
            // Instantiate SRL16-based delay line chain
            srl16_chain #(
                .WIDTH(DATA_WIDTH),
                .DEPTH(N-1)
            ) srl_delay (
                .clk(clk),
                .ce(srl_shift_en),
                .din(srl_data_in),
                .dout(srl_data_out)
            );
        end
    endgenerate
    
    reg i;
    // Main processing state machine
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            // Reset all registers
            data_out <= 0;
            data_out_valid <= 0;
            input_ready <= 1'b1;
            processing <= 1'b0;
            accumulator <= 0;
            coeff_addr <= 0;
            data_addr <= 0;
            cycle_counter <= 0;
            mac_counter <= 0;
            
            // Reset data buffer for regular implementation
            if (SRL_REG == 0) begin
                for (i = 0; i < N; i = i + 1) begin
                    data_buffer[i] <= 0;
                end
            end
            
        end else begin
            // Default outputs
            data_out_valid <= 0;
            srl_shift_en <= 0;
            
            // State machine
            if (input_ready && data_valid) begin
                // Load new sample and start processing
                input_ready <= 1'b0;
                processing <= 1'b1;
                cycle_counter <= 0;
                mac_counter <= 0;
                accumulator <= 0;
                coeff_addr <= 0;
                
                // Update delay line based on implementation
                if (SRL_REG == 0) begin
                    // Regular register-based delay line
                    for (i = N-1; i > 0; i = i - 1) begin
                        data_buffer[i] <= data_buffer[i-1];
                    end
                    data_buffer[0] <= data_in;
                    data_addr <= 0;
                end else begin
                    // SRL16-based delay line
                    srl_data_in <= data_in;
                    srl_shift_en <= 1'b1;
                end
                
            end else if (processing) begin
                // Time-multiplexed MAC operations
                if (cycle_counter < CYCLES_PER_SAMPLE) begin
                    // Perform M MAC operations in this cycle
                    for (i = 0; i < M; i = i + 1) begin
                        if (mac_counter < N) begin
                            // Read data based on implementation
                            if (SRL_REG == 0) begin
                                // From regular buffer
                                accumulator <= accumulator + 
                                             (data_buffer[mac_counter] * coeff_mem[mac_counter]);
                            end else begin
                                // For SRL16, data is in chain (simplified)
                                // Actual implementation would need proper addressing
                                accumulator <= accumulator + 
                                             (data_in * coeff_mem[mac_counter]);
                            end
                            mac_counter <= mac_counter + 1;
                        end
                    end
                    cycle_counter <= cycle_counter + 1;
                    
                end else begin
                    // Processing complete
                    data_out <= accumulator;
                    data_out_valid <= 1'b1;
                    processing <= 1'b0;
                    input_ready <= 1'b1;
                end
            end
        end
    end
    
endmodule