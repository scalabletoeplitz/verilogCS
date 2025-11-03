module B2BCD_unit#(
  parameter BINARY_WID = 4,
  parameter BCD_DIG = 2
)
(
  input [BINARY_WID-1:0] binary_code,
  output [BCD_DIG*4-1:0] BCD_code
);


//wire [BINARY_WID-1:0] x;
wire [19:0] x;

// 宣告線網陣列
wire [3:0] c [16:0];
wire [3:0] d [13:0];
wire [3:0] e [10:0];
wire [3:0] f [7:0];
wire [3:0] g [4:0];
wire [3:0] h [1:0];
// wire [3:0] h1, h2;

assign x = binary_code;

// 使用 generate 來簡化 add 模組的實例
genvar i;

//c[i]
generate
    for (i = 0; i < 17; i = i + 1) begin: c_gen
        if (i == 0) begin
            add a1 ({1'b0, x[19:17]}, c[i]);
            //add a1 ({1'b0, x[BINARY_WID-1:BINARY_WID-3]}, c[i]);
        end else begin
            add a2 ({c[i-1][2:0], x[19-i]}, c[i]);
        end
    end
endgenerate

// d[i]
generate
    for (i = 0; i < 14; i = i + 1) begin: d_gen
        if (i == 0) begin
            add a3 ({1'b0, c[0][3], c[1][3], c[2][3]}, d[i]);
        end else begin
            add a4 ({d[i-1][2:0], c[i+3][3]}, d[i]);
        end
    end
endgenerate

// e[i]
generate
    for (i = 0; i < 11; i = i + 1) begin: e_gen
        if (i == 0) begin
            add a5 ({1'b0, d[0][3], d[1][3], d[2][3]}, e[i]);
        end else begin
            add a6 ({e[i-1][2:0], d[i+3][3]}, e[i]);
        end
    end
endgenerate

// f[i]
generate
    for (i = 0; i < 8; i = i + 1) begin: f_gen
        if (i == 0) begin
            add a7 ({1'b0, e[0][3], e[1][3], e[2][3]}, f[i]);
        end else begin
            add a8 ({f[i-1][2:0], e[i+3][3]}, f[i]);
        end
    end
endgenerate

// g[i]
generate
    for (i = 0; i < 5; i = i + 1) begin: g_gen
        if (i == 0) begin
            add a9 ({1'b0, f[0][3], f[1][3], f[2][3]}, g[i]);
        end else begin
            add a10 ({g[i-1][2:0], f[i+3][3]}, g[i]);
        end
    end
endgenerate

// h[i]
generate
    for (i = 0; i < 2; i = i + 1) begin: h_gen
        if (i == 0) begin
            add a11 ({1'b0, g[0][3], g[1][3], g[2][3]}, h[i]);
        end else begin
            add a12 ({h[i-1][2:0], g[i+3][3]}, h[i]);
        end
    end
endgenerate

// BCD_code
assign BCD_code = {2'b00, h[0][3], h[1][3:0], g[4][3:0], f[7][3:0], e[10][3:0], d[13][3:0], c[16][3:0], x[0]};

endmodule

module add(
    input [3:0] in,
    output reg [3:0] out
);

always @ (in) begin
    case (in)
        4'b0000: out <= 4'b0000;
        4'b0001: out <= 4'b0001;
        4'b0010: out <= 4'b0010;
        4'b0011: out <= 4'b0011;
        4'b0100: out <= 4'b0100;
        4'b0101: out <= 4'b1000;
        4'b0110: out <= 4'b1001;
        4'b0111: out <= 4'b1010;
        4'b1000: out <= 4'b1011;
        4'b1001: out <= 4'b1100;
        default: out <= 4'b0000;
    endcase
end

endmodule
