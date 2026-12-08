module square_mover(
input clk,
input rst,
input load,               // 1 for one clock in LOAD_LEVEL: jump to the start spot
input tick,               // 1 for one clock each time enemies should take a step
input ccw,                // 0 = clockwise, 1 = counter-clockwise
input [7:0] corner_x, corner_y,   // top-left corner of the square path
input [7:0] side,         // side length in pixels (make it a multiple of speed)
input [7:0] speed,
input [1:0] start_dir,
input [7:0] start_step,
output [7:0] x,
output [7:0] y
);

reg [1:0] dir;    // which side we're on: 0 = top, 1 = right, 2 = bottom, 3 = left
reg [7:0] step;   // how far along that side

always @(posedge clk or negedge rst)
begin
if (rst == 1'b0) begin
dir <= 2'd0;
step <= 8'd0;
end
else if (load) begin
dir <= start_dir;
step <= start_step;
end
else if (tick) begin
if (step + speed >= side) begin   // reached the next corner, turn
step <= 8'd0;
dir <= dir + 2'd1;                // 3 + 1 wraps back to 0
end
else
step <= step + speed;
end
end

// turn (dir, step) into an offset from the corner
reg [7:0] off_x, off_y;
always @(*) begin
case (dir)
2'd0: begin off_x = step;        off_y = 8'd0;        end
2'd1: begin off_x = side;        off_y = step;        end
2'd2: begin off_x = side - step; off_y = side;        end
default: begin off_x = 8'd0;     off_y = side - step; end
endcase
end

// counter-clockwise is just the clockwise path flipped left-to-right
assign x = corner_x + (ccw ? (side - off_x) : off_x);
assign y = corner_y + off_y;

endmodule
