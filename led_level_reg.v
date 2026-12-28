module level_reg #(
    parameter MAX_LEVEL = 4'd8
)(
    input  wire       clk,
    input  wire       rst_n,

    input  wire       dec_pulse,   
    input  wire       inc_pulse,   

    output reg  [3:0] level        
);

    reg [3:0] next_level;

    always @* begin
        next_level = level;

        if (dec_pulse && next_level > 0)
            next_level = next_level - 4'd1;

        if (inc_pulse && next_level < MAX_LEVEL)
            next_level = next_level + 4'd1;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            level <= MAX_LEVEL;  
        else
            level <= next_level;
    end

endmodule
