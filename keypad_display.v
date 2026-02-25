module keypad_display (
    input  wire clk,        // 100 MHz
    input  wire rst,        // Active LOW
    input  wire [5:0] rows,
    output wire [5:0] cols,
    output wire [6:0]  seg,
    output wire uart_tx
);


    wire rst_n = rst;       // active LOW
    wire uart_rst = ~rst_n;    // active HIGH for UART


    wire [5:0] key_code;

 
    reg  tx_start;
    reg [7:0] tx_data;
    wire tx_busy;

  
    reg [23:0] cnt;

    keypad_scanner u_keypad (
        .clk(clk),
        .rst(rst_n),
        .rows(rows),
        .cols(cols),
        .key_code(key_code)
    );

 
    seg_lut u_seg (
        .key(key_code),
        .seg(seg)
    );


    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx_start <= 1'b0;
            tx_data <= 8'h30;   
            cnt <= 24'd0;
        end else begin
            tx_start <= 1'b0;
            cnt <= cnt + 1;

            // Send every ~0.1 s
            if (cnt == 24'd12_000_000 && !tx_busy) begin
                cnt      <= 24'd0;
                tx_start <= 1'b1;

                // ASCII conversion
                if (key_code < 10)
                    tx_data <= 8'h30 + key_code; // '0'-'9'
                else
                    tx_data <= 8'h41 + (key_code - 10); // 'A'+
            end
        end
    end


    uart_tx u_uart (
        .clk(clk),
        .rst(uart_rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(uart_tx),
        .tx_busy(tx_busy)
    );

endmodule
