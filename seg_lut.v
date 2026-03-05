module seg_lut (
    input  wire [5:0] key,
    output reg  [6:0] seg
);

always @(*) begin
    case (key)
      
        0 : seg = 7'b0001000; // A
        1 : seg = 7'b1100000; // b
        2 : seg = 7'b0110001; // C
        3 : seg = 7'b1000010; // d
        4 : seg = 7'b0110000; // E
        5 : seg = 7'b0111000; // F
        6 : seg = 7'b0100000; // G
        7 : seg = 7'b1001000; // H
        8 : seg = 7'b1111001; // I
        9 : seg = 7'b1000111; // J
        10 : seg = 7'b0001001; // K 
        11 : seg = 7'b1110001; // L
        12 : seg = 7'b1101010; // M 
        13 : seg = 7'b1101010; // n
        14 : seg = 7'b0000001; // O
        15 : seg = 7'b0011000; // P
        16 : seg = 7'b0001100; // q
        17 : seg = 7'b1111010; // r
        18 : seg = 7'b0100100; // S
        19 : seg = 7'b1110000; // t
        20 : seg = 7'b1000001; // U
        21 : seg = 7'b1000001; // V 
        22 : seg = 7'b1000001; // W 
        23 : seg = 7'b0001001; // X 
        24 : seg = 7'b1000100; // Y
        25 : seg = 7'b0100100; // Z 
        // Numbers
        26 : seg = 7'b0000001; // 0
        27 : seg = 7'b1001111; // 1
        28 : seg = 7'b0010010; // 2
        29 : seg = 7'b0000110; // 3
        30 : seg = 7'b1001100; // 4
        31 : seg = 7'b0100100; // 5
        32 : seg = 7'b0100000; // 6
        33 : seg = 7'b0001111; // 7
        34 : seg = 7'b0000000; // 8
        35 : seg = 7'b0000100; // 9
        default : seg = 7'b1111111; // blank
    endcase
end

endmodule
