module TIC(
        // input signals
	clk,
	rst_n,
	in_valid_1,
	in_valid_2,
	in_stone,
	in_action,
	in_starting_pos,
    	// output signals
    out_valid,
	out_combo
);

//---------------------------------------------------------------------
//   INPUT AND OUTPUT DECLARATION                         
//---------------------------------------------------------------------
input clk;
input rst_n;
input in_valid_1;
input in_valid_2;
input [2:0] in_stone;
input [2:0] in_action;
input [5:0] in_starting_pos;

//input signals
output reg out_valid;
output reg [3:0] out_combo;

//---------------------------------------------------------------------
// PARAMETER DECLARATION
//---------------------------------------------------------------------
parameter	ST_IDLE 			=	'd0,
			ST_INPUT_1 			=	'd1,
			ST_INPUT_2 			=	'd2,
			ST_TMP_CLK			= 	'd3,
			ST_CALCULATE_COMBO	=	'd4,
			ST_OUTPUT			=	'd5,
			ST_DELAY			=	'd9;

		


//---------------------------------------------------------------------
//   WIRE AND REG DECLARATION                             
//---------------------------------------------------------------------
reg [2:0]	cstate, nstate; // cstate = currentstate, nstate = nextstate
reg [2:0]	inA[29:0];
reg [4:0]	tmp_position, tmp_action; //2^4
reg [5:0]	counter;
reg [3:0]   row_combo_score, col_combo_score;
integer i;

//---------------------------------------------------------------------
//   COUNTER                                        
//---------------------------------------------------------------------
always@ (posedge clk or negedge rst_n) begin
	if (!rst_n)
		counter <= 'd0;

	else if (nstate == ST_INPUT_1 || nstate == ST_CALCULATE_COMBO || nstate == ST_OUTPUT) 
		counter <= counter + 'd1;

	else 
		counter <= 'd0;
end

//---------------------------------------------------------------------
//   INPUT_1 STONE                          
//---------------------------------------------------------------------
always@ (posedge clk or negedge rst_n)	
begin
	if (!rst_n)	
	begin
		//in_action <= 'd0; // only reg can initial
		//in_starting_pos <= 'd0;
		for (i = 0 ; i < 30 ; i = i + 1)
			inA[i] <= 'd0;	
	end
	
	else if (nstate == ST_INPUT_1 && counter < 'd30)	begin
		//inA[counter] <= in_stone;
		inA[29] <= in_stone;
		for (i = 28 ; i >= 0 ; i = i - 1 )
			inA[i] <= inA[i + 1];
	end

	else if (cstate == ST_INPUT_2 || nstate == ST_TMP_CLK)	
		
		//for (i = 6 ; i >= 0 ; i = i - 1)
			//action[i] <= action[i + 1];
			//action[7] <= in_action;

	begin
		case (tmp_action) 
		
			3'b000 : begin // Up
				if (tmp_position >= 'd6)
				begin
					inA[tmp_position] <=  inA[tmp_position - 'd6];
					inA[tmp_position - 'd6] <=  inA[tmp_position];
				end
				else
					inA[tmp_position] <=  inA[tmp_position];
			end

			3'b001 : begin // Down
				if (tmp_position <= 'd23)
				begin
					inA[tmp_position] <=  inA[tmp_position + 'd6];
					inA[tmp_position + 'd6] <=  inA[tmp_position];
				end
				else
					inA[tmp_position] <=  inA[tmp_position];
			end

			3'b010 : begin // Left
				if (tmp_position != 'd0  &&
					tmp_position != 'd6  &&
					tmp_position != 'd12 &&
					tmp_position != 'd18 &&
					tmp_position != 'd24)
				begin
					inA[tmp_position] <=  inA[tmp_position - 'd1];
					inA[tmp_position - 'd1] <= inA[tmp_position];
				end
				else
					inA[tmp_position] <=  inA[tmp_position];
			end

			3'b011 : begin // Right
				if (tmp_position != 'd5  &&
					tmp_position != 'd11 &&
					tmp_position != 'd17 &&
					tmp_position != 'd23 &&
					tmp_position != 'd29)
				begin
					inA[tmp_position] <=  inA[tmp_position + 'd1];
					inA[tmp_position + 'd1] <= inA[tmp_position];
				end
				else
					inA[tmp_position] <=  inA[tmp_position];
			end

			3'b100 : begin // Upper right
				if (tmp_position >= 'd6  &&
					tmp_position != 'd5  &&
					tmp_position != 'd11 &&
					tmp_position != 'd17 &&
					tmp_position != 'd23 &&
					tmp_position != 'd29)
				begin
					inA[tmp_position] <=  inA[tmp_position - 'd5];
					inA[tmp_position - 'd5] <=  inA[tmp_position];
				end
				else
					inA[tmp_position] <=  inA[tmp_position];
			end

			3'b101 : begin // Lower left
				if (tmp_position <= 'd23 &&
					tmp_position != 'd0  &&
					tmp_position != 'd6  &&
					tmp_position != 'd12 &&
					tmp_position != 'd18 &&
					tmp_position != 'd24)
				begin
					inA[tmp_position] <=  inA[tmp_position + 'd5];
					inA[tmp_position + 'd5] <=  inA[tmp_position];
				end
				else
					inA[tmp_position] <=  inA[tmp_position];
			end

			3'b110 : begin // Upper left
				if (tmp_position >= 'd6  &&
					tmp_position != 'd6  &&
					tmp_position != 'd12 &&
					tmp_position != 'd18 &&
					tmp_position != 'd24)
				begin
					inA[tmp_position] <=  inA[tmp_position - 'd7];
					inA[tmp_position - 'd7] <=  inA[tmp_position];
				end
				else
					inA[tmp_position] <=  inA[tmp_position];
			end

			3'b111 : begin // Lower right
				if (tmp_position <= 'd23 &&
					tmp_position != 'd5  &&
					tmp_position != 'd11 &&
					tmp_position != 'd17 &&
					tmp_position != 'd23 &&
					tmp_position != 'd29)
				begin
					inA[tmp_position] <=  inA[tmp_position + 'd7];
					inA[tmp_position + 'd7] <=  inA[tmp_position];
				end
				else
					inA[tmp_position] <=  inA[tmp_position];
			end

			default : 
				inA[tmp_position] <=  inA[tmp_position];
		endcase
	end
	else 
	begin
		for (i = 0 ; i <= 29 ; i = i + 1)
			inA[i] <= inA[i];
	end
end



always@ (posedge clk or negedge rst_n)	
begin
	if (!rst_n)	
	begin
		tmp_position <= 'd0;
		tmp_action 	 <= 'd0;
	end

	else if (nstate == ST_INPUT_2 && cstate == ST_WAIT)
	begin
		tmp_position <= in_starting_pos[5:3] * 'd6 + in_starting_pos[2:0];
		tmp_action <= in_action;
	end


	else if (nstate == ST_INPUT_2)
	begin
		//tmp_position <= in_starting_pos[5:3] * 'd6 + in_starting_pos[2:0];
		tmp_action <= in_action;


		case (tmp_action) 
		
			3'b000 : begin // Up
				if (tmp_position >= 'd6)
				begin
					tmp_position <= tmp_position - 'd6;
				end
				else
					tmp_position <= tmp_position;
			end

			3'b001 : begin // Down
				if (tmp_position <= 'd23)
				begin
					tmp_position <= tmp_position + 'd6;
				end
				else
					tmp_position <= tmp_position;
			end

			3'b010 : begin // Left
				if (tmp_position != 'd0  &&
					tmp_position != 'd6  &&
					tmp_position != 'd12 &&
					tmp_position != 'd18 &&
					tmp_position != 'd24)
				begin
					tmp_position <= tmp_position - 'd1;
				end
				else
					tmp_position <= tmp_position;
			end

			3'b011 : begin // Right
				if (tmp_position != 'd5  &&
					tmp_position != 'd11 &&
					tmp_position != 'd17 &&
					tmp_position != 'd23 &&
					tmp_position != 'd29)
				begin
					tmp_position <= tmp_position + 'd1; 
				end
				else
					tmp_position <= tmp_position;
			end

			3'b100 : begin // Upper right
				if (tmp_position >= 'd6  &&
					tmp_position != 'd5  &&
					tmp_position != 'd11 &&
					tmp_position != 'd17 &&
					tmp_position != 'd23 &&
					tmp_position != 'd29)
				begin
					tmp_position <= tmp_position - 'd5;
				end
				else
					tmp_position <= tmp_position;
			end

			3'b101 : begin // Lower left
				if (tmp_position <= 'd23 &&
					tmp_position != 'd0  &&
					tmp_position != 'd6  &&
					tmp_position != 'd12 &&
					tmp_position != 'd18 &&
					tmp_position != 'd24)
				begin
					tmp_position <= tmp_position + 'd5;
				end
				else
					tmp_position <= tmp_position;
			end

			3'b110 : begin // Upper left
				if (tmp_position >= 'd6  &&
					tmp_position != 'd6  &&
					tmp_position != 'd12 &&
					tmp_position != 'd18 &&
					tmp_position != 'd24)
				begin
					tmp_position <= tmp_position - 'd7;
				end
				else
					tmp_position <= tmp_position;
			end

			3'b111 : begin // Lower right
				if (tmp_position <= 'd23 &&
					tmp_position != 'd5  &&
					tmp_position != 'd11 &&
					tmp_position != 'd17 &&
					tmp_position != 'd23 &&
					tmp_position != 'd29)
				begin
					tmp_position <= tmp_position + 'd7;
				end
				else
					tmp_position <= tmp_position;
			end

			default : 
				tmp_position <= tmp_position;
		endcase
	end
	


	else
	begin
		tmp_position <= tmp_position;
		tmp_action <= tmp_action;
	end
end
//---------------------------------------------------------------------
//   CACULATE ROW COMBO SCORE-0 (0-5)                            
//---------------------------------------------------------------------
always@ (posedge clk or negedge rst_n)	
begin
	if (!rst_n)	
	begin
		row_combo_score <= 'd0;
	end
	
	else if (nstate == ST_CALCULATE_COMBO && counter == 'd0)	
	begin
		if (inA[0]  == inA[1] && inA[0] == inA[2] && inA[0] == inA[3] && inA[0]  == inA[4] && inA[0]  == inA[5])	// T T T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if ((inA[0] == inA[1] && inA[0] == inA[2]) && (inA[3] == inA[4] && inA[3] == inA[5]))					// T T T t t t
			row_combo_score <= row_combo_score + 'd2;
		else if (inA[0]  == inA[1] && inA[0] == inA[2] && inA[0] == inA[3] && inA[0] == inA[4])						// T T T T T F 
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[1] == inA[2] && inA[1] == inA[3] && inA[1] == inA[4] && inA[1] == inA[5])						// F T T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[0] == inA[1] && inA[0] == inA[2] && inA[0] == inA[3])											// T T T T F F 
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[1] == inA[2] && inA[1] == inA[3] && inA[1] == inA[4])											// F T T T T F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[2] == inA[3] && inA[2] == inA[4] && inA[2] == inA[5])											// F F T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[1] == inA[2] && inA[1] == inA[3])																// F T T T F F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[2] == inA[3] && inA[2] == inA[4])																// F F T T T F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[0] == inA[1] && inA[0] == inA[2])																// T T T F F F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[3] == inA[4] && inA[3] == inA[5])																// F F F T T T
			row_combo_score <= row_combo_score + 'd1;
		else 
			row_combo_score <= row_combo_score;
	end
//---------------------------------------------------------------------
//   CACULATE ROW COMBO SCORE-1 (6-11)                        
//---------------------------------------------------------------------
	else if (nstate == ST_CALCULATE_COMBO && counter == 'd1)	
	begin
		if (inA[6]  == inA[7] && inA[6] == inA[8] && inA[6] == inA[9] && inA[6]  == inA[10] && inA[6]  == inA[11])		// T T T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if ((inA[6] == inA[7] && inA[6] == inA[8]) && (inA[9] == inA[10] && inA[9] == inA[11]))					// T T T t t t
			row_combo_score <= row_combo_score + 'd2;
		else if (inA[6]  == inA[7] && inA[6] == inA[8] && inA[6] == inA[9] && inA[6] == inA[10])						// T T T T T F 
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[7] == inA[8] && inA[7] == inA[9] && inA[7] == inA[10] && inA[7] == inA[11])						// F T T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[6] == inA[7] && inA[6] == inA[8] && inA[6] == inA[9])												// T T T T F F 
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[7] == inA[8] && inA[7] == inA[9] && inA[7] == inA[10])												// F T T T T F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[8] == inA[9] && inA[8] == inA[10] && inA[8] == inA[11])											// F F T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[7] == inA[8] && inA[7] == inA[9])																	// F T T T F F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[8] == inA[9] && inA[8] == inA[10])																	// F F T T T F
			row_combo_score <= row_combo_score + 'd1;	
		else if (inA[6] == inA[7] && inA[6] == inA[8])																	// T T T F F F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[9] == inA[10] && inA[9] == inA[11])																// F F F T T T
			row_combo_score <= row_combo_score + 'd1;
		else 
			row_combo_score <= row_combo_score;
    end
//---------------------------------------------------------------------
//   CACULATE ROW COMBO SCORE-2 (12-17)                       
//---------------------------------------------------------------------
	else if (nstate == ST_CALCULATE_COMBO && counter == 'd2)	
	begin
	    if (inA[12]  == inA[13] && inA[12] == inA[14] && inA[12] == inA[15] && inA[12]  == inA[16] && inA[12]  == inA[17])	// T T T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if ((inA[12] == inA[13] && inA[12] == inA[14]) && (inA[15] == inA[16] && inA[15] == inA[17]))					// T T T t t t
			row_combo_score <= row_combo_score + 'd2;
		else if (inA[12]  == inA[13] && inA[12] == inA[14] && inA[12] == inA[15] && inA[12] == inA[16])						// T T T T T F 
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[13] == inA[14] && inA[13] == inA[15] && inA[13] == inA[16] && inA[13] == inA[17])						// F T T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[12] == inA[13] && inA[12] == inA[14] && inA[12] == inA[15])											// T T T T F F 
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[13] == inA[14] && inA[13] == inA[15] && inA[13] == inA[16])											// F T T T T F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[14] == inA[15] && inA[14] == inA[16] && inA[14] == inA[17])											// F F T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[13] == inA[14] && inA[13] == inA[15])																	// F T T T F F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[14] == inA[15] && inA[14] == inA[16])																	// F F T T T F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[12] == inA[13] && inA[12] == inA[14])																	// T T T F F F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[15] == inA[16] && inA[15] == inA[17])																	// F F F T T T
			row_combo_score <= row_combo_score + 'd1;
		else 
			row_combo_score <= row_combo_score;	
	end
//---------------------------------------------------------------------
//   CACULATE ROW COMBO SCORE-3 (18-23)                       
//---------------------------------------------------------------------
	else if (nstate == ST_CALCULATE_COMBO && counter == 'd3)	
	begin
		if (inA[18]  == inA[19] && inA[18] == inA[20] && inA[18] == inA[21] && inA[18]  == inA[22] && inA[18]  == inA[23])	// T T T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if ((inA[18] == inA[19] && inA[18] == inA[20]) && (inA[21] == inA[22] && inA[21] == inA[23]))					// T T T t t t
			row_combo_score <= row_combo_score + 'd2;
		else if (inA[18]  == inA[19] && inA[18] == inA[20] && inA[18] == inA[21] && inA[18] == inA[22])						// T T T T T F 
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[19] == inA[20] && inA[19] == inA[21] && inA[19] == inA[22] && inA[19] == inA[23])						// F T T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[18] == inA[19] && inA[18] == inA[20] && inA[18] == inA[21])											// T T T T F F 
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[19] == inA[20] && inA[19] == inA[21] && inA[19] == inA[22])											// F T T T T F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[20] == inA[21] && inA[20] == inA[22] && inA[20] == inA[23])											// F F T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[19] == inA[20] && inA[19] == inA[21])																	// F T T T F F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[20] == inA[21] && inA[20] == inA[22])																	// F F T T T F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[18] == inA[19] && inA[18] == inA[20])																	// T T T F F F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[21] == inA[22] && inA[21] == inA[23])																	// F F F T T T
			row_combo_score <= row_combo_score + 'd1;

		else 
			row_combo_score <= row_combo_score;	
	end

//---------------------------------------------------------------------
//   CACULATE ROW COMBO SCORE-4 (24-29)                       
//---------------------------------------------------------------------
	else if (nstate == ST_CALCULATE_COMBO && counter == 'd4)	
	begin
		if (inA[24]  == inA[25] && inA[24] == inA[26] && inA[24] == inA[27] && inA[24]  == inA[28] && inA[24]  == inA[29])	// T T T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if ((inA[24] == inA[25] && inA[24] == inA[26]) && (inA[27] == inA[28] && inA[27] == inA[29]))					// T T T t t t
			row_combo_score <= row_combo_score + 'd2;	
		else if (inA[24]  == inA[25] && inA[24] == inA[26] && inA[24] == inA[27] && inA[24] == inA[28])						// T T T T T F 
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[25] == inA[26] && inA[25] == inA[27] && inA[25] == inA[28] && inA[25] == inA[29])						// F T T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[24] == inA[25] && inA[24] == inA[26] && inA[24] == inA[27])											// T T T T F F 
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[25] == inA[26] && inA[25] == inA[27] && inA[25] == inA[28])											// F T T T T F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[26] == inA[27] && inA[26] == inA[28] && inA[26] == inA[29])											// F F T T T T
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[25] == inA[26] && inA[25] == inA[27])																	// F T T T F F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[26] == inA[27] && inA[26] == inA[28])																	// F F T T T F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[24] == inA[25] && inA[24] == inA[26])																	// T T T F F F
			row_combo_score <= row_combo_score + 'd1;
		else if (inA[27] == inA[28] && inA[27] == inA[29])																	// F F F T T T
			row_combo_score <= row_combo_score + 'd1;
		else 
			row_combo_score <= row_combo_score;
	end
	else if (nstate == ST_IDLE)
		row_combo_score <= 'd0;	
	else 
		row_combo_score <= row_combo_score;
end






//---------------------------------------------------------------------
//   CACULATE COLUMN COMBO SCORE-0 (0, 6, 12, 18, 24)                         
//---------------------------------------------------------------------
always@ (posedge clk or negedge rst_n)	
begin
	if (!rst_n)	
	begin
		col_combo_score <= 'd0;
	end
	
	else if (nstate == ST_CALCULATE_COMBO && counter == 'd5)	
	begin
		if (inA[0] == inA[6] && inA[0] == inA[12] && inA[0] == inA[18] && inA[0] == inA[24])	// T T T T T
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[0]   == inA[6] && inA[0]  == inA[12] && inA[0] == inA[18])					// T T T T F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[6]   == inA[12] && inA[6] == inA[18] && inA[6] == inA[24])					// F T T T T
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[0]   == inA[6] && inA[0]  == inA[12])										// T T T F F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[6]   == inA[12] && inA[6] == inA[18])										// F T T T F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[12] == inA[18] && inA[12] == inA[24])										// F F T T T
			col_combo_score <= col_combo_score + 'd1;
		else
			col_combo_score <= col_combo_score;
	end
//---------------------------------------------------------------------
//   CACULATE COLUMN COMBO SCORE-1 (1, 7, 13, 19, 25)                         
//---------------------------------------------------------------------
	else if (nstate == ST_CALCULATE_COMBO && counter == 'd6)	
	begin
		if (inA[1] == inA[7] && inA[1] == inA[13] && inA[1] == inA[19] && inA[1] == inA[25])	// T T T T T
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[1]   == inA[7] && inA[1]  == inA[13] && inA[1] == inA[19])					// T T T T F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[7]   == inA[13] && inA[7] == inA[19] && inA[7] == inA[25])					// F T T T T
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[1]   == inA[7] && inA[1]  == inA[13])										// T T T F F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[7]   == inA[13] && inA[7] == inA[19])										// F T T T F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[13] == inA[19] && inA[13] == inA[25])										// F F T T T
			col_combo_score <= col_combo_score + 'd1;
		else
			col_combo_score <= col_combo_score;
	end
//---------------------------------------------------------------------
//   CACULATE COLUMN COMBO SCORE-2 (2, 8, 14, 20, 26)                         
//---------------------------------------------------------------------
	else if (nstate == ST_CALCULATE_COMBO && counter == 'd7)	
	begin
		if (inA[2] == inA[8] && inA[2] == inA[14] && inA[2] == inA[20] && inA[2] == inA[26])	// T T T T T
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[2]   == inA[8] && inA[2]  == inA[14] && inA[2] == inA[20])					// T T T T F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[8]   == inA[14] && inA[8] == inA[20] && inA[8] == inA[26])					// F T T T T
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[2]   == inA[8] && inA[2]  == inA[14])										// T T T F F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[8]   == inA[14] && inA[8] == inA[20])										// F T T T F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[14] == inA[20] && inA[14] == inA[26])										// F F T T T
			col_combo_score <= col_combo_score + 'd1;
		else
			col_combo_score <= col_combo_score;
    end
//---------------------------------------------------------------------
//   CACULATE COLUMN COMBO SCORE-3 (3, 9, 15, 21, 27)                         
//---------------------------------------------------------------------
	else if (nstate == ST_CALCULATE_COMBO && counter == 'd8)	
	begin
		if (inA[3] == inA[9] && inA[3] == inA[15] && inA[3] == inA[21] && inA[3] == inA[27])	// T T T T T
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[3]   == inA[9] && inA[3]  == inA[15] && inA[3] == inA[21])					// T T T T F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[9]   == inA[15] && inA[9] == inA[21] && inA[9] == inA[27])					// F T T T T
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[3]   == inA[9] && inA[3]  == inA[15])										// T T T F F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[9]   == inA[15] && inA[9] == inA[21])										// F T T T F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[15] == inA[21] && inA[15] == inA[27])										// F F T T T
			col_combo_score <= col_combo_score + 'd1;
		else
			col_combo_score <= col_combo_score;
    end
//---------------------------------------------------------------------
//   CACULATE COLUMN COMBO SCORE-4 (4, 10, 16, 22, 28)                         
//---------------------------------------------------------------------
	else if (nstate == ST_CALCULATE_COMBO && counter == 'd9)	
	begin
		if (inA[4] == inA[10] && inA[4] == inA[16] && inA[4] == inA[22] && inA[4] == inA[28])	// T T T T T
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[4]   == inA[10] && inA[4]  == inA[16] && inA[4] == inA[22])				// T T T T F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[10]   == inA[16] && inA[10] == inA[22] && inA[10] == inA[28])				// F T T T T
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[4]   == inA[10] && inA[4]  == inA[16])										// T T T F F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[10]   == inA[16] && inA[10] == inA[22])									// F T T T F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[16] == inA[22] && inA[16] == inA[28])										// F F T T T
			col_combo_score <= col_combo_score + 'd1;
		else
			col_combo_score <= col_combo_score;
	end
//---------------------------------------------------------------------
//   CACULATE COLUMN COMBO SCORE-5 (5, 11, 17, 23, 29)                         
//---------------------------------------------------------------------
	else if (nstate == ST_CALCULATE_COMBO && counter == 'd10)	
	begin
		if (inA[5] == inA[11] && inA[5] == inA[17] && inA[5] == inA[23] && inA[5] == inA[29])	// T T T T T
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[5]   == inA[11] && inA[5]  == inA[17] && inA[5] == inA[23])				// T T T T F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[11]   == inA[17] && inA[11] == inA[23] && inA[11] == inA[29])				// F T T T T
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[5]   == inA[11] && inA[5]  == inA[17])										// T T T F F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[11]   == inA[17] && inA[11] == inA[23])									// F T T T F
			col_combo_score <= col_combo_score + 'd1;
		else if (inA[17] == inA[23] && inA[17] == inA[29])										// F F T T T
			col_combo_score <= col_combo_score + 'd1;	
		else
			col_combo_score <= col_combo_score;
	end
	else if (nstate == ST_IDLE)
		col_combo_score <= 'd0;
	else
		col_combo_score <= col_combo_score;
end




//---------------------------------------------------------------------
//   OUTPUT (TOTAL COMBO SCORE = ROW_COMBO_SCORE + COLUMN_)                         
//---------------------------------------------------------------------
always@ (posedge clk or negedge rst_n)	
begin
	if (!rst_n)	
	begin
		out_combo <= 4'd0;
	end
	
	else if (nstate == ST_OUTPUT)
	begin
		case (counter)
			'd11 : 
				out_combo <= row_combo_score;
			
			'd12 :
				out_combo <= col_combo_score;
		default :
			out_combo <= out_combo;
		endcase
	end
	else
		out_combo <= 'd0;
end
		
always@ (posedge clk or negedge rst_n)	
begin
	if(!rst_n)
		out_valid <= 'd0;
	else if (counter >= 'd11 && nstate == ST_OUTPUT)
		out_valid <= 'd1;
	else
		out_valid <= 'd0;


end
//---------------------------------------------------------------------
//   FINITE-STATE MACHINE (FSM)                                          
//---------------------------------------------------------------------
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		cstate <= ST_IDLE;
	else
		cstate <= nstate;
end

always@ (in_valid_1 or nstate or in_valid_2 or cstate)	begin
	case (cstate) 
		ST_IDLE :				begin 		// ST_IDLE == 0
			if (in_valid_1 == 'd1)
				nstate = ST_INPUT_1;
			else
				nstate = ST_IDLE;
		end

		ST_INPUT_1: begin
			if (in_valid_1 == 'd0)
				nstate = ST_WAIT;
			else
				nstate = ST_INPUT_1;
		end

		ST_WAIT: begin
			if (in_valid_2 == 'd1)
				nstate = ST_INPUT_2;
			else
				nstate = ST_WAIT;
		end
		
		ST_INPUT_1 :			begin 		//  ST_INPUT_1 == 1
			if (in_valid_2 != 'd1)
				nstate = ST_INPUT_1;
			else
				nstate = ST_INPUT_2;
		end

		/*ST_DELAY :			begin 		//  ST_DELAY == 9
			if (in_valid_2 == 'd1)
				nstate = ST_INPUT_2;
			else
				nstate = ST_DELAY;
		end*/


		/*ST_DELAY	:			begin 		// ST_TMP_CLK == 3
			//if (counter != 'd1)
				nstate = ST_INPUT_2;
			//else 
			//	nstate = ST_CALCULATE_COMBO;
		end*/

		ST_INPUT_2 	:			begin 		// ST_INPUT_2 == 2
			if (in_valid_2 == 'd1)
				nstate = ST_INPUT_2;
			else 
				nstate = ST_TMP_CLK;
		end

		ST_TMP_CLK	:			begin 		// ST_TMP_CLK == 3
			//if (counter != 'd1)
				nstate = ST_CALCULATE_COMBO;
			//else 
			//	nstate = ST_CALCULATE_COMBO;
			
		end

		ST_CALCULATE_COMBO :	begin 		// ST_CALCULATE_COMBO == 4
			if (counter >= 'd11) // counter <= 'd0
				nstate = ST_OUTPUT;
			else 
				nstate = ST_CALCULATE_COMBO;
		end

		ST_OUTPUT :	   			begin		 // ST_OUTPUT == 5
		if (counter == 'd13)
				nstate = ST_IDLE;
			else 
				nstate = ST_OUTPUT;
		end
		
		default:	begin
			nstate = ST_IDLE;
		end
	endcase
end

endmodule