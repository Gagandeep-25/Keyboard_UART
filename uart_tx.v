module uart_tx (
    input  wire clk,        // 100MHz
    input  wire rst,        
    input  wire tx_start,   // High for 1 clock cycle
    input  wire [7:0] tx_data,
    output reg  tx,
    output reg  tx_busy
);

    localparam integer CLK_FREQ = 100_000_000;
    localparam integer BAUD = 115_200;
    localparam integer BAUD_CNT_MAX = CLK_FREQ / BAUD;

    // States
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [15:0] baud_cnt;
    reg [2:0]  bit_idx;
    reg [7:0]  data_buffer;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            tx <= 1'b1;
            tx_busy <= 1'b0;
            baud_cnt <= 0;
            bit_idx <= 0;
        end else begin
            case (state)
                IDLE: begin
                    tx <= 1'b1;
                    tx_busy <= 1'b0;
                    baud_cnt <= 0;
                    bit_idx <= 0;
                    if (tx_start) begin
                        data_buffer <= tx_data;
                        tx_busy <= 1'b1;
                        state <= START;
                    end
                end

                START: begin
                    tx <= 1'b0; // Start Bit
                    if (baud_cnt == BAUD_CNT_MAX - 1) begin
                        baud_cnt <= 0;
                        state <= DATA;
                    end else begin
                        baud_cnt <= baud_cnt + 1;
                    end
                end

                DATA: begin
                    tx <= data_buffer[bit_idx];
                    if (baud_cnt == BAUD_CNT_MAX - 1) begin
                        baud_cnt <= 0;
                        if (bit_idx == 7) begin
                            bit_idx <= 0;
                            state <= STOP;
                        end else begin
                            bit_idx <= bit_idx + 1;
                        end
                    end else begin
                        baud_cnt <= baud_cnt + 1;
                    end
                end

                STOP: begin
                    tx <= 1'b1; // Stop Bit
                    if (baud_cnt == BAUD_CNT_MAX - 1) begin
                        baud_cnt <= 0;
                        tx_busy <= 1'b0;
                        state <= IDLE;
                    end else begin
                        baud_cnt <= baud_cnt + 1;
                    end
                end
                
                default: state <= IDLE;
            endcase
        end
    end
endmodule
