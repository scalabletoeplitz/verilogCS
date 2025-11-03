module MF (
    // input signal
    clk, 
    rst_n,
    image_in,
    invalid,

    // output signal
    outvalid,
    image_out
);
    
// declaration: input and output
input [0:0] clk, 
            rst_n,
            invalid;

input [7:0] image_in;

output reg [0:0] outvalid;
output reg [7:0] image_out;

// declaration: wire and reg
reg [7:0] image [143:0];
reg [3:0] cs, ns;
reg [6:0] counter;
reg [7:0] index;
reg [7:0] out; 

// parameter and integer
parameter   S0_IDLE   =     'd0,
            S1_INPUT  =     'd1,
            S2_GETMID =     'd2,
            S3_OUTPUT =     'd3;

parameter   INIT      =     'd0;

integer i;

// input: image [143:0] and image_in
always @(posedge clk or negedge rst_n) begin
    
    if (!rst_n) 
        begin
            for (i = 0; i <= 143; i = i + 1) 
                image[i] <= INIT;
        end

    else if (ns == S1_INPUT)
        begin

            image[130] <= image_in;
            for (i = 130 ; i <= 122 ; i = i - 1)
                image[i-1] <= image[i];

            image[118] <= image[121];
            for (i = 118 ; i <= 110 ; i = i - 1)
                image[i-1] <= image[i];
  
            image[106] <= image[109];
            for (i = 106 ; i <= 98 ; i = i - 1)
                image[i-1] <= image[i];

            image[94] <= image[97];
            for (i = 94 ; i <= 86 ; i = i - 1)
                image[i-1] <= image[i];

            image[82] <= image[85];
            for (i = 82 ; i <= 74 ; i = i - 1)
                image[i-1] <= image[i];

            image[70] <= image[73];
            for (i = 70 ; i <= 62 ; i = i - 1)
                image[i-1] <= image[i];

            image[58] <= image[61];
            for (i = 58 ; i <= 50 ; i = i - 1)
                image[i-1] <= image[i];       

            image[46] <= image[49];
            for (i = 46 ; i <= 38 ; i = i - 1)
                image[i-1] <= image[i];

            image[34] <= image[37];
            for (i = 34 ; i <= 26 ; i = i - 1)
                image[i-1] <= image[i];       

            image[22] <= image[25];
            for (i = 22 ; i <= 14 ; i = i - 1)
                image[i-1] <= image[i];
        end
    
    else
        begin
            for (i = 0; i <= 143; i = i + 1) 
                        image[i] <= image[i];
        end
end

// counter
always @(posedge clk or negedge rst_n) begin
    
    if (!rst_n) 
        counter <= INIT;

    else if (ns == S1_INPUT || ns == S3_OUTPUT)
        counter <= counter + 'd1;

    else
        counter <= INIT;    
end

// index
always @(posedge clk or negedge rst_n) begin
    
    if (!rst_n)
        index <= INIT;

    else if (ns == S1_INPUT)
        index <= 'd13;

    else if (ns == S2_GETMID)
        index <= index + 'd1;  

    else if (ns == S3_OUTPUT && index != 'd131 )   
        if (index == 'd22 || index == '34 || index == 'd46 || index == 'd58 || index == 'd70 ||
            index == 'd82 || index == 'd94 || index == 'd106 || index == 'd118) 
            index <= index + 'd3;

        else 
            index <= index + 'd1;   

    else 
        index <= index;        
end

MIDVALUE M1 (.clk(clk), 
             .in0(image[index - 'd13]), .in1(image[index - 'd12]), .in2(image[index - 'd11]), 
             .in3(image[index - 'd1] ), .in4(image[index]       ), .in5(image[index + 'd1] ),
             .in6(image[index + 'd11]), .in7(image[index + 'd12]), .in8(image[index + 'd13]),
             .out(out));


// outvalid
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        outvalid <= INIT;

    else if (ns == S3_OUTPUT)
        outvalid <= 'd1;

    else 
        outvalid <= INIT;        
end

// out and  image_out
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        image_out <= INIT;

    else if (ns == S3_OUTPUT)
        image_out <= out;

    else
        image_out <= INIT;        
end

// FSM
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        cs <= S0_IDLE;
    else     
        cs <= ns;  
end

always @(*) begin
    case (cs)
        S0_IDLE:       ns = (invalid)?              S1_INPUT : S0_IDLE;
        S1_INPUT:      ns = (counter == 'd100)?     S2_GETMID: S1_INPUT;
        S2_GETMID:     ns = (index == 'd18)?        S3_OUTPUT: S2_GETMID;
        S3_OUTPUT:     ns = (counter == 'd100)?     S0_IDLE  : S3_OUTPUT; 
        default: ns = S0_IDLE;
    endcase

end

endmodule


module MIDVALUE ( 
    clk,
    in0, in1, in2, in3, in4, in5, in6, in7, in8,
    out
);

    input [0:0] clk;
    input [7:0] in0, in1, in2, in3, in4, in5, in6, in7, in8;
    output reg [7:0] out;

    reg [7:0] a[8:0], b[8:0], c[8:0], d[8:0];

    
    // compare (to find Midean value)
    // in0 - in8 and a[0] - a[8]
    always @(posedge clk ) begin
        if (in1 >= in0 && in1 >= in2 && in1 >= in3 && in1 >= in4 && 
            in1 >= in5 && in1 >= in6 && in1 >= in7 && in1 >= in8)
            begin
                a[0] <= in1;  
                a[1] <= in0;  

                a[2] <= in2;
                a[3] <= in3;
                a[4] <= in4;
                a[5] <= in5;
                a[6] <= in6;
                a[7] <= in7;
                a[8] <= in8;
            end    

        else if (in2 >= in0 && in2 >= in1 && in2 >= in3 && in2 >= in4 && 
                 in2 >= in5 && in2 >= in6 && in2 >= in7 && in2 >= in8)
            begin
                a[0] <= in2; 
                a[2] <= in0; 

                a[1] <= in1;  
                a[3] <= in3;
                a[4] <= in4;
                a[5] <= in5;
                a[6] <= in6;
                a[7] <= in7;
                a[8] <= in8;
            end

        else if (in3 >= in0 && in3 >= in1 && in3 >= in2 && in3 >= in4 && 
                 in3 >= in5 && in3 >= in6 && in3 >= in7 && in3 >= in8)
            begin
                a[0] <= in3; 
                a[3] <= in0; 

                a[1] <= in1;  
                a[2] <= in2;
                a[4] <= in4;
                a[5] <= in5;
                a[6] <= in6;
                a[7] <= in7;
                a[8] <= in8;
            end

        else if (in4 >= in0 && in4 >= in1 && in4 >= in2 && in4 >= in3 && 
                 in4 >= in5 && in4 >= in6 && in4 >= in7 && in4 >= in8)
            begin
                a[0] <= in4; 
                a[4] <= in0; 

                a[1] <= in1;  
                a[2] <= in2;
                a[3] <= in3;
                a[5] <= in5;
                a[6] <= in6;
                a[7] <= in7;
                a[8] <= in8;
            end

        else if (in5 >= in0 && in5 >= in1 && in5 >= in2 && in5 >= in3 && 
                 in5 >= in4 && in5 >= in6 && in5 >= in7 && in5 >= in8)
            begin
                a[0] <= in5; 
                a[5] <= in0; 

                a[1] <= in1;  
                a[2] <= in2;
                a[3] <= in3;
                a[4] <= in4;
                a[6] <= in6;
                a[7] <= in7;
                a[8] <= in8;
            end

        else if (in6 >= in0 && in6 >= in1 && in6 >= in2 && in6 >= in3 && 
                 in6 >= in4 && in6 >= in5 && in6 >= in7 && in6 >= in8)
            begin
                a[0] <= in6; 
                a[6] <= in0; 

                a[1] <= in1;  
                a[2] <= in2;
                a[3] <= in3;
                a[4] <= in4;
                a[5] <= in5;
                a[7] <= in7;
                a[8] <= in8;
            end

        else if (in7 >= in0 && in7 >= in1 && in7 >= in2 && in7 >= in3 && 
                 in7 >= in4 && in7 >= in5 && in7 >= in6 && in7 >= in8)
            begin
                a[0] <= in7; 
                a[7] <= in0; 

                a[1] <= in1;  
                a[2] <= in2;
                a[3] <= in3;
                a[4] <= in4;
                a[5] <= in5;
                a[6] <= in6;
                a[8] <= in8;
            end  


        else if (in8 >= in0 && in8 >= in1 && in8 >= in2 && in8 >= in3 && 
                 in8 >= in4 && in8 >= in5 && in8 >= in6 && in8 >= in7)
            begin
                a[0] <= in8; 
                a[8] <= in0; 

                a[1] <= in1;  
                a[2] <= in2;
                a[3] <= in3;
                a[4] <= in4;
                a[5] <= in5;
                a[6] <= in6;
                a[7] <= in7;
            end 

        else 
            begin
                a[0] <= in0; 
                a[1] <= in1;  
                a[2] <= in2;
                a[3] <= in3;
                a[4] <= in4;
                a[5] <= in5;
                a[6] <= in6;
                a[7] <= in7; 
                a[8] <= in8;
            end 
    end

    // a[0] - a[8] and b[0] - b[8]
    always @(posedge clk ) begin
        b[0] <= a[0];

        if (a[2] >= a[1] && a[2] >= a[3] && a[2] >= a[4] && a[2] >= a[5] &&
            a[2] >= a[6] && a[2] >= a[7] && a[2] >= a[8]) 
            begin
                b[1] <= a[2];
                b[2] <= a[1];

                b[3] <= a[3];
                b[4] <= a[4];
                b[5] <= a[5];
                b[6] <= a[6];
                b[7] <= a[7];
                b[8] <= a[8];
            end

        else if (a[3] >= a[1] && a[3] >= a[2] && a[3] >= a[4] && a[3] >= a[5] &&
                 a[3] >= a[6] && a[3] >= a[7] && a[3] >= a[8])

            begin
                b[1] <= a[3];
                b[3] <= a[1];

                b[2] <= a[2];
                b[4] <= a[4];
                b[5] <= a[5];
                b[6] <= a[6];
                b[7] <= a[7];
                b[8] <= a[8];
            end

        else if (a[4] >= a[1] && a[4] >= a[2] && a[4] >= a[3] && a[4] >= a[5] &&
                 a[4] >= a[6] && a[4] >= a[7] && a[4] >= a[8])

            begin
                b[1] <= a[4];
                b[4] <= a[1];

                b[2] <= a[2];
                b[3] <= a[3];
                b[5] <= a[5];
                b[6] <= a[6];
                b[7] <= a[7];
                b[8] <= a[8];
            end

        else if (a[5] >= a[1] && a[5] >= a[2] && a[5] >= a[3] && a[5] >= a[4] &&
                 a[5] >= a[6] && a[5] >= a[7] && a[5] >= a[8])

            begin
                b[1] <= a[5];
                b[5] <= a[1];

                b[3] <= a[3];
                b[4] <= a[4];
                b[2] <= a[2];
                b[6] <= a[6];
                b[7] <= a[7];
                b[8] <= a[8];
            end

        else if (a[6] >= a[1] && a[6] >= a[2] && a[6] >= a[3] && a[6] >= a[4] &&
                 a[6] >= a[5] && a[6] >= a[7] && a[6] >= a[8])

            begin
                b[1] <= a[6];
                b[6] <= a[1];

                b[3] <= a[3];
                b[4] <= a[4];
                b[5] <= a[5];
                b[2] <= a[2];
                b[7] <= a[7];
                b[8] <= a[8];
            end

        else if (a[7] >= a[1] && a[7] >= a[2] && a[7] >= a[3] && a[7] >= a[4] &&
                 a[7] >= a[5] && a[7] >= a[6] && a[7] >= a[8])

            begin
                b[1] <= a[7];
                b[7] <= a[1];

                b[3] <= a[3];
                b[4] <= a[4];
                b[5] <= a[5];
                b[6] <= a[6];
                b[2] <= a[2];
                b[8] <= a[8];
            end

        else if (a[8] >= a[1] && a[8] >= a[2] && a[8] >= a[3] && a[8] >= a[4] &&
                 a[8] >= a[5] && a[8] >= a[6] && a[8] >= a[7])

            begin
                b[1] <= a[8];
                b[8] <= a[1];

                b[3] <= a[3];
                b[4] <= a[4];
                b[5] <= a[5];
                b[6] <= a[6];
                b[7] <= a[7];
                b[2] <= a[2];
            end

        else
            begin
                b[1] <= a[1];
                b[2] <= a[2];
                b[3] <= a[3];
                b[4] <= a[4];
                b[5] <= a[5];
                b[6] <= a[6];
                b[7] <= a[7];
                b[8] <= a[8];
            end    
    end

    // b[0] - b[8] and c[0] - c[8]
    always @(posedge clk ) begin
        c[0] <= b[0];
        c[1] <= b[1];

        if (b[3] >= b[2] && b[3] >= b[4] && b[3] >= b[5] && 
            b[3] >= b[6] && b[3] >= b[7] && b[3] >= b[8])
            begin
                c[2] <= b[3];
                c[3] <= b[2];

                for (i = 4 ; i <= 8 ; i = i + 1)
                    c[i] <= b[i];
            end

        else if (b[4] >= b[2] && b[4] >= b[3] && b[4] >= b[5] && 
                 b[4] >= b[6] && b[4] >= b[7] && b[4] >= b[8])    
            begin
                c[2] <= b[4];
                c[4] <= b[2];

                c[3] <= b[3];
                for (i = 5 ; i <= 8 ; i = i + 1)
                    c[i] <= b[i];
            end

        else if (b[5] >= b[2] && b[5] >= b[3] && b[5] >= b[4] && 
                 b[5] >= b[6] && b[5] >= b[7] && b[5] >= b[8])    
            begin
                c[2] <= b[5];
                c[5] <= b[2];

                c[3] <= b[3];
                c[4] <= b[4];
                for (i = 6 ; i <= 8 ; i = i + 1)
                    c[i] <= b[i];
            end

        else if (b[6] >= b[2] && b[6] >= b[3] && b[6] >= b[4] && 
                 b[6] >= b[5] && b[6] >= b[7] && b[6] >= b[8])    
            begin
                c[2] <= b[6];
                c[6] <= b[2];

                for (i = 3 ; i <= 5 ; i = i + 1)
                    c[i] <= b[i];  
                    
                c[7] <= b[7];
                c[8] <= b[8];
            end

        else if (b[7] >= b[2] && b[7] >= b[3] && b[7] >= b[4] && 
                 b[7] >= b[5] && b[7] >= b[6] && b[7] >= b[8])    
            begin
                c[2] <= b[7];
                c[7] <= b[2];

                for (i = 3 ; i <= 6 ; i = i + 1)
                    c[i] <= b[i];  
    
                c[8] <= b[8];
            end

        else if (b[8] >= b[2] && b[8] >= b[3] && b[8] >= b[4] && 
                 b[8] >= b[5] && b[8] >= b[6] && b[8] >= b[7])    
            begin
                c[2] <= b[8];
                c[8] <= b[2];

                for (i = 3 ; i <= 7 ; i = i + 1)
                    c[i] <= b[i];  
            end  

        else
            begin
                for (i = 2 ; i <= 8 ; i = i + 1)
                    c[i] <= b[i];
            end              
    end

    // c[0] - c[8] and d[0] - d[8]
    always @(posedge clk ) begin
        d[0] <= c[0];
        d[1] <= c[1];
        d[2] <= c[2];

        if (c[4] >= c[3] && c[4] >= c[5] && 
            c[4] >= c[6] && c[4] >= c[7] && c[4] >= c[8])
            begin
                d[3] <= c[4];
                d[4] <= c[3];

                for (i = 5 ; i <= 8 ; i = i + 1)
                    d[i] <= c[i];
            end
        
        else if (c[5] >= c[3] && c[5] >= c[4] && c[5] >= c[6] &&
                 c[5] >= c[7] && c[5] >= c[8])
            begin
                d[3] <= c[5];
                d[5] <= c[3];

                d[4] <= c[4];
                d[6] <= c[6];
                d[7] <= c[7];
                d[8] <= c[8];
            end  

        else if (c[6] >= c[3] && c[6] >= c[4] && c[6] >= c[5] &&
                 c[6] >= c[7] && c[6] >= c[8])
            begin
                d[3] <= c[6];
                d[6] <= c[3];

                d[4] <= c[4];
                d[5] <= c[5];
                d[7] <= c[7];
                d[8] <= c[8];
            end 

        else if (c[7] >= c[3] && c[7] >= c[4] && c[7] >= c[6] &&
                 c[7] >= c[5] && c[7] >= c[8])
            begin
                d[3] <= c[7];
                d[7] <= c[3];

                d[4] <= c[4];
                d[6] <= c[6];
                d[5] <= c[5];
                d[8] <= c[8];
            end 

        else if (c[8] >= c[3] && c[8] >= c[4] && c[8] >= c[6] &&
                 c[8] >= c[7] && c[8] >= c[5])
            begin
                d[3] <= c[8];
                d[8] <= c[3];

                d[4] <= c[4];
                d[6] <= c[6];
                d[7] <= c[7];
                d[5] <= c[5];
            end        

        else
            begin
                for (i = 0 ; i <= 8 ; i = i + 1)
                    d[i] <= c[i];
            end         
    end

    // d[0] - d[8] and out: midean value
    always @(posedge clk ) begin

        if (d[4] >= d[5] && d[4] >= d[6] && d[4] >= d[7] && d[4] >= d[8])
            out <= d[4];

        else if (d[5] >= d[4] && d[5] >= d[6] && d[5] >= d[7] && d[5] >= d[8])    
            out <= d[5];

        else if (d[6] >= d[4] && d[6] >= d[5] && d[6] >= d[7] && d[6] >= d[8])
            out <= d[6];

        else if (d[7] >= d[4] && d[7] >= d[5] && d[7] >= d[6] && d[7] >= d[8])
            out <= d[7];  

        else 
            out <= d[8];          
    end



endmodule
