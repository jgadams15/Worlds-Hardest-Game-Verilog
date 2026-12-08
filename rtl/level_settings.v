// LEVEL LAYOUTS ===================================================================
// Everything that changes per level. Only read in the LOAD_LEVEL state.
// Even enemies (0,2,4,6,8) start at L_LEFT, odd enemies (1,3,5,7,9) start at L_RIGHT.
// L_VERT = 0: L_LEFT/L_RIGHT are x bounds, each LANE is the enemy's y (its row).
// L_VERT = 1: L_LEFT/L_RIGHT are top/bottom y bounds, each LANE is the enemy's x (its column).
// Every level must set every L_ value, even for enemies that are off, or Quartus makes latches.
module level_settings(
    input [2:0] level,
    output reg [7:0] char_start_x, // Start positions for character, set per level below
    output reg [7:0] char_start_y,
    output [11:0] patrol_axes,
    output [95:0] patrol_low, patrol_high, patrol_lanes,
    output reg L_VERT,
    output reg [7:0]L_SPEED,
    output reg [7:0] L_LEFT, L_RIGHT,
    output reg [11:0] L_ON,
    output reg [7:0] L_E0_LANE, L_E1_LANE, L_E2_LANE, L_E3_LANE, L_E4_LANE, L_E5_LANE, L_E6_LANE, L_E7_LANE, L_E8_LANE, L_E9_LANE,
    output reg [7:0] L_C0_X, L_C0_Y, L_C1_X, L_C1_Y, L_C2_X, L_C2_Y, L_C3_X, L_C3_Y,
    output reg [3:0] L_C_ON,
    output reg L_SQUARE,                  // 1 = square path level
    output reg [7:0] L_SQ_X, L_SQ_Y, L_SIDE,
    output reg [11:0] L_CCW,
    output reg [7:0] L_E10_LANE, L_E11_LANE, L_E10_STEP, L_E11_STEP,
    output reg [1:0] L_E10_DIR, L_E11_DIR,
    output reg [1:0] L_E0_DIR, L_E1_DIR, L_E2_DIR, L_E3_DIR, L_E4_DIR, L_E5_DIR, L_E6_DIR, L_E7_DIR, L_E8_DIR, L_E9_DIR,   // which side each enemy starts on (0 top, 1 right, 2 bottom, 3 left)
    output reg [7:0] L_E0_STEP, L_E1_STEP, L_E2_STEP, L_E3_STEP, L_E4_STEP, L_E5_STEP, L_E6_STEP, L_E7_STEP, L_E8_STEP, L_E9_STEP  // how far along that side it starts
);

// Packed fields: enemy n uses bits [8*n +: 8].
wire mixed_patrols = (level == 3'd5);
wire box_level = (level == 3'd6);
assign patrol_axes = {12{L_VERT}};
assign patrol_low = {12{L_LEFT}};
assign patrol_high = {12{L_RIGHT}};
assign patrol_lanes = {L_E11_LANE, L_E10_LANE, L_E9_LANE, L_E8_LANE, L_E7_LANE, L_E6_LANE, L_E5_LANE, L_E4_LANE, L_E3_LANE, L_E2_LANE, L_E1_LANE, L_E0_LANE};

always @(*) begin
    case (level)
        // LEVEL 1 =====================================================
        3'd1: begin
            char_start_x = 8'd14; char_start_y = 8'd52;
            L_C_ON = 4'b0001;
            L_SPEED = 8'd1;
            L_VERT = 1'b1;     // up and down
            L_LEFT = 8'd34; L_RIGHT = 8'd74;
            L_ON = 10'b1111111111;
            L_E0_LANE = 8'd42; L_E1_LANE = 8'd50; L_E2_LANE = 8'd58; L_E3_LANE = 8'd66; L_E4_LANE = 8'd74;
            L_E5_LANE = 8'd82; L_E6_LANE = 8'd90; L_E7_LANE = 8'd98; L_E8_LANE = 8'd106; L_E9_LANE = 8'd114;
            L_C0_X = 8'd78; L_C0_Y = 8'd54;
            L_C1_X = 8'd0; L_C1_Y = 8'd0; L_C2_X = 8'd0; L_C2_Y = 8'd0; L_C3_X = 8'd0; L_C3_Y = 8'd0;
            L_SQUARE = 1'b0; L_SQ_X = 8'd0; L_SQ_Y = 8'd0; L_SIDE = 8'd0; L_CCW = 10'b0;   // not a square level
            L_E0_DIR = 2'd0; L_E1_DIR = 2'd0; L_E2_DIR = 2'd0; L_E3_DIR = 2'd0; L_E4_DIR = 2'd0; L_E5_DIR = 2'd0; L_E6_DIR = 2'd0; L_E7_DIR = 2'd0; L_E8_DIR = 2'd0; L_E9_DIR = 2'd0;
            L_E0_STEP = 8'd0; L_E1_STEP = 8'd0; L_E2_STEP = 8'd0; L_E3_STEP = 8'd0; L_E4_STEP = 8'd0; L_E5_STEP = 8'd0; L_E6_STEP = 8'd0; L_E7_STEP = 8'd0; L_E8_STEP = 8'd0; L_E9_STEP = 8'd0;
            L_E10_LANE = 8'd0; L_E11_LANE = 8'd0; L_E10_DIR = 2'd0; L_E11_DIR = 2'd0; L_E10_STEP = 8'd0; L_E11_STEP = 8'd0;   // enemies 10 and 11 off
        end
        // LEVEL 2 =====================================================
        3'd2: begin
            char_start_x = 8'd77; char_start_y = 8'd53;   
            L_C_ON = 4'b0001;                             
            L_SPEED = 8'd1;
            L_VERT = 1'b0;
            L_LEFT = 8'd0; L_RIGHT = 8'd0;
            L_ON = 12'b001111111111;         
            L_E0_LANE = 8'd0; L_E1_LANE = 8'd0; L_E2_LANE = 8'd0; L_E3_LANE = 8'd0; L_E4_LANE = 8'd0; L_E5_LANE = 8'd0; L_E6_LANE = 8'd0; L_E7_LANE = 8'd0; L_E8_LANE = 8'd0; L_E9_LANE = 8'd0;
            L_C0_X = 8'd66; L_C0_Y = 8'd34;  
            L_C1_X = 8'd0; L_C1_Y = 8'd0; L_C2_X = 8'd0; L_C2_Y = 8'd0; L_C3_X = 8'd0; L_C3_Y = 8'd0;
            L_SQUARE = 1'b1;
            L_SQ_X = 8'd66; L_SQ_Y = 8'd42; L_SIDE = 8'd24;
            L_CCW = 12'b000000000000;
           
            L_E0_DIR = 2'd0; L_E0_STEP = 8'd0;
            L_E1_DIR = 2'd0; L_E1_STEP = 8'd8;
            L_E2_DIR = 2'd0; L_E2_STEP = 8'd16;
            L_E3_DIR = 2'd1; L_E3_STEP = 8'd0;
            L_E4_DIR = 2'd1; L_E4_STEP = 8'd8;
            L_E5_DIR = 2'd1; L_E5_STEP = 8'd16;
            L_E6_DIR = 2'd2; L_E6_STEP = 8'd0;
            L_E7_DIR = 2'd2; L_E7_STEP = 8'd8;
            L_E8_DIR = 2'd2; L_E8_STEP = 8'd16;
            L_E9_DIR = 2'd3; L_E9_STEP = 8'd0;
            L_E10_DIR = 2'd0; L_E10_STEP = 8'd0;
            L_E11_DIR = 2'd0; L_E11_STEP = 8'd0;  // Turned this enemy off for gap
            L_E10_LANE = 8'd0; L_E11_LANE = 8'd0;
        end
        // LEVEL 3 ====================================================
        3'd3: begin
            char_start_x = 8'd14; char_start_y = 8'd52;
            L_C_ON = 4'b1111;
            L_SPEED = 8'd2;
            L_VERT = 1'b1;     // up and down
            L_LEFT = 8'd26; L_RIGHT = 8'd82;   // top and bottom y, same rows as the coins (82 - 26 = 56, a multiple of the speed)
            L_ON = 12'b111111111111;           // all 12 enemies
            // 12 lanes, 7 pixels apart, fitting between the coins at x = 34 and x = 122
            L_E0_LANE = 8'd34;  L_E1_LANE = 8'd42;  L_E2_LANE = 8'd50;  L_E3_LANE = 8'd58;
            L_E4_LANE = 8'd66;  L_E5_LANE = 8'd74;  L_E6_LANE = 8'd82;  L_E7_LANE = 8'd90;
            L_E8_LANE = 8'd98;  L_E9_LANE = 8'd106; L_E10_LANE = 8'd114; L_E11_LANE = 8'd122;
            L_C0_X = 8'd34; L_C0_Y = 8'd26;
            L_C1_X = 8'd34; L_C1_Y = 8'd82; L_C2_X = 8'd122; L_C2_Y = 8'd82; L_C3_X = 8'd122; L_C3_Y = 8'd26;
            L_SQUARE = 1'b0; L_SQ_X = 8'd0; L_SQ_Y = 8'd0; L_SIDE = 8'd0; L_CCW = 12'b0;   // not a square level
            L_E0_DIR = 2'd0; L_E1_DIR = 2'd0; L_E2_DIR = 2'd0; L_E3_DIR = 2'd0; L_E4_DIR = 2'd0; L_E5_DIR = 2'd0; L_E6_DIR = 2'd0; L_E7_DIR = 2'd0; L_E8_DIR = 2'd0; L_E9_DIR = 2'd0;
            L_E0_STEP = 8'd0; L_E1_STEP = 8'd0; L_E2_STEP = 8'd0; L_E3_STEP = 8'd0; L_E4_STEP = 8'd0; L_E5_STEP = 8'd0; L_E6_STEP = 8'd0; L_E7_STEP = 8'd0; L_E8_STEP = 8'd0; L_E9_STEP = 8'd0;
            L_E10_DIR = 2'd0; L_E11_DIR = 2'd0; L_E10_STEP = 8'd0; L_E11_STEP = 8'd0;
        end
        // LEVEL 4: checkpoint corridor
        3'd4: begin
            char_start_x = 8'd14; char_start_y = 8'd52;
            L_C_ON = 4'b0011;
            L_SPEED = 8'd1;
            L_VERT = 1'b1;     // up and down
            L_LEFT = 8'd34; L_RIGHT = 8'd74;
            L_ON = 12'b001111111111;
            L_E0_LANE = 8'd34; L_E1_LANE = 8'd42; L_E2_LANE = 8'd50; L_E3_LANE = 8'd58; L_E4_LANE = 8'd66;
            L_E5_LANE = 8'd90; L_E6_LANE = 8'd98; L_E7_LANE = 8'd106; L_E8_LANE = 8'd114; L_E9_LANE = 8'd122;
            L_C0_X = 8'd98; L_C0_Y = 8'd42;
            L_C1_X = 8'd114; L_C1_Y = 8'd66; L_C2_X = 8'd0; L_C2_Y = 8'd0; L_C3_X = 8'd0; L_C3_Y = 8'd0;
            L_SQUARE = 1'b0; L_SQ_X = 8'd0; L_SQ_Y = 8'd0; L_SIDE = 8'd0; L_CCW = 10'b0;   // not a square level
            L_E0_DIR = 2'd0; L_E1_DIR = 2'd0; L_E2_DIR = 2'd0; L_E3_DIR = 2'd0; L_E4_DIR = 2'd0; L_E5_DIR = 2'd0; L_E6_DIR = 2'd0; L_E7_DIR = 2'd0; L_E8_DIR = 2'd0; L_E9_DIR = 2'd0;
            L_E0_STEP = 8'd0; L_E1_STEP = 8'd0; L_E2_STEP = 8'd0; L_E3_STEP = 8'd0; L_E4_STEP = 8'd0; L_E5_STEP = 8'd0; L_E6_STEP = 8'd0; L_E7_STEP = 8'd0; L_E8_STEP = 8'd0; L_E9_STEP = 8'd0;
            L_E10_LANE = 8'd0; L_E11_LANE = 8'd0; L_E10_DIR = 2'd0; L_E11_DIR = 2'd0; L_E10_STEP = 8'd0; L_E11_STEP = 8'd0;   // enemies 10 and 11 off
        end
        // LEVEL 0 ====================================================
        default: begin
            L_C_ON = mixed_patrols ? 4'b0001 : 4'b0000;
            L_SPEED = 8'd1;
            // Level 5: center the 6x6 player in the 2x2 start zone.
            char_start_x = box_level ? 8'd21 : (mixed_patrols ? 8'd13 : 8'd25);
            char_start_y = box_level ? 8'd21 : (mixed_patrols ? 8'd29 : 8'd50);
            L_VERT = 1'b0;     // left and right
            L_LEFT = 8'd50; L_RIGHT = 8'd106;
            L_ON = mixed_patrols ? 12'b000000000000 :
                   (box_level ? 12'b000000000000 : 12'b000000011111);
            L_E0_LANE = 8'd34; L_E1_LANE = 8'd42; L_E2_LANE = 8'd50; L_E3_LANE = 8'd58; L_E4_LANE = 8'd66;
            L_E5_LANE = 8'd0; L_E6_LANE = 8'd0; L_E7_LANE = 8'd0; L_E8_LANE = 8'd0; L_E9_LANE = 8'd0;   // off on this level
            L_C0_X = mixed_patrols ? 8'd142 : 8'd0;
            L_C0_Y = mixed_patrols ? 8'd94 : 8'd0;
            L_C1_X = 8'd0; L_C1_Y = 8'd0; L_C2_X = 8'd0; L_C2_Y = 8'd0; L_C3_X = 8'd0; L_C3_Y = 8'd0;
            L_SQUARE = 1'b0; L_SQ_X = 8'd0; L_SQ_Y = 8'd0; L_SIDE = 8'd0; L_CCW = 10'b0;   // not a square level
            L_E0_DIR = 2'd0; L_E1_DIR = 2'd0; L_E2_DIR = 2'd0; L_E3_DIR = 2'd0; L_E4_DIR = 2'd0; L_E5_DIR = 2'd0; L_E6_DIR = 2'd0; L_E7_DIR = 2'd0; L_E8_DIR = 2'd0; L_E9_DIR = 2'd0;
            L_E0_STEP = 8'd0; L_E1_STEP = 8'd0; L_E2_STEP = 8'd0; L_E3_STEP = 8'd0; L_E4_STEP = 8'd0; L_E5_STEP = 8'd0; L_E6_STEP = 8'd0; L_E7_STEP = 8'd0; L_E8_STEP = 8'd0; L_E9_STEP = 8'd0;
            L_E10_LANE = 8'd0; L_E11_LANE = 8'd0; L_E10_DIR = 2'd0; L_E11_DIR = 2'd0; L_E10_STEP = 8'd0; L_E11_STEP = 8'd0;   // enemies 10 and 11 off
        end
    endcase
end

endmodule
