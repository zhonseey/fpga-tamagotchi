module tamo_registers #(
    parameter MAX_LEVEL = 4'd8
)(
    input  wire       clk,
    input  wire       rst_n,

    input  wire       btn_feed,
    input  wire       btn_sleep,
    input  wire       btn_reset,

    input  wire       tick_30s,

    output reg  [3:0] hunger,
    output reg  [3:0] sleepiness,
    output wire       alive
);

    // Edge detect for buttons
    reg feed_d, sleep_d, reset_d;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            feed_d  <= 0;
            sleep_d <= 0;
            reset_d <= 0;
        end else begin
            feed_d  <= btn_feed;
            sleep_d <= btn_sleep;
            reset_d <= btn_reset;
        end
    end

    wire feed_pulse  = btn_feed  & ~feed_d;
    wire sleep_pulse = btn_sleep & ~sleep_d;
    wire reset_pulse = btn_reset & ~reset_d;

    assign alive = (hunger != 0) && (sleepiness != 0);
    wire dead   = ~alive;

    // Next-state logic
    reg [3:0] nhunger;
    reg [3:0] nsleep;

    always @* begin
        nhunger = hunger;
        nsleep  = sleepiness;

        if (reset_pulse) begin
            nhunger = MAX_LEVEL;
            nsleep  = MAX_LEVEL;
        end else if (!dead) begin
            if (tick_30s) begin
                if (nhunger > 0) nhunger = nhunger - 1;
                if (nsleep  > 0) nsleep  = nsleep  - 1;
            end

            if (feed_pulse  && nhunger < MAX_LEVEL) nhunger = nhunger + 1;
            if (sleep_pulse && nsleep  < MAX_LEVEL) nsleep  = nsleep  + 1;
        end
    end

    // Registers
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            hunger     <= MAX_LEVEL;
            sleepiness <= MAX_LEVEL;
        end else begin
            hunger     <= nhunger;
            sleepiness <= nsleep;
        end
    end

endmodule
