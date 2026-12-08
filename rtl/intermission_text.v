// Rasterizes the approved original cards in 160x120 game-pixel space.
module intermission_text(
    input [2:0] upcoming_level,
    input [7:0] vx, vy,
    output reg [23:0] rgb
);
    reg [191:0] line;
    reg [4:0] length;
    reg [1:0] row;
    reg [2:0] glyph_y;
    reg [7:0] left_edge, dx;
    reg [4:0] slot;
    reg [2:0] glyph_x;
    reg [7:0] letter;
    reg [34:0] glyph;

    always @(*) begin
        row = 2'd3;
        glyph_y = 3'd0;
        if (vy >= 8'd33 && vy < 8'd40) begin
            row = 2'd0; glyph_y = vy - 8'd33;
        end else if (vy >= 8'd51 && vy < 8'd58) begin
            row = 2'd1; glyph_y = vy - 8'd51;
        end else if (vy >= 8'd64 && vy < 8'd71) begin
            row = 2'd2; glyph_y = vy - 8'd64;
        end

        line = 192'd0;
        length = 5'd0;
        case ({upcoming_level,row})
            5'd0: begin line = "ALL LEVELS CLEARED      "; length = 5'd18; end
            5'd1: begin line = "THE SQUARE WINS.        "; length = 5'd16; end
            5'd2: begin line = "THE DOTS WANT A REMATCH."; length = 5'd24; end
            5'd4: begin line = "LEVEL 2                 "; length = 5'd7; end
            5'd5: begin line = "THE GAPS ARE REAL.      "; length = 5'd18; end
            5'd6: begin line = "THEY JUST MOVE.         "; length = 5'd15; end
            5'd8: begin line = "LEVEL 3                 "; length = 5'd7; end
            5'd9: begin line = "WATCH THE CORNERS.      "; length = 5'd18; end
            5'd10: begin line = "THE DOTS DO.            "; length = 5'd12; end
            5'd12: begin line = "LEVEL 4                 "; length = 5'd7; end
            5'd13: begin line = "THE FINISH CAN WAIT.    "; length = 5'd20; end
            5'd14: begin line = "THE COINS CAN'T.        "; length = 5'd16; end
            5'd16: begin line = "LEVEL 5                 "; length = 5'd7; end
            5'd17: begin line = "A CHECKPOINT IS         "; length = 5'd15; end
            5'd18: begin line = "NOT A FINISH LINE.      "; length = 5'd18; end
            5'd20: begin line = "LEVEL 6                 "; length = 5'd7; end
            5'd21: begin line = "YES, THAT COIN IS       "; length = 5'd17; end
            5'd22: begin line = "ALL THE WAY OVER THERE. "; length = 5'd23; end
            5'd24: begin line = "LEVEL 7                 "; length = 5'd7; end
            5'd25: begin line = "THE PATROL ROUTES       "; length = 5'd17; end
            5'd26: begin line = "ARE A SUGGESTION.       "; length = 5'd17; end
            default: begin line = 192'd0; length = 5'd0; end
        endcase

        left_edge = (8'd160 - (length * 8'd6)) >> 1;
        dx = vx - left_edge;
        slot = dx / 8'd6;
        glyph_x = dx % 8'd6;
        letter = 8'd32;
        if (vx >= left_edge && slot < length && glyph_x < 3'd5)
            letter = line[(5'd23 - slot)*8 +: 8];

        case (letter)
            "A": glyph = 35'b01110_10001_10001_11111_10001_10001_10001;
            "B": glyph = 35'b11110_10001_10001_11110_10001_10001_11110;
            "C": glyph = 35'b01110_10001_10000_10000_10000_10001_01110;
            "D": glyph = 35'b11110_10001_10001_10001_10001_10001_11110;
            "E": glyph = 35'b11111_10000_10000_11110_10000_10000_11111;
            "F": glyph = 35'b11111_10000_10000_11110_10000_10000_10000;
            "G": glyph = 35'b01110_10001_10000_10111_10001_10001_01111;
            "H": glyph = 35'b10001_10001_10001_11111_10001_10001_10001;
            "I": glyph = 35'b01110_00100_00100_00100_00100_00100_01110;
            "J": glyph = 35'b00111_00010_00010_00010_10010_10010_01100;
            "K": glyph = 35'b10001_10010_10100_11000_10100_10010_10001;
            "L": glyph = 35'b10000_10000_10000_10000_10000_10000_11111;
            "M": glyph = 35'b10001_11011_10101_10101_10001_10001_10001;
            "N": glyph = 35'b10001_11001_10101_10011_10001_10001_10001;
            "O": glyph = 35'b01110_10001_10001_10001_10001_10001_01110;
            "P": glyph = 35'b11110_10001_10001_11110_10000_10000_10000;
            "Q": glyph = 35'b01110_10001_10001_10001_10101_10010_01101;
            "R": glyph = 35'b11110_10001_10001_11110_10100_10010_10001;
            "S": glyph = 35'b01111_10000_10000_01110_00001_00001_11110;
            "T": glyph = 35'b11111_00100_00100_00100_00100_00100_00100;
            "U": glyph = 35'b10001_10001_10001_10001_10001_10001_01110;
            "V": glyph = 35'b10001_10001_10001_10001_10001_01010_00100;
            "W": glyph = 35'b10001_10001_10001_10101_10101_10101_01010;
            "X": glyph = 35'b10001_10001_01010_00100_01010_10001_10001;
            "Y": glyph = 35'b10001_10001_01010_00100_00100_00100_00100;
            "Z": glyph = 35'b11111_00001_00010_00100_01000_10000_11111;
            "1": glyph = 35'b00100_01100_00100_00100_00100_00100_01110;
            "2": glyph = 35'b01110_10001_00001_00010_00100_01000_11111;
            "3": glyph = 35'b11110_00001_00001_01110_00001_00001_11110;
            "4": glyph = 35'b00010_00110_01010_10010_11111_00010_00010;
            "5": glyph = 35'b11111_10000_10000_11110_00001_00001_11110;
            "6": glyph = 35'b01110_10000_10000_11110_10001_10001_01110;
				"7": glyph = 35'b11111_00001_00010_00100_01000_01000_01000;
            ".": glyph = 35'b00000_00000_00000_00000_00000_01100_01100;
            ",": glyph = 35'b00000_00000_00000_00000_01100_01100_01000;
            "'": glyph = 35'b00100_00100_01000_00000_00000_00000_00000;
            "/": glyph = 35'b00001_00001_00010_00100_01000_10000_10000;
            default: glyph = 35'd0;
        endcase

        rgb = 24'hB4B4FF;
        if (glyph_x < 3'd5 && glyph[34 - (glyph_y * 5 + glyph_x)])
            rgb = (row == 2'd0) ? 24'h392873 : 24'h171B2E;
    end
endmodule
