module PWM_generator #(parameter int WIDTH = 8)(
    input logic clk,
    input logic rst,
    input logic en,
    input logic [WIDTH-1:0] duty_cycle,
    output logic pwm_out
);

    logic [WIDTH-1:0] count;

    always_ff @(posedge clk) begin 
        if(rst) begin 
            count <= '0; //fill count [7:0] with zeros
            pwm_out <= 1'b0;
        end else if(en) begin 
            count <= count + {(WIDTH-1){'b0}, 1'b1};
            if (count<duty_cycle) begin 
                pwm_out <= 1'b1;
            end else begin 
                pwm_out <= 1'b0;
            end
                
        end else begin 
            pwm_out <= 1'b0;
        end
    end
endmodule

module SPI_controller #(parameter int WIDTH = 8) (
    input logic clk, // clock
    input logic [WIDTH-1:0] mosi,// SLave in
    output logic miso_pwm_out, // slave out
    input logic cs // chip select active High
);
    logic [WIDTH-1:0] shft_reg_mosi = '0; //initialization
    logic [WIDTH-1:0] event_count = '0;


    always_ff@(posedge clk) begin 
        if(!cs) begin 
            // I am storing the value of mosi(with will be the duty cycle). It takes 8bits of mosi
            if(event_count< 'o8) begin
                miso_pwm <
                if(mosi) begin 
                    shft_reg_mosi <= shft_reg_mosi + 'b1;
                    event_count <= event_count + 'b1;
                end else begin 
                    shft_reg_mosi <= (shft_reg_mosi<<1);
                    event_count <= event_count + 'b1;
                end 
            end

            
        end
    end
endmodule