module tb_comparator;
    // Declare input and output signals
    reg clk, rst, select;
    reg [5:0] input_a, input_b;
    wire equal, greater, less;

    // Instantiate the Comparator module
    comparator uut (
        .clk(clk),
        .rst(rst),
        .input_a(input_a),
        .input_b(input_b),
        .select(select),
        .equal(equal),
        .greater(greater),
        .less(less)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #22 clk = ~clk; 
    end

    initial begin
        // Apply reset at the beginning of the simulation
        rst = 1;
        #44 rst = 0; // Assert reset
        #44 rst = 1; // De-assert reset
        
        // Test unsigned comparison (when select = 0)
        select = 0;
        for (integer a = 0; a < 64; a = a + 1) begin
            for (integer b = 0; b < 64; b = b + 1) begin
                input_a = a;
                input_b = b;
                #88; // Wait for 10 time units for the output to stabilize
                // Check if the outputs are correct and print the result
                if (a == b && equal === 1) 
                    $display("Pass (Unsigned, Equal): a=%0d, b=%0d", a, b);
                else if (a > b && greater === 1) 
                    $display("Pass (Unsigned, Greater): a=%0d, b=%0d", a, b);
                else if (a < b && less === 1) 
                    $display("Pass (Unsigned, Less): a=%0d, b=%0d", a, b);
                else
                    $display("Fail (Unsigned): a=%0d, b=%0d", a, b);
            end
        end
        
        // Test signed comparison (when select = 1)
        select = 1;
        for (integer a = -32; a < 32; a = a + 1) begin
            for (integer b = -32; b < 32; b = b + 1) begin
                input_a = a;
                input_b = b;
                #88; // Wait for 10 time units for the output to stabilize
                // Check if the outputs are correct and print the result
                if (a == b && equal === 1) 
                    $display("Pass (Signed, Equal): a=%0d, b=%0d", a, b);
                else if (a > b && greater === 1) 
                    $display("Pass (Signed, Greater): a=%0d, b=%0d", a, b);
                else if (a < b && less === 1) 
                    $display("Pass (Signed, Less): a=%0d, b=%0d", a, b);
                else
                    $display("Fail (Signed): a=%0d, b=%0d", a, b);
            end
        end

        // Finish the simulation
        $finish;
    end
endmodule