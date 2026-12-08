module coin_layer(
    input [7:0] vx, vy,
    input [7:0] c0_x, c0_y, c1_x, c1_y, c2_x, c2_y, c3_x, c3_y,
    input [3:0] c_on,
    input [3:0] coins_grabbed,
    output [3:0] c_bodies,
    output coin_body, coin_outline
);

wire c0_body, c0_outline, c1_body, c1_outline, c2_body, c2_outline, c3_body, c3_outline;
coin #(.SIZE(3)) c0(.vx(vx), .vy(vy), .ex(c0_x), .ey(c0_y), .body(c0_body), .outline(c0_outline));
coin #(.SIZE(3)) c1(.vx(vx), .vy(vy), .ex(c1_x), .ey(c1_y), .body(c1_body), .outline(c1_outline));
coin #(.SIZE(3)) c2(.vx(vx), .vy(vy), .ex(c2_x), .ey(c2_y), .body(c2_body), .outline(c2_outline));
coin #(.SIZE(3)) c3(.vx(vx), .vy(vy), .ex(c3_x), .ey(c3_y), .body(c3_body), .outline(c3_outline));
assign c_bodies   = {c3_body, c2_body, c1_body, c0_body};
wire [3:0] c_outlines = {c3_outline, c2_outline, c1_outline, c0_outline};
// a coin only shows if it's on this level AND not grabbed yet
assign coin_body    = |(c_bodies   & c_on & ~coins_grabbed);
assign coin_outline = |(c_outlines & c_on & ~coins_grabbed);

endmodule
