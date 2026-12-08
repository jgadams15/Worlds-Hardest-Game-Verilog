module tile_walls(
    input [7:0] vx, vy,
    input [2:0] level,
    output [4:0] col,
    output [3:0] row,
    output [2:0] tile,
    output wall
);

assign col = vx[7:3];   //drops the last 3 bits of the column, breaking it down into a 20x15 tile
assign row = vy[6:3];   // ^^
wire [2:0] x_in_tile = vx[2:0]; // pixels in individual tiles
wire [2:0] y_in_tile = vy[2:0];

// checks tiles above, below, left, and right of current tile.
wire [2:0] tile_left, tile_right, tile_up, tile_down;
level_rom here  (.col(col),        .row(row),        .tile(tile), .level(level));
level_rom left  (.col(col - 1'b1), .row(row),        .tile(tile_left), .level(level));
level_rom right (.col(col + 1'b1), .row(row),        .tile(tile_right), .level(level));
level_rom up    (.col(col),        .row(row - 1'b1), .tile(tile_up), .level(level));
level_rom down  (.col(col),        .row(row + 1'b1), .tile(tile_down), .level(level));

// When on the edge of a tile, set equal to 1
wire on_left_edge   = (x_in_tile == 3'd0);
wire on_right_edge  = (x_in_tile == 3'd7);
wire on_top_edge    = (y_in_tile == 3'd0);
wire on_bottom_edge = (y_in_tile == 3'd7);

// if on the edge of the tile, and a tile next to current tile isn't background, display wall.
assign wall = (tile == 3'd0) && (
    (on_left_edge   && tile_left  != 3'd0) ||
    (on_right_edge  && tile_right != 3'd0) ||
    (on_top_edge    && tile_up    != 3'd0) ||
    (on_bottom_edge && tile_down  != 3'd0));

endmodule
