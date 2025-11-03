//synopsys translate_off 
`include "/misc/RAID2/COURSE/iclab/iclab39/Lab05/EXERCISE/04_MEM/RA1SH.v"
//synopsys translate_on

module SRS (
	clk, 
	rst_n,
	in_valid, 
	in_data, 
	action, 
	out_valid, 
	out_data,
	out_action
);

input clk, rst_n, in_valid;
input [1:0] action; 
input [7:0] in_data; 

output reg out_valid, out_action; 
output reg [7:0] out_data;
/***************************************************/
parameter	ST_IDLE		=	'd0,
			ST_INPUT	=	'd1,
			ST_RESERVE	=	'd2,
			ST_CANCEL1	=	'd3,
			ST_CANCEL2	=	'd4,
			ST_CHECK	=	'd5,
			ST_ERASE	=	'd6,
			ST_OUTPUT1	=	'd7,
			ST_OUTPUT2	=	'd8,
			ST_OUTPUT3	=	'd9;
			
integer i;

reg CEN;
reg WEN;
reg [7:0] A;
reg [32:0] D;
reg OEN;


reg	[3:0]	cs, ns;

reg [8:0]	counter;

reg	[7:0]	data[4:0];
reg	[1:0]	mode;

wire	[32:0]	Q;

reg [0:0]	action_flag;

reg [255:0]	record;
/***************************************************/

RA1SH R1 ( .Q(Q), .CLK(clk), .CEN(CEN), .WEN(WEN), .A(A), .D(D), .OEN(OEN) );

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			data[i] <= 'd0;
	end

	else if (ns == ST_INPUT)	begin
		data[4] <= in_data;
		
		for (i = 3 ; i >= 0 ; i = i - 1)
			data[i] <= data[i+1];
	end
	
	else	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			data[i] <= data[i];
	end
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		counter <= 'd0;
	
	else if (ns == ST_INPUT || ns == ST_CANCEL1 || ns == ST_CHECK || ns == ST_OUTPUT2)
		counter <= counter + 'd1;
		
	else
		counter <= 'd0;
end


always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		mode <= 'd0;
	
	else if (ns == ST_INPUT && counter == 'd0)
		mode <= action;
		
	else
		mode <= mode;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		record <= 'd0;
	
	else if (ns == ST_RESERVE && record[data[4]] == 1'b0) ////////?excel
		record[data[4]] <= 1'b1;		//?????
		
	else if (ns == ST_CANCEL2 && Q == {data[0], data[1], data[2], data[3], 1'b0}) //????
		record[data[4]] <= 1'b0;
		
	else if (ns == ST_ERASE)
		record <= 'd0;
		
	else
		record <= record;
end









always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		out_valid <= 'd0;
		
	else if (ns == ST_OUTPUT1 || ns == ST_OUTPUT2 || ns == ST_OUTPUT3)
		out_valid <= 'd1;
		
	else
		out_valid <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		out_data <= 'd0;
		
	else if (ns == ST_OUTPUT2 && record[data[0]] == 1'b0)
		out_data <= 'd0;
	
	else if (ns == ST_OUTPUT2 && record[data[0]] == 1'b1)	begin // ?? 
		case (counter)
			'd7:		out_data <= Q[32:25];
			'd8:		out_data <= Q[24:17];
			'd9:		out_data <= Q[16:9];
			'd10:		out_data <= Q[8:1];
			default:	out_data <= 'd0;
		endcase
	end
		
	else
		out_data <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		out_action <= 'd0;
		
	else if (ns == ST_OUTPUT1)
		out_action <= action_flag;
		
	else if (ns == ST_OUTPUT2 || ns == ST_OUTPUT3)
		out_action <= 'd1;
		
	else
		out_action <= 'd0;
end







always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		CEN <= 'd1;
		
	else if (ns == ST_RESERVE && record[data[4]] == 1'b0)
		CEN <= 'd0;
		
	else if (ns == ST_CANCEL1 && record[data[4]] == 1'b1 && counter == 'd5)
		CEN <= 'd0;
		
	else if (ns == ST_CHECK)
		CEN <= 'd0;

	else
		CEN <= 'd1;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		WEN <= 'd1;
	
	else if (ns == ST_RESERVE && record[data[4]] == 1'b0)
		WEN <= 'd0;
		
	else if (ns == ST_CANCEL1 && record[data[4]] == 1'b1 && counter == 'd5)
		WEN <= 'd1;
		
	else if (ns == ST_CHECK)
		WEN <= 'd1;

	else
		WEN <= 'd1;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		OEN <= 'd1;

	else if (ns == ST_RESERVE && record[data[4]] == 1'b0)
		OEN <= 'd0;
		
	else if (ns == ST_CANCEL1 && record[data[4]] == 1'b1 && counter == 'd5)
		OEN <= 'd0;
		
	else if (ns == ST_CHECK)
		OEN <= 'd0;

	else
		OEN <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		A <= 'd0;

	else if (ns == ST_RESERVE && record[data[4]] == 1'b0)
		A <= data[4];
		
	else if (ns == ST_CANCEL1 && record[data[4]] == 1'b1 && counter == 'd5)
		A <= data[4]; 
		
	else if (ns == ST_CHECK)
		A <= data[0]; //????

	else
		A <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		D <= 'd0;
		
	else if (ns == ST_RESERVE && record[data[4]] == 1'b0)
		D <= {data[0], data[1], data[2], data[3], 1'b0};

	else
		D <= 'd0;
end





always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		action_flag <= 'd0;
		
	else if (ns == ST_RESERVE)	begin
		if (record[data[4]] == 1'b0)
			action_flag <= 'd1;
		
		else
			action_flag <= 'd0;
	end
	
	else if (ns == ST_CANCEL1)	begin
		if (record[data[4]] == 1'b1)
			action_flag <= 'd1;
		
		else
			action_flag <= 'd0;
	end
	
	else if (ns == ST_CANCEL2)	begin
		if (Q == {data[0], data[1], data[2], data[3], 1'b0})
			action_flag <= 'd1;
			
		else
			action_flag <= 'd0;
	end
	
	else
		action_flag <= action_flag;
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
			if (counter == 'd5)	begin
				case (mode)
					'd0:		ns = ST_RESERVE;
					'd1:		ns = ST_CANCEL1;
					'd2:		begin
						if (record[data[0]] == 1'b1)
							ns = ST_CHECK;
							
						else
							ns = ST_OUTPUT2;
					end
					'd3:		ns = ST_ERASE;
					default:	ns = ST_IDLE;
				endcase
			end
				
			else
				ns = ST_INPUT;
		end

		ST_RESERVE:	begin
			ns = ST_OUTPUT1;
		end
		
		ST_CANCEL1:	begin
			if (record[data[4]] == 1'b1)	begin
				if (counter == 'd7) // 為什麼要等到 counte = 'd7?
					ns = ST_CANCEL2;
				
				else
					ns = ST_CANCEL1;
			end
				
			else
				ns = ST_OUTPUT1;
		end
		
		ST_CANCEL2:	begin
			ns = ST_OUTPUT1;
		end
		
		ST_CHECK:	begin
			if (counter == 'd7)
				ns = ST_OUTPUT2;
				
			else
				ns = ST_CHECK;
		end
		
		ST_ERASE:	begin
			ns = ST_OUTPUT3;
		end
		
		ST_OUTPUT1:	begin
			ns = ST_IDLE;
		end
		
		ST_OUTPUT2:	begin
			if (record[data[0]] == 1'b0 && counter == 'd9)
				ns = ST_IDLE;
				
			else if (record[data[0]] == 1'b1 && counter == 'd11)
				ns = ST_IDLE;
				
			else
				ns = ST_OUTPUT2;
		end
		
		ST_OUTPUT3:	begin
			ns = ST_IDLE;
		end
		
		default:	begin
			ns = ST_IDLE;
		end
		
	endcase
end

endmodule
