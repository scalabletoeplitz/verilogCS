//############################################################################
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//   (C) Copyright Laboratory System Integration and Silicon Implementation
//   All Right Reserved
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//
//   2018 ICLAB Spring Course
//   Lab05	    : Workstation Logging Simulation
//   Author     : Ning-Kai Yang 
//
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//
//   File Name   : WLS.v
//   Module Name : WLS
//   Release version : v1.0
//
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//############################################################################

module WLS(
	// Input signals
	clk,
	rst_n,
	in_valid,
	in_data,
	action,

	// Output signals
	out_valid,
	out_data,
	out_action
);

//---------------------------------------------------------------------
//		INPUT AND OUTPUT DECLARATION                         
//---------------------------------------------------------------------
	input clk,
	      rst_n,
	      in_valid;

	input [7:0] in_data;
	input [1:0]	action;

	output reg	out_valid,
				out_action;

	output reg	[7:0] out_data;
//---------------------------------------------------------------------
//		PARAMETER DECLARATION
//---------------------------------------------------------------------
	parameter INITIALIZE = 'd0,
			  FALSE	     = 'd0,
			  TRUE	     = 'd1;

	parameter ST_IDLE 	           = 'd0,
			  ST_INPUT		       = 'd1,
			  ST_EXE 			   = 'd2,

			  ST_LOG_CHECK         = 'd3,
			  ST_LOG_IN	           = 'd4,
			  ST_LOG_OUT           = 'd5,
			  ST_CHECKING          = 'd6,
			  ST_ERASE             = 'd7,

			  ST_OUTPUT 	       = 'd8,

			  ST_MEMORY_INITIALIZE = 'd9;

	integer i;
//---------------------------------------------------------------------
//		WIRE AND REG DECLARATION                             
//---------------------------------------------------------------------
	reg [7:0] in_value [4:0]; // in_value [0]-[3] = St. ID ... // in_value [4] = #workstation 
	reg [8:0]  Count_Mem_Clk; 

	reg [6:0] Count_Design_Clk;
			  	
	reg [3:0] current_state,
			  next_state,
			  Cycle_Number;

	reg [3:0] counter,	     // be appplied on FSM 
			  in_action;
	reg [31:0] tmp_Out_data [2:0];

	reg [1:0] availability;
	reg [31:0] tmp_result_Q [2:0];

	reg [1:0] Init_mem_flag,
			  log_valid,
			  erase_flag;

	wire [7:0] memory_Q;

//-----------------------------
//		MEMORY DECLARATION                             
//-----------------------------
	reg [0:0] CEN,
			  WEN,
			  OEN;	
	//reg [0:0] CLK;
	reg [32:0] D, // IN
			   Q; // OUT
	reg [7:0]  A;  // address

//---------------------------------------------------------------------
//		FINITE STATE MACHINE (FSM)                                       
//---------------------------------------------------------------------
	always@ (posedge clk or negedge rst_n)	
		begin
			if (!rst_n)
				current_state <= ST_IDLE;

			else
				current_state <= next_state;
		end

	always@ (*)
		begin
			case (current_state)
				ST_IDLE :
					begin
						if (in_valid)
							next_state = ST_INPUT;
						else
							next_state = ST_IDLE;
					end

				ST_INPUT :
					begin
						if (in_valid)
							next_state <= ST_INPUT;
						else
							next_state <= ST_IDLE;	
					end

				ST_MEMORY_INITIALIZE :
					begin 
						if (Count_Design_Clk < 'd256) // ST_MEMORY_INITIALIZE -> 261 complete
							next_state <= ST_MEMORY_INITIALIZE;
						else 
							next_state <= ST_IDLE;
					end

				ST_EXE :
					begin
						if (Count_Design_Clk == 'd256 && Init_mem_flag == 'd0)
							begin
								case (in_action)
									'd0 : 
										next_state = ST_LOG_CHECK;

									'd1 : 
										next_state = ST_LOG_CHECK;

									'd2 :
										next_state = ST_CHECKING;

									// the 1st action is not 'd3
									//'d3 :  						
									//	next_state = ST_ERASE;

									default :
										next_state = ST_IDLE;
								endcase
							end

						else if (Count_Design_Clk == 'd0 && Init_mem_flag == 'd1)	
							begin
								case (in_action)
									'd0 : 
										next_state = ST_LOG_CHECK;

									'd1 : 
										next_state = ST_LOG_CHECK;

									'd2 :
										next_state = ST_CHECKING;

									'd3 :
										next_state = ST_ERASE;

									default :
										next_state = ST_IDLE;
								endcase
							end
						else
							next_state <= ST_IDLE;
					end	

				ST_LOG_CHECK :
					begin
						case (in_action)
							'd0 :
								next_state = ST_LOG_IN;
							'd1 :
								next_state = ST_LOG_OUT;
							default :
								next_state = ILDE;	
						endcase
					end

				ST_LOG_IN :
					next_state = ST_OUTPUT_ACTION;

				ST_LOG_OUT :
					next_state = ST_OUTPUT_ACTION;	

				ST_CHECKING :
					begin
						if (counter < 'd4) // ST_CHECKING do 3 times
							next_state = ST_CHECKING;
						else
							next_state = ST_OUTPUT;
					end

				ST_ERASE :
					begin
						if (Count_Design_Clk < 'd256)
							next_state <= ST_ERASE;
						else 
							next_state <= ST_IDLE;
					end

				ST_OUTPUT:
					begin
						if (counter < Cycle_Number)
							next_state = ST_IDLE;
						else
							next_state = ST_OUTPUT;
					end	


				default :
					next_state = ST_IDLE;
			endcase	
		end

//-------------------------------------------
//		COUNTER for DESIGN                            
//-------------------------------------------
	always@ (posedge clk or negedge rst_n)	
		begin
			if (!rst_n) 
				Count_Design_Clk <= 'd0;

			else if (next_state == ST_MEMORY_INITIALIZE ||
					 next_state == ST_EXE 				|| 
					 next_state == ST_LOG_CHECK 		||
					 next_state == ST_LOG_IN 			||
					 next_state == ST_LOG_OUT 			||
					 next_state == ST_CHECKING  		||
					 next_state == ST_ERASE)

				Count_Design_Clk <= Count_Design_Clk + 'd1;

			else		
				Count_Design_Clk <= Count_Design_Clk;
		end



	always@ (posedge clk or negedge rst_n)	
		begin
			if (!rst_n) 
				counter <= 'd0;

			else if (next_state == ST_CHECKING || next_state == ST_OUTPUT)
				counter <= counter + 'd1;

			else		
				counter <= counter;
		end
//---------------------------------------------------------------------
//		CIRCUIT DESIGN                                          
//---------------------------------------------------------------------

//SRAM_MODULE
RA1SH U_SRAM(.Q(memory_Q),
			 .CLK(clk),
			 .CEN(CEN),
			 .WEN(WEN),
			 .A(A),
			 .D(D),
			 .OEN(OEN)
			 );

//---------------------------
//		RECEIEVE DATA                                          
//---------------------------
	always@ (posedge clk or negedge rst_n) // recv in_data into in_value[0]-[4]
		begin
			if (!rst_n)
				begin
					in_action <= INITIALIZE;

					for (i = 'd0 ; i < 'd5 ; i = i + 'd1)
						in_value[i] <= INITIALIZE;
				end

			else if (next_state == ST_INPUT)
				begin
					in_value[4] <= in_data;
					in_action <= action;

					for (i = 'd3 ; i >= 'd0 ; i = i - 'd1)
						in_value[i] <= in_value[i+1];
				end
			else
				begin
					in_value[i] <= in_value[i];
					in_action <= in_action;
				end
		end


	// DETECT Init_mem_flag
	always@ (posedge clk or rst_n)
		begin
			if (!rst_n)
				Init_mem_flag <= INITIALIZE;

			else if (Init_mem_flag == 'd0 && in_valid == 'd0)
				begin
					next_state <= ST_MEMORY_INITIALIZE;
					Init_mem_flag <= TRUE;
				end

			else if (Init_mem_flag == TRUE && in_valid == 'd0)
				next_state <= ST_EXE;
			
			else
				Init_mem_flag <= Init_mem_flag;
		end

	always@ (posedge clk or rst_n)

//---------------------------
//		OUTPUT DATA                                          
//---------------------------
	always@ (posedge clk or negedge rst_n)	
		begin
			if (!rst_n)
				out_valid <= FALSE;
				
			else if (next_state == ST_OUTPUT)
				out_valid <= TRUE;
				
			else
				out_valid <= FALSE;
		end

	always@ (posedge clk or negedge rst_n)	
		begin
			if (!rst_n)
				begin
					out_action <= 'd0;
					out_data <= INITIALIZE;
				end
			else if (next_state == ST_OUTPUT)
				begin
					case (in_action)
						'd0 :
							begin
								if (log_valid)
									out_action <= 'd1;
								else
									out_action <= 'd0;
							end

						'd1 :
							begin
								if (log_valid)
									out_action <= 'd1;
								else
									out_action <= 'd0;
							end

						'd2 :
							begin
								case (counter)
									'd4 :
										begin
											if (tmp_result_Q[0] != 'd0 && tmp_result_Q[1] != 'd0 && tmp_result_Q[2] != 'd0)		 // X X X
												begin
													out_data <= tmp_Out_data[0];
													out_action <= TRUE;
												end

											else if (tmp_result_Q[0] != 'd0 && tmp_result_Q[1] != 'd0 && tmp_result_Q[2] == 'd0) // X X 0
												begin
													out_data <= tmp_Out_data[2];
													out_action <= TRUE;
												end

											else if (tmp_result_Q[0] != 'd0 && tmp_result_Q[1] == 'd0 && tmp_result_Q[2] != 'd0) // X 0 X
												begin
													out_data   <= tmp_Out_data[1];
													out_action <= TRUE;
												end

											else if (tmp_result_Q[0] == 'd0 && tmp_result_Q[1] != 'd0 && tmp_result_Q[2] != 'd0) // 0 X X
												begin
													out_data   <= tmp_Out_data[0];
													out_action <= TRUE;
												end

											else if (tmp_result_Q[0] != 'd0 && tmp_result_Q[1] == 'd0 && tmp_result_Q[2] == 'd0) // X 0 0
												begin
													out_data   <= tmp_Out_data[1];
													out_action <= TRUE;
												end

											else if (tmp_result_Q[0] == 'd0 && tmp_result_Q[1] != 'd0 && tmp_result_Q[2] == 'd0) // 0 X 0
												begin
													out_data   <= tmp_Out_data[0];
													out_action <= TRUE;
												end

											else if (tmp_result_Q[0] == 'd0 && tmp_result_Q[1] == 'd0 && tmp_result_Q[2] != 'd0) // 0 0 X
												begin
													out_data   <= tmp_Out_data[0];
													out_action <= TRUE;
												end

											else if (tmp_result_Q[0] == 'd0 && tmp_result_Q[1] == 'd0 && tmp_result_Q[2] == 'd0) // 0 0 0
												begin
													out_data   <= tmp_Out_data[0];
													out_action <= TRUE;
												end

											else 
												begin
													out_data   <= out_data;
													out_action <= out_action;
												end
										end

									'd5 :
										begin
											if (tmp_result_Q[0] != 'd0 && tmp_result_Q[1] == 'd0 && tmp_result_Q[2] == 'd0)      // X 0 0
												begin
													out_data   <= tmp_Out_data[2];
													out_action <= TRUE;
												end

											else if (tmp_result_Q[0] == 'd0 && tmp_result_Q[1] != 'd0 && tmp_result_Q[2] == 'd0) // 0 X 0
												begin
													out_data   <= tmp_Out_data[2];
													out_action <= TRUE;
												end

											else if (tmp_result_Q[0] == 'd0 && tmp_result_Q[1] == 'd0 && tmp_result_Q[2] != 'd0) // 0 0 X
												begin
													out_data   <= tmp_Out_data[1];
													out_action <= TRUE;
												end

											else if (tmp_result_Q[0] == 'd0 && tmp_result_Q[1] == 'd0 && tmp_result_Q[2] == 'd0) // 0 0 0
												begin
													out_data   <= tmp_Out_data[1];
													out_action <= TRUE;
												end

											else
												begin
													out_data   <= out_data;
													out_action <= out_action;
												end
										end

									'd6 :
										begin
											if (tmp_result_Q[0] == 'd0 && tmp_result_Q[1] == 'd0 && tmp_result_Q[2] == 'd0) // 0 0 0
												begin
													out_data   <= tmp_Out_data[2];
													out_action <= TRUE;
												end

											else
												begin
													out_data   <= out_data;
													out_action <= out_action;
												end
										end

									default :
										begin
											out_data   <= out_data;
											out_action <= out_action;
										end
								endcase
							end
						'd3 :
							begin
								if (erase_flag)
									out_action <= 'd1;
								else
									out_action <= 'd0;
							end

						default :
							next_state <= ST_IDLE;
					endcase
				end

			else if (next_state == ST_OUTPUT)	
				begin
					case (Cycle_Number)
						'd0:
							begin		
								if (tmp_result_Q[0] != 'd0 && tmp_result_Q[1] != 'd0 && tmp_result_Q[2] != 'd0)

							end
						'd1:
							out_data <= tmp_Out_data[1];
						'd2:		
							out_data <= tmp_Out_data[2];
						default:	
							out_data <= out_data;
					endcase
				end

			else
				begin
					out_action <= out_action;
					out_data   <= out_data;
				end
		end



//############################################################################
//############################################################################
//############################################################################


//----------------------------------------
//		MEMORY CONTROL-CEN, WEN, OEN                          
//----------------------------------------
	always@ (posedge clk or negedge rst_n)	
		begin
			if (!rst_n)
				CEN <= 'd1;

			else if (next_state == ST_MEMORY_INITIALIZE)
				CEN <= 'd0;
				
			else if (next_state == ST_LOG_CHECK)
				CEN <= 'd0;

			else if (next_state == ST_LOG_IN)
				CEN <= 'd0;

			else if (next_state == ST_LOG_OUT)
				CEN <= 'd0;

			else if (next_state == ST_CHECKING)
				CEN <= 'd0;

			else if	(next_state == ST_ERASE)
				CEN <= 'd0;

			else
				CEN <= 'd1;
		end

	always@ (posedge clk or negedge rst_n)	
		begin
			if (!rst_n)
				WEN <= 'd1;

			else if (next_state == ST_MEMORY_INITIALIZE)
				WEN <= 'd0;
			
			else if (next_state == ST_LOG_CHECK)
				WEN <= 'd1;

			else if (next_state == ST_LOG_IN)
				WEN <= 'd0;

			else if (next_state == ST_LOG_OUT)
				WEN <= 'd0;	

			else if (next_state == ST_CHECKING)
				WEN <= 'd1;

			else if (next_state == ST_ERASE)
				WEN <= 'd0;

			else
				WEN <= 'd1;
		end

	always@ (posedge clk or negedge rst_n)	
		begin
			if (!rst_n)
				OEN <= 'd1;

			else if (next_state == ST_MEMORY_INITIALIZE)
				OEN <= 'd0;

			else if (next_state == ST_LOG_CHECK)
				OEN <= 'd0;

			else if (next_state == ST_LOG_IN)
				OEN <= 'd0;

			else if (next_state == ST_LOG_OUT)
				OEN <= 'd0;	

			else if (next_state == ST_CHECKING)
				OEN <= 'd0;

			else if (next_state == ST_ERASE)
				OEN <= 'd0;
				
			else
				OEN <= 'd0;
		end

//----------------------------------------
//		MEMORY CONTROL-A, D, Q                          
//----------------------------------------
	// CONTROL A
	always@ (posedge clk or negedge rst_n) 
		begin
			if (!rst_n)
				A <= INITIALIZE;

			else if (next_state == ST_MEMORY_INITIALIZE)
				A <= Count_Design_Clk;

			else if (next_state == ST_LOG_CHECK)
				A <= in_value[4];

			else if (next_state == ST_LOG_IN)
				A <= in_value[4];

			else if (next_state == ST_LOG_OUT)
				A <= in_value[4];

			else if (next_state == ST_CHECKING)
				begin
					case (counter)
						'd0 :
							A <= in_value[4];

						'd1 :
							begin
								if (in_value[4] == 'd0)
									A <= 'd255;
								else
									A <= in_value[4] - 'd1;
							end

						'd2 :
							begin
								if (in_value[4] == 'd255)
									A <= 'd1;
								else
									A <= in_value[4] + 'd1;
							end
						default :
							A <= A;
					endcase		
				end

			else if (next_state == ST_ERASE)
				A <= in_value[4];

			else
				A <= A;
		end		

	// CONTROL D
	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				D <= INITIALIZE;

			else if (next_state == ST_MEMORY_INITIALIZE)
				D <= INITIALIZE;

			else if (next_state == ST_LOG_IN)
				D <= {in_value[0], in_value[1], in_value[2], in_value[3], 1'd0};


			else if (next_state == ST_LOG_OUT)
				D <= {8'd0, 8'd0, 8'd0, 8'd0, 1'd0};


			else if (next_state == ST_CHECKING) // (ST_CHECKING) -> D = in_data = 0
				D <= 'd0; 						// memory in read, D -> don't care (input data)

			else if (next_state == ST_ERASE)
				D <= INITIALIZE;	

			else
				D <= D;			
		end

	// CONTROL Q
	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				begin
					memory_Q <= INITIALIZE;

					for (i = 'd0 ; i < 'd3 ; i = i + 'd1)
						tmp_result_Q[i] <= INITIALIZE;
				end

			else if (next_state == ST_LOG_CHECK)
				begin
					case (in_action)
						'd0 :
							begin
								if (memory_Q == 'd0)
									next_state <= ST_LOG_IN;        // ST_LOG_IN = insert data, 
								else 
									next_state <= ST_OUTPUT; // (Q!='d0) -> out_action = 'd0 
							end

						'd1 :
							begin
								if (memory_Q != 'd0)
									next_state <= ST_LOG_OUT;       // ST_LOG_OUT = output inserted Q ... // out_action = 'd1 
								else  
									next_state <= ST_OUTPUT; // (Q =='d0) -> out_action = 'd0 
							end
						default :
							next_state <= ST_IDLE;
					endcase
				end
			
			else if (next_state == ST_CHECKING)
				begin
					case (counter)
						'd0 :
							tmp_result_Q[0] <= memory_Q[32:1]; // memory_Q[32:1] gets values from the 32th to 1th positions 
															   // tmp_result_Q[0] -> mid value
						'd1 :                                  // tmp_result_Q[1] -> smallest value
							tmp_result_Q[1] <= memory_Q[32:1]; // tmp_result_Q[2] -> largest value

						'd2 :
							tmp_result_Q[2] <= memory_Q[32:1];

						default :
							begin
								tmp_result_Q[0] <= tmp_result_Q[0];
								tmp_result_Q[1] <= tmp_result_Q[1];
								tmp_result_Q[2] <= tmp_result_Q[2];
							end
					endcase
				end
			else
				D <= D;

		end


	// DETERMINE OUPUT_DATA's CYCLES in ST_CHECKING
	always@ (posedge clk or negedge rst_n)
		begin
			if (!rst_n)
				begin
					Cycle_Number <= INITIALIZE;

					for (i = 'd0 ; i < 3 ; i = i +'d1)
						tmp_Out_data[i] <= 'd0;
				end
			//------------------------------------	
			// 		tmp_Out_data[0] -> small
			// 		tmp_Out_data[1] -> mid			
			// 		tmp_Out_data[2] -> large
			//------------------------------------
			else if (next_state == ST_CHECKING && counter == 'd3)
				begin
					if (tmp_result_Q[0] == 'd0 && tmp_result_Q[1] == 'd0 && tmp_result_Q[2] == 'd0) // 0 0 0
						begin
							Cycle_Number <= 'd3;

							tmp_Out_data[0] <= in_value[4] - 'd1;
							tmp_Out_data[1] <= in_value[4];
							tmp_Out_data[2] <= in_value[4] + 'd1;
						end

					else if (tmp_result_Q[0] == 'd0 && tmp_result_Q[1] == 'd0 && tmp_result_Q[2] != 'd0) // 0 0 X
						begin
							Cycle_Number <= 'd2;

							tmp_Out_data[0] <= in_value[4] - 'd1;
							tmp_Out_data[1] <= in_value[4];
						end

					else if (tmp_result_Q[0] == 'd0 && tmp_result_Q[1] != 'd0 && tmp_result_Q[2] == 'd0) // 0 X 0
						begin
							Cycle_Number <= 'd2;

							tmp_Out_data[0] <= in_value[4] - 'd1;
							tmp_Out_data[2] <= in_value[4] + 'd1;
						end


					else if (tmp_result_Q[0] != 'd0 && tmp_result_Q[1] == 'd0 && tmp_result_Q[2] == 'd0) // X 0 0
						begin
							Cycle_Number <= 'd2;

							tmp_Out_data[1] <= in_value[4];
							tmp_Out_data[2] <= in_value[4] + 'd1;
						end

					else if (tmp_result_Q[0] == 'd0 && tmp_result_Q[1] != 'd0 && tmp_result_Q[2] != 'd0)
						begin
							Cycle_Number <= 'd1;

							tmp_Out_data[0] <= in_value[4] - 'd1;
						end

					else if (tmp_result_Q[0] != 'd0 && tmp_result_Q[1] == 'd0 && tmp_result_Q[2] != 'd0)
						begin
							Cycle_Number <= 'd1;

							tmp_Out_data[1] <= in_value[4];
						end

					else if (tmp_result_Q[0] != 'd0 && tmp_result_Q[1] != 'd0 && tmp_result_Q[2] == 'd0))
						begin
							Cycle_Number <= 'd1;

							tmp_Out_data[2] <= in_value[4] + 'd1;
						end

					else if (tmp_result_Q[0] != 'd0 && tmp_result_Q[1] != 'd0 && tmp_result_Q[2] != 'd0)
						begin
							Cycle_Number <= 'd1;

							tmp_Out_data[0] <= 'd0;
						end
				end
			else
				begin
					Cycle_Number <= Cycle_Number;
					tmp_Out_data[0] <= tmp_Out_data[0];
					tmp_Out_data[1] <= tmp_Out_data[1];
					tmp_Out_data[2] <= tmp_Out_data[2];
				end
		end


	// DETECT log_valid
	always@ (posedge clk or rst_n)
		begin
			if (!rst_n)
				log_valid <= INITIALIZE;

			else if (next_state == ST_LOG_IN || next_state == ST_LOG_OUT)
				log_valid <= TRUE;

			else
				log_valid <= log_valid;
		end

	// DETECT erase_flag
		always@ (posedge clk or rst_n)
			begin
				if (!rst_n)
					erase_flag <= INITIALIZE;

				else if (next_state == ST_ERASE)
					erase_flag <= TRUE;

				else
					erase_flag <= erase_flag;
			end



endmodule
