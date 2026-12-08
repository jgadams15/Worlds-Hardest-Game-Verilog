module level_rom(input [2:0]level, input [4:0]col, input[3:0] row, output reg [2:0]tile); // tile is the type of tile
	parameter BACKGROUND = 3'd0,
		FLOOR = 3'd1,
		START = 3'd2,
		FINISH = 3'd3,
		CHECKPOINT = 3'd4;
	reg [159:0]line; // each line on x axis contains 20 tiles, 8 bits each
	reg [7:0] letter; // letter representing 8 bit code expression of color.
	
	always @(*) begin
		// LEVEL 0 ====================================================
		if(level == 3'd0) begin
		case (row)
			4'd0: line =  "....................";
			4'd1: line =  "....................";
			4'd2: line =  "....................";
			4'd3: line =  ".SSSS........FFEEEE.";
			4'd4: line =  ".SSSS.FFFFFFFF.EEEE.";
			4'd5: line =  ".SSSS.FFFFFFFF.EEEE.";
			4'd6: line =  ".SSSS.FFFFFFFF.EEEE.";
			4'd7: line =  ".SSSS.FFFFFFFF.EEEE.";
			4'd8: line =  ".SSSS.FFFFFFFF.EEEE.";
			4'd9: line =  ".SSSSFF........EEEE.";
			4'd10: line = "....................";
			4'd11: line = "....................";
			4'd12: line = "....................";
			4'd13: line = "....................";
			4'd14: line = "....................";
			default: line =  "....................";
		endcase
		end
		// LEVEL 1 ====================================================
		else if(level == 3'd1) begin
		case (row)
			4'd0: line =  "....................";
			4'd1: line =  "....................";
			4'd2: line =  "....................";
			4'd3: line =  "....................";
			4'd4: line =  ".....FFFFFFFFFF.....";
			4'd5: line =  ".....FFFFFFFFFF.....";
			4'd6: line =  ".SSSFFFFFFFFFFFFEEE.";
			4'd7: line =  ".SSSFFFFFFFFFFFFEEE.";
			4'd8: line =  ".....FFFFFFFFFF.....";
			4'd9: line =  ".....FFFFFFFFFF.....";
			4'd10: line = "....................";
			4'd11: line = "....................";
			4'd12: line = "....................";
			4'd13: line = "....................";
			4'd14: line = "....................";
			default: line =  "....................";
		endcase
		end
		// LEVEL 2 ====================================================
		else if(level == 3'd2) begin
			case(row)
			4'd0: line =  "....................";
			4'd1: line =  "....................";
			4'd2: line =  "....................";
			4'd3: line =  "....................";
			4'd4: line =  "........F...........";
			4'd5: line =  "........FFFF........";
			4'd6: line =  "........FEEF........";
			4'd7: line =  "........FEEF........";
			4'd8: line =  "........FFFF........";
			4'd9: line =  "....................";
			4'd10: line = "....................";
			4'd11: line = "....................";
			4'd12: line = "....................";
			4'd13: line = "....................";
			4'd14: line = "....................";
			default: line =  "....................";
		endcase 
		end
		// LEVEL 3 ====================================================
		else if(level == 3'd3) begin
		case(row)
			4'd0: line =  "....................";
			4'd1: line =  "....................";
			4'd2: line =  "....................";
			4'd3: line =  "....FFFFFFFFFFFF....";
			4'd4: line =  "....FFFFFFFFFFFF....";
			4'd5: line =  "....FFFFFFFFFFFF....";
			4'd6: line =  ".SSSFFFFFFFFFFFFEEE.";
			4'd7: line =  ".SSSFFFFFFFFFFFFEEE.";
			4'd8: line =  "....FFFFFFFFFFFF....";
			4'd9: line =  "....FFFFFFFFFFFF....";
			4'd10: line = "....FFFFFFFFFFFF....";
			4'd11: line = "....................";
			4'd12: line = "....................";
			4'd13: line = "....................";
			4'd14: line = "....................";			
			default: line =  "....................";
		endcase 
		end
		// LEVEL 4: checkpoint corridor
		else if(level == 3'd4) begin
		case(row)
			4'd0: line =  "....................";
			4'd1: line =  "....................";
			4'd2: line =  "....................";
			4'd3: line =  "....................";
			4'd4: line =  "....FFFFFCCFFFFF....";
			4'd5: line =  "....FFFFFCCFFFFF....";
			4'd6: line =  ".SSSFFFFFCCFFFFFEEE.";
			4'd7: line =  ".SSSFFFFFCCFFFFFEEE.";
			4'd8: line =  "....FFFFFCCFFFFF....";
			4'd9: line =  "....FFFFFCCFFFFF....";
			4'd10: line = "....................";
			4'd11: line = "....................";
			4'd12: line = "....................";
			4'd13: line = "....................";
			4'd14: line = "....................";
			default: line = "....................";
		endcase
		end
		else if(level == 3'd5) begin
			case(row)
			4'd0: line =  "....................";
			4'd1: line =  "....................";
			4'd2: line =  "....................";
			4'd3: line =  ".SS..FFFFFF..FFFFFF.";
			4'd4: line =  ".SS..FFFFFF..FFFFFF.";
			4'd5: line =  ".FFFFFF..FF..FF..FF.";
			4'd6: line =  ".FFFFFF..FF..FF..FF.";
			4'd7: line =  ".FF......FF..FF..EE.";
			4'd8: line =  ".FF......FF..FF..EE.";
			4'd9: line =  ".FF..FFFFCCFFFF.....";
			4'd10: line = ".FF..FFFFCCFFFF.....";
			4'd11: line = ".FFFFFF......FFFFFF.";
			4'd12: line = ".FFFFFF......FFFFFF.";
			4'd13: line = "....................";
			4'd14: line = "....................";
			default: line = "....................";
		endcase
		end
		else if (level == 3'd6) begin
			case (row)
				4'd0: line = "....................";
				4'd1: line = "....................";
				4'd2: line = "..SSFFFFFFFFFFFFFF..";
				4'd3: line = "..SSFFFFFFFFFFFFFF..";
				4'd4: line = "..FFFFFFFFFFFFFFFF..";
				4'd5: line = "..FFFFFFFFFFFFFFFF..";
				4'd6: line = "..FFFFFFFCCFFFFFFF..";
				4'd7: line = "..FFFFFFFCCFFFFFFF..";
				4'd8: line = "..FFFFFFFFFFFFFFFF..";
				4'd9: line = "..FFFFFFFFFFFFFFFF..";
				4'd10: line = "..FFFFFFFFFFFFFFEE..";
				4'd11: line = "..FFFFFFFFFFFFFFEE..";
				4'd12: line = "....................";
				4'd13: line = "....................";
				4'd14: line = "....................";
				default: line = "....................";
			endcase
		end
		else
			line = "....................";   // any other level is blank (also stops a latch)
	
	// ASSIGNING TILES FROM LETTERS =========================================================
	// first letter is in the top 8 bits, so count from the left
		if (col < 5'd20)
			letter = line[(5'd19 - col)*8 +:8]; // grab 8 bits from line to allocate for letter.
		else
			letter = ".";
	
		case (letter)
			"F": tile = FLOOR;
			"S": tile = START;
			"E": tile = FINISH;
			"C": tile = CHECKPOINT;
			default: tile = BACKGROUND;
		endcase
	end
	endmodule
			