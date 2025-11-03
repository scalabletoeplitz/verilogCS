
`include "B2BCD_unit.v"


module SA(
////Output Port
	clk,
	rst_n,
	in_valid,
	in,
////Input Port
	out_valid,
	out
);
//Port Declaration
output reg				out_valid;
output reg		[3:0]	out;
input  					clk;
input      				rst_n; 
input      				in_valid;
input 			[3:0] 	in; 


parameter	ST_IDLE		=	'd0,
			ST_INPUT	=	'd1,
			ST_SORT		=	'd2,
			ST_PUTNUM	=	'd3,
			ST_MUL		=	'd4,
			ST_B2BCD	=	'd5,
			ST_GETBCD	=	'd6,
			ST_OUTPUT	=	'd7;
			
reg	[2:0] cs, ns;

reg [3:0] num[5:0];
reg [9:0] m1, m2;
reg [9:0] n1, n2;

reg [19:0]	p1, p2;
reg [19:0]	product;

reg [0:0] flag_m;

reg [3:0] counter;

wire [27:0] bcd_wire;

reg [27:0]	bcd;

integer i;

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		for (i = 0 ; i <= 5 ; i = i + 1)
			num[i] <= 'd0;
	end
	
	else if (ns == ST_INPUT)	begin
		num[5] <= in;
		for (i = 4 ; i >= 0 ; i = i - 1)
			num[i] <= num[i + 1];
	end
	
	else if (ns == ST_SORT && counter == 'd6)	begin
		if (num[2] <= num[3])	begin
			num[2] <= num[2];
			num[3] <= num[3];
		end
		
		else	begin
			num[2] <= num[3];
			num[3] <= num[2];
		end
		
		if (num[4] <= num[5])	begin
			num[4] <= num[4];
			num[5] <= num[5];
		end
		
		else	begin
			num[4] <= num[5];
			num[5] <= num[4];
		end
	end
	
	else if (ns == ST_SORT && counter == 'd7)	begin
		if (num[2] <= num[4])	begin
			num[2] <= num[2];
			num[4] <= num[4];
		end
		
		else	begin
			num[2] <= num[4];
			num[4] <= num[2];
		end
		
		if (num[5] >= num[3])	begin
			num[5] <= num[5];
			num[3] <= num[3];
		end
		
		else	begin
			num[5] <= num[3];
			num[3] <= num[5];
		end
	end
	
	else if (ns == ST_SORT && counter == 'd8)	begin
		if (num[3] <= num[4])	begin
			num[3] <= num[3];
			num[4] <= num[4];
		end
		
		else	begin
			num[3] <= num[4];
			num[4] <= num[3];
		end
	end
	
	else	begin
		for (i = 0 ; i <= 5 ; i = i + 1)
			num[i] <= num[i];
	end
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		counter <= 'd0;
		
	else if (ns == ST_INPUT || ns == ST_SORT || ns == ST_OUTPUT)
		counter <= counter + 'd1;
		
	else
		counter <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		m1 <= 'd0;
		
	else if (ns == ST_OUTPUT)
		m1 <= 'd0;
		
	else if (ns == ST_INPUT && counter == 'd0)	begin
		case (in)
			'd1:		m1 <= m1 + 'd10;
			'd2:		m1 <= m1 + 'd20;
			'd3:		m1 <= m1 + 'd30;
			'd4:		m1 <= m1 + 'd40;
			'd5:		m1 <= m1 + 'd50;
			'd6:		m1 <= m1 + 'd60;
			'd7:		m1 <= m1 + 'd70;
			'd8:		m1 <= m1 + 'd80;
			'd9:		m1 <= m1 + 'd90;
			default:	m1 <= m1;
		endcase
	end
	
	else if (ns == ST_PUTNUM && flag_m == 'd0)	begin
		case (num[2])
			'd1:		m1 <= (m1 + 'd100) + num[4];
			'd2:		m1 <= (m1 + 'd200) + num[4];
			'd3:		m1 <= (m1 + 'd300) + num[4];
			'd4:		m1 <= (m1 + 'd400) + num[4];
			'd5:		m1 <= (m1 + 'd500) + num[4];
			'd6:		m1 <= (m1 + 'd600) + num[4];
			'd7:		m1 <= (m1 + 'd700) + num[4];
			'd8:		m1 <= (m1 + 'd800) + num[4];
			'd9:		m1 <= (m1 + 'd900) + num[4];
			default:	m1 <= m1 + num[4];
		endcase
	end
	
	else if (ns == ST_PUTNUM && flag_m == 'd1)	begin
		case (num[3])
			'd1:		m1 <= (m1 + 'd100) + num[5];
			'd2:		m1 <= (m1 + 'd200) + num[5];
			'd3:		m1 <= (m1 + 'd300) + num[5];
			'd4:		m1 <= (m1 + 'd400) + num[5];
			'd5:		m1 <= (m1 + 'd500) + num[5];
			'd6:		m1 <= (m1 + 'd600) + num[5];
			'd7:		m1 <= (m1 + 'd700) + num[5];
			'd8:		m1 <= (m1 + 'd800) + num[5];
			'd9:		m1 <= (m1 + 'd900) + num[5];
			default:	m1 <= m1 + num[5];
		endcase
	end
	
	else
		m1 <= m1;
end


always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		m2 <= 'd0;
		
	else if (ns == ST_OUTPUT)
		m2 <= 'd0;
		
	else if (ns == ST_INPUT && counter == 'd1)	begin
		case (in)
			'd1:		m2 <= m2 + 'd10;
			'd2:		m2 <= m2 + 'd20;
			'd3:		m2 <= m2 + 'd30;
			'd4:		m2 <= m2 + 'd40;
			'd5:		m2 <= m2 + 'd50;
			'd6:		m2 <= m2 + 'd60;
			'd7:		m2 <= m2 + 'd70;
			'd8:		m2 <= m2 + 'd80;
			'd9:		m2 <= m2 + 'd90;
			default:	m2 <= m2;
		endcase
	end
	
	else if (ns == ST_PUTNUM && flag_m == 'd1)	begin
		case (num[2])
			'd1:		m2 <= (m2 + 'd100) + num[4];
			'd2:		m2 <= (m2 + 'd200) + num[4];
			'd3:		m2 <= (m2 + 'd300) + num[4];
			'd4:		m2 <= (m2 + 'd400) + num[4];
			'd5:		m2 <= (m2 + 'd500) + num[4];
			'd6:		m2 <= (m2 + 'd600) + num[4];
			'd7:		m2 <= (m2 + 'd700) + num[4];
			'd8:		m2 <= (m2 + 'd800) + num[4];
			'd9:		m2 <= (m2 + 'd900) + num[4];
			default:	m2 <= m2 + num[4];
		endcase
	end
	
	else if (ns == ST_PUTNUM && flag_m == 'd0)	begin
		case (num[3])
			'd1:		m2 <= (m2 + 'd100) + num[5];
			'd2:		m2 <= (m2 + 'd200) + num[5];
			'd3:		m2 <= (m2 + 'd300) + num[5];
			'd4:		m2 <= (m2 + 'd400) + num[5];
			'd5:		m2 <= (m2 + 'd500) + num[5];
			'd6:		m2 <= (m2 + 'd600) + num[5];
			'd7:		m2 <= (m2 + 'd700) + num[5];
			'd8:		m2 <= (m2 + 'd800) + num[5];
			'd9:		m2 <= (m2 + 'd900) + num[5];
			default:	m2 <= m2 + num[5];
		endcase
	end
	
	else
		m2 <= m2;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		n1 <= 'd0;
		
	else if (ns == ST_OUTPUT)
		n1 <= 'd0;
		
	else if (ns == ST_INPUT && counter == 'd0)	begin
		case (in)
			'd1:		n1 <= n1 + 'd10;
			'd2:		n1 <= n1 + 'd20;
			'd3:		n1 <= n1 + 'd30;
			'd4:		n1 <= n1 + 'd40;
			'd5:		n1 <= n1 + 'd50;
			'd6:		n1 <= n1 + 'd60;
			'd7:		n1 <= n1 + 'd70;
			'd8:		n1 <= n1 + 'd80;
			'd9:		n1 <= n1 + 'd90;
			default:	n1 <= n1;
		endcase
	end
	
	else if (ns == ST_PUTNUM && flag_m == 'd0)	begin
		case (num[2])
			'd1:		n1 <= (n1 + 'd100) + num[3];
			'd2:		n1 <= (n1 + 'd200) + num[3];
			'd3:		n1 <= (n1 + 'd300) + num[3];
			'd4:		n1 <= (n1 + 'd400) + num[3];
			'd5:		n1 <= (n1 + 'd500) + num[3];
			'd6:		n1 <= (n1 + 'd600) + num[3];
			'd7:		n1 <= (n1 + 'd700) + num[3];
			'd8:		n1 <= (n1 + 'd800) + num[3];
			'd9:		n1 <= (n1 + 'd900) + num[3];
			default:	n1 <= n1 + num[3];
		endcase
	end
	
	else if (ns == ST_PUTNUM && flag_m == 'd1)	begin
		case (num[4])
			'd1:		n1 <= (n1 + 'd100) + num[5];
			'd2:		n1 <= (n1 + 'd200) + num[5];
			'd3:		n1 <= (n1 + 'd300) + num[5];
			'd4:		n1 <= (n1 + 'd400) + num[5];
			'd5:		n1 <= (n1 + 'd500) + num[5];
			'd6:		n1 <= (n1 + 'd600) + num[5];
			'd7:		n1 <= (n1 + 'd700) + num[5];
			'd8:		n1 <= (n1 + 'd800) + num[5];
			'd9:		n1 <= (n1 + 'd900) + num[5];
			default:	n1 <= n1 + num[5];
		endcase
	end
	
	else
		n1 <= n1;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		n2 <= 'd0;
		
	else if (ns == ST_OUTPUT)
		n2 <= 'd0;
		
	else if (ns == ST_INPUT && counter == 'd1)	begin
		case (in)
			'd1:		n2 <= n2 + 'd10;
			'd2:		n2 <= n2 + 'd20;
			'd3:		n2 <= n2 + 'd30;
			'd4:		n2 <= n2 + 'd40;
			'd5:		n2 <= n2 + 'd50;
			'd6:		n2 <= n2 + 'd60;
			'd7:		n2 <= n2 + 'd70;
			'd8:		n2 <= n2 + 'd80;
			'd9:		n2 <= n2 + 'd90;
			default:	n2 <= n2;
		endcase
	end
	
	else if (ns == ST_PUTNUM && flag_m == 'd1)	begin
		case (num[2])
			'd1:		n2 <= (n2 + 'd100) + num[3];
			'd2:		n2 <= (n2 + 'd200) + num[3];
			'd3:		n2 <= (n2 + 'd300) + num[3];
			'd4:		n2 <= (n2 + 'd400) + num[3];
			'd5:		n2 <= (n2 + 'd500) + num[3];
			'd6:		n2 <= (n2 + 'd600) + num[3];
			'd7:		n2 <= (n2 + 'd700) + num[3];
			'd8:		n2 <= (n2 + 'd800) + num[3];
			'd9:		n2 <= (n2 + 'd900) + num[3];
			default:	n2 <= n2 + num[3];
		endcase
	end
	
	else if (ns == ST_PUTNUM && flag_m == 'd0)	begin
		case (num[4])
			'd1:		n2 <= (n2 + 'd100) + num[5];
			'd2:		n2 <= (n2 + 'd200) + num[5];
			'd3:		n2 <= (n2 + 'd300) + num[5];
			'd4:		n2 <= (n2 + 'd400) + num[5];
			'd5:		n2 <= (n2 + 'd500) + num[5];
			'd6:		n2 <= (n2 + 'd600) + num[5];
			'd7:		n2 <= (n2 + 'd700) + num[5];
			'd8:		n2 <= (n2 + 'd800) + num[5];
			'd9:		n2 <= (n2 + 'd900) + num[5];
			default:	n2 <= n2 + num[5];
		endcase
	end
	
	else
		n2 <= n2;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		flag_m <= 'd0;
	
	else if (ns == ST_INPUT && counter == 'd2)	begin
		if (m1 <= m2)
			flag_m <= 'd0;
			
		else
			flag_m <= 'd1;
	end
	
	else
		flag_m <= flag_m;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		p1 <= 'd0;
		
	else if (ns == ST_MUL)
		p1 <= m1 * m2;
		
	else
		p1 <= p1;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		p2 <= 'd0;
		
	else if (ns == ST_MUL)
		p2 <= n1 * n2;
		
	else
		p2 <= p2;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		product <= 'd0;
		
	else if (ns == ST_B2BCD)	begin
		if (p1 <= p2)
			product <= p1;
		else
			product <= p2;
	end
	
	else
		product <= product;
end



B2BCD_unit #(20, 7) M1 ( .binary_code(product),  .BCD_code(bcd_wire) );

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		bcd <= 'd0;
		
	else if (ns == ST_GETBCD)
		bcd <= bcd_wire;
		
	else
		bcd <= bcd;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		out_valid <= 'd0;
		
	else if (ns == ST_OUTPUT)
		out_valid <= 'd1;
		
	else
		out_valid <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		out <= 'd0;
		
	else if (ns == ST_OUTPUT)	begin
		case (counter)
			'd0:		out <= bcd[23:20];
			'd1:		out <= bcd[19:16];
			'd2:		out <= bcd[15:12];
			'd3:		out <= bcd[11:8];
			'd4:		out <= bcd[7:4];
			'd5:		out <= bcd[3:0];
			default:	out <= 'd0;
		endcase
	end
	
	else
		out <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		cs <= ST_IDLE;
	
	else
		cs <= ns;
end

always@ (*)	begin
	case (cs)
		ST_IDLE:	begin
			if (in_valid == 'd1)
				ns = ST_INPUT;
				
			else
				ns = ST_IDLE;
		end
		
		ST_INPUT:	begin
			if (counter == 'd6)
				ns = ST_SORT;
				
			else
				ns = ST_INPUT;
		end
		
		ST_SORT:	begin
			if (counter == 'd9)
				ns = ST_PUTNUM;
			else
				ns = ST_SORT;
		end
		
		ST_PUTNUM:	begin
			ns = ST_MUL;
		end
		
		ST_MUL:		begin
			ns = ST_B2BCD;
		end
		
		ST_B2BCD:	begin
			ns = ST_GETBCD;
		end
		
		ST_GETBCD:	begin
			ns = ST_OUTPUT;
		end
		
		ST_OUTPUT:	begin
			if (counter == 'd6)
				ns = ST_IDLE;
			else
				ns = ST_OUTPUT;
		end
		
		default:	begin
			ns = ST_IDLE;
		end
	endcase
end

endmodule



