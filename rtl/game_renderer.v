module game_renderer(
    input clk,
    input rst,
    input frame_done,
    input [3:0] move,
    input level_next,   // 1 while the "next level" button is held
    input level_prev,   // 1 while the "previous level" button is held
    output reg [14:0] wr_address,
    output reg [23:0] wr_data,
    output reg wr_en
);

reg [7:0] vx;
reg [7:0] vy;
reg [7:0]char_x;
reg [7:0] char_y;
reg [14:0] addr;   // memory is column-major: addr = vx*120 + vy
reg [2:0] level; // declared up here so everything below can use it
wire [7:0] char_start_x; // Start positions for character, set per level below
wire [7:0] char_start_y;
reg [7:0] respawn_x, respawn_y;
reg checkpoint_active, checkpoint_seen;
wire [7:0] player_center_x = char_x + 8'd3;
wire [7:0] player_center_y = char_y + 8'd3;

wire character;
wire at_left_strip, at_right_strip, at_up_strip, at_down_strip;
player_hitbox hitbox(.vx(vx), .vy(vy), .char_x(char_x), .char_y(char_y), .character(character),
    .at_left_strip(at_left_strip), .at_right_strip(at_right_strip), .at_up_strip(at_up_strip),
    .at_down_strip(at_down_strip));


// ENEMY ASSIGNMENTS ===================================================================
// movement start and end for enemies
reg [7:0]e_speed;
reg [11:0] e_on;              // 1 bit per enemy, 1 = enemy exists on this level

wire [11:0] e_hits;   // 1 bit per enemy, 1 = this pixel is that enemy (enemy_unit instances are below the FSM)


// SQUARE PATH ENEMIES ===================================================================
reg e_square;                  // 1 = this level's enemies walk a square instead of patrolling
reg [7:0] sq_x, sq_y, sq_side; // the square's top-left corner and side length
reg [11:0] e_ccw;               // 1 bit per enemy, 1 = goes around counter-clockwise
wire [25:0] rectangle_hits;
wire [20:0] wander_hits;
wire enemy_body = (|e_hits) || (|rectangle_hits) || (|wander_hits);

//coins
reg [7:0] c0_x, c0_y, c1_x, c1_y, c2_x, c2_y, c3_x, c3_y;
reg [3:0] c_on;           // 1 bit per coin, 1 = coin exists on this level
reg [3:0] coins_grabbed;  // 1 bit per coin, 1 = already picked up
wire [3:0] c_bodies;
wire coin_body, coin_outline;
coin_layer coins(.vx(vx), .vy(vy), .c0_x(c0_x), .c0_y(c0_y), .c1_x(c1_x), .c1_y(c1_y), .c2_x(c2_x), .c2_y(c2_y),
    .c3_x(c3_x), .c3_y(c3_y), .c_on(c_on), .coins_grabbed(coins_grabbed), .c_bodies(c_bodies), .coin_body(coin_body),
    .coin_outline(coin_outline));

reg block_left, block_right, block_up, block_down;
reg hit_enemy;
reg dying;
reg[5:0] fade;
// DEATH COUNTER ===================================================================
// kept as 3 decimal digits so the text module never has to divide by 10
reg [3:0] deaths_h, deaths_t, deaths_o;   // hundreds, tens, ones
wire text_on;
death_text dtext(.vx(vx), .vy(vy), .hundreds(deaths_h), .tens(deaths_t), .ones(deaths_o), .on(text_on));
reg reached_finish;


// LEVEL LAYOUTS ===================================================================
wire L_VERT;
wire [7:0]L_SPEED;
wire [7:0] L_LEFT, L_RIGHT;
wire [11:0] L_ON;
wire [7:0] L_E0_LANE, L_E1_LANE, L_E2_LANE, L_E3_LANE, L_E4_LANE, L_E5_LANE, L_E6_LANE, L_E7_LANE, L_E8_LANE, L_E9_LANE;
wire [7:0] L_C0_X, L_C0_Y, L_C1_X, L_C1_Y, L_C2_X, L_C2_Y, L_C3_X, L_C3_Y;
wire [3:0] L_C_ON;
wire L_SQUARE;                  // 1 = square path level
wire [7:0] L_SQ_X, L_SQ_Y, L_SIDE;
wire [11:0] L_CCW;
wire [7:0] L_E10_LANE, L_E11_LANE, L_E10_STEP, L_E11_STEP;
wire [1:0] L_E10_DIR, L_E11_DIR;
wire [1:0] L_E0_DIR, L_E1_DIR, L_E2_DIR, L_E3_DIR, L_E4_DIR, L_E5_DIR, L_E6_DIR, L_E7_DIR, L_E8_DIR, L_E9_DIR;   // which side each enemy starts on (0 top, 1 right, 2 bottom, 3 left)
wire [7:0] L_E0_STEP, L_E1_STEP, L_E2_STEP, L_E3_STEP, L_E4_STEP, L_E5_STEP, L_E6_STEP, L_E7_STEP, L_E8_STEP, L_E9_STEP;  // how far along that side it starts
wire [11:0] patrol_axes;
wire [95:0] patrol_low, patrol_high, patrol_lanes;
level_settings settings(.patrol_axes(patrol_axes), .patrol_low(patrol_low),
    .patrol_high(patrol_high), .patrol_lanes(patrol_lanes), .level(level), .char_start_x(char_start_x), .char_start_y(char_start_y), .L_VERT(L_VERT),
    .L_SPEED(L_SPEED), .L_LEFT(L_LEFT), .L_RIGHT(L_RIGHT), .L_ON(L_ON), .L_E0_LANE(L_E0_LANE), .L_E1_LANE(L_E1_LANE),
    .L_E2_LANE(L_E2_LANE), .L_E3_LANE(L_E3_LANE), .L_E4_LANE(L_E4_LANE), .L_E5_LANE(L_E5_LANE), .L_E6_LANE(L_E6_LANE),
    .L_E7_LANE(L_E7_LANE), .L_E8_LANE(L_E8_LANE), .L_E9_LANE(L_E9_LANE), .L_C0_X(L_C0_X), .L_C0_Y(L_C0_Y), .L_C1_X(L_C1_X),
    .L_C1_Y(L_C1_Y), .L_C2_X(L_C2_X), .L_C2_Y(L_C2_Y), .L_C3_X(L_C3_X), .L_C3_Y(L_C3_Y), .L_C_ON(L_C_ON),
    .L_SQUARE(L_SQUARE), .L_SQ_X(L_SQ_X), .L_SQ_Y(L_SQ_Y), .L_SIDE(L_SIDE), .L_CCW(L_CCW), .L_E10_LANE(L_E10_LANE),
    .L_E11_LANE(L_E11_LANE), .L_E10_STEP(L_E10_STEP), .L_E11_STEP(L_E11_STEP), .L_E10_DIR(L_E10_DIR), .L_E11_DIR(L_E11_DIR),
    .L_E0_DIR(L_E0_DIR), .L_E1_DIR(L_E1_DIR), .L_E2_DIR(L_E2_DIR), .L_E3_DIR(L_E3_DIR), .L_E4_DIR(L_E4_DIR),
    .L_E5_DIR(L_E5_DIR), .L_E6_DIR(L_E6_DIR), .L_E7_DIR(L_E7_DIR), .L_E8_DIR(L_E8_DIR), .L_E9_DIR(L_E9_DIR),
    .L_E0_STEP(L_E0_STEP), .L_E1_STEP(L_E1_STEP), .L_E2_STEP(L_E2_STEP), .L_E3_STEP(L_E3_STEP), .L_E4_STEP(L_E4_STEP),
    .L_E5_STEP(L_E5_STEP), .L_E6_STEP(L_E6_STEP), .L_E7_STEP(L_E7_STEP), .L_E8_STEP(L_E8_STEP), .L_E9_STEP(L_E9_STEP));


// ASSIGNING TILES TO COLORS =================================================================================
wire [4:0] col;
wire [3:0] row;
wire [2:0] tile;
wire wall;
tile_walls tiles(.vx(vx), .vy(vy), .level(level), .col(col), .row(row), .tile(tile), .wall(wall));

wire [23:0] color;
pixel_color pixel(.enemy_body(enemy_body), .text_on(text_on), .coin_outline(coin_outline), .coin_body(coin_body),
    .wall(wall), .tile(tile), .col(col), .row(row), .character(character), .dying(dying), .fade(fade), .color(color));


// LEVEL DECIDER
parameter [2:0] LAST_LEVEL = 3'd6;
wire [2:0] next_level = (level == LAST_LEVEL) ? 3'd0 : (level + 3'd1);
wire won_level = reached_finish && ((coins_grabbed | ~c_on) == 4'b1111);   // every coin on this level grabbed
wire level_up = won_level && !hit_enemy;

// LEVEL SKIP BUTTONS ==================================================================================
wire [2:0] prev_level = (level == 3'd0) ? LAST_LEVEL : (level - 3'd1);
wire skip_up, skip_down;           // 1 = a press is waiting for the next blank to change level
reg show_intermission;
reg [6:0] intermission_frames;
parameter [6:0] CARD_FRAMES = 7'd90;
wire debug_skip = skip_up || skip_down;
wire card_start = !show_intermission && level_up && !debug_skip;
wire card_done = show_intermission && (intermission_frames == CARD_FRAMES - 7'd1);
wire change_level = debug_skip || card_done;
wire [23:0] card_color;
intermission_text card(.upcoming_level(next_level), .vx(vx), .vy(vy), .rgb(card_color));

// FSM TO WORK DISPLAY =================================================================================
reg [3:0] S;
reg [3:0] NS;
parameter
    START        = 4'd0,
    WAIT_BLANK   = 4'd1,
    DRAW         = 4'd2,
    NEXT_PIXEL   = 4'd3,
    NEXT_COLUMN  = 4'd4,
    WAIT_VISIBLE = 4'd5,
    LOAD_LEVEL   = 4'd6,
    SETTLE       = 4'd7,

    ERROR        = 4'd15;

always @(posedge clk or negedge rst)
begin
    if (rst == 1'b0) begin
        S <= START;

    end
    else
        S <= NS;
end

always @(*)
begin
    case (S)
        START: NS = LOAD_LEVEL;
        LOAD_LEVEL: NS = WAIT_BLANK;
        WAIT_BLANK:   // only draw while frame_done = 1, or it corrupts the frame being displayed
            if (frame_done == 1'b1 && change_level)
                NS = LOAD_LEVEL;
            else if (frame_done == 1'b1)
                NS = DRAW;
            else
                NS = WAIT_BLANK;
        DRAW:
            if (vy == 8'd119 && vx == 8'd159)
                NS = WAIT_VISIBLE;
            else if (vy == 8'd119)
                NS = NEXT_COLUMN;
            else
                NS = NEXT_PIXEL;
        NEXT_PIXEL:  NS = SETTLE;
        NEXT_COLUMN: NS = SETTLE;
        SETTLE:      NS = DRAW;
        WAIT_VISIBLE:   // wait so we only draw once per frame
            if (frame_done == 1'b0)
                NS = WAIT_BLANK;
            else
                NS = WAIT_VISIBLE;
        default: NS = ERROR;
    endcase
end
// WAIT_BLANK is entered once per frame. Rendering continues in DRAW.
always @(posedge clk or negedge rst) begin
    if (!rst) begin
        show_intermission <= 1'b0;
        intermission_frames <= 7'd0;
    end else if ((S == WAIT_BLANK) && frame_done) begin
        if (change_level) begin
            show_intermission <= 1'b0;
            intermission_frames <= 7'd0;
        end else if (card_start) begin
            show_intermission <= 1'b1;
            intermission_frames <= 7'd0;
        end else if (show_intermission) begin
            intermission_frames <= intermission_frames + 7'd1;
        end
    end
end

reg count;

// one-clock pulses for the square movers
wire sq_load = (S == LOAD_LEVEL);
wire sq_tick = (S == WAIT_BLANK) && frame_done && (count == 1'b1) && !show_intermission && !card_start && !debug_skip && !dying;

// Shared enable; each unit independently turns at its own endpoints.
wire e_step = (S == WAIT_BLANK) && frame_done && (count == 1'b1) && !show_intermission && !card_start && !debug_skip && !dying && !hit_enemy;
// Level 5 patrols get one enemy step per two movement ticks.
reg short_patrol_phase;
always @(posedge clk or negedge rst) begin
    if (!rst)
        short_patrol_phase <= 1'b0;
    else if (sq_load)
        short_patrol_phase <= 1'b0;
    else if (e_step && level == 3'd5)
        short_patrol_phase <= ~short_patrol_phase;
end
wire short_e_step = e_step && ((level != 3'd5) || !short_patrol_phase);


// ENEMIES ===================================================================
enemy_unit #(.ODD(0)) eu0(.clk(clk), .rst(rst), .vx(vx), .vy(vy), .on(e_on[0]),
    .flip_start(1'b0), .load(sq_load), .step(short_e_step), .vert(patrol_axes[0]),
    .left(patrol_low[0 +: 8]), .right(patrol_high[0 +: 8]), .lane(patrol_lanes[0 +: 8]), .speed(e_speed),
    .square(e_square), .sq_tick(sq_tick), .ccw(e_ccw[0]), .sq_x(sq_x), .sq_y(sq_y), .sq_side(sq_side),
    .start_dir(L_E0_DIR), .start_step(L_E0_STEP), .hit(e_hits[0]));
enemy_unit #(.ODD(1)) eu1(.clk(clk), .rst(rst), .vx(vx), .vy(vy), .on(e_on[1]),
    .flip_start(1'b0), .load(sq_load), .step(short_e_step), .vert(patrol_axes[1]),
    .left(patrol_low[8 +: 8]), .right(patrol_high[8 +: 8]), .lane(patrol_lanes[8 +: 8]), .speed(e_speed),
    .square(e_square), .sq_tick(sq_tick), .ccw(e_ccw[1]), .sq_x(sq_x), .sq_y(sq_y), .sq_side(sq_side),
    .start_dir(L_E1_DIR), .start_step(L_E1_STEP), .hit(e_hits[1]));
enemy_unit #(.ODD(0)) eu2(.clk(clk), .rst(rst), .vx(vx), .vy(vy), .on(e_on[2]),
    .flip_start(1'b0), .load(sq_load), .step(short_e_step), .vert(patrol_axes[2]),
    .left(patrol_low[16 +: 8]), .right(patrol_high[16 +: 8]), .lane(patrol_lanes[16 +: 8]), .speed(e_speed),
    .square(e_square), .sq_tick(sq_tick), .ccw(e_ccw[2]), .sq_x(sq_x), .sq_y(sq_y), .sq_side(sq_side),
    .start_dir(L_E2_DIR), .start_step(L_E2_STEP), .hit(e_hits[2]));
enemy_unit #(.ODD(1)) eu3(.clk(clk), .rst(rst), .vx(vx), .vy(vy), .on(e_on[3]),
    .flip_start(1'b0), .load(sq_load), .step(short_e_step), .vert(patrol_axes[3]),
    .left(patrol_low[24 +: 8]), .right(patrol_high[24 +: 8]), .lane(patrol_lanes[24 +: 8]), .speed(e_speed),
    .square(e_square), .sq_tick(sq_tick), .ccw(e_ccw[3]), .sq_x(sq_x), .sq_y(sq_y), .sq_side(sq_side),
    .start_dir(L_E3_DIR), .start_step(L_E3_STEP), .hit(e_hits[3]));
enemy_unit #(.ODD(0)) eu4(.clk(clk), .rst(rst), .vx(vx), .vy(vy), .on(e_on[4]),
    .flip_start(1'b0), .load(sq_load), .step(short_e_step), .vert(patrol_axes[4]),
    .left(patrol_low[32 +: 8]), .right(patrol_high[32 +: 8]), .lane(patrol_lanes[32 +: 8]), .speed(e_speed),
    .square(e_square), .sq_tick(sq_tick), .ccw(e_ccw[4]), .sq_x(sq_x), .sq_y(sq_y), .sq_side(sq_side),
    .start_dir(L_E4_DIR), .start_step(L_E4_STEP), .hit(e_hits[4]));
enemy_unit #(.ODD(1)) eu5(.clk(clk), .rst(rst), .vx(vx), .vy(vy), .on(e_on[5]),
    .flip_start(1'b0), .load(sq_load), .step(short_e_step), .vert(patrol_axes[5]),
    .left(patrol_low[40 +: 8]), .right(patrol_high[40 +: 8]), .lane(patrol_lanes[40 +: 8]), .speed(e_speed),
    .square(e_square), .sq_tick(sq_tick), .ccw(e_ccw[5]), .sq_x(sq_x), .sq_y(sq_y), .sq_side(sq_side),
    .start_dir(L_E5_DIR), .start_step(L_E5_STEP), .hit(e_hits[5]));
enemy_unit #(.ODD(0)) eu6(.clk(clk), .rst(rst), .vx(vx), .vy(vy), .on(e_on[6]),
    .flip_start(1'b0), .load(sq_load), .step(short_e_step), .vert(patrol_axes[6]),
    .left(patrol_low[48 +: 8]), .right(patrol_high[48 +: 8]), .lane(patrol_lanes[48 +: 8]), .speed(e_speed),
    .square(e_square), .sq_tick(sq_tick), .ccw(e_ccw[6]), .sq_x(sq_x), .sq_y(sq_y), .sq_side(sq_side),
    .start_dir(L_E6_DIR), .start_step(L_E6_STEP), .hit(e_hits[6]));
enemy_unit #(.ODD(1)) eu7(.clk(clk), .rst(rst), .vx(vx), .vy(vy), .on(e_on[7]),
    .flip_start(1'b0), .load(sq_load), .step(short_e_step), .vert(patrol_axes[7]),
    .left(patrol_low[56 +: 8]), .right(patrol_high[56 +: 8]), .lane(patrol_lanes[56 +: 8]), .speed(e_speed),
    .square(e_square), .sq_tick(sq_tick), .ccw(e_ccw[7]), .sq_x(sq_x), .sq_y(sq_y), .sq_side(sq_side),
    .start_dir(L_E7_DIR), .start_step(L_E7_STEP), .hit(e_hits[7]));
enemy_unit #(.ODD(0)) eu8(.clk(clk), .rst(rst), .vx(vx), .vy(vy), .on(e_on[8]),
    .flip_start(1'b0), .load(sq_load), .step(short_e_step), .vert(patrol_axes[8]),
    .left(patrol_low[64 +: 8]), .right(patrol_high[64 +: 8]), .lane(patrol_lanes[64 +: 8]), .speed(e_speed),
    .square(e_square), .sq_tick(sq_tick), .ccw(e_ccw[8]), .sq_x(sq_x), .sq_y(sq_y), .sq_side(sq_side),
    .start_dir(L_E8_DIR), .start_step(L_E8_STEP), .hit(e_hits[8]));
enemy_unit #(.ODD(1)) eu9(.clk(clk), .rst(rst), .vx(vx), .vy(vy), .on(e_on[9]),
    .flip_start(1'b0), .load(sq_load), .step(short_e_step), .vert(patrol_axes[9]),
    .left(patrol_low[72 +: 8]), .right(patrol_high[72 +: 8]), .lane(patrol_lanes[72 +: 8]), .speed(e_speed),
    .square(e_square), .sq_tick(sq_tick), .ccw(e_ccw[9]), .sq_x(sq_x), .sq_y(sq_y), .sq_side(sq_side),
    .start_dir(L_E9_DIR), .start_step(L_E9_STEP), .hit(e_hits[9]));
enemy_unit #(.ODD(0)) eu10(.clk(clk), .rst(rst), .vx(vx), .vy(vy), .on(e_on[10]),
    .flip_start(1'b0), .load(sq_load), .step(e_step), .vert(patrol_axes[10]),
    .left(patrol_low[80 +: 8]), .right(patrol_high[80 +: 8]), .lane(patrol_lanes[80 +: 8]), .speed(e_speed),
    .square(e_square), .sq_tick(sq_tick), .ccw(e_ccw[10]), .sq_x(sq_x), .sq_y(sq_y), .sq_side(sq_side),
    .start_dir(L_E10_DIR), .start_step(L_E10_STEP), .hit(e_hits[10]));
enemy_unit #(.ODD(1)) eu11(.clk(clk), .rst(rst), .vx(vx), .vy(vy), .on(e_on[11]),
    .flip_start(1'b0), .load(sq_load), .step(e_step), .vert(patrol_axes[11]),
    .left(patrol_low[88 +: 8]), .right(patrol_high[88 +: 8]), .lane(patrol_lanes[88 +: 8]), .speed(e_speed),
    .square(e_square), .sq_tick(sq_tick), .ccw(e_ccw[11]), .sq_x(sq_x), .sq_y(sq_y), .sq_side(sq_side),
    .start_dir(L_E11_DIR), .start_step(L_E11_STEP), .hit(e_hits[11]));

// Level 5: one synchronized square patrol per non-overlapping 2x2 floor block.
genvar ring;
generate
    for (ring = 0; ring < 26; ring = ring + 1) begin : rectangle_patrols
        localparam [207:0] LOOP_X = {8'd138, 8'd122, 8'd106, 8'd42, 8'd26, 8'd10, 8'd106, 8'd90, 8'd58, 8'd42, 8'd10, 8'd106, 8'd74, 8'd10, 8'd138, 8'd106, 8'd74, 8'd42, 8'd26, 8'd10, 8'd138, 8'd122, 8'd106, 8'd74, 8'd58, 8'd42};
        localparam [207:0] LOOP_Y = {8'd90, 8'd90, 8'd90, 8'd90, 8'd90, 8'd90, 8'd74, 8'd74, 8'd74, 8'd74, 8'd74, 8'd58, 8'd58, 8'd58, 8'd42, 8'd42, 8'd42, 8'd42, 8'd42, 8'd42, 8'd26, 8'd26, 8'd26, 8'd26, 8'd26, 8'd26};
        localparam [207:0] LOOP_PHASE = {26{8'd4}};
        localparam [7:0] X0 = LOOP_X[8*ring +: 8];
        localparam [7:0] Y0 = LOOP_Y[8*ring +: 8];
        localparam [7:0] PHASE = LOOP_PHASE[8*ring +: 8];
        reg [7:0] progress;
        reg [7:0] ring_x, ring_y;
        wire ring_body;

        always @(posedge clk or negedge rst) begin
            if (!rst)
                progress <= 8'd0;
            else if (sq_load)
                progress <= PHASE;
            else if ((level == 3'd5) && short_e_step)
                progress <= (progress == 8'd31) ? 8'd0 : progress + 8'd1;
        end

        always @(*) begin
            if (progress < 8'd8) begin
                ring_x = X0 + progress;
                ring_y = Y0;
            end else if (progress < 8'd16) begin
                ring_x = X0 + 8'd8;
                ring_y = Y0 + (progress - 8'd8);
            end else if (progress < 8'd24) begin
                ring_x = X0 + (8'd24 - progress);
                ring_y = Y0 + 8'd8;
            end else begin
                ring_x = X0;
                ring_y = Y0 + (8'd32 - progress);
            end
        end

        enemy #(.SIZE(4)) sprite(
            .vx(vx), .vy(vy), .ex(ring_x), .ey(ring_y), .body(ring_body)
        );
        assign rectangle_hits[ring] = (level == 3'd5) && ring_body;
    end
endgenerate

// Level 6: independent walkers, including four near the finish approach.
localparam [167:0] WALK_X = {8'd119, 8'd128, 8'd36, 8'd58, 8'd25, 8'd50, 8'd36, 8'd126, 8'd103, 8'd133, 8'd118, 8'd111, 8'd65, 8'd22, 8'd128, 8'd65, 8'd130, 8'd104, 8'd40, 8'd99, 8'd42};
localparam [167:0] WALK_Y = {8'd89, 8'd72, 8'd44, 8'd22, 8'd39, 8'd28, 8'd20, 8'd72, 8'd87, 8'd70, 8'd86, 8'd82, 8'd81, 8'd59, 8'd23, 8'd25, 8'd43, 8'd65, 8'd74, 8'd27, 8'd31};
localparam [335:0] WALK_SEEDS = {16'h9C61, 16'hF247, 16'hA961, 16'h52AB, 16'hD24F, 16'h7BA3, 16'h38D7, 16'hEF45, 16'h9213, 16'hF135, 16'h7521, 16'h4653, 16'h5B90, 16'h6235, 16'h735B, 16'h98EA, 16'hDA7A, 16'h1234, 16'hBEEF, 16'hCAFE, 16'hACE1};
localparam [2:0] WALK_RESELECT_TICKS = 3'd6;
genvar walker;
generate
    for (walker = 0; walker < 21; walker = walker + 1) begin : walkers
        random_walk_enemy #(
            .START_X(WALK_X[8*walker +: 8]), .START_Y(WALK_Y[8*walker +: 8]),
            .SEED(WALK_SEEDS[16*walker +: 16]), .RESELECT_TICKS(WALK_RESELECT_TICKS)
        ) foe (
            .clk(clk), .rst(rst), .load(sq_load), .step(e_step),
            .on(level == 3'd6), .vx(vx), .vy(vy), .hit(wander_hits[walker])
        );
    end
endgenerate

skip_buttons skips(.clk(clk), .rst(rst), .level_next(level_next), .level_prev(level_prev),
    .clear(S == WAIT_BLANK && frame_done), .skip_up(skip_up), .skip_down(skip_down));

always @(posedge clk or negedge rst)
begin
    if (rst == 1'b0) begin
        vx <= 8'd0;
        vy <= 8'd0;
        addr <= 15'd0;
        wr_address <= 15'd0;
        wr_data <= 24'd0;
        wr_en <= 1'b0;
        count <= 1'b0;   // char position is set by LOAD_LEVEL right after reset
        block_left <= 1'b1;
        block_right <= 1'b1;
        block_up <= 1'b1;
        block_down <= 1'b1;
        hit_enemy <= 1'b0;
        reached_finish <= 1'b0;
        respawn_x <= 8'd0;
        respawn_y <= 8'd0;
        checkpoint_active <= 1'b0;
        checkpoint_seen <= 1'b0;
        coins_grabbed <= 4'b0000;
		  dying <= 1'b0;
		  fade <= 6'd0;
        level <= 3'd0;
        deaths_h <= 4'd0;
        deaths_t <= 4'd0;
        deaths_o <= 4'd0;   // START -> LOAD_LEVEL puts level 0's enemies and coins in
    end
    else
    begin
        case (S)
            START:
            begin
                vx <= 8'd0;
                vy <= 8'd0;
                addr <= 15'd0;
                wr_en <= 1'b0;
            end
            WAIT_BLANK:
            begin
                vx <= 8'd0;
                vy <= 8'd0;
                addr <= 15'd0;
                wr_en <= 1'b0;

                //Coin & Finish Check
                if(frame_done) begin
                    if (skip_up)
                        level <= next_level;
                    else if (skip_down)
                        level <= prev_level;
                    else if (card_done)
                        level <= next_level;

                    if (!show_intermission && !card_start && !debug_skip) begin
                    count <= count + 1'd1;
                    // Commit the checkpoint only after a collision-free complete frame.
                    if (checkpoint_seen && !hit_enemy && !dying) begin
                        respawn_x <= {player_center_x[7:3], 3'b001};
                        respawn_y <= {player_center_y[7:3], 3'b001};
                        checkpoint_active <= 1'b1;
                    end
                    checkpoint_seen <= 1'b0;
                    if(hit_enemy) begin
								dying <= 1'b1;
								fade <= 6'd0;
							end
							else if(dying) begin
								if(fade == 6'd63) begin
									dying <= 1'b0;
									char_x <= checkpoint_active ? respawn_x : char_start_x;
									char_y <= checkpoint_active ? respawn_y : char_start_y;
									coins_grabbed <= 4'b0000;
								end
							else
								fade <= fade + 6'd1;
						end
                    // add 1 death, carrying into the next digit at 9 (stops at 999)
                    if(hit_enemy && !(deaths_h == 4'd9 && deaths_t == 4'd9 && deaths_o == 4'd9)) begin
                        if(deaths_o == 4'd9) begin
                            deaths_o <= 4'd0;
                            if(deaths_t == 4'd9) begin
                                deaths_t <= 4'd0;
                                deaths_h <= deaths_h + 4'd1;
                            end
                            else
                                deaths_t <= deaths_t + 4'd1;
                        end
                        else
                            deaths_o <= deaths_o + 4'd1;
                    end
                    hit_enemy <= 1'b0;
                    reached_finish <= 1'b0;
                    if(count == 1'b1 && !dying && !hit_enemy) begin
                        //CHARACTER MOVEMENT ==========================================================
                        if(!hit_enemy) begin
                            //left
                            if(move[1] && ~move[0] && char_x > 8'd0 && !block_left)
                                char_x <= char_x - 8'd1;
                            //right
                            else if(move[0] && ~move[1] && char_x < 8'd160 - 8'd6 && !block_right)
                                char_x <= char_x + 8'd1;
                            //down
                            if(move[3] && ~move[2] && char_y > 8'd0 && !block_down)
                                char_y <= char_y - 8'd1;
                            // up
                            else if(move[2] && ~move[3] && char_y < 8'd120 - 8'd6 && !block_up)
                                char_y <= char_y + 8'd1;
                        end
                    end
                    block_left <= 1'b0;
                    block_right <= 1'b0;
                    block_up <= 1'b0;
                    block_down <= 1'b0; 
                    end else begin
                        reached_finish <= 1'b0;
                        hit_enemy <= 1'b0;
                        checkpoint_seen <= 1'b0;
                    end

                end
            end
            DRAW:
            begin
                wr_address <= addr;
                wr_data <= show_intermission ? card_color : color;
                wr_en <= 1'b1;
					 if (!show_intermission && !dying) begin
						 //check collision with an enemy
						 if (character && enemy_body) hit_enemy <= 1'b1;
                         if (tile == 3'd4 && vx == player_center_x && vy == player_center_y)
                             checkpoint_seen <= 1'b1;

						 if (character) coins_grabbed <= coins_grabbed | (c_bodies & c_on);   // grab whichever coin you're touching
						 //check if reached finish
						 if (character && (tile == 3'd3)) reached_finish <= 1'b1;
						 //Collision Detection with Walls
					 end
                if (!show_intermission && wall) begin
                    if (at_left_strip) block_left <= 1'b1;
                    if (at_right_strip) block_right <= 1'b1;
                    if (at_up_strip) block_up <= 1'b1;
                    if (at_down_strip) block_down <= 1'b1;
                end
            end
            NEXT_PIXEL:
            begin
                wr_en <= 1'b0;
                vy <= vy + 1'b1;
                addr <= addr + 1'b1;
            end
            NEXT_COLUMN:   // addr still just +1 because of column-major order
            begin
                wr_en <= 1'b0;
                vy <= 8'd0;
                vx <= vx + 1'b1;
                addr <= addr + 1'b1;
            end
            SETTLE:   // do nothing, just give color one more clock to finish
                wr_en <= 1'b0;
            WAIT_VISIBLE:
                wr_en <= 1'b0;
            LOAD_LEVEL:   // level already points at the new level here
            begin
                wr_en <= 1'b0;
                char_x <= char_start_x;
                char_y <= char_start_y;
                respawn_x <= char_start_x;
                respawn_y <= char_start_y;
                checkpoint_active <= 1'b0;
                checkpoint_seen <= 1'b0;
                e_on <= L_ON;
                c_on <= L_C_ON;
                e_speed <= L_SPEED;
                e_square <= L_SQUARE;
                sq_x <= L_SQ_X;
                sq_y <= L_SQ_Y;
                sq_side <= L_SIDE;
                e_ccw <= L_CCW;
                c0_x <= L_C0_X;  c0_y <= L_C0_Y;
                c1_x <= L_C1_X;  c1_y <= L_C1_Y;
                c2_x <= L_C2_X;  c2_y <= L_C2_Y;
                c3_x <= L_C3_X;  c3_y <= L_C3_Y;
                coins_grabbed <= 4'b0000;
                reached_finish <= 1'b0;
                hit_enemy <= 1'b0;
					 dying <= 1'b0;
					 fade <= 6'd0;
            end
        endcase
    end
end

endmodule
