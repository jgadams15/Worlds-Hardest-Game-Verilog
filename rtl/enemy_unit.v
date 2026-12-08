// One enemy: its patrol position, its square-path mover, and its hit box.
// game_renderer makes 12 of these. ODD = 1 for enemies 1, 3, 5, ... (they start at the
// other end of the patrol and move the opposite way).
module enemy_unit #(parameter ODD = 1'b0) (
    input clk,
    input rst,
    input [7:0] vx, vy,                 // pixel being painted
    input on,                           // 1 = this enemy exists on this level
    // patrol (left/right or up/down)
    input flip_start,                   // swap patrol spawn endpoint and initial direction
    input load,                         // 1 for one clock in LOAD_LEVEL
    input step,                         // 1 for one clock when patrol enemies take a step
    input vert,                         // 1 = vertical patrol
    input [7:0] left, right,            // L_LEFT / L_RIGHT, the patrol bounds
    input [7:0] lane,                   // L_Ek_LANE: this enemy's row (or column when vertical)
    input [7:0] speed,
    // square path
    input square,                       // 1 = draw it on the square path instead
    input sq_tick,
    input ccw,
    input [7:0] sq_x, sq_y, sq_side,
    input [1:0] start_dir,
    input [7:0] start_step,
    output hit                          // 1 = this pixel is this enemy's body
);

reg [7:0] patrol_pos, patrol_lo, patrol_hi, patrol_lane;
reg patrol_vert, moving_back;
wire [7:0] s_x, s_y;
wire [8:0] forward_pos = {1'b0, patrol_pos} + {1'b0, speed};
wire [8:0] reverse_limit = {1'b0, patrol_lo} + {1'b0, speed};

always @(posedge clk or negedge rst) begin
    if (!rst) begin
        patrol_pos <= 8'd0;
        patrol_lo <= 8'd0;
        patrol_hi <= 8'd0;
        patrol_lane <= 8'd0;
        patrol_vert <= 1'b0;
        moving_back <= 1'b0;
    end else if (load) begin
        patrol_pos <= (ODD ^ flip_start) ? right : left;
        patrol_lo <= left;
        patrol_hi <= right;
        patrol_lane <= lane;
        patrol_vert <= vert;
        moving_back <= ODD ^ flip_start;
    end else if (step && on && !square) begin
        // Hold at the endpoint for one tick, matching the old patrol timing.
        if (moving_back) begin
            if (patrol_pos <= patrol_lo)
                moving_back <= 1'b0;
            else if ({1'b0, patrol_pos} <= reverse_limit)
                patrol_pos <= patrol_lo;
            else
                patrol_pos <= patrol_pos - speed;
        end else begin
            if (patrol_pos >= patrol_hi)
                moving_back <= 1'b1;
            else if (forward_pos >= {1'b0, patrol_hi})
                patrol_pos <= patrol_hi;
            else
                patrol_pos <= forward_pos[7:0];
        end
    end
end

wire [7:0] e_x = patrol_vert ? patrol_lane : patrol_pos;
wire [7:0] e_y = patrol_vert ? patrol_pos : patrol_lane;

square_mover sq(.clk(clk), .rst(rst), .load(load), .tick(sq_tick), .ccw(ccw),
    .corner_x(sq_x), .corner_y(sq_y), .side(sq_side), .speed(speed),
    .start_dir(start_dir), .start_step(start_step), .x(s_x), .y(s_y));

// draw it wherever its current movement mode puts it
wire [7:0] d_x = square ? s_x : e_x;
wire [7:0] d_y = square ? s_y : e_y;

wire body;
enemy #(.SIZE(4)) en(.vx(vx), .vy(vy), .ex(d_x), .ey(d_y), .body(body));

// an enemy that is off doesn't draw and can't hit you
assign hit = body & on;

endmodule
