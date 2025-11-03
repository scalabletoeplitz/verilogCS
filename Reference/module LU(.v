module LU(
	//input signals
	clk,
	rst_n,
	in_valid,
	in_data,
	//output signals
    out_valid, 
	invertible,
	decomposable,
	out_l,
	out_u
);
//---------------------------------------------------------------------
// INPUT AND OUTPUT DECLARATION
//---------------------------------------------------------------------
//input signals
input clk;
input rst_n;
input in_valid;
input in_data;
//input signals
output reg out_valid;
output reg invertible;
output reg decomposable;
output reg signed[2:0] out_l;
output reg signed[2:0] out_u;
//---------------------------------------------------------------------
// PARAMETER DECLARATION
//---------------------------------------------------------------------
parameter	ST_IDLE 		=	'd0,
			ST_INPUT 		=	'd1,
			ST_DETERMINE	=	'd2,
			ST_PERMUTATION  =	'd3,
			ST_LU_DECOMPOSE =	'd4,
			ST_OUTPUT_1		=	'd5,
			ST_OUTPUT_2		=	'd6;

//---------------------------------------------------------------------
//   WIRE AND REG DECLARATION                             
//---------------------------------------------------------------------
reg [2:0]	cstate, nstate; // cstate = currentstate, nstate = nextstate	
reg [3:0]	counter, L, U; //2^4
reg [0:0]	det_value;
reg signed [2:0] X, Y, Z, inA[8:0], Matrix_I[8:0];

integer i;


//---------------------------------------------------------------------
//   DATA INPUT, Perform Gaussuian Elimination, Obtain L and U                            
//---------------------------------------------------------------------
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
		for (i = 0 ; i < 9 ; i = i + 1)
			inA[i] <= 1'b0;
		X <= 'b0;
		Y <= 'b0;
		Z <= 'b0; 	
	end
	
	else if (nstate == ST_INPUT && counter < 'd9)	begin
		inA[8] <= in_data;
		
		for (i = 7 ; i >= 0 ; i = i - 1)
			inA[i] <= inA[i + 1];
	end

	else if (nstate == ST_LU_DECOMPOSE) begin
		case ( counter )
			'd2 : begin
				if (inA[3] != 0) begin
					X <= inA[3];
					if (inA[0][2:2] == 0) begin
						inA[3] <= inA[3] - inA[0] * inA[3];
						inA[4] <= inA[4] - inA[1] * inA[3];
						inA[5] <= inA[5] - inA[2] * inA[3];
					end
					else begin
						inA[3] <= inA[3] + inA[0] * inA[3];
						inA[4] <= inA[4] + inA[1] * inA[3];
						inA[5] <= inA[5] + inA[2] * inA[3];
					end
				end
				else begin
					Z <= 1'b0;
				end
			end

			'd3: begin
				if (inA[6] != 0) begin
					Y <= inA[6];
					if (inA[0][2:2] == 0) begin
						inA[6] <= inA[6] - inA[0] * inA[6];
						inA[7] <= inA[7] - inA[1] * inA[6];
						inA[8] <= inA[8] - inA[2] * inA[6];
					end
					else begin
						inA[6] <= inA[6] + inA[0] * inA[6];
						inA[7] <= inA[7] + inA[1] * inA[6];
						inA[8] <= inA[8] + inA[2] * inA[6];
					end
				end
				else begin
					Y <= 1'b0;
				end

			end

			'd4 : begin
				if (inA[7] != 0) begin
				Z <= inA[7];
					if (inA[4][2:2] == 0) begin //[2:2] represent positive and negative
						inA[7] <= inA[7] - inA[4] * inA[7];
						inA[8] <= inA[8] - inA[5] * inA[7];
					end 
					else begin
						inA[7] <= inA[7] + inA[4] * inA[7];
						inA[8] <= inA[8] + inA[5] * inA[7];
					end
				end
				else begin
					Z <= 1'b0;
				end
			end

			default: begin
				X <= 'b0;
				Y <= 'b0;
				Z <= 'b0;
			end
		endcase
	end 	
	else if (nstate == ST_PERMUTATION) begin
		case (counter)
			'd0 : begin
				if(inA[0] == 0 && inA[3] == 1) begin
					inA[0] <= inA[3];
					inA[3] <= inA[0];
					inA[1] <= inA[4];
					inA[4] <= inA[1];
					inA[2] <= inA[5];
					inA[5] <= inA[2];
				end
		
				else if(inA[0] == 0 && inA[6] == 1) begin
					inA[0] <= inA[6];
					inA[6] <= inA[0];
					inA[1] <= inA[7];
					inA[7] <= inA[1];
					inA[2] <= inA[8];
					inA[8] <= inA[2];
				end

				else begin
					inA[0] <= inA[0];
					inA[1] <= inA[1];
					inA[2] <= inA[2];
				end
			end

			'd1 : begin
				if((inA[4] == 0 && inA[3] == 0 && inA[7] == 1) || (inA[3] == 0 && inA[4] == 0) || (inA[0] == inA[3] && inA[1] == inA[4])) begin
					inA[3] <= inA[6];
					inA[6] <= inA[3];
					inA[4] <= inA[7];
					inA[7] <= inA[4];
					inA[5] <= inA[8];
					inA[8] <= inA[5];
				end

				else begin
					inA[3] <= inA[3];
					inA[4] <= inA[4];
					inA[5] <= inA[5];
				end
			end	

			default: begin
				inA[0] <= inA[0];
				inA[1] <= inA[1];
				inA[2] <= inA[2];
				inA[3] <= inA[3];
				inA[4] <= inA[4];
				inA[5] <= inA[5];
			end
		endcase
	end

	else begin
		for (i = 0 ; i < 9 ; i = i + 1)
			inA[i] <= inA[i];
	end
end


always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)	begin
			Matrix_I[0] <= 1'b1;
			Matrix_I[1] <= 1'b0;
			Matrix_I[2] <= 1'b0;
			Matrix_I[3] <= 1'b0;
			Matrix_I[4] <= 1'b1;
			Matrix_I[5] <= 1'b0;
			Matrix_I[6] <= 1'b0;
			Matrix_I[7] <= 1'b0;
			Matrix_I[8] <= 1'b1;
	end

	else if (nstate == ST_IDLE) begin
			Matrix_I[0] <= 1'b1;
			Matrix_I[1] <= 1'b0;
			Matrix_I[2] <= 1'b0;
			Matrix_I[3] <= 1'b0;
			Matrix_I[4] <= 1'b1;
			Matrix_I[5] <= 1'b0;
			Matrix_I[6] <= 1'b0;
			Matrix_I[7] <= 1'b0;
			Matrix_I[8] <= 1'b1;
	end

	else if (nstate == ST_LU_DECOMPOSE && counter == 5) begin
			Matrix_I[7] <= inA[4] * Z;
			Matrix_I[6] <= inA[0] * Y;
			Matrix_I[3] <= inA[0] * X;
	end

	else begin 
			Matrix_I[0] <= Matrix_I[0];
			Matrix_I[1] <= Matrix_I[1];
			Matrix_I[2] <= Matrix_I[2];
			Matrix_I[3] <= Matrix_I[3];
			Matrix_I[4] <= Matrix_I[4];
			Matrix_I[5] <= Matrix_I[5];
			Matrix_I[6] <= Matrix_I[6];
			Matrix_I[7] <= Matrix_I[7];
			Matrix_I[8] <= Matrix_I[8];
	end
end


//---------------------------------------------------------------------
//   Counter                                          
//---------------------------------------------------------------------
always@(posedge clk or negedge rst_n) begin
	if (!rst_n)	begin
		counter <= 1'b0;
	end
	else if (nstate == ST_INPUT || nstate == ST_LU_DECOMPOSE || nstate==ST_PERMUTATION || nstate == ST_OUTPUT_2) 
			counter <= counter + 1;
	else 
		counter <= 0;
end
//---------------------------------------------------------------------
//   Determine Invertible                                    
//---------------------------------------------------------------------
always@(posedge clk or negedge rst_n) begin
	if (!rst_n)	begin
		det_value <= 1'b0;
	end
	else if (nstate == ST_DETERMINE) begin
		det_value <= (((inA[0] & inA[4] & inA[8]) + (inA[1] & inA[5] & inA[6]) + (inA[2] & inA[3] & inA[7])) == 
					   ((inA[2] & inA[4] & inA[6]) + (inA[5] & inA[7] & inA[0]) + (inA[8] & inA[1] & inA[3])));

	end
	else
		det_value <= det_value;
end
//---------------------------------------------------------------------
//   Permutation                                    
//---------------------------------------------------------------------



//---------------------------------------------------------------------
//   LU Decomposition                                    
//---------------------------------------------------------------------
always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n) begin
		out_valid <= 'd0;
		invertible <= 'd0;
		decomposable <= 'd0;
		out_l <= 'd0;
		out_u <= 'd0;
	end

	else if (nstate == ST_OUTPUT_1) begin
		out_valid <= 'd1;
		invertible <= 'd0;
		decomposable <= 'd0;
	end

	else if (nstate == ST_OUTPUT_2) begin
		out_valid <= 'd1;
		invertible <= 'd1;
		decomposable <= 'd1;
 									//      'd5???????
		case (counter)
			'd6  : begin
				out_l <= Matrix_I[0];
				out_u <= inA[0];
			end

			'd7  : begin
				out_l <= Matrix_I[1];
				out_u <= inA[1];
			end

			'd8  : begin
				out_l <= Matrix_I[2];
				out_u <= inA[2];
			end

			'd9 : begin
				out_l <= Matrix_I[3];
				out_u <= inA[3];
			end

			'd10  : begin
				out_l <= Matrix_I[4];
				out_u <= inA[4];
			end

			'd11  : begin
				out_l <= Matrix_I[5];
				out_u <= inA[5];
			end

			'd12 : begin
				out_l <= Matrix_I[6];
				out_u <= inA[6];
			end
			'd13 : begin
				out_l <= Matrix_I[7];
				out_u <= inA[7];
			end
			'd14 : begin
				out_l <= Matrix_I[8];
				out_u <= inA[8];
			end
			default : begin
				out_valid <= 'd1;
				invertible <= 'd1;
				decomposable <= 'd1;
			end
		endcase
	end
	else begin
			out_valid    <= 'd0;	
			invertible   <= 'd0;
			decomposable <= 'd0;
			out_u 		 <= 'd0;
			out_l 		 <= 'd0;
	end
end


always@ (posedge clk or negedge rst_n)	begin
	if (!rst_n)
		cstate <= ST_IDLE;
	else
		cstate <= nstate;
end
//---------------------------------------------------------------------
//   Finite-State Machine                                          
//---------------------------------------------------------------------
always@ (*)	begin
	case (cstate) 
		ST_IDLE :	begin
			if (in_valid == 1)
				nstate = ST_INPUT;
			else
				nstate = ST_IDLE;
		end
		
		ST_INPUT :	begin
			if (counter == 9)
				nstate = ST_DETERMINE;
			else
				nstate = ST_INPUT;
		end

		ST_DETERMINE:	begin
			if (det_value == 1)
				nstate = ST_OUTPUT_1;
			else 
				nstate = ST_PERMUTATION;
		end

		ST_PERMUTATION: begin
			if (counter == 2)
				nstate = ST_LU_DECOMPOSE;
			else 
				nstate = ST_PERMUTATION;
		end

		ST_LU_DECOMPOSE:	begin
			if (counter == 6)
				nstate = ST_OUTPUT_2;
			else 
				nstate = ST_LU_DECOMPOSE;
		end
		
		ST_OUTPUT_1:	begin
			nstate = ST_IDLE;
		end

		ST_OUTPUT_2:	begin
		if (counter == 15)
				nstate = ST_IDLE;
			else 
				nstate = ST_OUTPUT_2;
		end
		
		default:	begin
			nstate = ST_IDLE;
		end
	endcase
end


endmodule
