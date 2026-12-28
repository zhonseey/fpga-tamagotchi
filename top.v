module top_tamagotchi (
    input  wire clk,
    input  wire btnC,
    input  wire btnU,
    input  wire btnD,
    input  wire sw1,

    output wire [7:0] led,

    output wire       AR_SEG_A,
    output wire       AR_SEG_B,
    output wire       AR_SEG_C,
    output wire       AR_SEG_D,
    output wire       AR_SEG_E,
    output wire       AR_SEG_F,
    output wire       AR_SEG_G,
    output wire       AR_SEG_DP,
    output wire [7:0] AR_SEG_S,
    
    output wire       LCD_RS,
    output wire       LCD_EN,
    output wire       LCD_RW,      // ? ADDED
    output wire [7:0] LCD_DATA
);

    wire rst_n = ~btnC; 

    wire tick_30s;
    timer_30s #(
        .CLK_FREQ    (50_000_000),
        .INTERVAL_SEC(10)
    ) u_timer_30s (
        .clk     (clk),
        .rst_n   (rst_n),
        .tick_30s(tick_30s)
    );

    wire feed_pulse_raw;
    wire sleep_pulse_raw;

    button_edge u_btn_feed (
        .clk       (clk),
        .rst_n     (rst_n),
        .btn_raw   (btnU),
        .btn_pulse (feed_pulse_raw)
    );

    button_edge u_btn_sleep (
        .clk       (clk),
        .rst_n     (rst_n),
        .btn_raw   (btnD),
        .btn_pulse (sleep_pulse_raw)
    );

    wire [3:0] hunger;
    wire [3:0] sleep;

    wire feed_pulse_safe;
    wire sleep_pulse_safe;
    wire dec_tick_safe;

    level_reg #(.MAX_LEVEL(8)) u_hunger (
        .clk       (clk),
        .rst_n     (rst_n),
        .dec_pulse (dec_tick_safe),
        .inc_pulse (feed_pulse_safe),
        .level     (hunger)
    );

    level_reg #(.MAX_LEVEL(8)) u_sleep (
        .clk       (clk),
        .rst_n     (rst_n),
        .dec_pulse (dec_tick_safe),
        .inc_pulse (sleep_pulse_safe),
        .level     (sleep)
    );

    wire sel_sleep;
    dip_display_select u_dip (
        .sw1        (sw1),
        .sel_sleep  (sel_sleep)
    );

    wire dead;
    wire [1:0] mood;

    mood_fsm u_mood_fsm (
        .clk    (clk),
        .rst_n  (rst_n),
        .hunger (hunger),
        .sleep  (sleep),
        .dead   (dead),
        .mood   (mood)
    );

    assign feed_pulse_safe  = feed_pulse_raw  & ~dead;
    assign sleep_pulse_safe = sleep_pulse_raw & ~dead;
    assign dec_tick_safe    = tick_30s & ~dead;

    wire [3:0] display_level = sel_sleep ? sleep : hunger;

    wire [7:0] led_raw;
    led_bar #(.MAX_LEVEL(8)) u_led_bar (
        .level (display_level),
        .led   (led_raw)
    );

    assign led = dead ? 8'b0000_0000 : led_raw;

    seven_seg_display u_seven_seg (
        .clk       (clk),
        .sel_sleep (sel_sleep),
        .segA      (AR_SEG_A),
        .segB      (AR_SEG_B),
        .segC      (AR_SEG_C),
        .segD      (AR_SEG_D),
        .segE      (AR_SEG_E),
        .segF      (AR_SEG_F),
        .segG      (AR_SEG_G),
        .segDP     (AR_SEG_DP),
        .segS      (AR_SEG_S)
    );

    assign LCD_RW = 1'b0;

    lcd_top u_lcd (
        .clk      (clk),
        .rst_n    (rst_n),
        .mood     (mood),
        .LCD_RS   (LCD_RS),
        .LCD_EN   (LCD_EN),
        .LCD_DATA (LCD_DATA)
    );

endmodule
