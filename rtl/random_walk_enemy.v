// A full-speed level 6 walker. All coordinates are in game pixels.
module random_walk_enemy #(
    parameter [7:0] START_X = 8'd42,
    parameter [7:0] START_Y = 8'd31,
    parameter [15:0] SEED = 16'hACE1,
    parameter [2:0] RESELECT_TICKS = 3'd6
)(
    input clk, rst, load, step, on,
    input [7:0] vx, vy,
    output hit
);
    reg [7:0] x, y;
    reg [15:0] rng;
    reg [2:0] remaining;
    reg [1:0] direction;
    reg [7:0] nx, ny;
    wire [15:0] next_rng = (rng >> 1) ^ (rng[0] ? 16'hB400 : 16'h0000);
    wire [1:0] move_dir = (remaining == 3'd0) ? next_rng[1:0] : direction;

    always @(*) begin
        nx = x;
        ny = y;
        case (move_dir)
            2'd0: nx = x + 8'd1;
            2'd1: nx = x - 8'd1;
            2'd2: ny = y + 8'd1;
            2'd3: ny = y - 8'd1;
        endcase
    end

    // Test the full 4x4 sprite against half-open safe rectangles.
    function overlaps;
        input [7:0] px, py, left, top, right, bottom;
        begin
            overlaps = (px < right) && ({1'b0,px} + 9'd4 > {1'b0,left})
                    && (py < bottom) && ({1'b0,py} + 9'd4 > {1'b0,top});
        end
    endfunction
    wire legal = (nx >= 8'd16) && (nx <= 8'd140) &&
                 (ny >= 8'd16) && (ny <= 8'd92) &&
                 !overlaps(nx,ny,8'd16,8'd16,8'd32,8'd32) &&
                 !overlaps(nx,ny,8'd72,8'd48,8'd88,8'd64) &&
                 !overlaps(nx,ny,8'd128,8'd80,8'd144,8'd96);

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            x <= START_X; y <= START_Y;
            rng <= SEED; remaining <= 3'd0; direction <= 2'd0;
        end else if (load) begin
            x <= START_X; y <= START_Y;
            rng <= SEED; remaining <= 3'd0; direction <= 2'd0;
        end else if (on && step) begin
            if (remaining == 3'd0) begin
                rng <= next_rng;
                direction <= move_dir;
                remaining <= RESELECT_TICKS - 3'd1;
            end else begin
                remaining <= remaining - 3'd1;
            end
            if (legal) begin
                x <= nx;
                y <= ny;
            end
        end
    end

    wire sprite_body;
    enemy #(.SIZE(4)) sprite(.vx(vx), .vy(vy), .ex(x), .ey(y), .body(sprite_body));
    assign hit = on && sprite_body;
endmodule
