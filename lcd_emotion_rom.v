module lcd_emotion_rom (
    input  wire [1:0] mood,
    input  wire [1:0] char_idx,
    output reg  [7:0] char_out
);

    always @(*) begin
        case (mood)

            2'b00: begin  // HAPPY
                case (char_idx)
                    2'd0: char_out = "^";
                    2'd1: char_out = "_";
                    2'd2: char_out = "^";
                    default: char_out = " ";
                endcase
            end

            2'b01: begin  // NEUTRAL
                case (char_idx)
                    2'd0: char_out = "-";
                    2'd1: char_out = "_";
                    2'd2: char_out = "-";
                    default: char_out = " ";
                endcase
            end

            2'b10: begin  // SAD
                case (char_idx)
                    2'd0: char_out = "T";
                    2'd1: char_out = "_";
                    2'd2: char_out = "T";
                    default: char_out = " ";
                endcase
            end

            default: begin // DEAD
                case (char_idx)
                    2'd0: char_out = "x";
                    2'd1: char_out = "_";
                    2'd2: char_out = "x";
                    default: char_out = " ";
                endcase
            end

        endcase
    end

endmodule
