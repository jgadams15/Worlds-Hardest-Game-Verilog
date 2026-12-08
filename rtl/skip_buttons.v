module skip_buttons(
    input clk,
    input rst,
    input level_next,
    input level_prev,
    input clear,
    output reg skip_up, skip_down           // 1 = a press is waiting for the next blank to change level
);

reg [1:0] next_sync, prev_sync;   // 2 flip-flops each so the button is safe to read
reg next_was, prev_was;           // what the button was last clock, to catch the moment it goes down

// catch each press once, and hold it until WAIT_BLANK uses it
always @(posedge clk or negedge rst)
begin
    if (rst == 1'b0) begin
        next_sync <= 2'b00;
        prev_sync <= 2'b00;
        next_was <= 1'b0;
        prev_was <= 1'b0;
        skip_up <= 1'b0;
        skip_down <= 1'b0;
    end
    else begin
        next_sync <= {next_sync[0], level_next};
        prev_sync <= {prev_sync[0], level_prev};
        next_was <= next_sync[1];
        prev_was <= prev_sync[1];

        if (clear) begin   // the level change happens this clock, so clear the request
            skip_up <= 1'b0;
            skip_down <= 1'b0;
        end
        if (next_sync[1] && !next_was) skip_up <= 1'b1;     // just pressed
        if (prev_sync[1] && !prev_was) skip_down <= 1'b1;
    end
end

endmodule
