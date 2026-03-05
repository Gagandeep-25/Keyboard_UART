module uart_tx (
    input  wire clk,        // 100MHz
    input  wire rst,        
    input  wire tx_start,   
    input  wire [7:0] tx_data,
    output reg  tx,
    output reg  tx_busy
);

    // Baud Rate Calculation: 100,000,000 / 115,200 = 868
    // 100,000,000 / 9600 = 10416
    reg [15:0] baud_cnt;
    reg [3:0] bit_index;
    reg [9:0] tx_shift;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tx <= 1'b1;
            tx_busy <= 0;
            baud_cnt <= 0;
            bit_index <= 0;
            tx_shift <= 10'b1111111111;
        end else begin
            if (!tx_busy) begin
                tx <= 1'b1; // Ensure Idle High
                if (tx_start) begin
                    // Load frame: {Stop(1), Data(8), Start(0)}
                    tx_shift <= {1'b1, tx_data, 1'b0};
                    tx_busy <= 1'b1;
                    bit_index <= 0;
                    baud_cnt <= 0;
                end
            end else begin
                // Baud Rate Timing
                if (baud_cnt < 10416) begin
                    baud_cnt <= baud_cnt + 1'b1;
                end else begin
                    baud_cnt <= 0;
                    tx <= tx_shift[bit_index];
                    
                    if (bit_index == 9) begin
                        tx_busy <= 1'b0;
                    end else begin
                        bit_index <= bit_index + 1'b1;
                    end
                end
            end
        end
    end
endmodule
