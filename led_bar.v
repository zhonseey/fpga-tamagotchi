module led_bar #(
    parameter MAX_LEVEL = 4'd8
)(
    input  wire [3:0] level,
    output reg  [7:0] led
);

    always @* begin
        if (level == 4'd0)
            led = 8'b0000_0000;
        else begin
            case (level)
                4'd1: led = 8'b0000_0001;
                4'd2: led = 8'b0000_0011;
                4'd3: led = 8'b0000_0111;
                4'd4: led = 8'b0000_1111;
                4'd5: led = 8'b0001_1111;
                4'd6: led = 8'b0011_1111;
                4'd7: led = 8'b0111_1111;
                default: led = 8'b1111_1111;
            endcase
        end
    end

endmodule
