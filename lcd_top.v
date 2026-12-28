module lcd_top (
    input  wire clk,
    input  wire rst_n,
    input  wire [1:0] mood,
    output reg  LCD_RS,
    output reg  LCD_EN,
    output reg  [7:0] LCD_DATA
);

    reg [19:0] clk_div;
    reg lcd_tick;

    always @(posedge clk) begin
        if (!rst_n) begin
            clk_div  <= 0;
            lcd_tick <= 0;
        end else begin
            clk_div <= clk_div + 1;
            if (clk_div == 20_000) begin
                clk_div  <= 0;
                lcd_tick <= 1;
            end else
                lcd_tick <= 0;
        end
    end

    reg [20:0] power_cnt;
    reg lcd_ready;

    always @(posedge clk) begin
        if (!rst_n) begin
            power_cnt <= 0;
            lcd_ready <= 0;
        end else if (!lcd_ready) begin
            power_cnt <= power_cnt + 1;
            if (power_cnt == 21'd1_000_000)
                lcd_ready <= 1;
        end
    end

    reg  [1:0] char_idx;
    wire [7:0] emotion_char;

    lcd_emotion_rom u_rom (
        .mood     (mood),
        .char_idx (char_idx),
        .char_out (emotion_char)
    );

    reg [3:0] state;

    always @(posedge clk) begin
        if (!rst_n) begin
            state    <= 0;
            char_idx <= 0;
            LCD_EN   <= 0;
            LCD_RS   <= 0;
            LCD_DATA <= 8'h00;
        end
        else if (lcd_tick && lcd_ready) begin
            case (state)

                // Function set
                0: begin
                    LCD_RS   <= 0;
                    LCD_DATA <= 8'h38;
                    LCD_EN   <= 1;
                    state    <= 1;
                end
                1: begin
                    LCD_EN <= 0;
                    state  <= 2;
                end

                // Display ON
                2: begin
                    LCD_RS   <= 0;
                    LCD_DATA <= 8'h0C;
                    LCD_EN   <= 1;
                    state    <= 3;
                end
                3: begin
                    LCD_EN <= 0;
                    state  <= 4;
                end

                // Clear display
                4: begin
                    LCD_RS   <= 0;
                    LCD_DATA <= 8'h01;
                    LCD_EN   <= 1;
                    state    <= 5;
                end
                5: begin
                    LCD_EN <= 0;
                    state  <= 6;
                end
                
                6: begin
                    LCD_RS   <= 0;
                    LCD_DATA <= 8'h80;
                    LCD_EN   <= 1;
                    state    <= 7;
                end
                7: begin
                    LCD_EN   <= 0;
                    char_idx <= 0;
                    state    <= 8;
                end

                // Write 3 emoji characters
                8: begin
                    LCD_RS   <= 1;
                    LCD_DATA <= emotion_char;
                    LCD_EN   <= 1;
                    state    <= 9;
                end
                9: begin
                    LCD_EN <= 0;
                    if (char_idx == 2)
                        state <= 6;       
                    else begin
                        char_idx <= char_idx + 1;
                        state    <= 8;
                    end
                end

                default: state <= 0;

            endcase
        end
    end

endmodule
