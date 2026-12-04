`timescale 1ns/1ps

module tb_pwm_gen;
    localparam int WIDTH = 8;

    logic             clk;
    logic             rst;
    logic             en;
    logic [WIDTH-1:0] duty_cycle;
    logic             pwm_out;

    // 1. Instantiate Device Under Test (DUT)
    pwm_gen #(.WIDTH(WIDTH)) dut (
        .clk        (clk),
        .rst        (rst),
        .en         (en),
        .duty_cycle (duty_cycle),
        .pwm_out    (pwm_out)
    );

    // 2. 100 MHz clock (10 ns period)
    initial clk = 1'b0;
    always  #5 clk = ~clk;

    // 3. Stimulus and checks
    initial begin
        rst        = 1'b1;
        en         = 1'b0;
        duty_cycle = '0;

        repeat (3) @(posedge clk);
        rst = 1'b0;
        @(posedge clk);
        assert (pwm_out === 1'b0) else $error("Expected pwm_out=0 after reset");

        // Enable at 25% duty cycle (64 / 256)
        en         = 1'b1;
        duty_cycle = 8'd64;

        // Measure high cycles over one full 256-cycle period
        begin
            int high_count;
            // Wait for counter wrap to align with a fresh period
            wait (dut.count == '0);
            @(posedge clk);

            high_count = 0;
            for (int i = 0; i < (1 << WIDTH); i++) begin
                if (pwm_out === 1'b1)
                    high_count++;
                @(posedge clk);
            end

            if (high_count != duty_cycle) begin
                $error("Duty mismatch: got %0d high cycles, expected %0d", high_count, duty_cycle);
            end else begin
                $display("PASS: got %0d high cycles out of %0d", high_count, (1 << WIDTH));
            end
        end

        // Test disable behavior
        en = 1'b0;
        repeat (5) @(posedge clk);

        $finish;
    end
endmodule