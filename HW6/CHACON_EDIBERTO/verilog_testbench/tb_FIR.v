`timescale 1ns / 1ps

module tb_FIR;
    
    parameter CLK_PERIOD = 10;
    parameter DATA_WIDTH = 24;
    parameter COEFF_WIDTH = 24;
    parameter OUTPUT_WIDTH = 48;
    parameter N = 64;
    parameter M = 4;
    parameter NUM_SAMPLES = 1000;    // Number of neural signal samples
    
    // Clock and reset
    reg clk;
    reg reset_n;
    
    // Input signals
    reg signed [DATA_WIDTH-1:0] data_in;
    reg data_valid;
    wire input_ready_0, input_ready_1;
    
    // Neural signal samples (loaded from memory)
    reg signed [DATA_WIDTH-1:0] neural_samples [0:NUM_SAMPLES-1];
    integer sample_index;
    
    // Output signals
    wire signed [OUTPUT_WIDTH-1:0] data_out_0, data_out_1;
    wire data_out_valid_0, data_out_valid_1;
    
    // File handles
    integer file_0, file_1;
    integer output_count_0, output_count_1;
    
    // Instantiate two FIR filters with different SRL_REG settings
    FIR_top #(
        .DATA_WIDTH(DATA_WIDTH),
        .COEFF_WIDTH(COEFF_WIDTH),
        .OUTPUT_WIDTH(OUTPUT_WIDTH),
        .N(N),
        .M(M),
        .SRL_REG(0),        // Regular registers
        .COEFF_FILE("hw6_bpf_coeffs.mem")
    ) fir_reg (
        .clk(clk),
        .reset_n(reset_n),
        .data_in(data_in),
        .data_valid(data_valid),
        .data_out(data_out_0),
        .data_out_valid(data_out_valid_0),
        .input_ready(input_ready_0)
    );
    
    FIR_top #(
        .DATA_WIDTH(DATA_WIDTH),
        .COEFF_WIDTH(COEFF_WIDTH),
        .OUTPUT_WIDTH(OUTPUT_WIDTH),
        .N(N),
        .M(M),
        .SRL_REG(1),        // SRL16 registers
        .COEFF_FILE("hw6_bpf_coeffs.mem")
    ) fir_srl (
        .clk(clk),
        .reset_n(reset_n),
        .data_in(data_in),
        .data_valid(data_valid),
        .data_out(data_out_1),
        .data_out_valid(data_out_valid_1),
        .input_ready(input_ready_1)
    );
    
    reg i;
    // Clock generation
    always begin
        #(CLK_PERIOD/2) clk = ~clk;
    end
    
    // Load neural signal samples from file (simulated)
    initial begin
        // In real implementation, load from Neural_Signal_Sample.mat
        // For simulation, create synthetic neural-like signal
        for (i = 0; i < NUM_SAMPLES; i = i + 1) begin
            // Generate neural-like signal (combination of slow waves and spikes)
            neural_samples[i] = $sin(i * 0.1) * 1000 + 
                               ($random % 500) * (i % 50 == 0);  // Add occasional spikes
        end
    end
    
    // Test sequence
    initial begin
        // Initialize
        clk = 0;
        reset_n = 0;
        data_in = 0;
        data_valid = 0;
        sample_index = 0;
        
        // Open output files
        file_0 = $fopen("fir_output_reg.txt", "w");
        file_1 = $fopen("fir_output_srl.txt", "w");
        output_count_0 = 0;
        output_count_1 = 0;
        
        // Apply reset
        #100 reset_n = 1;
        #100;
        
        $display("Starting neural signal processing...");
        
        // Send neural signal samples
        while (sample_index < NUM_SAMPLES) begin
            // Wait for filter to be ready
            wait(input_ready_0 && input_ready_1);
            
            // Apply sample
            data_in = neural_samples[sample_index];
            data_valid = 1;
            
            #CLK_PERIOD;
            
            data_valid = 0;
            sample_index = sample_index + 1;
            
            // Wait appropriate number of cycles for processing
            #(CLK_PERIOD * ((N/M) + 2));
        end
        
        // Wait for remaining outputs
        #(CLK_PERIOD * 100);
        
        // Close files
        $fclose(file_0);
        $fclose(file_1);
        
        $display("Simulation completed. Processed %d samples.", NUM_SAMPLES);
        $display("Outputs: Regular=%d, SRL=%d", output_count_0, output_count_1);
        $finish;
    end
    
    // Capture outputs to files
    always @(posedge clk) begin
        if (data_out_valid_0) begin
            $fwrite(file_0, "%d\n", data_out_0);
            output_count_0 = output_count_0 + 1;
        end
        if (data_out_valid_1) begin
            $fwrite(file_1, "%d\n", data_out_1);
            output_count_1 = output_count_1 + 1;
        end
    end
    
    // Monitor
    initial begin
        $monitor("Time: %t ns, Sample: %d, Input: %h, Out0: %h (v:%b), Out1: %h (v:%b)",
                 $time, sample_index, data_in, data_out_0, data_out_valid_0, 
                 data_out_1, data_out_valid_1);
    end
    
endmodule