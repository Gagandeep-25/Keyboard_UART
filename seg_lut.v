`timescale 1ns / 1ps

module keypad_scanner (
    input  wire clk,
    input  wire rst,
    input  wire [5:0] rows,
    output reg  [5:0] cols,
    output reg  [5:0] key_code
);

    reg [16:0] slow_cnt;
    wire slow_pulse;

    always @(posedge clk) begin
        if (!rst)
            slow_cnt <= 0;
        else if (slow_cnt == 100000)
            slow_cnt <= 0;
        else
            slow_cnt <= slow_cnt + 1;
    end

    assign slow_pulse = (slow_cnt == 100000);

    reg [2:0] scan_col;

    always @(posedge clk) begin
        if (!rst)
            scan_col <= 0;
        else if (slow_pulse)
            scan_col <= (scan_col == 5) ? 0 : scan_col + 1;
    end

    always @(*) begin
        cols = 6'b111111;
        cols[scan_col] = 1'b0;   
    end

    reg key_valid;

    always @(posedge clk) begin
        if (!rst) begin
            key_code  <= 6'd63;
            key_valid <= 1'b0;
        end else if (slow_pulse) begin
            key_valid <= 1'b1;

            if (!rows[0])      key_code <= (0*6) + scan_col;
            else if (!rows[1]) key_code <= (1*6) + scan_col;
            else if (!rows[2]) key_code <= (2*6) + scan_col;
            else if (!rows[3]) key_code <= (3*6) + scan_col;
            else if (!rows[4]) key_code <= (4*6) + scan_col;
            else if (!rows[5]) key_code <= (5*6) + scan_col;
            else key_valid <= 1'b0;
        end
    end

endmodule
