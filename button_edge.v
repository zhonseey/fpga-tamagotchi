module button_edge (
    input  wire clk,
    input  wire rst_n,
    input  wire btn_raw,
    output wire btn_pulse
);
    reg btn_d;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            btn_d <= 1'b0;
        else
            btn_d <= btn_raw;
    end

    assign btn_pulse = btn_raw & ~btn_d;  

endmodule
