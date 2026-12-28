module tamo_registers #(
    parameter MAX_LEVEL = 4'd8
)(
    input  wire       clk,
    input  wire       rst_n,        

    input  wire       btn_feed,     // BTN1
    input  wire       btn_sleep,    // BTN2
    input  wire       btn_reset,    // BTN3

    input  wire       tick_30s,     // 1-clock pulse from timer

    output reg  [3:0] hunger,
    output reg  [3:0] sleepiness,
    output wire       alive         // 1 = alive, 0 = dead
);

    reg feed_d, sleep_d, reset_d;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            feed_d  <= 1'b0;
            sleep_d <= 1'b0;
            reset_d <= 1'b0;
        end else begin
            feed_d  <= btn_feed;
            sleep_d <= btn_sleep;
            reset_d <= btn_reset;
        end
    end

    wire feed_pulse  = btn_feed  & ~feed_d;   // rising edge
    wire sleep_pulse = btn_sleep & ~sleep_d;
    wire reset_pulse = btn_reset & ~reset_d;

    // ------------------------------------------------------------
    // 2. Alive / dead check
    // ------------------------------------------------------------
    assign alive = (hunger != 4'd0) && (sleepiness != 4'd0);
    wire dead   = ~alive;

    // ------------------------------------------------------------
    // 3. Next-state logic (very small, no extra FSM)
    // ------------------------------------------------------------
    reg [3:0] next_hunger;
    reg [3:0] next_sleep;

    always @* begin
        // default: hold current values
        next_hunger = hunger;
        next_sleep  = sleepiness;

        // RESET: revive and fill both meters
        if (reset_pulse) begin
            next_hunger = MAX_LEVEL;
            next_sleep  = MAX_LEVEL;
        end else begin
            // Only update if pet is alive
            if (!dead) begin
                // Timer: decrease both (saturate at 0)
                if (tick_30s) begin
                    if (next_hunger > 4'd0)
                        next_hunger = next_hunger - 4'd1;
                    if (next_sleep > 4'd0)
                        next_sleep  = next_sleep  - 4'd1;
                end

                // Feed button: increase Hunger up to MAX_LEVEL
                if (feed_pulse && next_hunger < MAX_LEVEL)
                    next_hunger = next_hunger + 4'd1;

                // Sleep button: increase Sleepiness up to MAX_LEVEL
                if (sleep_pulse && next_sleep < MAX_LEVEL)
                    next_sleep = next_sleep + 4'd1;
            end
            // if dead: ignore feed/sleep; only reset can change values
        end
    end

    // ------------------------------------------------------------
    // 4. Registers
    // ------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            hunger     <= MAX_LEVEL;  // initial 8
            sleepiness <= MAX_LEVEL;  // initial 8
        end else begin
            hunger     <= next_hunger;
            sleepiness <= next_sleep;
        end
    end

endmodule
