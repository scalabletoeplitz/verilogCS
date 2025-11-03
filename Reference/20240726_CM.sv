`include "Usertype_PKG.sv"

module CM(input clk, INF.DESIGN inf);
import usertype::*;		

parameter	ST_IDLE				=	'd0,
			ST_INPUT_INSERT		=	'd1,
			ST_OUTPUT_INSERT	=	'd2,
			
			ST_INPUT_MAKE		=	'd3,
			ST_INPUT_MAKE_UD	=	'd4,
			ST_FUCK				=	'd5,
			ST_GET_UNIT			=	'd6,
			ST_GET_AMOUNT		=	'd7,
			ST_MAKE 			=	'd8,
			ST_OUTPUT_MAKE 		=	'd9,
			ST_OUTPUT_BAD_MAKE	=	'd10;

logic [3:0]	cs, ns;

logic [2:0]	ratio_espresso, ratio_milk, ratio_chocolate, ratio_froth;

logic [9:0]	coffee_size;

logic [3:0]	counter;

logic [9:0] denominator;
logic [9:0] unit;

logic [9:0]	amount_espresso, amount_milk, amount_chocolate, amount_froth;

flavor flvr;

logic [2:0] c0, c2, c3, c4, c6;
logic [1:0] lcd;

always_ff @(posedge clk or negedge inf.rst_n)	begin
	if (!inf.rst_n)						counter <= 'd0;
	else if (ns == ST_INPUT_MAKE_UD)	counter <= counter + 'd1;
	else								counter <= 'd0;
end

always_ff @(posedge clk or negedge inf.rst_n)	begin
	if (!inf.rst_n)	begin
		ratio_espresso	<= 'd0;
		ratio_milk		<= 'd0;
		ratio_chocolate	<= 'd0;
		ratio_froth		<= 'd0;
	end

	else if (ns == ST_INPUT_MAKE)	begin
		case (inf.flavor_btn)
			latte:	begin
				ratio_espresso	<= 'd2;
				ratio_milk		<= 'd1;
				ratio_chocolate	<= 'd0;
				ratio_froth		<= 'd2;
			end

			cappuccino:	begin
				ratio_espresso	<= 'd2;
				ratio_milk		<= 'd1;
				ratio_chocolate	<= 'd0;
				ratio_froth		<= 'd1;
			end

			mocha:	begin
				ratio_espresso	<= 'd1;
				ratio_milk		<= 'd1;
				ratio_chocolate	<= 'd1;
				ratio_froth		<= 'd0;
			end

			default:	begin
				ratio_espresso <= 'd0;
			end
		endcase
	end

	else if (ns == ST_INPUT_MAKE_UD)	begin
		ratio_froth		<= inf.ratio;
		ratio_chocolate	<= ratio_froth;
		ratio_milk		<= ratio_chocolate;
		ratio_espresso	<= ratio_milk;
	end

	else if (ns == ST_FUCK)	begin
		case (lcd)
			'd1:	begin
				if (ratio_espresso != 'd0)	ratio_espresso	<= 'd1;
				else						ratio_espresso	<= 'd0;
				if (ratio_milk != 'd0)		ratio_milk 		<= 'd1;
				else						ratio_milk		<= 'd0;
				if (ratio_chocolate != 'd0)	ratio_chocolate <= 'd1;
				else						ratio_chocolate <= 'd0;
				if (ratio_froth != 'd0)		ratio_froth		<= 'd1;
				else						ratio_froth		<= 'd0;
			end

			'd2:	begin
				if (ratio_espresso != 'd0)	ratio_espresso	<= ratio_espresso	/ 'd2;
				else						ratio_espresso	<= ratio_espresso;
				if (ratio_milk != 'd0)		ratio_milk 		<= ratio_milk		/ 'd2;
				else						ratio_milk		<= ratio_milk;
				if (ratio_chocolate != 'd0)	ratio_chocolate <= ratio_chocolate	/ 'd2;
				else						ratio_chocolate <= ratio_chocolate;
				if (ratio_froth != 'd0)		ratio_froth		<= ratio_froth		/ 'd2;
				else						ratio_froth		<= ratio_froth;
			end

			'd3:	begin
				if (ratio_espresso != 'd0)	ratio_espresso	<= ratio_espresso	/ 'd3;
				else						ratio_espresso	<= ratio_espresso;
				if (ratio_milk != 'd0)		ratio_milk 		<= ratio_milk		/ 'd3;
				else						ratio_milk		<= ratio_milk;
				if (ratio_chocolate != 'd0)	ratio_chocolate <= ratio_chocolate	/ 'd3;
				else						ratio_chocolate <= ratio_chocolate;
				if (ratio_froth != 'd0)		ratio_froth		<= ratio_froth		/ 'd3;
				else						ratio_froth		<= ratio_froth;
			end

			default:	begin
				ratio_espresso	<= ratio_espresso;
			end
		endcase
	end

	else	begin
		ratio_espresso	<= ratio_espresso;
		ratio_milk		<= ratio_milk;
		ratio_chocolate	<= ratio_chocolate;
		ratio_froth		<= ratio_froth;
	end
end

always_ff @(posedge clk or negedge inf.rst_n)	begin
	if (!inf.rst_n)	begin
		c0 <= 'd0;
		c2 <= 'd0;
		c3 <= 'd0;
		c4 <= 'd0;
		c6 <= 'd0;
	end

	else if (ns == ST_IDLE)	begin
		c0 <= 'd0;
		c2 <= 'd0;
		c3 <= 'd0;
		c4 <= 'd0;
		c6 <= 'd0;
	end

	else if (ns == ST_INPUT_MAKE_UD)	begin
		case (inf.ratio)
			'd0:		c0 <= c0 + 'd1;
			'd2:		c2 <= c2 + 'd1;
			'd3:		c3 <= c3 + 'd1;
			'd4:		c4 <= c4 + 'd1;
			'd6:		c6 <= c6 + 'd1;
			default:	c2 <= c2;
		endcase
	end

	else	begin
		c0 <= c0;
		c2 <= c2;
		c3 <= c3;
		c4 <= c4;
		c6 <= c6;
	end
end

always_ff @(posedge clk or negedge inf.rst_n)	begin
	if (!inf.rst_n)				lcd <= 'd0;
	else if (ns == ST_IDLE)		lcd <= 'd0;
	else if (ns == ST_INPUT_MAKE_UD && counter == 'd3)	begin
		if (((ratio_milk == 'd0) || (ratio_milk == 'd1)) && ((ratio_chocolate == 'd0) || (ratio_chocolate == 'd1)) && ((ratio_froth == 'd0) || (ratio_froth == 'd1)) && ((inf.ratio == 'd0) || (inf.ratio == 'd1)))
								lcd <= 'd1;
		else if (((ratio_milk == 'd0) || (ratio_milk == 'd2)) && ((ratio_chocolate == 'd0) || (ratio_chocolate == 'd2)) && ((ratio_froth == 'd0) || (ratio_froth == 'd2)) && ((inf.ratio == 'd0) || (inf.ratio == 'd2)))
								lcd <= 'd1;
		else if (((ratio_milk == 'd0) || (ratio_milk == 'd3)) && ((ratio_chocolate == 'd0) || (ratio_chocolate == 'd3)) && ((ratio_froth == 'd0) || (ratio_froth == 'd3)) && ((inf.ratio == 'd0) || (inf.ratio == 'd3)))
								lcd <= 'd1;
		else if (((ratio_milk == 'd0) || (ratio_milk == 'd4)) && ((ratio_chocolate == 'd0) || (ratio_chocolate == 'd4)) && ((ratio_froth == 'd0) || (ratio_froth == 'd4)) && ((inf.ratio == 'd0) || (inf.ratio == 'd4)))
								lcd <= 'd1;
		else if (((ratio_milk == 'd0) || (ratio_milk == 'd5)) && ((ratio_chocolate == 'd0) || (ratio_chocolate == 'd5)) && ((ratio_froth == 'd0) || (ratio_froth == 'd5)) && ((inf.ratio == 'd0) || (inf.ratio == 'd5)))
								lcd <= 'd1;
		else if (((ratio_milk == 'd0) || (ratio_milk == 'd6)) && ((ratio_chocolate == 'd0) || (ratio_chocolate == 'd6)) && ((ratio_froth == 'd0) || (ratio_froth == 'd6)) && ((inf.ratio == 'd0) || (inf.ratio == 'd6)))
								lcd <= 'd1;
		else if (((ratio_milk == 'd0) || (ratio_milk == 'd7)) && ((ratio_chocolate == 'd0) || (ratio_chocolate == 'd7)) && ((ratio_froth == 'd0) || (ratio_froth == 'd7)) && ((inf.ratio == 'd0) || (inf.ratio == 'd7)))
								lcd <= 'd1;
		else if ((c0 + c2 + c4 + c6) == 'd3 && (inf.ratio == 'd0 || inf.ratio == 'd2 || inf.ratio == 'd4 || inf.ratio == 'd6))
								lcd <= 'd2;
		else if ((c0 + c3 + c6) == 'd3 && (inf.ratio == 'd0 || inf.ratio == 'd3 || inf.ratio == 'd6))
								lcd <= 'd3;
		else
								lcd <= 'd0;
	end
	else						lcd <= lcd;
end

always_ff @(posedge clk or negedge inf.rst_n)	begin
	if (!inf.rst_n)						denominator <= 'd0;
	else if (ns == ST_IDLE)				denominator <= 'd0;
	else if (ns == ST_INPUT_MAKE)	begin
		case (inf.flavor_btn)
			latte:						denominator <= 'd5;
			cappuccino:					denominator <= 'd4;
			mocha:						denominator <= 'd3;
			default:					denominator <= denominator;
		endcase
	end
	else if (ns == ST_INPUT_MAKE_UD)	denominator <= denominator + inf.ratio;
	else if (ns == ST_FUCK)	begin
		case (lcd)
			'd1:						denominator <= (ratio_espresso[0] | ratio_espresso[1] | ratio_espresso[2]) + (ratio_milk[0] | ratio_milk[1] | ratio_milk[2]) + (ratio_chocolate[0] | ratio_chocolate[1] | ratio_chocolate[2]) + (ratio_froth[0] | ratio_froth[1] | ratio_froth[2]);
			'd2:						denominator <= denominator / 'd2;
			'd3:						denominator <= denominator / 'd3;
			default:					denominator <= denominator;
		endcase
	end
	else								denominator <= denominator;
end

always_ff @(posedge clk or negedge inf.rst_n)	begin
	if (!inf.rst_n)		coffee_size <= 'd0;
	else if (ns == ST_INPUT_MAKE || (ns == ST_INPUT_MAKE_UD && counter == 'd0))	begin
		case (inf.required_size)
			s:			coffee_size <= 'd240;
			m:			coffee_size <= 'd360;
			l:			coffee_size <= 'd480;
			xl:			coffee_size <= 'd600;
			default:	coffee_size <= 'd0;
		endcase
	end
	else				coffee_size <= coffee_size;
end

always_ff @(posedge clk or negedge inf.rst_n)	begin
	if (!inf.rst_n)																flvr <= no_coffee;
	else if (ns == ST_INPUT_MAKE || (ns == ST_INPUT_MAKE_UD && counter == 'd0))	flvr <= inf.flavor_btn;
	else																		flvr <= flvr;
end

always_ff @(posedge clk or negedge inf.rst_n)	begin
	if (!inf.rst_n)				unit <= 'd0;
	else if (ns == ST_GET_UNIT)	unit <= coffee_size / denominator;
	else						unit <= unit;
end

always_ff @(posedge clk or negedge inf.rst_n)	begin
	if (!inf.rst_n)	begin
		amount_espresso 	<= 'd0;
		amount_milk 		<= 'd0;
		amount_chocolate 	<= 'd0;
		amount_froth 		<= 'd0;
	end

	else if (ns == ST_GET_AMOUNT)	begin
		amount_espresso 	<= ratio_espresso	* unit;
		amount_milk 		<= ratio_milk		* unit;
		amount_chocolate 	<= ratio_chocolate	* unit;
		amount_froth 		<= ratio_froth		* unit;
	end

	else	begin
		amount_espresso 	<= amount_espresso;
		amount_milk 		<= amount_milk;
		amount_chocolate 	<= amount_chocolate;
		amount_froth 		<= amount_froth;
	end
end

always_ff @(posedge clk or negedge inf.rst_n)	begin
	if (!inf.rst_n)	begin
		inf.window.espresso.led			<= red;
		inf.window.espresso.monitor 	<= 'd0;
		inf.window.milk.led				<= red;
		inf.window.milk.monitor			<= 'd0;
		inf.window.chocolate.led		<= red;
		inf.window.chocolate.monitor	<= 'd0;
		inf.window.froth.led			<= red;
		inf.window.froth.monitor		<= 'd0;
	end
	
	else if (ns == ST_IDLE)	begin
		if (inf.window.espresso.monitor == 'd0)	inf.window.espresso.led		<= red;
		else											inf.window.espresso.led		<= green;
		if (inf.window.milk.monitor == 'd0)			inf.window.milk.led			<= red;
		else											inf.window.milk.led			<= green;
		if (inf.window.chocolate.monitor == 'd0)	inf.window.chocolate.led	<= red;
		else											inf.window.chocolate.led	<= green;
		if (inf.window.froth.monitor == 'd0)			inf.window.froth.led		<= red;
		else											inf.window.froth.led		<= green;
	end
	
	else if (ns == ST_INPUT_INSERT)	begin
		case (inf.select_i)
			espresso:	begin
				if (inf.supply == 'd0)	inf.window.espresso.led <= inf.window.espresso.led;
				else					inf.window.espresso.led <= green;
				inf.window.espresso.monitor <= inf.window.espresso.monitor + inf.supply;
			end
			
			milk:	begin
				if (inf.supply == 'd0)	inf.window.milk.led <= inf.window.milk.led;
				else					inf.window.milk.led <= green;
				inf.window.milk.monitor <= inf.window.milk.monitor + inf.supply;
			end
			
			chocolate:	begin
				if (inf.supply == 'd0)	inf.window.chocolate.led <= inf.window.chocolate.led;
				else					inf.window.chocolate.led <= green;
				inf.window.chocolate.monitor <= inf.window.chocolate.monitor + inf.supply;
			end
			
			froth:	begin
				if (inf.supply == 'd0)	inf.window.froth.led <= inf.window.froth.led;
				else					inf.window.froth.led <= green;
				inf.window.froth.monitor <= inf.window.froth.monitor + inf.supply;
			end
			
			default:	begin
				inf.window.espresso.led			<= inf.window.espresso.led;
			end
		endcase
	end

	else if (ns == ST_MAKE)	begin
		if (inf.window.espresso.monitor == amount_espresso)	inf.window.espresso.led		<= red;
		else											inf.window.espresso.led		<= green;
		if (inf.window.milk.monitor == amount_milk)			inf.window.milk.led			<= red;
		else											inf.window.milk.led			<= green;
		if (inf.window.chocolate.monitor == amount_chocolate)	inf.window.chocolate.led	<= red;
		else											inf.window.chocolate.led	<= green;
		if (inf.window.froth.monitor == amount_froth)			inf.window.froth.led		<= red;
		else											inf.window.froth.led		<= green;

		inf.window.espresso.monitor 		<= inf.window.espresso.monitor	- amount_espresso;
		inf.window.milk.monitor			<= inf.window.milk.monitor		- amount_milk;
		inf.window.chocolate.monitor	<= inf.window.chocolate.monitor	- amount_chocolate;
		inf.window.froth.monitor		<= inf.window.froth.monitor		- amount_froth;
	end
	
	else if (ns == ST_OUTPUT_BAD_MAKE)	begin
		if (inf.window.espresso.monitor < amount_espresso)	inf.window.espresso.led		<= red;
		else											inf.window.espresso.led		<= green;
		if (inf.window.milk.monitor < amount_milk)			inf.window.milk.led			<= red;
		else											inf.window.milk.led			<= green;
		if (inf.window.chocolate.monitor < amount_chocolate)	inf.window.chocolate.led	<= red;
		else											inf.window.chocolate.led	<= green;
		if (inf.window.froth.monitor < amount_froth)			inf.window.froth.led		<= red;
		else											inf.window.froth.led		<= green;											
	end
	
	else begin
		inf.window.espresso.led			<= inf.window.espresso.led;
		inf.window.espresso.monitor 	<= inf.window.espresso.monitor;
		inf.window.milk.led				<= inf.window.milk.led;
		inf.window.milk.monitor			<= inf.window.milk.monitor;
		inf.window.chocolate.led		<= inf.window.chocolate.led;
		inf.window.chocolate.monitor	<= inf.window.chocolate.monitor;
		inf.window.froth.led			<= inf.window.froth.led;
		inf.window.froth.monitor		<= inf.window.froth.monitor;
	end
end

always_ff @(posedge clk or negedge inf.rst_n)	begin
	if (!inf.rst_n)						inf.flavor_out <= no_coffee;
	else if (ns == ST_OUTPUT_BAD_MAKE)	inf.flavor_out <= no_coffee;
	else if (ns == ST_OUTPUT_MAKE) 		inf.flavor_out <= flvr;
	else								inf.flavor_out <= no_coffee;
end

always_ff @(posedge clk or negedge inf.rst_n)	begin
	if (!inf.rst_n)						inf.out_valid <= 'd0;
	else if (ns == ST_OUTPUT_INSERT)	inf.out_valid <= 'd1;
	else if (ns == ST_OUTPUT_BAD_MAKE)	inf.out_valid <= 'd1;
	else if (ns == ST_OUTPUT_MAKE) 		inf.out_valid <= 'd1;
	else								inf.out_valid <= 'd0;
end





always_ff @(posedge clk or negedge inf.rst_n)	begin
	if (!inf.rst_n)	cs <= ST_IDLE;
	else			cs <= ns;
end

always_comb	begin
	case (cs)
		ST_IDLE:	begin
			if (inf.select_i != none)				ns = ST_INPUT_INSERT;
			else if (inf.flavor_btn != no_coffee)	begin
				if (inf.flavor_btn == user_define)	ns = ST_INPUT_MAKE_UD;
				else								ns = ST_INPUT_MAKE;
			end
			else									ns = ST_IDLE;
		end

		/**/
		
		ST_INPUT_INSERT:	begin
			if (inf.select_i != none)	ns = ST_INPUT_INSERT;
			else						ns = ST_OUTPUT_INSERT;
		end
		
		ST_OUTPUT_INSERT:	begin
			ns = ST_IDLE;
		end

		/**/

		ST_INPUT_MAKE:	begin
			ns = ST_GET_UNIT;
		end

		ST_INPUT_MAKE_UD:	begin
			if (counter == 'd4)	ns = ST_FUCK;
			else				ns = ST_INPUT_MAKE_UD;
		end

		ST_FUCK:	begin
			ns = ST_GET_UNIT;
		end

		ST_GET_UNIT:	begin
			ns = ST_GET_AMOUNT;
		end

		ST_GET_AMOUNT:	begin
			if (inf.window.espresso.monitor < amount_espresso || inf.window.milk.monitor < amount_milk || inf.window.chocolate.monitor < amount_chocolate || inf.window.froth.monitor < amount_froth)
				ns = ST_OUTPUT_BAD_MAKE;
			else
				ns = ST_MAKE;
		end
		
		ST_MAKE:	begin
			ns = ST_OUTPUT_MAKE;
		end

		ST_OUTPUT_MAKE:	begin
			ns = ST_IDLE;
		end

		ST_OUTPUT_BAD_MAKE:	begin
			ns = ST_IDLE;
		end

		/**/

		default:	begin
			ns = ST_IDLE;
		end
	endcase
end

endmodule
