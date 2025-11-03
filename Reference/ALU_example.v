//synopsys translate_off 
`include "DW_sqrt.v"
`include "DW_sqrt_pipe.v"
`include "DW_div.v"
`include "DW_div_pipe.v"
//synopsys translate_on

module ALU(
  // Input signals
  clk,
  rst_n,
  in_valid,
  mode,
  in_number1,
  in_number2,
  in_number3,
  in_number4,
  in_number5,
  // Output signals
  out_valid,
  out_number
);
//---------------------------------------------------------------------
//   INPUT AND OUTPUT DECLARATION                         
//---------------------------------------------------------------------
input 				        clk, rst_n, in_valid;
input		        [1:0]   mode;
input signed		[4:0]   in_number1, in_number2, in_number3, in_number4, in_number5;
output reg			        out_valid;
output reg	signed  [9:0]	out_number;
//---------------------------------------------------------------------
//   WIRE AND REG DECLARATION                             
//---------------------------------------------------------------------
reg	signed	[4:0]	pipe_in_num[4:0];
reg [2:0]	pipe_in_mode;

reg	signed	[4:0]	pipe_sort1_num[4:0];
reg [2:0]	pipe_sort1_mode;

reg	signed	[4:0]	pipe_sort2_num[4:0];
reg [2:0]	pipe_sort2_mode;

reg	signed	[4:0]	pipe_sort3_num[4:0];
reg [2:0]	pipe_sort3_mode;

reg	signed	[4:0]	pipe_sort4_num[4:0];
reg [2:0]	pipe_sort4_mode;

reg	signed	[19:0]	pipe_sort5_num[4:0];
reg [2:0]	pipe_sort5_mode;

reg	signed	[19:0]	pipe_exe1_num[4:0];
reg [2:0]	pipe_exe1_mode;
reg [0:0]	pipe_exe1_n;

reg	signed	[19:0]	pipe_exe2_num[4:0];
reg [2:0]	pipe_exe2_mode;
reg [0:0]	pipe_exe2_n;

reg	signed	[19:0]	pipe_exe3_result;
reg [2:0]	pipe_exe3_mode;
reg [0:0]	pipe_exe3_n;

reg	signed	[19:0]	pipe_exe4_result;
reg [2:0]	pipe_exe4_mode;
reg [0:0]	pipe_exe4_n;

reg	signed	[19:0]	pipe_exe5_result;
reg [2:0]	pipe_exe5_mode;
reg [0:0]	pipe_exe5_n;

reg	signed	[19:0]	pipe_exe6_result;
reg [2:0]	pipe_exe6_mode;
reg [0:0]	pipe_exe6_n;

reg	signed	[19:0]	pipe_exe7_result;
reg [2:0]	pipe_exe7_mode;
reg [0:0]	pipe_exe7_n;

reg	signed	[19:0]	pipe_exe8_result;
reg [2:0]	pipe_exe8_mode;
reg [0:0]	pipe_exe8_n;

reg	signed	[9:0]	pipe_exe9_result;
reg [2:0]	pipe_exe9_mode;
reg [0:0]	pipe_exe9_n;




reg [0:0]	flag_sort1, flag_sort2, flag_sort3, flag_sort4, flag_sort5,
			flag_exe1, flag_exe2, flag_exe3, flag_exe4, flag_exe5, flag_exe6, flag_exe7, flag_exe8, flag_exe9,
			flag_out;
			
wire signed	[11:0]	quotient;
wire signed	[4:0]	remainder;
wire	[0:0]	divide_by_0;

reg signed	[11:0]	q;
reg signed	[4:0]	r;
reg	[0:0]	d;


wire signed [9:0] temp;
			
integer i;

//---------------------------------------------------------------------
//   Finite-State Machine                                          
//---------------------------------------------------------------------

/* input */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_in_num[i] <= 'd0;
	end
		
	else if (in_valid == 'd1)	begin
		pipe_in_num[0] <= in_number1;
		pipe_in_num[1] <= in_number2;
		pipe_in_num[2] <= in_number3;
		pipe_in_num[3] <= in_number4;
		pipe_in_num[4] <= in_number5;
	end
	
	else	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_in_num[i] <= 'd0;
	end
end

/* sort1 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_sort1_num[i] <= 'd0;
	end

	else if (flag_sort1 == 'd1)	begin
		if (pipe_in_num[0] > pipe_in_num[1])	begin
			pipe_sort1_num[0] <= pipe_in_num[0];
			pipe_sort1_num[1] <= pipe_in_num[1];
		end
		else	begin
			pipe_sort1_num[0] <= pipe_in_num[1];
			pipe_sort1_num[1] <= pipe_in_num[0];
		end
		
		if (pipe_in_num[2] > pipe_in_num[3])	begin
			pipe_sort1_num[2] <= pipe_in_num[2];
			pipe_sort1_num[3] <= pipe_in_num[3];
		end
		else	begin
			pipe_sort1_num[2] <= pipe_in_num[3];
			pipe_sort1_num[3] <= pipe_in_num[2];
		end
		
		pipe_sort1_num[4] <= pipe_in_num[4];
	end
	
	else	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_sort1_num[i] <= 'd0;
	end
end

/* sort2 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_sort2_num[i] <= 'd0;
	end

	else if (flag_sort2 == 'd1)	begin
		if (pipe_sort1_num[0] >= pipe_sort1_num[2] && pipe_sort1_num[0] >= pipe_sort1_num[4])	begin
			pipe_sort2_num[0] <= pipe_sort1_num[0];
			pipe_sort2_num[2] <= pipe_sort1_num[2];
			pipe_sort2_num[4] <= pipe_sort1_num[4];
		end
		else if (pipe_sort1_num[2] >= pipe_sort1_num[0] && pipe_sort1_num[2] >= pipe_sort1_num[4])	begin
			pipe_sort2_num[0] <= pipe_sort1_num[2];
			pipe_sort2_num[2] <= pipe_sort1_num[0];
			pipe_sort2_num[4] <= pipe_sort1_num[4];
		end
		else	begin
			pipe_sort2_num[0] <= pipe_sort1_num[4];
			pipe_sort2_num[2] <= pipe_sort1_num[2];
			pipe_sort2_num[4] <= pipe_sort1_num[0];
		end
		
		pipe_sort2_num[1] <= pipe_sort1_num[1];
		pipe_sort2_num[3] <= pipe_sort1_num[3];
	end
	
	else	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_sort2_num[i] <= 'd0;
	end
end

/* sort3 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_sort3_num[i] <= 'd0;
	end

	else if (flag_sort3 == 'd1)	begin
		if (pipe_sort2_num[1] > pipe_sort2_num[2])	begin
			pipe_sort3_num[1] <= pipe_sort2_num[1];
			pipe_sort3_num[2] <= pipe_sort2_num[2];
		end
		else	begin
			pipe_sort3_num[1] <= pipe_sort2_num[2];
			pipe_sort3_num[2] <= pipe_sort2_num[1];
		end
		
		if (pipe_sort2_num[3] > pipe_sort2_num[4])	begin
			pipe_sort3_num[3] <= pipe_sort2_num[3];
			pipe_sort3_num[4] <= pipe_sort2_num[4];
		end
		else	begin
			pipe_sort3_num[3] <= pipe_sort2_num[4];
			pipe_sort3_num[4] <= pipe_sort2_num[3];
		end
		
		pipe_sort3_num[0] <= pipe_sort2_num[0];
	end
	
	else	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_sort3_num[i] <= 'd0;
	end
end

/* sort4 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_sort4_num[i] <= 'd0;
	end

	else if (flag_sort4 == 'd1)	begin
		if (pipe_sort3_num[1] > pipe_sort3_num[3])	begin
			pipe_sort4_num[1] <= pipe_sort3_num[1];
			pipe_sort4_num[3] <= pipe_sort3_num[3];
		end
		else	begin
			pipe_sort4_num[1] <= pipe_sort3_num[3];
			pipe_sort4_num[3] <= pipe_sort3_num[1];
		end
		
		if (pipe_sort3_num[2] > pipe_sort3_num[4])	begin
			pipe_sort4_num[2] <= pipe_sort3_num[2];
			pipe_sort4_num[4] <= pipe_sort3_num[4];
		end
		else	begin
			pipe_sort4_num[2] <= pipe_sort3_num[4];
			pipe_sort4_num[4] <= pipe_sort3_num[2];
		end
		
		pipe_sort4_num[0] <= pipe_sort3_num[0];
	end
	
	else	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_sort4_num[i] <= 'd0;
	end
end

/* sort5 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_sort5_num[i] <= 'd0;
	end

	else if (flag_sort5 == 'd1)	begin
		if (pipe_sort4_num[2] > pipe_sort4_num[3])	begin
			pipe_sort5_num[2] <= pipe_sort4_num[2];
			pipe_sort5_num[3] <= pipe_sort4_num[3];
		end
		else	begin
			pipe_sort5_num[2] <= pipe_sort4_num[3];
			pipe_sort5_num[3] <= pipe_sort4_num[2];
		end
		
		pipe_sort5_num[0] <= pipe_sort4_num[0];
		pipe_sort5_num[1] <= pipe_sort4_num[1];
		pipe_sort5_num[4] <= pipe_sort4_num[4];
	end
	
	else	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_sort5_num[i] <= 'd0;
	end
end

/* exe1 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_exe1_num[i] <= 'd0;
	end

	else if (flag_exe1 == 'd1)	begin
		case (pipe_sort5_mode)
			'd0:	begin
				pipe_exe1_num[0] <= pipe_sort5_num[0];
				pipe_exe1_num[1] <= 'd0;
				pipe_exe1_num[2] <= pipe_sort5_num[2];
				pipe_exe1_num[3] <= 'd0;
				pipe_exe1_num[4] <= pipe_sort5_num[4];
			end
			
			'd1:	begin
				for (i = 0 ; i <= 4 ; i = i + 1)
					pipe_exe1_num[i] <= pipe_sort5_num[i] * pipe_sort5_num[i];
			end
			
			'd2:	begin
				pipe_exe1_num[0] <= pipe_sort5_num[0] * pipe_sort5_num[0];
				pipe_exe1_num[1] <= 'd0;
				pipe_exe1_num[2] <= 'd0;
				pipe_exe1_num[3] <= 'd0;
				pipe_exe1_num[4] <= pipe_sort5_num[4] * pipe_sort5_num[4];
			end
			
			'd3:	begin
				pipe_exe1_num[0] <= 'd0;
				
				if (pipe_sort5_num[1][19] == 1'b1)
					pipe_exe1_num[1] <= (((~pipe_sort5_num[1]) + 'd1) << 7);
				else
					pipe_exe1_num[1] <= (pipe_sort5_num[1] << 7);
					
				pipe_exe1_num[2] <= 'd0;
				
				if (pipe_sort5_num[3][19] == 1'b1)
					pipe_exe1_num[3] <= ((~pipe_sort5_num[3]) + 'd1);
				else
					pipe_exe1_num[3] <= pipe_sort5_num[3];
					
				pipe_exe1_num[4] <= 'd0;
			end
			
			default:	begin
				for (i = 0 ; i <= 4 ; i = i + 1)
					pipe_exe1_num[i] <= 'd0;
			end
		endcase
	end
	
	else	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_exe1_num[i] <= 'd0;
	end
end

/* exe2 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_exe2_num[i] <= 'd0;
	end

	else if (flag_exe2 == 'd1)	begin
		case (pipe_exe1_mode)
			'd0:	begin
				pipe_exe2_num[0] <= pipe_exe1_num[0];
				pipe_exe2_num[1] <= 'd0;
				pipe_exe2_num[2] <= pipe_exe1_num[2];
				pipe_exe2_num[3] <= 'd0;
				pipe_exe2_num[4] <= pipe_exe1_num[4];
			end
			
			'd1:	begin
				for (i = 0 ; i <= 4 ; i = i + 1)
					pipe_exe2_num[i] <= pipe_exe1_num[i];
			end
			
			'd2:	begin
				pipe_exe2_num[0] <= pipe_exe1_num[0] * pipe_exe1_num[0];
				pipe_exe2_num[1] <= 'd0;
				pipe_exe2_num[2] <= 'd0;
				pipe_exe2_num[3] <= 'd0;
				pipe_exe2_num[4] <= pipe_exe1_num[4] * pipe_exe1_num[4];
			end
			
			'd3:	begin
				pipe_exe2_num[0] <= 'd0;
				pipe_exe2_num[1] <= pipe_exe1_num[1];
				pipe_exe2_num[2] <= 'd0;
				pipe_exe2_num[3] <= pipe_exe1_num[3];
				pipe_exe2_num[4] <= 'd0;
			end
			
			default:	begin
				for (i = 0 ; i <= 4 ; i = i + 1)
					pipe_exe2_num[i] <= 'd0;
			end
		endcase
	end
	
	else	begin
		for (i = 0 ; i <= 4 ; i = i + 1)
			pipe_exe2_num[i] <= 'd0;
	end
end

DW_div_pipe #(12, 5, 0, 1, 6, 0, 1) D1 ( .clk(clk), .rst_n(rst_n), .en(in_valid),
										 .a(pipe_exe1_num[1][11:0]), .b(pipe_exe1_num[3][4:0]),
										 .quotient(quotient), .remainder(remainder),
										 .divide_by_0(divide_by_0) );

/* exe3 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		pipe_exe3_result <= 'd0;
	end

	else if (flag_exe3 == 'd1)	begin
		case (pipe_exe2_mode)
			'd0:	begin
				pipe_exe3_result <= (pipe_exe2_num[0] + pipe_exe2_num[2]) + pipe_exe2_num[4];
			end
			
			'd1:	begin
				pipe_exe3_result <= (((pipe_exe2_num[0] + pipe_exe2_num[1]) + (pipe_exe2_num[2] + pipe_exe2_num[3])) + pipe_exe2_num[4]);
			end
			
			'd2:	begin
				pipe_exe3_result <= pipe_exe2_num[0] - pipe_exe2_num[4];
			end
			
			'd3:	begin
				pipe_exe3_result <= 'd0;
			end
			
			default:	begin
				pipe_exe3_result <= 'd0;
			end
		endcase
	end
	
	else	begin
		pipe_exe3_result <= 'd0;
	end
end

DW_sqrt_pipe #(20, 1, 6, 0, 1) S1 ( .clk(clk), .rst_n(rst_n), .en(in_valid), .a(pipe_exe3_result), .root(temp) );

/* exe4 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		pipe_exe4_result <= 'd0;
	end

	else if (flag_exe4 == 'd1)	begin
		case (pipe_exe3_mode)
			'd0:	begin
				pipe_exe4_result <= pipe_exe3_result;
			end
			
			'd1, 'd2, 'd3:	begin
				pipe_exe4_result <= 'd0;
			end
			
			default:	begin
				pipe_exe4_result <= 'd0;
			end
		endcase
	end
	
	else	begin
		pipe_exe4_result <= 'd0;
	end
end

/* exe5 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		pipe_exe5_result <= 'd0;
	end

	else if (flag_exe5 == 'd1)	begin
		case (pipe_exe4_mode)
			'd0:	begin
				pipe_exe5_result <= pipe_exe4_result;
			end
			
			'd1, 'd2, 'd3:	begin
				pipe_exe5_result <= 'd0;
			end
			
			default:	begin
				pipe_exe5_result <= 'd0;
			end
		endcase
	end
	
	else	begin
		pipe_exe5_result <= 'd0;
	end
end

/* exe6 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		pipe_exe6_result <= 'd0;
	end

	else if (flag_exe6 == 'd1)	begin
		case (pipe_exe5_mode)
			'd0:	begin
				pipe_exe6_result <= pipe_exe5_result;
			end
			
			'd1, 'd2, 'd3:	begin
				pipe_exe6_result <= 'd0;
			end
			
			default:	begin
				pipe_exe6_result <= 'd0;
			end
		endcase
	end
	
	else	begin
		pipe_exe6_result <= 'd0;
	end
end

/* exe7 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		pipe_exe7_result <= 'd0;
	end

	else if (flag_exe7 == 'd1)	begin
		case (pipe_exe6_mode)
			'd0:	begin
				pipe_exe7_result <= pipe_exe6_result;
			end
			
			'd1, 'd2:	begin
				pipe_exe7_result <= 'd0;
			end
			
			'd3:	begin
				pipe_exe7_result <= quotient;
			end
			
			default:	begin
				pipe_exe7_result <= 'd0;
			end
		endcase
	end
	
	else	begin
		pipe_exe7_result <= remainder;
	end
end

/* exe8 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		pipe_exe8_result <= 'd0;
	end

	else if (flag_exe8 == 'd1)	begin
		case (pipe_exe7_mode)
			'd0:	begin
				pipe_exe8_result <= pipe_exe7_result;
			end
			
			'd1:	begin
				pipe_exe8_result <= 'd0;
			end
			
			'd2:	begin
				pipe_exe8_result <= 'd0;
			end
			
			'd3:	begin
				pipe_exe8_result <= ((pipe_exe7_result >>> 6) + 'd1);
			end
			
			default:	begin
				pipe_exe8_result <= 'd0;
			end
		endcase
	end
	
	else	begin
		pipe_exe8_result <= divide_by_0;
	end
end

/* exe9 */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		pipe_exe9_result <= 'd0;
	end

	else if (flag_exe9 == 'd1)	begin
		case (pipe_exe8_mode)
			'd0:	begin
				pipe_exe9_result <= pipe_exe8_result;
			end
			
			'd1:	begin
				pipe_exe9_result <= temp;
			end
			
			'd2:	begin
				pipe_exe9_result <= temp;
			end
			
			'd3:	begin
				if (pipe_exe8_n == 'd1)
					pipe_exe9_result <= (((~(pipe_exe8_result >>> 1)) + 'd1));
					
				else
					pipe_exe9_result <= (pipe_exe8_result >>> 1);
			end
			
			default:	begin
				pipe_exe9_result <= 'd0;
			end
		endcase
	end
	
	else	begin
		pipe_exe9_result <= 'd0;
	end
end

/* output */
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		out_valid <= 'd0;

	else if (flag_out == 'd1)
		out_valid <= 'd1;
	
	else
		out_valid <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		out_number <= 'd0;

	else if (flag_out == 'd1)
		out_number <= pipe_exe9_result;
	
	else
		out_number <= 'd0;
end











always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_in_mode <= 'd0;
		
	else if (in_valid == 'd1)	
		pipe_in_mode <= mode;
		
	else
		pipe_in_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_sort1_mode <= 'd0;
		
	else if (flag_sort1 == 'd1)	
		pipe_sort1_mode <= pipe_in_mode;
		
	else
		pipe_sort1_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_sort2_mode <= 'd0;
		
	else if (flag_sort2 == 'd1)	
		pipe_sort2_mode <= pipe_sort1_mode;
		
	else
		pipe_sort2_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_sort3_mode <= 'd0;
		
	else if (flag_sort3 == 'd1)	
		pipe_sort3_mode <= pipe_sort2_mode;
		
	else
		pipe_sort3_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_sort4_mode <= 'd0;
		
	else if (flag_sort4 == 'd1)	
		pipe_sort4_mode <= pipe_sort3_mode;
		
	else
		pipe_sort4_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_sort5_mode <= 'd0;
		
	else if (flag_sort5 == 'd1)	
		pipe_sort5_mode <= pipe_sort4_mode;
		
	else
		pipe_sort5_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe1_mode <= 'd0;
		
	else if (flag_exe1 == 'd1)	
		pipe_exe1_mode <= pipe_sort5_mode;
		
	else
		pipe_exe1_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe2_mode <= 'd0;
		
	else if (flag_exe2 == 'd1)	
		pipe_exe2_mode <= pipe_exe1_mode;
		
	else
		pipe_exe2_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe3_mode <= 'd0;
		
	else if (flag_exe3 == 'd1)	
		pipe_exe3_mode <= pipe_exe2_mode;
		
	else
		pipe_exe3_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe4_mode <= 'd0;
		
	else if (flag_exe4 == 'd1)	
		pipe_exe4_mode <= pipe_exe3_mode;
		
	else
		pipe_exe4_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe5_mode <= 'd0;
		
	else if (flag_exe5 == 'd1)	
		pipe_exe5_mode <= pipe_exe4_mode;
		
	else
		pipe_exe5_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe6_mode <= 'd0;
		
	else if (flag_exe6 == 'd1)	
		pipe_exe6_mode <= pipe_exe5_mode;
		
	else
		pipe_exe6_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe7_mode <= 'd0;
		
	else if (flag_exe7 == 'd1)	
		pipe_exe7_mode <= pipe_exe6_mode;
		
	else
		pipe_exe7_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe8_mode <= 'd0;
		
	else if (flag_exe8 == 'd1)	
		pipe_exe8_mode <= pipe_exe7_mode;
		
	else
		pipe_exe8_mode <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe9_mode <= 'd0;
		
	else if (flag_exe9 == 'd1)	
		pipe_exe9_mode <= pipe_exe8_mode;
		
	else
		pipe_exe9_mode <= 'd0;
end








always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe1_n <= 'd0;
		
	else if (flag_exe1 == 'd1)	begin
		if (pipe_sort5_num[1][19] == 1'b1 && pipe_sort5_num[3][19] == 1'b1)
			pipe_exe1_n <= 'd0;
		else if (pipe_sort5_num[1][19] == 1'b0 && pipe_sort5_num[3][19] == 1'b0)
			pipe_exe1_n <= 'd0;
		else if (pipe_sort5_num[1][19] == 1'b1 || pipe_sort5_num[3][19] == 1'b1)
			pipe_exe1_n <= 'd1;
	end
		
	else
		pipe_exe1_n <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe2_n <= 'd0;
		
	else if (flag_exe2 == 'd1)
		pipe_exe2_n <= pipe_exe1_n;
		
	else
		pipe_exe2_n <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe3_n <= 'd0;
		
	else if (flag_exe3 == 'd1)
		pipe_exe3_n <= pipe_exe2_n;
		
	else
		pipe_exe3_n <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe4_n <= 'd0;
		
	else if (flag_exe4 == 'd1)
		pipe_exe4_n <= pipe_exe3_n;
		
	else
		pipe_exe4_n <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe5_n <= 'd0;
		
	else if (flag_exe5 == 'd1)
		pipe_exe5_n <= pipe_exe4_n;
		
	else
		pipe_exe5_n <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe6_n <= 'd0;
		
	else if (flag_exe6 == 'd1)
		pipe_exe6_n <= pipe_exe5_n;
		
	else
		pipe_exe6_n <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe7_n <= 'd0;
		
	else if (flag_exe7 == 'd1)
		pipe_exe7_n <= pipe_exe6_n;
		
	else
		pipe_exe7_n <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe8_n <= 'd0;
		
	else if (flag_exe8 == 'd1)
		pipe_exe8_n <= pipe_exe7_n;
		
	else
		pipe_exe8_n <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		pipe_exe9_n <= 'd0;
		
	else if (flag_exe9 == 'd1)
		pipe_exe9_n <= pipe_exe8_n;
		
	else
		pipe_exe9_n <= 'd0;
end















always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	

		flag_sort1 <= 'd0;
		
	else if (in_valid == 'd1)	
		flag_sort1 <= 'd1;
		
	else
		flag_sort1 <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_sort2 <= 'd0;
		
	else if (flag_sort1 == 'd1)	
		flag_sort2 <= 'd1;
		
	else
		flag_sort2 <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_sort3 <= 'd0;
		
	else if (flag_sort2 == 'd1)	
		flag_sort3 <= 'd1;
		
	else
		flag_sort3 <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_sort4 <= 'd0;
		
	else if (flag_sort3 == 'd1)	
		flag_sort4 <= 'd1;
		
	else
		flag_sort4 <= 'd0;
end




//////////////////////////////
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_sort5 <= 'd0;
		
	else if (flag_sort4 == 'd1)	
		flag_sort5 <= 'd1;
		
	else
		flag_sort5 <= 'd0;
end
//////////////////////////////






always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_exe1 <= 'd0;
		
	else if (flag_sort5 == 'd1)	
		flag_exe1 <= 'd1;
		
	else
		flag_exe1 <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_exe2 <= 'd0;
		
	else if (flag_exe1 == 'd1)	
		flag_exe2 <= 'd1;
		
	else
		flag_exe2 <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_exe3 <= 'd0;
		
	else if (flag_exe2 == 'd1)	
		flag_exe3 <= 'd1;
		
	else
		flag_exe3 <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_exe4 <= 'd0;
		
	else if (flag_exe3 == 'd1)	
		flag_exe4 <= 'd1;
		
	else
		flag_exe4 <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_exe5 <= 'd0;
		
	else if (flag_exe4 == 'd1)	
		flag_exe5 <= 'd1;
		
	else
		flag_exe5 <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_exe6 <= 'd0;
		
	else if (flag_exe5 == 'd1)	
		flag_exe6 <= 'd1;
		
	else
		flag_exe6 <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_exe7 <= 'd0;
		
	else if (flag_exe6 == 'd1)	
		flag_exe7 <= 'd1;
		
	else
		flag_exe7 <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_exe8 <= 'd0;
		
	else if (flag_exe7 == 'd1)	
		flag_exe8 <= 'd1;
		
	else
		flag_exe8 <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_exe9 <= 'd0;
		
	else if (flag_exe8 == 'd1)	
		flag_exe9 <= 'd1;
		
	else
		flag_exe9 <= 'd0;
end

always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	
		flag_out <= 'd0;
		
	else if (flag_exe9 == 'd1)	
		flag_out <= 'd1;
		
	else
		flag_out <= 'd0;
end




endmodule
