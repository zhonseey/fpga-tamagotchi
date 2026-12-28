module tamo_pet_simple #(
    parameter CLK_FREQ     = 100_000_000, // set this to your board clock (e.g. 50_000_000)
    parameter INTERVAL_SEC = 30,
    parameter MAX_LEVEL    = 4'd8
)(
    input  wire       clk,
    input  wire       rst_n,      // active-low reset

    input  wire       btn_feed,   // feed button
    input  wire       btn_sleep,  // sleep button
    input  wire       btn_reset,  // reset / revive button

    output reg  [7:0] led,        // LED bar = hunger level
    output wire       alive       // 1 = alive, 0 = dead
);
    // ---------------------------------------------------------
    // 1. 30-second timer
    // ---------------------------------------------------------
    localparam integer TICKS_30S = CLK_FREQ * INTERVAL_SEC;

    reg [31:0] tick_cnt;
    wire       tick_30s = (tick_cnt == TICKS_30S - 1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            tick_cnt <= 32'd0;
        else if (tick_30s)
            tick_cnt <= 32'd0;
        else
            tick_cnt <= tick_cnt + 1;
    end

    // ---------------------------------------------------------
    // 2. Simple button edge detection (one FF per button)
    // ---------------------------------------------------------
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

    // ---------------------------------------------------------
    // 3. Hunger & Sleepiness registers (0..8)
    // ---------------------------------------------------------
    reg [3:0] hunger;
    reg [3:0] sleepiness;

    assign alive = (hunger != 4'd0) && (sleepiness != 4'd0);
    wire dead = ~alive;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            hunger     <= MAX_LEVEL;  // start full
            sleepiness <= MAX_LEVEL;
        end else begin
            // RESET button: revive & set both to max
            if (reset_pulse) begin
                hunger     <= MAX_LEVEL;
                sleepiness <= MAX_LEVEL;
            end else if (!dead) begin
                // Every 30 seconds: both go down by 1 (down to 0)
                if (tick_30s) begin
                    if (hunger > 0)
                        hunger <= hunger - 4'd1;
                    if (sleepiness > 0)
                        sleepiness <= sleepiness - 4'd1;
                end

                // Feed button: increase hunger (up to MAX_LEVEL)
                if (feed_pulse && hunger < MAX_LEVEL)
                    hunger <= hunger + 4'd1;

                // Sleep button: increase sleepiness (up to MAX_LEVEL)
                if (sleep_pulse && sleepiness < MAX_LEVEL)
                    sleepiness <= sleepiness + 4'd1;
            end
            // If dead: ignore feed/sleep until reset
        end
    end

    // ---------------------------------------------------------
    // 4. LED bar = hunger level
    //    hunger 0 ? 0000_0000
    //    hunger 1 ? 0000_0001
    //    ...
    //    hunger 8 ? 1111_1111
    // ---------------------------------------------------------
    always @* begin
        if (hunger == 4'd0)
            led = 8'b0000_0000;
        else
            led = 8'hFF >> (8 - hunger); // bar from LSB upwards
    end

endmodule
