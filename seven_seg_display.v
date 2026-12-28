module seven_seg_display (
    input  wire clk,
    input  wire sel_sleep,

    output wire segA,
    output wire segB,
    output wire segC,
    output wire segD,
    output wire segE,
    output wire segF,
    output wire segG,
    output wire segDP,
    output reg  [7:0] segS
);

    function [6:0] decode_char;
        input [3:0] char_code;
        begin
            case (char_code)
                4'h0: decode_char = 7'b0100100; // S
                4'h1: decode_char = 7'b1110001; // L
                4'h2: decode_char = 7'b0110000; // E
                4'h3: decode_char = 7'b0110000; // E
                4'h4: decode_char = 7'b0011000; // P
                4'h5: decode_char = 7'b1001000; // H
                4'h6: decode_char = 7'b1000001; // U
                4'h7: decode_char = 7'b0001001; // N
                4'h8: decode_char = 7'b0100000; // G
                4'h9: decode_char = 7'b0110000; // E
                4'hA: decode_char = 7'b0001000; // R
                default: decode_char = 7'b1111111;
            endcase
        end
    endfunction

    reg [3:0] display_mem [0:7];
    reg sel_sleep_sync;
    reg [19:0] clk_div = 0;
    reg [2:0] idx = 0;

    always @(posedge clk) begin
        sel_sleep_sync <= sel_sleep;
    end

    always @(posedge clk) begin
        clk_div <= clk_div + 1;
        if (clk_div >= 20'd49999) begin
            clk_div <= 0;
            idx <= idx + 1;
        end
    end

    always @(posedge clk) begin
        if (idx == 3'd0) begin
            if (sel_sleep_sync) begin
                // SLEEP
                display_mem[0] <= 4'h0;
                display_mem[1] <= 4'h1;
                display_mem[2] <= 4'h2;
                display_mem[3] <= 4'h3;
                display_mem[4] <= 4'h4;
                display_mem[5] <= 4'hF;
                display_mem[6] <= 4'hF;
                display_mem[7] <= 4'hF;
            end else begin
                // HUNGER
                display_mem[0] <= 4'h5;
                display_mem[1] <= 4'h6;
                display_mem[2] <= 4'h7;
                display_mem[3] <= 4'h8;
                display_mem[4] <= 4'h9;
                display_mem[5] <= 4'hA;
                display_mem[6] <= 4'hF;
                display_mem[7] <= 4'hF;
            end
        end
    end

    wire [6:0] seg_raw = decode_char(display_mem[idx]);

    always @(*) begin
        case (idx)
            3'd0: segS = 8'b1111_1110;
            3'd1: segS = 8'b1111_1101;
            3'd2: segS = 8'b1111_1011;
            3'd3: segS = 8'b1111_0111;
            3'd4: segS = 8'b1110_1111;
            3'd5: segS = 8'b1101_1111;
            3'd6: segS = 8'b1011_1111;
            3'd7: segS = 8'b0111_1111;
            default: segS = 8'b1111_1111;
        endcase
    end
    
    assign segA = ~seg_raw[6];
    assign segB = ~seg_raw[5];
    assign segC = ~seg_raw[4];
    assign segD = ~seg_raw[3];
    assign segE = ~seg_raw[2];
    assign segF = ~seg_raw[1];
    assign segG = ~seg_raw[0];
    assign segDP = 1'b0;
endmodule