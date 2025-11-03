
module B2BCD_unit#(
  parameter BINARY_WID = 4,
  parameter BCD_DIG = 2
)
(
  input [BINARY_WID-1:0] binary_code,
  output [BCD_DIG*4-1:0] BCD_code
);

wire [27:0]	x;

wire [3:0] c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17;
wire [3:0] d1, d2, d3, d4, d5, d6, d7, d8, d9, d10, d11, d12, d13, d14;
wire [3:0] e1, e2, e3, e4, e5, e6, e7, e8, e9, e10, e11;
wire [3:0] f1, f2, f3, f4, f5, f6, f7, f8;
wire [3:0] g1, g2, g3, g4, g5;
wire [3:0] h1, h2;


assign x = binary_code;

add a1  ({1'b0, x[19:17]}, c1);
add a2  ({c1[2:0],  x[16]}, c2);
add a3  ({c2[2:0],  x[15]}, c3);
add a4  ({c3[2:0],  x[14]}, c4);
add a5  ({c4[2:0],  x[13]}, c5);
add a6  ({c5[2:0],  x[12]}, c6);
add a7  ({c6[2:0],  x[11]}, c7);
add a8  ({c7[2:0],  x[10]}, c8);
add a9  ({c8[2:0],  x[9]},  c9);
add a10 ({c9[2:0],  x[8]},  c10);
add a11 ({c10[2:0], x[7]},  c11);
add a12 ({c11[2:0], x[6]},  c12);
add a13 ({c12[2:0], x[5]},  c13);
add a14 ({c13[2:0], x[4]},  c14);
add a15 ({c14[2:0], x[3]},  c15);
add a16 ({c15[2:0], x[2]},  c16);
add a17 ({c16[2:0], x[1]},  c17);

add a18 ({1'b0, c1[3], c2[3], c3[3]}, d1);
add a19 ({d1[2:0],  c4[3]},  d2);
add a20 ({d2[2:0],  c5[3]},  d3);
add a21 ({d3[2:0],  c6[3]},  d4);
add a22 ({d4[2:0],  c7[3]},  d5);
add a23 ({d5[2:0],  c8[3]},  d6);
add a24 ({d6[2:0],  c9[3]},  d7);
add a25 ({d7[2:0],  c10[3]}, d8);
add a26 ({d8[2:0],  c11[3]}, d9);
add a27 ({d9[2:0],  c12[3]}, d10);
add a28 ({d10[2:0], c13[3]}, d11);
add a29 ({d11[2:0], c14[3]}, d12);
add a30 ({d12[2:0], c15[3]}, d13);
add a31 ({d13[2:0], c16[3]}, d14);

add a32 ({1'b0, d1[3], d2[3], d3[3]}, e1);
add a33 ({e1[2:0],  d4[3]},  e2);
add a34 ({e2[2:0],  d5[3]},  e3);
add a35 ({e3[2:0],  d6[3]},  e4);
add a36 ({e4[2:0],  d7[3]},  e5);
add a37 ({e5[2:0],  d8[3]},  e6);
add a38 ({e6[2:0],  d9[3]},  e7);
add a39 ({e7[2:0],  d10[3]}, e8);
add a40 ({e8[2:0],  d11[3]}, e9);
add a41 ({e9[2:0],  d12[3]}, e10);
add a42 ({e10[2:0], d13[3]}, e11);

add a43 ({1'b0, e1[3], e2[3], e3[3]}, f1);
add a44 ({f1[2:0], e4[3]},  f2);
add a45 ({f2[2:0], e5[3]},  f3);
add a46 ({f3[2:0], e6[3]},  f4);
add a47 ({f4[2:0], e7[3]},  f5);
add a48 ({f5[2:0], e8[3]},  f6);
add a49 ({f6[2:0], e9[3]},  f7);
add a50 ({f7[2:0], e10[3]}, f8);

add a51 ({1'b0, f1[3], f2[3], f3[3]}, g1);
add a52 ({g1[2:0], f4[3]}, g2);
add a53 ({g2[2:0], f5[3]}, g3);
add a54 ({g3[2:0], f6[3]}, g4);
add a55 ({g4[2:0], f7[3]}, g5);

add a56 ({1'b0, g1[3], g2[3], g3[3]}, h1);
add a57 ({h1[2:0], g4[3]}, h2);

assign BCD_code = {2'b00, h1[3], h2[3:0], g5[3:0], f8[3:0], e11[3:0], d14[3:0], c17[3:0], x[0]};





 /*
genvar i;

generate 

	for (i = 0 ; i <= BINARY_WID - 4 ; i = i + 1)	begin	:	for_name
		if (i == 0)	begin	:	if_1
			add a1 (x[BINARY_WID:BINARY_WID-3], c[i]);
		end
		else	begin	:	else_1
			add a2 ({c[i-1][2:0],x[BINARY_WID-3-i]}, c[i]);
		end
			
		if (i >= 3)	begin	:	if_2
			
		end
		
	end

endgenerate
*/

endmodule

module add(
	in,
	out
);

input	[3:0]	in;
output	[3:0]	out;
reg		[3:0]	out;

always@ (in)	begin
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