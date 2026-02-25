module uart_tx (
    input  wire       clk,        // 100 MHz
    input  wire       rst,        // active-HIGH
    input  wire       tx_start,   // 1-cycle pulse
    input  wire [7:0] tx_data,
    output reg        tx,
    output reg        tx_busy
);

    localparam integer CLK_FREQ = 100_000_000;
    localparam integer BAUD     = 115_200;
    localparam integer BAUD_CNT = CLK_FREQ / BAUD;

    reg [$clog2(BAUD_CNT)-1:0] baud_cnt;
    reg [3:0] bit_cnt;
    reg [9:0] shift_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tx        <= 1'b1;   // idle
            tx_busy   <= 1'b0;
            baud_cnt  <= 0;
            bit_cnt   <= 0;
            shift_reg <= 10'b1111111111;
        end else begin
            if (tx_start && !tx_busy) begin
                // {stop, data, start}
                shift_reg <= {1'b1, tx_data, 1'b0};
                tx_busy   <= 1'b1;
                baud_cnt  <= 0;
                bit_cnt   <= 0;
            end else if (tx_busy) begin
                if (baud_cnt == BAUD_CNT - 1) begin
                    baud_cnt <= 0;
                    tx       <= shift_reg[0];
                    shift_reg <= shift_reg >> 1;
                    bit_cnt  <= bit_cnt + 1;

                    if (bit_cnt == 4'd9) begin
                        tx_busy <= 1'b0;
                        tx      <= 1'b1; // idle
                    end
                end else begin
                    baud_cnt <= baud_cnt + 1;
                end
            end
        end
    end

endmodule
