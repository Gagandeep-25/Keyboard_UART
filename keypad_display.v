module keypad_display (
    input  wire clk,        
    input  wire rst,       
    input  wire [5:0] rows,
    output wire [5:0] cols,
    output wire [6:0] seg,
    output wire uart_tx
);

    wire rst_n = rst;
    wire uart_rst = ~rst_n;
    wire [5:0] key_code;
    wire key_valid;

    reg tx_start;
    reg [7:0] tx_data;
    wire tx_busy;

    // --- NEW: Edge Detection logic to prevent UART flooding ---
    reg key_valid_d; 
    always @(posedge clk) key_valid_d <= key_valid;
    wire key_edge = key_valid && !key_valid_d; // True for ONLY 1 clock cycle

    keypad_scanner u_keypad (
        .clk(clk),
        .rst(rst_n),
        .rows(rows),
        .cols(cols),
        .key_code(key_code),
        .key_valid(key_valid)
    );

    seg_lut u_seg (
        .key(key_code),
        .seg(seg)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx_start <= 1'b0;
            tx_data  <= 8'h00;
        end else begin
            tx_start <= 1'b0; // Default to low

            // Trigger only once per edge, and only if UART isn't busy
            if (key_edge && !tx_busy) begin
                tx_start <= 1'b1;

                // Map your key_codes (0-35) to ASCII
                if (key_code < 26)
                    tx_data <= 8'h41 + key_code;      // A-Z
                else if (key_code >= 26 && key_code <= 35)
                    tx_data <= 8'h30 + (key_code - 26); // 0-9
                else
                    tx_data <= 8'h3F;                 // '?'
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
