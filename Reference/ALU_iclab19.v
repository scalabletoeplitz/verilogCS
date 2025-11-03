//synopsys translate_off 
`include "/usr/synthesis/dw/sim_ver/DW_sqrt.v"
`include "/usr/synthesis/dw/sim_ver/DW_sqrt_pipe.v"
`include "/usr/synthesis/dw/sim_ver/DW_div.v"
`include "/usr/synthesis/dw/sim_ver/DW_div_pipe.v"
//`include "/usr/synthesis/dw/sim_ver/DW_div_pipe.v"
//synopsys translate_on


module ALU(
	// Input signals
	clk,
	rst_n,
	in_valid,
	mode,
	in_number,
	// Output signals
	out_valid,
	out_number
);
	//---------------------------------------------------------------------
	//   INPUT AND OUTPUT DECLARATION                         
	//---------------------------------------------------------------------
	input 				        clk, rst_n, in_valid;
	input		        [1:0]   mode;
	input signed		[4:0]   in_number;
	output reg			        out_valid;
	output reg	signed  [6:0]	out_number;
	//---------------------------------------------------------------------
	//   WIRE AND REG DECLARATION
	//---------------------------------------------------------------------
	reg signed [9:0] in_value [4:0],
					 in_sort1_value [4:0],
					 in_sort2_value [4:0],
					 in_sort3_value [4:0],
					 in_sort4_value [4:0],
					 in_sort5_value [4:0];

	//wire signed [9:0] sorted_value [4:0];
	reg	signed [4:0] temp_pipe1_value [4:0];

	reg	signed [4:0] mode1_result;
	reg	signed [4:0] mode2_result;
	reg	signed [4:0] mode3_result;




	
	reg	signed [9:0] tmp_exe1_result [4:0];
	reg	signed [9:0] tmp_exe2_result;
	reg	signed [6:0] tmp_exe3_result;
	reg	signed [9:0] tmp_DIV_result_1,
					 tmp_DIV_result_2 [2:0];


	//--------------------------------------
	//		Mode Deliver for Pipelining
	//--------------------------------------
	reg [1:0] in_sort1_mode,
			  in_sort2_mode,
			  in_sort3_mode,
			  in_sort4_mode,
			  in_sort5_mode,
			  in_sort6_mode,
			  in_exe1_mode,
			  in_exe2_mode,
			  in_exe3_mode,
			  in_exe4_mode,
		      in_exe5_mode;
	
	reg [1:0] in_Div_DW_mode_1,
			  in_Div_DW_mode_2;

	reg	[5:0] count_clk;
	reg [9:0] out_clk;
	reg [0:0] in_flag;



	//--------------------------------------------------
	//		Execution State Deliver for Pipelining
	//--------------------------------------------------
	reg	[1:0] do_sort1,
			  do_sort2,
			  do_sort3,
			  do_sort4,
			  do_sort5,
			  do_sort6,
			  do_exe1,
		 	  do_exe2,
		 	  do_exe3;
		      
	reg [1:0] do_Div_DW_1,
			  do_Div_DW_2,
			  do_Sqr_DW;

	reg	[1:0] do_out;

	
	//-----------------------------------------------------------
	//		Recognize the Postive and Negatice for Diviosin
	//-----------------------------------------------------------
	reg [1:0] mark,
			  DW_Div_mark_1,
			  DW_Div_mark_2;


	//-----------------------------------------
	//		DW Result Connected by "wire"
	//-----------------------------------------
	wire [9:0] result_quotient;
	wire [4:0] result_square_root;
	wire [9:0] result_remainder;
	wire [0:0] result_div_by_0;

	integer i;

	reg  [6:0] count;
	reg  [6:0] count_out;
	//parameter INITIALIZATION = 0;

	//----------------------------------
	//		Count each clk amount
	//----------------------------------
	always@ (posedge clk or negedge rst_n)	
		begin
			if (!rst_n) 
				count <= 'd0;

			else if (!in_valid && !out_valid)
				count <= 'd0;	

			else if(in_valid) 
				count <= count + 'd1;
			else		
				count <= count;
		end

	always@ (posedge clk or negedge rst_n)	
		begin
			if (!rst_n) 
				count_out <= 'd0;

			else if (!in_valid && !out_valid)
				count_out <= 'd0;

			else if(count_clk>='d10) 
				count_out <= count_out + 'd1;
			else		
				count_out <= count_out;
		end
	//---------------------------------------------------------------------
	//   Design
	//---------------------------------------------------------------------
	always@ (posedge clk or negedge rst_n)	
		begin
			// reset all value
			if (!rst_n)	
				begin 
					//in_exe1_mode <= 'd0;
					in_sort1_mode <= 'd0;

					for (i = 0 ; i <= 4 ; i = i + 1)
						in_value[i] <= 'd0;
						//sorted_value[i] <= 'd0;
				end
			
			// get input number and mode value 
			// deal with the decending manner
			else if (in_valid) 
				begin
					in_sort1_mode <= mode;			//get mode value
					in_value[4] <= in_number;		//get number when in_valid is high
					in_value[3] <= in_value[4];
					in_value[2] <= in_value[3];
					in_value[1] <= in_value[2];
					in_value[0] <= in_value[1];
				end

			// invalid is low
			else 
				begin
					for (i = 0 ; i <= 4 ; i = i + 1)
						in_value[i] <= 'd0;
				end		
		end
	
	//-------------------------------------
	//		1st sorting - Pipeline
	//-------------------------------------
	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				begin
					in_sort2_mode <= 'd0;
					for (i = 'd0; i < 'd5; i = i + 'd1)
						in_sort1_value[i] <= 'd0;
				end	

			else if (do_sort1)
				begin
					if (in_value[0] > in_value[1])
						begin
							in_sort1_value[0] <= in_value[0];
							in_sort1_value[1] <= in_value[1];
						end
					else
						begin
							in_sort1_value[0] <= in_value[1];
							in_sort1_value[1] <= in_value[0];
						end

					if (in_value[2] > in_value[3])
						begin
							in_sort1_value[2] <= in_value[2];
							in_sort1_value[3] <= in_value[3];
						end
					else
						begin
							in_sort1_value[2] <= in_value[3];
							in_sort1_value[3] <= in_value[2];
						end	
					
					in_sort1_value[4] <= in_value[4];
					in_sort2_mode <= in_sort1_mode;
				end
			else
				in_sort2_mode <= in_sort2_mode;
		end


	//-------------------------------------
	//		2nd sorting - Pipeline
	//-------------------------------------
	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				begin
					in_sort3_mode <= 'd0;
					for (i = 'd0; i < 'd5; i = i + 'd1)
						in_sort2_value[i] <= 'd0;
				end	

			else if (do_sort2)
				begin
					if (in_sort1_value[0] >= in_sort1_value[2] && in_sort1_value[0] >= in_sort1_value[4])
						begin
							in_sort2_value[0] <= in_sort1_value[0];
							in_sort2_value[2] <= in_sort1_value[2];
							in_sort2_value[4] <= in_sort1_value[4];
						end
					else if (in_sort1_value[2] >= in_sort1_value[0] && in_sort1_value[2] >= in_sort1_value[4])
						begin
							in_sort2_value[0] <= in_sort1_value[2]; // in_sort1_value[0] is larger than in_sort1_value[2]
							in_sort2_value[2] <= in_sort1_value[0]; // in_sort1_value[0] is smaller than in_sort1_value[2]
							in_sort2_value[4] <= in_sort1_value[4]; // in_sort1_value[4] is the smallest
						end 
					else 
						begin
							in_sort2_value[0] <= in_sort1_value[4]; // in_sort1_value[4] is the largest now
							in_sort2_value[2] <= in_sort1_value[2];
							in_sort2_value[4] <= in_sort1_value[0];
						end
					// no comparison
					in_sort2_value[1] <= in_sort1_value[1];
					in_sort2_value[3] <= in_sort1_value[3];	
					in_sort3_mode <= in_sort2_mode;	
				end
			else
				in_sort3_mode <= in_sort3_mode;
		end

	//-------------------------------------
	//		3rd sorting - Pipeline
	//-------------------------------------
	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				begin
					in_sort4_mode <= 'd0;
					for (i = 'd0; i < 'd5; i = i + 'd1)
						in_sort3_value[i] <= 'd0;
				end	

			else if (do_sort3)
				begin
					if (in_sort2_value[1] <= in_sort2_value[3] && in_sort2_value[1] <= in_sort2_value[4])
						begin
							in_sort3_value[4] <= in_sort2_value[1];
							in_sort3_value[3] <= in_sort2_value[3];
							in_sort3_value[1] <= in_sort2_value[4];
						end
					else if(in_sort2_value[3] <= in_sort2_value[1] && in_sort2_value[3] <= in_sort2_value[4])
						begin
							in_sort3_value[4] <= in_sort2_value[3];
							in_sort3_value[3] <= in_sort2_value[4];
							in_sort3_value[1] <= in_sort2_value[1];
						end
					else
						begin
							in_sort3_value[4] <= in_sort2_value[4];
							in_sort3_value[3] <= in_sort2_value[3];
							in_sort3_value[1] <= in_sort2_value[1];
						end					
					// no compareison
					in_sort3_value[2] <= in_sort2_value[2]; 
					in_sort3_value[0] <= in_sort2_value[0]; 
					in_sort4_mode <= in_sort3_mode;
				end
			else
				in_sort4_mode <= in_sort4_mode;
		end


	//-------------------------------------
	//		4th sorting - Pipeline
	//-------------------------------------
	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				begin
					in_sort5_mode <= 'd0;
					for (i = 'd0; i < 'd5; i = i + 'd1)
						in_sort4_value[i] <= 'd0;
				end	

			else if (do_sort4)
				begin
					if (in_sort3_value[1] >= in_sort3_value[2] &&  in_sort3_value[1] >= in_sort3_value[3])
						begin
							in_sort4_value[1] <= in_sort3_value[1];
							in_sort4_value[2] <= in_sort3_value[2];
							in_sort4_value[3] <= in_sort3_value[3];
						end
					else if(in_sort3_value[2] >= in_sort3_value[1] &&  in_sort3_value[2] >= in_sort3_value[3])
						begin
							in_sort4_value[1] <= in_sort3_value[2];
							in_sort4_value[2] <= in_sort3_value[1];
							in_sort4_value[3] <= in_sort3_value[3];

						end
					else
						begin
							in_sort4_value[1] <= in_sort3_value[3];
							in_sort4_value[2] <= in_sort3_value[2];
							in_sort4_value[3] <= in_sort3_value[1];

						end

					in_sort4_value[0] <= in_sort3_value[0];
					in_sort4_value[4] <= in_sort3_value[4];		
					in_sort5_mode <= in_sort4_mode;
				end
			else
				in_sort5_mode <= in_sort5_mode;
		end


	//-------------------------------------
	//		5th sorting - Pipeline
	//-------------------------------------
	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				begin
					in_sort6_mode <= 'd0;
					for (i = 'd0; i < 'd5; i = i + 'd1)
						in_sort5_value[i] <= 'd0;
				end	

			else if (do_sort5)
				begin
					if (in_sort4_value[2] >= in_sort4_value[3])
						begin
							in_sort5_value[2] <= in_sort4_value[2];
							in_sort5_value[3] <= in_sort4_value[3];
						end
					else
						begin
							in_sort5_value[2] <= in_sort4_value[3];
							in_sort5_value[3] <= in_sort4_value[2];
						end

					in_sort5_value[0] <= in_sort4_value[0]; 
					in_sort5_value[1] <= in_sort4_value[1]; 
					in_sort5_value[4] <= in_sort4_value[4];
					in_sort6_mode <= in_sort5_mode;
				end
			else
				in_sort6_mode <= in_sort6_mode;
		end


/*====================================================================================================*/

	//-------------------------------------
	//		Perform Mode 0-2 Operation
	//-------------------------------------

	//-----------------------
	//		Execution 1
	//-----------------------
	always@ (posedge clk or negedge rst_n)	
	begin
		if (!rst_n)	
			begin
			mark <= 'd0;
			in_exe1_mode 	 <= 'd0;
				for (i = 0 ; i <= 4 ; i = i + 1)
				begin
					//sorted_value[i]	    <= 'd0;
					tmp_exe1_result[i]  <= 5'd0;
				end
			end

		// determine mode and perform it
		else if (do_exe1 == 'd1)
		begin
			case (in_sort6_mode)
				'd0	: // difference
					tmp_exe1_result[0] <= in_sort5_value[0] - in_sort5_value[4];

				'd1	: // square
					tmp_exe1_result[1] <= (in_sort5_value[0] + in_sort5_value[1]) * (in_sort5_value[0] - in_sort5_value[1]);

				'd2 : // distribute the sorted values into the tmp register for Design Ware division
					begin
					//-------------------------
					//			+a/+b
					//-------------------------
						if (in_sort5_value[1][4] == 'd0 && in_sort5_value[3][4] == 'd0)
							begin
								tmp_exe1_result[2] <= in_sort5_value[1];
								tmp_exe1_result[3] <= in_sort5_value[3];
								mark <= 'd0;
							end

					//-------------------------
					//			-a/-b
					//-------------------------
						else if (in_sort5_value[1][4] == 'd1 && in_sort5_value[3][4] == 'd1)
							begin
								tmp_exe1_result[2] <= ~in_sort5_value[1] + 'd1;
								tmp_exe1_result[3] <= ~in_sort5_value[3] + 'd1;
								mark <= 'd0;
							end

					//-------------------------
					//			-a/+b
					//-------------------------	
						else if (in_sort5_value[1][4] == 'd1 && in_sort5_value[3][4] == 'd0)
							begin
								tmp_exe1_result[2] <= ~in_sort5_value[1] + 'd1;
								tmp_exe1_result[3] <= in_sort5_value[3];
								mark <= 'd1;
							end

					//-------------------------
					//			+a/-b
					//-------------------------	
						else if (in_sort5_value[1][4] == 'd0 && in_sort5_value[3][4] == 'd1)
							begin
								tmp_exe1_result[2] <= in_sort5_value[1];
								tmp_exe1_result[3] <= ~in_sort5_value[3] + 'd1;
								mark <= 'd1;
							end	
						else
						 mark <= 'd0;
					end
				default : // do nothing
					for (i = 0 ; i <= 4 ; i = i + 1)
						tmp_exe1_result[i]  <= 'd0;
			endcase
			in_exe1_mode <= in_sort6_mode;
		end

		else
			begin
				tmp_exe1_result[0]	 <= tmp_exe1_result[0];
				tmp_exe1_result[1]	 <= tmp_exe1_result[1];
				tmp_exe1_result[2]	 <= tmp_exe1_result[2];
				tmp_exe1_result[3]	 <= tmp_exe1_result[3];
				tmp_exe1_result[4]	 <= tmp_exe1_result[4];
				in_exe1_mode 		 <= in_sort6_mode;
			end
	end
	
	

	DW_div_pipe #(10, 10, 0, 1, 2, 0, 1) U1 ( .clk(clk), 
											  .rst_n(rst_n), 
											  .en(in_valid),
										 	  .a(tmp_exe1_result[2]), 
										 	  .b(tmp_exe1_result[3]),
										 	  .quotient(result_quotient), 
										 	  .remainder(result_remainder),
										 	  .divide_by_0(result_div_by_0) );

	//-----------------------------------------
	//		Execution for DW_Div_Pipeline-1
	//-----------------------------------------
	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				begin
					in_Div_DW_mode_1 	<= 'd0;
					tmp_DIV_result_1	<= 'd0;
					DW_Div_mark_1		<= 'd0;
				end

			else if (do_Div_DW_1)
				begin
					case (in_exe1_mode)
						'd0 :
							tmp_DIV_result_1 <= tmp_exe1_result[0];

						'd1 :
							tmp_DIV_result_1 <= tmp_exe1_result[1];

						'd2 :
							begin
								tmp_DIV_result_1 <= tmp_exe1_result[3];
								DW_Div_mark_1 	 <= mark;
							end

						default :
							tmp_DIV_result_1 <= 'd0;


					endcase
					in_Div_DW_mode_1 <= in_exe1_mode;

				end
			else
				begin
					tmp_DIV_result_1 	<= 'd0;
					DW_Div_mark_1 	    <= 'd0;
					in_Div_DW_mode_1    <= in_exe1_mode;
				end
		end





	//-----------------------------------------
	//		Execution for DW_Div_Pipeline-2
	//-----------------------------------------
	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				begin
					in_Div_DW_mode_2    <= 'd0;
					tmp_DIV_result_2[0] <= 'd0;
					tmp_DIV_result_2[1] <= 'd0;
					tmp_DIV_result_2[2] <= 'd0;
					DW_Div_mark_2	    <= 'd0;
				end

			else if (do_Div_DW_2)
				begin
					case (in_Div_DW_mode_1)
						'd0 :
							tmp_DIV_result_2[0] <= tmp_DIV_result_1;

						'd1 :
							tmp_DIV_result_2[0] <= tmp_DIV_result_1;

						'd2 :
							begin
								tmp_DIV_result_2[0] <= result_quotient;    // tmp_DIV_result[0] is quotient
								tmp_DIV_result_2[1] <= result_remainder;   // tmp_DIV_result[1] is remainder
								tmp_DIV_result_2[2] <= tmp_DIV_result_1;   // tmp_DIV_result_1 = b .... ( a / b )
								DW_Div_mark_2 	    <= DW_Div_mark_1;
							end

						default :
							begin
								tmp_DIV_result_2[0] <= 'd0;
								tmp_DIV_result_2[1] <= 'd0;
								tmp_DIV_result_2[2] <= 'd0;
							end
					endcase
					in_Div_DW_mode_2 <= in_Div_DW_mode_1;

				end
			else
				begin
					tmp_DIV_result_2[0] <= 'd0;
					tmp_DIV_result_2[1] <= 'd0;
					tmp_DIV_result_2[2] <= 'd0;
					DW_Div_mark_2 	    <= 'd0;
					in_Div_DW_mode_2    <= in_Div_DW_mode_1;
				end
		end


	// Execution 2
	always@ (posedge clk or negedge rst_n)	
	begin
		if (!rst_n)	
		begin 
			tmp_exe2_result	 <= 'd0;
			in_exe2_mode 	 <= 'd0;
		end

		else if (do_exe2 == 'd1)
			begin
				case (in_Div_DW_mode_2)
					'd0 : // mode 0 is complete    // the final result for mode 0 is delivered into tmp_exe2_result
						tmp_exe2_result <= tmp_DIV_result_2[0];

					'd1 : // abslute(tmp_exe1_result)	
						begin	
							if(tmp_DIV_result_2[0][9] == 'd1)
								tmp_exe2_result <= 'd0 - tmp_DIV_result_2[0] ; // example: 4^2 - 8^2
							else
								tmp_exe2_result <= tmp_DIV_result_2[0];
						end

					'd2 : // tmp_DIV_result[0] is quotient
						  // tmp_DIV_result[1] is remainder
						  // tmp_DIV_result[2] is b where ( a / b )
						begin	
							//-------------------------
							//		+a/+b and -a/-b
							//-------------------------
							if (DW_Div_mark_2 == 'd0 && (tmp_DIV_result_2[1] >= tmp_DIV_result_2[2] - tmp_DIV_result_2[1]))
								tmp_exe2_result <= tmp_DIV_result_2[0] + 'd1;


							//-------------------------
							//		-a/+b and +a/-b
							//-------------------------
							else if (DW_Div_mark_2 == 'd1) 
								begin
									if (tmp_DIV_result_2[1] >= tmp_DIV_result_2[2] - tmp_DIV_result_2[1])
										tmp_exe2_result <= ~(tmp_DIV_result_2[0] + 'd1) + 'd1;

									else 
										tmp_exe2_result <= ~tmp_DIV_result_2[0] + 'd1;
								end
							else
								tmp_exe2_result <= tmp_DIV_result_2[0];
						end

					default :
						begin
							tmp_exe2_result <= tmp_exe2_result;
							in_exe2_mode 	<= in_Div_DW_mode_2;
						end
				endcase
				in_exe2_mode <= in_Div_DW_mode_2;
			end
		else
			begin
				tmp_exe2_result <= tmp_exe2_result;
				in_exe2_mode 	<= in_Div_DW_mode_2;
			end
	end

	
	// perform DesignWare square root function
	DW_sqrt #(10, 0) B1 (.a(tmp_exe2_result),
						 .root(result_square_root));




	// Execution 4
	always@ (posedge clk or negedge rst_n)
	begin
		if (!rst_n)
		begin
			tmp_exe3_result	 <= 'd0;
			in_exe3_mode 	 <= 'd0;
		end

		else if (do_exe3 == 'd1)
			begin
				case (in_exe2_mode)
					'd0 : // mode 0 is complete    // the final result for mode 0 is delivered into tmp_exe2_result
						tmp_exe3_result <= tmp_exe2_result;

					'd1 :
						tmp_exe3_result <= result_square_root;
							
					'd2 :
						tmp_exe3_result <= tmp_exe2_result;

					default :
						tmp_exe3_result <= tmp_exe3_result;	
				endcase
				in_exe3_mode <= in_exe2_mode;
			end
		else
			begin
				tmp_exe3_result <= tmp_exe3_result;
				in_exe3_mode <= in_exe2_mode;
			end
	end

	// Ouput
	always@ (posedge clk or negedge rst_n)
	begin
		if (!rst_n)
			begin
				out_valid 	 <= 'd0;
				out_number	 <= 'd0;
			end

		else if (count_out >= count+'d1) 
			begin
				out_number <= 'd0;
				out_valid  <= 'd0;
			end
		else if (count_out >= 'd1) 
			begin
				out_number <= tmp_exe3_result;
				out_valid  <= 'd1;
			end

		else
			begin
				out_number <= out_number;
				out_valid  <= out_valid ;
			end
	end




	// Pull up out_valid at the 4th clk 
	always@ (posedge clk or negedge rst_n)
	begin
		if (!rst_n)
			 count_clk<= 'd0;

        else if (!in_valid && !out_valid)
        	count_clk <= 'd0;	

		else if (count_clk == 'd11)
			count_clk <= 'd11;



		else if (in_valid == 'd1)
			count_clk <= count_clk +'d1;

		else
			count_clk <= 'd0;
	end


	//-------------------------------
	// 		Setup clk numbers
	//-------------------------------
	always@ (posedge clk or negedge rst_n)
	begin
		if (!rst_n)
			do_sort1 <= 'd0;
		
		else if (in_valid)
			do_sort1 <= 'd1; 

		else
			do_sort1 <= 'd0;
	end

	always@ (posedge clk or negedge rst_n)
	begin
		if (!rst_n)
			do_sort2 <= 'd0;
		
		else if (do_sort1)
			do_sort2 <= 'd1;

		else
			do_sort2 <= 'd0;
	end

	always@ (posedge clk or negedge rst_n)
	begin
		if (!rst_n)
			do_sort3 <= 'd0;
		
		else if (do_sort2)
			do_sort3 <= 'd1;

		else
			do_sort3 <= 'd0;
	end

	always@ (posedge clk or negedge rst_n)
	begin
		if (!rst_n)
			do_sort4 <= 'd0;
		
		else if (do_sort3)
			do_sort4 <= 'd1;

		else
			do_sort4 <= 'd0;
	end

	always@ (posedge clk or negedge rst_n)
	begin
		if (!rst_n)
			do_sort5 <= 'd0;
		
		else if (do_sort4)
			do_sort5 <= 'd1;

		else
			do_sort5 <= 'd0;
	end

	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				do_exe1 <= 'd0;
			
			else if (do_sort5)
				do_exe1 <= 'd1;

			else
				do_exe1 <= 'd0;
		end


	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				do_Div_DW_1 <= 'd0;

			else if (do_exe1)
				do_Div_DW_1 <= 'd1;

			else
				do_Div_DW_1 <= 'd0;
		end

	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				do_Div_DW_2 <= 'd0;

			else if (do_Div_DW_1)
				do_Div_DW_2 <= 'd1;

			else
				do_Div_DW_2 <= 'd0;
		end



	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				do_exe2 <= 'd0;
			
			else if (do_Div_DW_2)
				do_exe2 <= 'd1;

			else
				do_exe2 <= 'd0;
		end

	always@ (posedge clk or negedge rst_n)
	begin
		if (!rst_n)
			do_exe3 <= 'd0;
		
		else if (do_exe2 == 'd1)
			do_exe3 <= 'd1;

		else
			do_exe3 <= 'd0;
	end


endmodule
