module enemy #(parameter SIZE = 4) (input [7:0] vx, vy, input [7:0] ex, ey, output body);
	//building the raiud
	assign body = (vx >= ex) && (vx < ex + SIZE) && (vy >= ey) && (vy < ey + SIZE);
endmodule
	