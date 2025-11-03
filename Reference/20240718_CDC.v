`include "syn_XOR.v"

module CDC(// Input signals
			clk_1,
			clk_2,
			clk_3,
			invalid,
			rst_n,
			recieved_data1,
			recieved_data2,
			message,
			mode,
		  //  Output signals
			outvalid,
			out
			);
	
input clk_1; 
input clk_2;
input clk_3;			
input rst_n;
input invalid;
input[63:0]message;
input[71:0]recieved_data1;
input[6:0]recieved_data2;
input [1:0]mode;

output reg outvalid;
output reg [71:0]out; 

parameter	ST_IDLE		=	'd0,
			ST_CRC_1	=	'd1,
			ST_CRC_2	=	'd2,
			ST_HAM_1	=	'd3,
			ST_HAM_2	=	'd4,
			ST_OUTPUT	=	'd5;

reg	[2:0]	cs, ns;

reg  [0:0]	flag_1_to_2,		flag_2_to_3;
wire [0:0]	flag_1_to_2_out, 	flag_2_to_3_out;

reg [63:0]	msg;
reg [71:0]	rd1;
reg [6:0] 	rd2;
reg [1:0] 	mod;

reg	[71:0]	dend,
			dsor;
			
reg	[6:0]	counter;

reg [6:0]	hamcode;

reg [2:0]	c1, c2, c3;


always@ (posedge clk_1 or negedge rst_n)	begin
	if (!rst_n)					flag_1_to_2 <= 'd0;
	else if (invalid == 'd1)	flag_1_to_2 <= 'd1;
	else						flag_1_to_2 <= 'd0;
end

always@ (posedge clk_2 or negedge rst_n)	begin
	if (!rst_n)					flag_2_to_3 <= 'd0;
	else if (ns == ST_OUTPUT)	flag_2_to_3 <= 'd1;
	else						flag_2_to_3 <= 'd0;
end

syn_XOR X1 (.IN(flag_1_to_2), .OUT(flag_1_to_2_out), .TX_CLK(clk_1), .RX_CLK(clk_2), .RST_N(rst_n));
syn_XOR X2 (.IN(flag_2_to_3), .OUT(flag_2_to_3_out), .TX_CLK(clk_2), .RX_CLK(clk_3), .RST_N(rst_n));


always@ (posedge clk_1 or negedge rst_n)	begin
	if (!rst_n)					msg <= 'd0;
	else if (invalid == 'd1)	msg <= message;
	else						msg <= msg;
end

always@ (posedge clk_1 or negedge rst_n)	begin
	if (!rst_n)					rd1 <= 'd0;
	else if (invalid == 'd1)	rd1 <= recieved_data1;
	else						rd1 <= rd1;
end

always@ (posedge clk_1 or negedge rst_n)	begin
	if (!rst_n)					rd2 <= 'd0;
	else if (invalid == 'd1)	rd2 <= recieved_data2;
	else						rd2 <= rd2;
end

always@ (posedge clk_1 or negedge rst_n)	begin
	if (!rst_n)					mod <= 'd0;
	else if (invalid == 'd1)	mod <= mode;
	else						mod <= mod;
end






always@ (posedge clk_2 or negedge rst_n)	begin
	if (!rst_n)						dend <= 'd0;
	else if (ns == ST_CRC_1)	begin
		if (mod == 'd0)				dend <= {msg, 8'b00000000};
		else						dend <= rd1;
	end
	else if (ns == ST_CRC_2)	begin
		if (dend[counter] == 'd1)	dend <= dend ^ dsor;
		else						dend <= dend;
	end
	else							dend <= dend;
end

always@ (posedge clk_2 or negedge rst_n)	begin
	if (!rst_n)					dsor <= 'd0;
	else if (ns == ST_CRC_1)	dsor <= {9'b110001101, 63'b0};
	else if (ns == ST_CRC_2)	dsor <= (dsor >> 1);
	else						dsor <= 'd0;
end

always@ (posedge clk_2 or negedge rst_n)	begin
	if (!rst_n)					counter <= 'd0;
	else if (ns == ST_CRC_1)	counter <= 'd71;
	else if (ns == ST_CRC_2)	counter <= counter - 'd1;
	else						counter <= 'd0;	
end





always@ (posedge clk_2 or negedge rst_n)	begin
	if (!rst_n)	begin
		c1 <= 'd0;
		c2 <= 'd0;
		c3 <= 'd0;
	end
	
	else if (ns == ST_HAM_1)	begin
		c1 <= rd2[1] + rd2[3] + rd2[5] + rd2[6];
		c2 <= rd2[2] + rd2[4] + rd2[5] + rd2[6];
		c3 <= rd2[0] + rd2[3] + rd2[4] + rd2[6];
	end
	
	else	begin
		c1 <= c1;
		c2 <= c2;
		c3 <= c3;
	end
end

always@ (posedge clk_2 or negedge rst_n)	begin
	if (!rst_n)												hamcode <= 'd0;
	else if (ns == ST_HAM_1)								hamcode <= rd2;
	
	else if (ns == ST_HAM_2)	begin
		if (c1[0] == 'd1 && c2[0] == 'd1 && c3[0] == 'd1)	hamcode[6] <= ~hamcode[6];
		else if (c1[0] == 'd1 && c2[0] == 'd1)				hamcode[5] <= ~hamcode[5];
		else if (c1[0] == 'd1 && c3[0] == 'd1)				hamcode[3] <= ~hamcode[3];
		else if (c2[0] == 'd1 && c3[0] == 'd1)				hamcode[4] <= ~hamcode[4];
		else if (c1[0] == 'd1)								hamcode[1] <= ~hamcode[1];
		else if (c2[0] == 'd1)								hamcode[2] <= ~hamcode[2];
		else if (c3[0] == 'd1)								hamcode[0] <= ~hamcode[0];
		else 												hamcode <= hamcode;
	end
	
	else													hamcode <= hamcode;
end








always@ (posedge clk_3 or negedge rst_n)	begin
	if (!rst_n)							outvalid <= 'd0;
	else if (flag_2_to_3_out == 'd1)	outvalid <= 'd1;
	else								outvalid <= 'd0;
end

always@ (posedge clk_3 or negedge rst_n)	begin
	if (!rst_n)							out <= 'd0;
	else if (flag_2_to_3_out == 'd1)	begin
		case (mod)
			'd0:						out <= {msg, dend[7:0]};
			'd1:	begin
				if (dend == 'd0)		out <= { 72{1'b0} };
				else					out <= { 72{1'b1} };
			end
			default:					out <= {65'b0, hamcode};
		endcase
	end
	else								out <= 'd0;
end




			
		
always@ (posedge clk_2 or negedge rst_n)	begin
	if (!rst_n)	cs <= ST_IDLE;
	else		cs <= ns;
end

always@ (*)	begin
	case (cs)
		ST_IDLE:	begin
			if (flag_1_to_2_out == 'd1)	begin
				if (mod == 'd0 || mod == 'd1)	ns = ST_CRC_1;
				else							ns = ST_HAM_1;
			end
			else								ns = ST_IDLE;
		end
		
		ST_CRC_1:	begin
			ns = ST_CRC_2;
		end
		
		ST_CRC_2:	begin
			if (counter == 'd7)		ns = ST_OUTPUT;
			else					ns = ST_CRC_2;
		end
		
		ST_HAM_1:	begin
			ns = ST_HAM_2;
		end
		
		ST_HAM_2:	begin
			ns = ST_OUTPUT;
		end
		
		ST_OUTPUT:	begin
			ns = ST_IDLE;
		end
		
		default:	begin
			ns = ST_IDLE;
		end
	endcase
end




		
endmodule


