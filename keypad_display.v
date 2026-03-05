module keypad_display (
    input  wire clk,        
    input  wire rst,       
    input  wire [5:0] rows,
    output wire [5:0] cols,
    output wire [6:0] seg,
    output wire [7:0] an,     
    output wire uart_tx
);

    wire rst_n = rst;
    wire uart_rst = ~rst_n;

    wire [5:0] key_code;
    wire key_valid;

    reg tx_start;
    reg [7:0] tx_data;
    wire tx_busy;

    reg key_valid_d; 

    assign an = 8'b11111110; 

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

    // This block handles the "One Press = One Character" logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            key_valid_d <= 1'b0;
            tx_start    <= 1'b0;
            tx_data     <= 8'h00;
        end else begin
            // Update the delayed register to track the previous state
            key_valid_d <= key_valid;

            // Trigger ONLY when key_valid goes from 0 to 1 (the rising edge)
            if (key_valid && !key_valid_d && !tx_busy) begin
                tx_start <= 1'b1;

                // ASCII Mapping
                if (key_code < 26)
                    tx_data <= 8'h41 + key_code;      // A-Z
                else if (key_code >= 26 && key_code <= 35)
                    tx_data <= 8'h30 + (key_code - 26); // 0-9
                else
                    tx_data <= 8'h3F;                 // '?'
            end else begin
                // Pull tx_start low immediately after 1 clock cycle
                tx_start <= 1'b0; 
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
