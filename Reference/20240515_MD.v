module moduleName (
    // input signals
    clk, 
    rst_n, 
    in_valid_1, 
    in_valid_2, 
    rotate_flag,
    in_score, 
    in_rotation,
    in_dart,
    //output signals
    out_valid,
    out_sum
);
    
//---------------------------------------------------------------------
//   INPUT AND OUTPUT DECLARATION                         
//---------------------------------------------------------------------
input [0:0] clk, rst_n, in_valid_1, in_valid_2, rotate_flag;
input [2:0] in_score, in_rotation;
input [3:0] in_dart;

output [0:0] out_valid;
output [6:0] out_sum;


//---------------------------------------------------------------------
// PARAMETER DECLARATION
//---------------------------------------------------------------------
















endmodule
/*
module moduleName (
    input [0:0] clk, rst_n, in_valid_1, in_valid_2, rotate_flag,
    input [2:0] in_score, in_rotation,
    input [3:0] in_dart,
    output [0:0] out_valid,
    output [6:0] out_sum
);
    


endmodule */
