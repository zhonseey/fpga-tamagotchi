module timer_30s #(
    parameter CLK_FREQ     = 50_000_000, 
    parameter INTERVAL_SEC = 10          
)(
    input  wire clk,
    input  wire rst_n,       
    output wire tick_30s     
);

    localparam integer TICKS_30S = CLK_FREQ * INTERVAL_SEC;

    reg [31:0] cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cnt <= 32'd0;
        else if (cnt == TICKS_30S - 1)
            cnt <= 32'd0;
        else
            cnt <= cnt + 1;
    end

    assign tick_30s = (cnt == TICKS_30S - 1);

endmodule
