
module death_text #(parameter X0 = 8'd115, parameter Y0 = 8'd2) (
    input [7:0] vx, vy,
    input [3:0] hundreds, tens, ones,
    output on
);


parameter D_ = 5'd10, E_ = 5'd11, A_ = 5'd12, T_ = 5'd13, H_ = 5'd14, S_ = 5'd15, COLON = 5'd16, BLANK = 5'd17;

wire in_box = (vx >= X0) && (vx < X0 + 8'd44) && (vy >= Y0) && (vy < Y0 + 8'd5);
wire [7:0] dx = vx - X0;
wire [3:0] slot = dx[5:2];       // which letter (dx / 4)
wire [1:0] px = dx[1:0];         // column inside the letter (dx % 4), 3 = the gap
wire [7:0] dy = vy - Y0;
wire [2:0] py = dy[2:0];         // row inside the letter, 0..4

// no leading zeros: the number always starts right after "DEATHS:"
reg [4:0] code;
always @(*) begin
    case (slot)
        4'd0: code = D_;
        4'd1: code = E_;
        4'd2: code = A_;
        4'd3: code = T_;
        4'd4: code = H_;
        4'd5: code = S_;
        4'd6: code = COLON;
        4'd7: code = BLANK;
        4'd8: code = (hundreds != 0) ? hundreds : (tens != 0) ? tens : ones;
        4'd9: code = (hundreds != 0) ? tens     : (tens != 0) ? ones : BLANK;
        4'd10: code = (hundreds != 0) ? ones    : BLANK;
        default: code = BLANK;
    endcase
end


reg [14:0] glyph;
always @(*) begin
    case (code)
        5'd0: glyph = 15'b111_101_101_101_111;
        5'd1: glyph = 15'b010_110_010_010_111;
        5'd2: glyph = 15'b111_001_111_100_111;
        5'd3: glyph = 15'b111_001_111_001_111;
        5'd4: glyph = 15'b101_101_111_001_001;
        5'd5: glyph = 15'b111_100_111_001_111;
        5'd6: glyph = 15'b111_100_111_101_111;
        5'd7: glyph = 15'b111_001_001_001_001;
        5'd8: glyph = 15'b111_101_111_101_111;
        5'd9: glyph = 15'b111_101_111_001_111;
        D_:   glyph = 15'b110_101_101_101_110;
        E_:   glyph = 15'b111_100_111_100_111;
        A_:   glyph = 15'b010_101_111_101_101;
        T_:   glyph = 15'b111_010_010_010_010;
        H_:   glyph = 15'b101_101_111_101_101;
        S_:   glyph = 15'b011_100_010_001_110;
        COLON: glyph = 15'b000_010_000_010_000;
        default: glyph = 15'b0;
    endcase
end

assign on = in_box && (px != 2'd3) && glyph[5'd14 - (py * 3 + px)];

endmodule
