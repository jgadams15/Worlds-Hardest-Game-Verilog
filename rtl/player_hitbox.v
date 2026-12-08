module player_hitbox(
    input [7:0] vx, vy,
    input [7:0] char_x, char_y,
    output character,
    output at_left_strip, at_right_strip, at_up_strip, at_down_strip
);

//Mapping out a square for character with and statements, player width == 24x24.
assign character = (vx >= char_x) && (vx < char_x + 5'd6) && (vy >= char_y) && (vy < char_y + 5'd6);

//break tiles into rows and columns
wire in_char_rows = (vy >= char_y) && (vy < char_y + 5'd6);
wire in_char_columns = (vx >= char_x) && (vx < char_x + 5'd6);

//Mapping out edges of the charecter hitbox
assign at_left_strip = (vx == char_x - 1'b1) && in_char_rows;
assign at_right_strip = (vx == char_x + 5'd6) && in_char_rows;
assign at_up_strip = (vy == char_y + 5'd6) && in_char_columns;
assign at_down_strip = (vy == char_y - 1'b1) && in_char_columns;

endmodule
