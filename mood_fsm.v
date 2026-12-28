module mood_fsm (
    input  wire       clk,
    input  wire       rst_n,

    input  wire [3:0] hunger,
    input  wire [3:0] sleep,

    output reg        dead,
    output reg  [1:0] mood
);

    // Mood encoding
    localparam HAPPY   = 2'b00;
    localparam NEUTRAL = 2'b01;
    localparam SAD     = 2'b10;
    localparam DEAD    = 2'b11;

    wire [3:0] min_level;
    assign min_level = (hunger < sleep) ? hunger : sleep;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dead <= 1'b0;
            mood <= HAPPY;
        end
        else begin
            if (min_level == 0) begin
                dead <= 1'b1;
                mood <= DEAD;
            end
            else begin
                dead <= 1'b0;

                if (min_level >= 7)
                    mood <= HAPPY;
                else if (min_level >= 4)
                    mood <= NEUTRAL;
                else
                    mood <= SAD;
            end
        end
    end

endmodule
