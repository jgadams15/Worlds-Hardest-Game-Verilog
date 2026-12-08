module coin #(parameter SIZE = 4) (input [7:0] vx, vy, input [7:0] ex, ey, output body, output outline);
	//building the raiud
	assign body = (vx >= ex) && (vx < ex + SIZE) && (vy >= ey) && (vy < ey + SIZE);
	
	assign outline = body && (
                     (vx == ex) ||
                     (vx == ex + SIZE - 1) ||
                     (vy == ey) ||
                     (vy == ey + SIZE - 1)
                     );
endmodule