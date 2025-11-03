`include "BCD_unit.v"

module SA (
    // input signal
    clk,
    rst_n,
    in_valid,
    in,

    // output signal
    out_valid,
    out
);
    //-----------------------------------------
    //   Declaration: input and output
    //-----------------------------------------
    input [0:0] clk, rst_n, in_valid;
    input [3:0] in;

    output reg [0:0] out_valid;
    output reg [3:0] out;


    //-----------------------------------------
    //   Declaration: FSM
    //----------------------------------------- 
    parameter S0_IDLE       =     'd0,
              S1_INPUT      =     'd1,
              S2_SORTIN     =     'd2,
              S3_PUTNUM     =     'd3,
              S4_MULTIPLY   =     'd4,
              S5_B2BCD      =     'd5,
              S6_GETBCD     =     'd6,
              S7_OUTPUT     =     'd7;

    parameter INIT = 'd0;

    //-----------------------------------------
    //   Declaration: wire and register
    //-----------------------------------------   
    integer i;

    reg [3:0] cs, ns;
    reg [3:0] in_num [5:0];
    reg [3:0] counter;
    reg [3:0] mid [1:0];
    reg [0:0] flag_compare;
    reg [9:0] number_1, number_2, number_3, number_4;
    reg [19:0] product_1, product_2, product;

    wire [27:0] bcd_wire;
    reg [27:0] bcd;
  

    /***************************************************/    

    // Get data
    always @(posedge clk or negedge rst_n) begin
       
        if (!rst_n) 
            begin
                for (i = 0 ; i < 6 ; i = i + 1)
                    in_num[i] <= INIT; 
            end

        else if (ns == S1_INPUT) 
            begin
                in_num[5] <= in;

                for (i = 5 ; i >= 1 ; i = i - 1) 
                    in_num[i-1] <= in_num[i];
            end

        else  
            begin
                for (i = 0 ; i < 6 ; i = i + 1)
                    in_num[i] <= in_num[i]; 
            end  
    end

    // Sortin
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            begin
                for (i = 0 ; i < 6 ; i = i + 1)
                    in_num[i] <= INIT; 
            end

        else if (ns == S2_SORTIN && counter == 'd6)    
            begin
                // in_num[2] and in_num[3]
                // {in_num[2], in_num[3]} <= 
                // (in_num[2] <= in_num[3])? {in_num[2], in_num[3]} : {in_num[3], in_num[2]};
                if (in_num[2] <= in_num[3])
                    begin
                        in_num[2] <= in_num[2];
                        in_num[3] <= in_num[3];
                    end

                else 
                    begin
                        in_num[2] <= in_num[3];
                        in_num[3] <= in_num[2];
                    end   

                // in_num[4] and in_num[5]
                if (in_num[4] <= in_num[5])
                    begin
                        in_num[4] <= in_num[4];
                        in_num[5] <= in_num[5];
                    end

                else 
                    begin
                        in_num[4] <= in_num[5];
                        in_num[5] <= in_num[4];
                    end 
            end

        else if (ns == S2_SORTIN && counter == 'd7)
            begin
                // in_num[2]: smallest value and in_num[4] 
                if (in_num[2] <= in_num[4])
                    begin
                        in_num[2] <= in_num[2];
                        in_num[4] <= in_num[4];
                    end

                else 
                    begin
                        in_num[2] <= in_num[4];
                        in_num[4] <= in_num[2];
                    end   

                // in_num[3] and in_num[5]: largest value
                if (in_num[3] <= in_num[5])
                    begin
                        in_num[3] <= in_num[3];
                        in_num[5] <= in_num[5];
                    end

                else 
                    begin
                        in_num[3] <= in_num[5];
                        in_num[5] <= in_num[3];
                    end 
            end

        else if (ns == S2_SORTIN && counter == 'd8)
            begin
                 // in_num[3] and in_num[4]
                 // 
                if (in_num[3] <= in_num[4])
                    begin
                        in_num[3] <= in_num[3];
                        in_num[4] <= in_num[4];
                    end

                else 
                    begin
                        in_num[3] <= in_num[4];
                        in_num[4] <= in_num[3];
                    end
            end

        else
            begin
                for (i = 0 ; i < 6 ; i = i + 1)
                    in_num[i] <= in_num[i];
            end
    end

    // number_1
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
           number_1 <= INIT; 

        else if (ns == S1_INPUT && counter == 'd0) 
            begin
                case (in)
                    'd1:    number_1 <= number_1 + 'd10; 
                    'd2:    number_1 <= number_1 + 'd20; 
                    'd3:    number_1 <= number_1 + 'd30; 
                    'd4:    number_1 <= number_1 + 'd40; 
                    'd5:    number_1 <= number_1 + 'd50; 
                    'd6:    number_1 <= number_1 + 'd60; 
                    'd7:    number_1 <= number_1 + 'd70; 
                    'd8:    number_1 <= number_1 + 'd80; 
                    'd9:    number_1 <= number_1 + 'd90; 
                    default: number_1 <= number_1;
                endcase
            end    

        else if (ns == S3_PUTNUM && flag_compare == 'd0) 
            begin
                case (in_num[2])
                    'd1:    number_1 <= number_1 + 'd100 + in_num[4]; 
                    'd2:    number_1 <= number_1 + 'd200 + in_num[4]; 
                    'd3:    number_1 <= number_1 + 'd300 + in_num[4]; 
                    'd4:    number_1 <= number_1 + 'd400 + in_num[4]; 
                    'd5:    number_1 <= number_1 + 'd500 + in_num[4]; 
                    'd6:    number_1 <= number_1 + 'd600 + in_num[4]; 
                    'd7:    number_1 <= number_1 + 'd700 + in_num[4]; 
                    'd8:    number_1 <= number_1 + 'd800 + in_num[4]; 
                    'd9:    number_1 <= number_1 + 'd900 + in_num[4];
                    default: number_1 <= number_1;
                endcase
            end   

        else if (ns == S3_PUTNUM && flag_compare == 'd1) 
            begin
                case (in_num[3])
                    'd1:    number_1 <= number_1 + 'd100 + in_num[5]; 
                    'd2:    number_1 <= number_1 + 'd200 + in_num[5]; 
                    'd3:    number_1 <= number_1 + 'd300 + in_num[5]; 
                    'd4:    number_1 <= number_1 + 'd400 + in_num[5]; 
                    'd5:    number_1 <= number_1 + 'd500 + in_num[5]; 
                    'd6:    number_1 <= number_1 + 'd600 + in_num[5]; 
                    'd7:    number_1 <= number_1 + 'd700 + in_num[5]; 
                    'd8:    number_1 <= number_1 + 'd800 + in_num[5]; 
                    'd9:    number_1 <= number_1 + 'd900 + in_num[5];
                    default: number_1 <= number_1;
                endcase
            end

        else if (ns == S7_OUTPUT) 
            number_1 <= INIT;     

        else
            number_1 <= number_1;
    end

    // number_2
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            number_2 <= INIT;

        else if (ns == S1_INPUT && counter == 'd1)    
            begin
                case (in)
                    'd1:    number_2 <= number_2 + 'd10; 
                    'd2:    number_2 <= number_2 + 'd20; 
                    'd3:    number_2 <= number_2 + 'd30; 
                    'd4:    number_2 <= number_2 + 'd40; 
                    'd5:    number_2 <= number_2 + 'd50; 
                    'd6:    number_2 <= number_2 + 'd60; 
                    'd7:    number_2 <= number_2 + 'd70; 
                    'd8:    number_2 <= number_2 + 'd80; 
                    'd9:    number_2 <= number_2 + 'd90; 
                    default: number_2 <= number_2; 
                endcase
            end

        else if (ns == S3_PUTNUM && flag_compare == 'd0)    
            begin
                case (in_num[3])
                    'd1:    number_2 <= number_2 + 'd100 + in_num[5]; 
                    'd2:    number_2 <= number_2 + 'd200 + in_num[5]; 
                    'd3:    number_2 <= number_2 + 'd300 + in_num[5]; 
                    'd4:    number_2 <= number_2 + 'd400 + in_num[5]; 
                    'd5:    number_2 <= number_2 + 'd500 + in_num[5]; 
                    'd6:    number_2 <= number_2 + 'd600 + in_num[5]; 
                    'd7:    number_2 <= number_2 + 'd700 + in_num[5]; 
                    'd8:    number_2 <= number_2 + 'd800 + in_num[5]; 
                    'd9:    number_2 <= number_2 + 'd900 + in_num[5];
                    default: number_2 <= number_2;
                endcase
            end

        else if (ns == S3_PUTNUM && flag_compare == 'd1)    
            begin
                case (in_num[2])
                    'd1:    number_2 <= number_2 + 'd100 + in_num[4]; 
                    'd2:    number_2 <= number_2 + 'd200 + in_num[4]; 
                    'd3:    number_2 <= number_2 + 'd300 + in_num[4]; 
                    'd4:    number_2 <= number_2 + 'd400 + in_num[4]; 
                    'd5:    number_2 <= number_2 + 'd500 + in_num[4]; 
                    'd6:    number_2 <= number_2 + 'd600 + in_num[4]; 
                    'd7:    number_2 <= number_2 + 'd700 + in_num[4]; 
                    'd8:    number_2 <= number_2 + 'd800 + in_num[4]; 
                    'd9:    number_2 <= number_2 + 'd900 + in_num[4];
                    default: number_2 <= number_2;
                endcase
            end   

        else if (ns == S7_OUTPUT) 
            number_2 <= INIT; 

        else
            number_2 <= number_2;     
    end

    // number_3
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            number_3 <= INIT;

        else if (ns == S1_INPUT && counter == 'd0) 
            begin
                case (in)
                    'd1:    number_3 <= number_3 + 'd10; 
                    'd2:    number_3 <= number_3 + 'd20; 
                    'd3:    number_3 <= number_3 + 'd30; 
                    'd4:    number_3 <= number_3 + 'd40; 
                    'd5:    number_3 <= number_3 + 'd50; 
                    'd6:    number_3 <= number_3 + 'd60; 
                    'd7:    number_3 <= number_3 + 'd70; 
                    'd8:    number_3 <= number_3 + 'd80; 
                    'd9:    number_3 <= number_3 + 'd90; 
                    default: number_3 <= number_3;
                endcase
            end 

        else if (ns == S3_PUTNUM && flag_compare == 'd0)    
            begin
                case (in_num[2])
                    'd1:    number_3 <= number_3 + 'd100 + in_num[3]; 
                    'd2:    number_3 <= number_3 + 'd200 + in_num[3]; 
                    'd3:    number_3 <= number_3 + 'd300 + in_num[3]; 
                    'd4:    number_3 <= number_3 + 'd400 + in_num[3]; 
                    'd5:    number_3 <= number_3 + 'd500 + in_num[3]; 
                    'd6:    number_3 <= number_3 + 'd600 + in_num[3]; 
                    'd7:    number_3 <= number_3 + 'd700 + in_num[3]; 
                    'd8:    number_3 <= number_3 + 'd800 + in_num[3]; 
                    'd9:    number_3 <= number_3 + 'd900 + in_num[3];
                    default: number_3 <= number_3;
                endcase
            end

        else if (ns == S3_PUTNUM && flag_compare == 'd1)    
            begin
                case (in_num[4])
                    'd1:    number_3 <= number_3 + 'd100 + in_num[5]; 
                    'd2:    number_3 <= number_3 + 'd200 + in_num[5]; 
                    'd3:    number_3 <= number_3 + 'd300 + in_num[5]; 
                    'd4:    number_3 <= number_3 + 'd400 + in_num[5]; 
                    'd5:    number_3 <= number_3 + 'd500 + in_num[5]; 
                    'd6:    number_3 <= number_3 + 'd600 + in_num[5]; 
                    'd7:    number_3 <= number_3 + 'd700 + in_num[5]; 
                    'd8:    number_3 <= number_3 + 'd800 + in_num[5]; 
                    'd9:    number_3 <= number_3 + 'd900 + in_num[5];
                    default: number_3 <= number_3;
                endcase
            end   

        else if (ns == S7_OUTPUT) 
            number_3 <= INIT; 

        else
            number_3 <= number_3;     
    end

    // number_4
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            number_4 <= INIT;

        else if (ns == S1_INPUT && counter == 'd1) 
            begin
                case (in)
                    'd1:    number_4 <= number_4 + 'd10; 
                    'd2:    number_4 <= number_4 + 'd20; 
                    'd3:    number_4 <= number_4 + 'd30; 
                    'd4:    number_4 <= number_4 + 'd40; 
                    'd5:    number_4 <= number_4 + 'd50; 
                    'd6:    number_4 <= number_4 + 'd60; 
                    'd7:    number_4 <= number_4 + 'd70; 
                    'd8:    number_4 <= number_4 + 'd80; 
                    'd9:    number_4 <= number_4 + 'd90; 
                    default: number_4 <= number_4;
                endcase
            end        

        else if (ns == S3_PUTNUM && flag_compare == 'd0)    
            begin
                case (in_num[4])
                    'd1:    number_4 <= number_4 + 'd100 + in_num[5]; 
                    'd2:    number_4 <= number_4 + 'd200 + in_num[5]; 
                    'd3:    number_4 <= number_4 + 'd300 + in_num[5]; 
                    'd4:    number_4 <= number_4 + 'd400 + in_num[5]; 
                    'd5:    number_4 <= number_4 + 'd500 + in_num[5]; 
                    'd6:    number_4 <= number_4 + 'd600 + in_num[5]; 
                    'd7:    number_4 <= number_4 + 'd700 + in_num[5]; 
                    'd8:    number_4 <= number_4 + 'd800 + in_num[5]; 
                    'd9:    number_4 <= number_4 + 'd900 + in_num[5];
                    default: number_4 <= number_4;
                endcase
            end

        else if (ns == S3_PUTNUM && flag_compare == 'd1)    
            begin
                case (in_num[2])
                    'd1:    number_4 <= number_4 + 'd100 + in_num[3]; 
                    'd2:    number_4 <= number_4 + 'd200 + in_num[3]; 
                    'd3:    number_4 <= number_4 + 'd300 + in_num[3]; 
                    'd4:    number_4 <= number_4 + 'd400 + in_num[3]; 
                    'd5:    number_4 <= number_4 + 'd500 + in_num[3]; 
                    'd6:    number_4 <= number_4 + 'd600 + in_num[3]; 
                    'd7:    number_4 <= number_4 + 'd700 + in_num[3]; 
                    'd8:    number_4 <= number_4 + 'd800 + in_num[3]; 
                    'd9:    number_4 <= number_4 + 'd900 + in_num[3];
                    default: number_4 <= number_4;
                endcase
            end   

        else if (ns == S7_OUTPUT) 
            number_4 <= INIT; 

        else
            number_4 <= number_4;     
    end

    // Compare the values of number_1 (cnt = 'd0) and number_2 (cnt = 'd1)
    // flag_compare
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            flag_compare <= INIT;
           
        else if (ns == S1_INPUT && counter == 'd2)
            begin
                if(number_1 <= number_2)
                    flag_compare <= 'd0;

                else
                    flag_compare <= 'd1;    
            end

        else
            flag_compare <= flag_compare;     
    end

    // Counter
    always @(posedge clk or negedge rst_n) begin
       
        if (!rst_n) 
            counter <= INIT;

        else if (ns == S1_INPUT || ns == S2_SORTIN || ns == S7_OUTPUT)
            counter <= counter + 'd1;

        else
            counter <= INIT;    
    end

    // product_1
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            product_1 <= INIT;

        else if (ns == S4_MULTIPLY) 
            product_1 <= number_1 * number_2;

        else
            product_1 <= product_1;      
    end

    // product_2
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            product_2 <= INIT;

        else if (ns == S4_MULTIPLY) 
            product_2 <= number_3 * number_4;

        else
            product_2 <= product_2;      
    end

    // product
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            product <= INIT;

        else if (ns == S5_B2BCD)  
            product <= (product_1 <= product_2)? product_1 : product_2;

        else
            product <= product;     
    end

    B2BCD_unit #(20,7) B1 (.binary_code(product), .BCD_code(bcd_wire));

    // Get bcd and store into reg (bcd)
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            bcd <= INIT;

        else if (ns == S6_GETBCD)  
            bcd <= bcd_wire;

        else
            bcd <= bcd;      
    end

    // out_valid
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            out_valid <= INIT;

        else if (ns == S7_OUTPUT)    
            out_valid <= 'd1;

        else
            out_valid <= 'd0;    
    end

    // out
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            out <= INIT;
            
        else if (ns == S7_OUTPUT)
            begin
                case (counter)
                    'd0:    out <= bcd[23:20];
                    'd1:    out <= bcd[19:16];                    
                    'd2:    out <= bcd[15:12];
                    'd3:    out <= bcd[11:8];        
                    'd4:    out <= bcd[7:4];
                    'd5:    out <= bcd[3:0];
                    default: out <= 'd0;
                endcase
            end    
    end

    // cs and ns
    always @(posedge clk or negedge rst_n) 
        cs <= (!rst_n)? S0_IDLE : ns;
    
    // FSM
    always @(*) begin

        case (cs)
            S0_IDLE:     ns = (in_valid)?        S1_INPUT   :  S0_IDLE;
            S1_INPUT:    ns = (counter == 'd6)?  S2_SORTIN  :  S1_INPUT;
            S2_SORTIN:   ns = (counter == 'd9)?  S3_PUTNUM  :  S2_SORTIN;
            S3_PUTNUM:   ns = S4_MULTIPLY;
            S4_MULTIPLY: ns = S5_B2BCD;
            S5_B2BCD:    ns = S6_GETBCD;
            S6_GETBCD:   ns = S7_OUTPUT;
            S7_OUTPUT:   ns = (counter == 'd6)? S0_IDLE : S7_OUTPUT; // S7_OUTPUT什麼時候結束??
            default: ns = S0_IDLE;
        endcase
    end


endmodule