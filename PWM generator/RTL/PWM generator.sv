
//The aim of this it to create an IC that can create PWMs based on a 8 bit dutycyle

module pwm_gen #(parameter int WIDTH = 8) (
    input  logic             clk,
    input  logic             rst,        // reset pin ACTIVE HIGH
    input  logic             en,         // enable pin ACTIVE HIGH
    input  logic [WIDTH-1:0] duty_cycle, //duty cycle
    output logic             pwm_out // the output pin
);

    logic [WIDTH-1:0] count; //

    always_ff @(posedge clk) begin
        if (rst) begin
            count   <= '0;
            pwm_out <= 1'b0;
        end else if (en) begin
            count   <= count + {{(WIDTH-1){1'b0}}, 1'b1};
            pwm_out <= (count < duty_cycle);
        end
    end

endmodule