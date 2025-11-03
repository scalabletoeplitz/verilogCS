module MS(
	rst_n , 
	clk , 
	maze ,
	in_valid ,
	mode ,
	out_valid,
	maze_not_valid,
	out_x, 
	out_y
);
	input rst_n, clk, maze ,in_valid , mode ;
	output reg out_valid;
	output reg maze_not_valid;
	output reg [3:0]out_x, out_y ;

	parameter	ST_IDLE				=	'd0,
				ST_INPUT			=	'd1,
				ST_GETADJACENT		=	'd2,
				ST_DFS_1			=	'd3,
				ST_BFS_1			=	'd4,
				ST_BFS_2			=	'd5,
				ST_BFS_3			=	'd6,
				ST_BFS_4			=	'd7,
				ST_BFS_5			=	'd8,
				ST_BAD_OUTPUT		=	'd9,
				ST_DFS_OUTPUT		=	'd10,
				ST_BFS_OUTPUT_1		=	'd11,
				ST_BFS_OUTPUT_2		=	'd12;
				
	reg	[2:0]	mz[224:0];
	reg [0:0]	mod;
	
	reg	[3:0]	cs, ns;
	
	reg [7:0]	counter;
	
	reg [296:0]	bucket; // ?
	
	reg [10:0]	index; // ?
	
	reg [7:0]	position;
	reg	[2:0]	up, down, left, right; // 為何要3個bit?
	
	integer i;
	

	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)	begin
			for (i = 0 ; i <= 224 ; i = i + 1) begin mz[i] <= 'd0; end
		end
		
		else if (ns == ST_INPUT)	begin
			mz[224] <= maze;
			for (i = 223 ; i >= 0 ; i = i - 1)	begin mz[i] <= mz[i+1];	end
		end
		
		else if (ns == ST_GETADJACENT)	begin
			mz[16] <= 3'b001;
		end
		
		else if (ns == ST_DFS_1)	begin
			if (right == 3'b000)		mz[position + 'd1]  <= 3'b001;
			else if (down == 3'b000)	mz[position + 'd15] <= 3'b001;
			else if (left == 3'b000)	mz[position - 'd1]  <= 3'b001;
			else if (up == 3'b000)		mz[position - 'd15] <= 3'b001;
			else						mz[0] 				<= mz[0];
		end
		
		else if (ns == ST_BFS_1 && right[0:0] == 1'b0)	mz[position + 'd1]	<= 3'b111; // 11: 從左邊來的, LSB的1代表走過變成牆壁
		
		else if (ns == ST_BFS_2 && down[0:0] == 1'b0)	mz[position + 'd15]	<= 3'b001; // 00: 從上邊來的, LSB的1代表走過變成牆壁 自己定義就可以了
		
		else if (ns == ST_BFS_3 && left[0:0] == 1'b0)	mz[position - 'd1]	<= 3'b011;

		else if (ns == ST_BFS_4 && up[0:0] == 1'b0)		mz[position - 'd15]	<= 3'b101;

		else											mz[0] <= mz[0];

	end
	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)									mod <= 'd0;
		else if (ns == ST_INPUT && counter == 'd0)	mod <= mode;
		else 										mod <= mod;
	end
	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)					counter <= 'd0;
		else if (ns == ST_INPUT)	counter <= counter + 'd1;
		else						counter <= 'd0;
	end
	
	
	
	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)						bucket <= 'b0;
		else if (ns == ST_IDLE)			bucket <= 'b0;
		
		else if (ns == ST_INPUT && counter == 'd224)	begin
			if (mod == 'd0)	bucket[7:0] <= 8'b00010001;
			else			bucket[7:0] <= 8'b00010000;
		end
			
		else if (ns == ST_DFS_1)	begin
			if (right == 3'b000)	begin
				bucket[296:8] <= bucket[288:0];		  //?
				bucket[7:4] <= bucket[7:4] + 4'b0001; //?
			end
			else if (down == 3'b000)	begin
				bucket[296:8] <= bucket[288:0];
				bucket[3:0] <= bucket[3:0] + 4'b0001;
			end
			else if (left == 3'b000)	begin
				bucket[296:8] <= bucket[288:0];
				bucket[7:4] <= bucket[7:4] - 4'b0001;
			end
			else if (up == 3'b000)	begin
				bucket[296:8] <= bucket[288:0];
				bucket[3:0] <= bucket[3:0] - 4'b0001;
			end
			else	begin
				bucket <= (bucket >> 8);
			end
		end
		
		else if (ns == ST_BFS_1 && right[0:0] == 1'b0)
			bucket <= {bucket[288:0],(position + 1'b1)}; // [288:0]:position+1
		
		else if (ns == ST_BFS_2 && down[0:0] == 1'b0)
			bucket <= {bucket[288:0],(position + 4'b1111)};
		
		else if (ns == ST_BFS_3 && left[0:0] == 1'b0)
			bucket <= {bucket[288:0],(position - 1'b1)};

		else if (ns == ST_BFS_4 && up[0:0] == 1'b0)
			bucket <= {bucket[288:0],(position - 4'b1111)};
		
		else if (ns == ST_DFS_OUTPUT)	bucket <= (bucket >> 8);
		else							bucket <= bucket;
	end

/*
	DFS OUTPUT
	0111 0100   0001 0100   0001 1100   0010 0010    output = 0010 0010
										^^^^ ^^^^ goal
	0000 0000   0111 0100   0001 0100   0001 1100    output = 0001 1100 
	0000 0000   0000 0000   0111 0100   0001 0100    output = 0001 0100
	0000 0000   0000 0000   0000 0000   0111 0100    output = 0111 0100
	0000 0000   0000 0000   0000 0000   0000 0000

	196 = 13*13 (maze裡都是0, 都可以走的話), BFS需要196*4 bits

	297 bits
	00000000 00000000 00000000 00000000  index = 0
	00000000 00000000 00000000 00010001  x = 1 y = 1 index = 8
	00000000 00000000 00010001 00100010  x = 2 y = 2 index = 16
	00000000 00010001 00100010 01000101  x = 4 y = 5
													[index:index-8]
	                  ^
	
	idle
	                               98   7654 3210
	0000 0000   0000 0000   0000 0000   0000 0000 index = 7
                                        ^

	input (BFS)
	0000 0000   0000 0000   0000 0000   0001 0000 index = 7 x = 1 y = 0
	                                    ^

	BFS
	1 round   0000 0000   0000 0000   0000 0000   0001 0001 index = 7 x = 1 y = 1
	                                              ^

	index = 0, 7, 15, 23, 31, 39 ... = 8 * n - 1
*/

	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)										index <= 'd0;
		else if (ns == ST_IDLE)							index <= 'd7;
		else if (ns == ST_GETADJACENT)					index <= index - 'd8;
		else if (ns == ST_BFS_1 && right[0:0] == 1'b0)	index <= index + 'd8;
		else if (ns == ST_BFS_2 && down[0:0] == 1'b0)	index <= index + 'd8;
		else if (ns == ST_BFS_3 && left[0:0] == 1'b0)	index <= index + 'd8;
		else if (ns == ST_BFS_4 && up[0:0] == 1'b0)		index <= index + 'd8;
		else if (ns == ST_BFS_OUTPUT_1)					index <= 'd208;
		
		else if (ns == ST_BFS_OUTPUT_2)	begin
			if 		(mz[index][2:1] == 2'b00)	index <= index - 4'b1111;
			else if (mz[index][2:1] == 2'b01)	index <= index + 1'b1;
			else if (mz[index][2:1] == 2'b10)	index <= index + 4'b1111;
			else								index <= index - 1'b1;
		end
		
		else											index <= index;
	end
	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)										position <= 'd0;
		else if (ns == ST_INPUT && counter == 'd224)	position <= 'd16;
		
		else if (ns == ST_DFS_1)	begin
			if 		(right[0:0] == 1'b0)	position <= position + 'd1;
			else if (down[0:0]  == 1'b0)	position <= position + 'd15;
			else if (left[0:0]  == 1'b0)	position <= position - 'd1;
			else if (up[0:0]    == 1'b0)	position <= position - 'd15;
			else							position <= (bucket[11:8] << 4) - bucket[11:8] + bucket[15:12];
		end
/*
BFS max index = 13 * 13 * 8 = 1352     bucket[10000:0]

		bucket data order        bucket[31:0]
index	                               98   7654 3210 
		0000 0000   0000 0000   0000 0000   0000 0000   index = 7
		                                	^
		0000 0000   0000 0000   0000 0000   0001 0010  x = 1 y = 2 index = 7
		                                    ^       
		0000 0000   0000 0000   0001 0010   0011 0100  x = 3 y = 4 index = 15   <---
		                        ^    
								.
								.
								.
        xxxx xxxx   xxxx xxxx   xxxx xxxx   xxxx xxxx  index = 1352     
		
		x = 10 y = 8
		1010 1000   ->    1D array index (0~224)
		8 << 4 bit = 8 * 16 = 128
		128 - 8 = 120
		120 + 10 = 130

		y << 4 - y + x    =   y * 16 - y + x   =  y * 15 + x  =>  8 * 15 + 10 = 120 + 10 = 130

		[10-:2] == [10:10-2]
		[10+:2] == [10:10+2]

		!!! incorrect !!! index = 0, 8, 16, 24, 32...
	    !!!!!!!!! CORRECT !!!!!!!!!!!!   index = 0, 7, 15, 23, 31, 39 ... = 8 * n - 1

		16 15 14 13    12 11 10 9    =>  8 bits
*/
		else if (ns == ST_BFS_5)						position <= bucket[index-:4'b1000];  [15:8]
		else if (ns == ST_BFS_OUTPUT_1)					position <= 8'b11011101;
		
		else if (ns == ST_BFS_OUTPUT_2)	begin
			case (mz[index][2:1])
				2'b00:		position[3:0] <= position[3:0] - 1'b1;
				2'b01:		position[7:4] <= position[7:4] + 1'b1;
				2'b10:		position[3:0] <= position[3:0] + 1'b1;
				default:	position[7:4] <= position[7:4] - 1'b1;
			endcase
		end
		
		else											position <= position;
	end
	
	
	
	
	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)						up <= 'd0;
		else if (ns == ST_GETADJACENT)	up <= mz[position - 'd15];
		else							up <= up;
	end
	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)						down <= 'd0;
		else if (ns == ST_GETADJACENT)	down <= mz[position + 'd15];
		else							down <= down;
	end
	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)						left <= 'd0;
		else if (ns == ST_GETADJACENT)	left <= mz[position - 'd1];
		else							left <= left;
	end
	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)						right <= 'd0;
		else if (ns == ST_GETADJACENT)	right <= mz[position + 'd1];
		else							right <= right;
	end
	
	
	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)																		out_valid <= 'd0;
		else if (ns == ST_BAD_OUTPUT || ns == ST_DFS_OUTPUT || ns == ST_BFS_OUTPUT_2)	out_valid <= 'd1;
		else 																			out_valid <= 'd0;
	end
	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)						maze_not_valid <= 'd0;
		else if (ns == ST_BAD_OUTPUT)	maze_not_valid <= 'd1;
		else							maze_not_valid <= 'd0;
	end
	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)						out_x <= 'd0;
		else if (ns == ST_DFS_OUTPUT)	out_x <= bucket[7:4];
		else if (ns == ST_BFS_OUTPUT_2)	out_x <= position[7:4];
		else							out_x <= 'd0;
	end
	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)						out_y <= 'd0;
		else if (ns == ST_DFS_OUTPUT)	out_y <= bucket[3:0];
		else if (ns == ST_BFS_OUTPUT_2)	out_y <= position[3:0];
		else							out_y <= 'd0;
	end
	
	
	
	
	
	always@ (posedge clk or negedge rst_n)	begin
		if (!rst_n)	cs <= ST_IDLE;
		else		cs <= ns;
	end
	
	always@ (*)	begin
		case (cs)
			ST_IDLE:	begin
				if (in_valid == 'd1)	ns = ST_INPUT;
				else					ns = ST_IDLE;
			end
			
			ST_INPUT:	begin
				if (counter == 'd225)	begin
					if (mz[16] == 3'b001 || mz[208] == 3'b001)	ns = ST_BAD_OUTPUT;
					else										ns = ST_GETADJACENT;
				end
				
				else	begin
					ns = ST_INPUT;
				end
			end
			
			ST_GETADJACENT:	begin
				if (mod == 'd0)		ns = ST_DFS_1;
				else				ns = ST_BFS_1;
			end
			
			ST_DFS_1:	begin
				if (bucket[7:0] == 8'b11011101)		ns = ST_DFS_OUTPUT;
				else if (bucket == 'd0)				ns = ST_BAD_OUTPUT;
				else								ns = ST_GETADJACENT;
			end
			
			ST_BFS_1:	begin
				ns = ST_BFS_2;
			end
			
			ST_BFS_2:	begin
				ns = ST_BFS_3;
			end
			
			ST_BFS_3:	begin
				ns = ST_BFS_4;
			end
			
			ST_BFS_4:	begin
				if (mz[208][0:0] == 1'b1)			ns = ST_BFS_OUTPUT_1;
				else if (index == 11'b11111111111)	ns = ST_BAD_OUTPUT;
				else								ns = ST_BFS_5;
			end

			ST_BFS_5:	begin
				ns = ST_GETADJACENT;
			end
			
			ST_BAD_OUTPUT:	begin
				ns = ST_IDLE;
			end
			
			ST_DFS_OUTPUT:	begin
				if (bucket == 'd0)	ns = ST_IDLE;
				else				ns = ST_DFS_OUTPUT;
			end
			
			ST_BFS_OUTPUT_1:	begin
				ns = ST_BFS_OUTPUT_2;
			end
			
			ST_BFS_OUTPUT_2:	begin
				if (position == 8'b00010000)	ns = ST_IDLE;
				else							ns = ST_BFS_OUTPUT_2;
			end
			
			default:	begin
				ns = ST_IDLE;
			end
		endcase
	end
endmodule 
