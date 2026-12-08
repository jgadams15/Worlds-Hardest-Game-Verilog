module pixel_color(
    input enemy_body, text_on, coin_outline, coin_body, wall,
    input [2:0] tile,
    input [4:0] col,
    input [3:0] row,
    input character, dying,
    input [5:0] fade,
    output [23:0] color
);

// colors of different tile types.
parameter
    C_BACKGROUND = 24'hB4B4FF,
    C_WALL       = 24'h000000,
    C_FLOOR_1    = 24'hF8F8FF, // two diff floor colors for checkerboard
    C_FLOOR_2    = 24'hE0E0FA,
    C_START      = 24'hB4FFB4,
    C_FINISH     = 24'hB4FFB4,
    C_CHECKPOINT = 24'hB4FFB4,
    C_CHARACTER  = 24'hFF2C2C,
    C_ENEMY      = 24'h0000FF,
    C_COIN = 24'hE6CC00,
    C_COIN_BGRND = 24'h333333,
    C_TEXT       = 24'h000000;

reg [23:0] scene;

always @(*) begin
    if (enemy_body)
        scene = C_ENEMY;
    else if (text_on)
        scene = C_TEXT;
    else if (coin_outline)
        scene = C_COIN_BGRND;
    else if (coin_body)
        scene = C_COIN;
    else if (wall)
        scene = C_WALL;
    else
        case (tile)
            3'd1: scene = (col[0] ^ row[0]) ? C_FLOOR_2 : C_FLOOR_1;   // checkerboard
            3'd2: scene = C_START;
            3'd3: scene = C_FINISH;
            3'd4: scene = C_CHECKPOINT;
            default: scene = C_BACKGROUND;
        endcase
end
// Implementing the player fade
wire [4:0] fade_k = dying ? {1'b0, fade[5:2]} : 5'd0; //{1'b0, fade[5:2]} = fade/4
wire [4:0] keep_k = 5'd16 - fade_k;
wire [12:0] mix_r = C_CHARACTER[23:16] * keep_k + scene[23:16] * fade_k;
wire [12:0] mix_g = C_CHARACTER[15:8] * keep_k + scene[15:8] * fade_k;
wire [12:0] mix_b = C_CHARACTER[7:0] * keep_k + scene[7:0] * fade_k;
wire [23:0] player_color = {mix_r[11:4], mix_g[11:4], mix_b[11:4]};

assign color = character ? player_color: scene;

endmodule
