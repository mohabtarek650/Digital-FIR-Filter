module testbech();

   
    localparam DATA_WIDTH = 16;
    localparam CLK_PERIOD = 10; // 

 
    logic clk;
    logic rst_n;
    logic [DATA_WIDTH-1:0] data_in;
    logic valid_in;
    logic [DATA_WIDTH-1:0] data_out;
    logic valid_out;
    integer input_file, output_file, ref_file, status, ref_data;
    integer passed_tests, total_tests;
    
  
    DSP_filter #(
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(data_in),
        .valid_in(valid_in),
        .data_out(data_out),
        .valid_out(valid_out)
    );

 
    always # (CLK_PERIOD / 2) clk = ~clk;

  
    initial begin
       
        clk = 0;
        rst_n = 0;
        data_in = 0;
        valid_in = 0;
        passed_tests = 0;
        total_tests = 0;

  
        input_file = $fopen("input_data.txt", "r");
        ref_file = $fopen("reference_output.txt", "r");

        if (input_file == 0) begin
            $display("ERROR: Failed to open input_data.txt");
           
        end
        if (ref_file == 0) begin
            $display("ERROR: Failed to open reference_output.txt");
           
        end

 
        #20;
        rst_n = 1;

      
        while (!$feof(input_file)) begin
            status = $fscanf(input_file, "%d\n", data_in);
            send_data(data_in);
            total_tests = total_tests + 1;

            if (valid_out) begin
                status = $fscanf(ref_file, "%d\n", ref_data); 
                if (data_out !== ref_data) begin
                    $display("ERROR at time %0t: Expected %0d, Got %0d", $time, ref_data, data_out);
                end else begin
                    passed_tests = passed_tests + 1;
                    $display("Test Passed at time %0t: Output = %0d, Expected = %0d", $time, data_out, ref_data);
                end
            end

            #CLK_PERIOD;
        end

       
        $fclose(input_file);
        $fclose(ref_file);

        
        $display("Simulation completed: %0d/%0d tests passed.", passed_tests, total_tests);
        $stop;
    end


    task send_data(input [DATA_WIDTH-1:0] data);
        begin
            data_in = data;
            valid_in = 1;
            #CLK_PERIOD;
            valid_in = 0;
            #CLK_PERIOD;
        end
    endtask

    // Monitor output
    initial begin
        $monitor("Time = %0t, data_in = %0d, data_out = %0d, valid_out = %0b", $time, data_in, data_out, valid_out);
    end

endmodule
