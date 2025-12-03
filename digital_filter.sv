module DSP_filter #(
    parameter DATA_WIDTH = 16
)(
    input logic clk,
    input logic rst_n,
    input logic [DATA_WIDTH-1:0] data_in,
    input logic valid_in,
    output logic [DATA_WIDTH-1:0] data_out,
    output logic valid_out
);

    // Coefficients H = [1, 0.5, 0.25, 0.125] 
    localparam COEFF_0 = 4096; // 1.0 * 2^12 = 4096
    localparam COEFF_1 = 2048; 
    localparam COEFF_2 = 1024; 
    localparam COEFF_3 = 512;  
    
    logic [DATA_WIDTH-1:0] data_in_reg [0:3]; 
    logic [DATA_WIDTH+11:0] product [0:3];    
    logic [DATA_WIDTH+11:0] sum;              
    logic [2:0] valid_count;                 


    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            data_in_reg[0] <= 0;
            data_in_reg[1] <= 0;
            data_in_reg[2] <= 0;
            data_in_reg[3] <= 0;
            valid_count <= 0;
        end else if (valid_in) begin
            data_in_reg[3] <= data_in_reg[2];
            data_in_reg[2] <= data_in_reg[1];
            data_in_reg[1] <= data_in_reg[0];
            data_in_reg[0] <= data_in;
            if (valid_count < 4)
                valid_count <= valid_count + 1;
        end
    end


    always_comb begin
        product[0] = data_in_reg[0] * COEFF_0;
        product[1] = data_in_reg[1] * COEFF_1;
        product[2] = data_in_reg[2] * COEFF_2;
        product[3] = data_in_reg[3] * COEFF_3;
    end

  
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sum <= 0;
        end else begin
            sum <= product[0] + product[1] + product[2] + product[3];
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            data_out <= 0;
            valid_out <= 0;
        end else if (valid_count >= 4) begin
            data_out <= sum[DATA_WIDTH+11:12]; 
            valid_out <= 1;
        end else begin
            valid_out <= 0;
        end
    end

endmodule
