module CC (
    input [3:0] in_n0, in_n1, in_n2, in_n3, 
    input [1:0] opt,
    output [3:0] out_n0, out_n1, out_n2, out_n3
);
    reg [3:0] out_n0, out_n1, out_n2, out_n3; 

    // w0-w3:sorted values
    // w4-w7:smoothed values
    // w8-w11:iversed values
    // w12-w15:normalized values (the first time)
    // w16-w19:normalized values (the second time)
    // w20-w23:smoothed values (the second time)
    // w24-w27:mirrored values
    wire [3:0] w0,  w1,  w2,  w3, 
               w4,  w5,  w6,  w7,
               w8,  w9,  w10, w11,
               w12, w13, w14, w15,
               w16, w17, w18, w19,
               w20, w21, w22, w23,
               w24, w25, w26, w27;


    // Call module to do opt
    // opt=0, sorting and then smoothing
    sort M1 (in_n0, in_n1, in_n2, in_n3, w0, w1, w2, w3);
    smooth M2 (w0, w1, w2, w3, w4, w5,  w6,  w7);

    // opt=1, sorting and then normailizing
    normalization M3 (w0, w1, w2, w3, w12, w13, w14, w15);

    // pot=2, inversing and then normailizing
    inverse M4 (in_n0, in_n1, in_n2, in_n3, w8,  w9,  w10, w11);
    normalization M5 (w8,  w9,  w10, w11, w16, w17, w18, w19);

    // opt=3, smoothing and then mirroring
    smooth M6 (in_n0, in_n1, in_n2, in_n3, w20, w21, w22, w23);
    mirror M7 (w20, w21, w22, w23, w24, w25, w26, w27);

    always@(*)begin
        case(opt)
            'd0: {out_n0,out_n1 out_n2,out_n3}={w4, w5,  w6,  w7};
            'd1: {out_n0,out_n1 out_n2,out_n3}={w12, w13, w14, w15};
            'd2: {out_n0,out_n1 out_n2,out_n3}={w16, w17, w18, w19};
            'd3: {out_n0,out_n1 out_n2,out_n3}={w24, w25, w26, w27};
            default: {out_n0,out_n1 out_n2,out_n3}={'d0};
        endcase
    end
endmodule





// Smoothing
module smooth (
    in_n0, in_n1, in_n2, in_n3, 
    out_n0, out_n1, out_n2, out_n3
);

    input [3:0] in_n0, in_n1, in_n2, in_n3;
    output reg [3:0] out_n0, out_n1, out_n2, out_n3;

    wire [5:0] avg;

    assign avg = (in_n0 + in_n1 + in_n2 + in_n3) / 'd4;

    always@(*)begin 

        if(in_n3>=in_n2 && in_n3>=n_n1 && in_n3>=in_n0)begin   // 數值近來順序為:in_n3 -> in_n2 -> in_n1 -> in_n0 (因為宣告為 input [3:0])
            out_n0 = in_n0;
            out_n1 = in_n1;
            out_n2 = in_n2;
            out_n3 = avg;
        end
        else if(in_n2>=in_n1 && in_n2>=in_n0)begin
            out_n0 = in_n0;
            out_n1 = in_n1;
            out_n2 = avg;
            out_n3 = in_n3;
        end
        else if (in_n1>=in_n0) begin
            out_n0 = in_n0;
            out_n1 = avg;
            out_n2 = in_n2;
            out_n3 = in_n3;
        end
        else begin
            out_n0 = avg;
            out_n1 = in_n1;
            out_n2 = in_n2;
            out_n3 = in_n3;
        end

    end  
endmodule

// Mirror
module mirror (
    in_n0, in_n1, in_n2, in_n3, 
    out_n0, out_n1, out_n2, out_n3
);

    input [3:0] in_n0, in_n1, in_n2, in_n3;
    output reg [3:0] out_n0, out_n1, out_n2, out_n3;

    assign out_n0 = (in_n0=='d0 || in_n0=='d5)?in_n0:('d10-in_n0);
    assign out_n1 = (in_n1=='d0 || in_n1=='d5)?in_n1:('d10-in_n1);
    assign out_n2 = (in_n2=='d0 || in_n2=='d5)?in_n2:('d10-in_n2);
    assign out_n3 = (in_n3=='d0 || in_n3=='d5)?in_n3:('d10-in_n3);
endmodule

// Inverse
module inverse (
    in_n0, in_n1, in_n2, in_n3, 
    out_n0, out_n1, out_n2, out_n3
);
    input [3:0] in_n0, in_n1, in_n2, in_n3;
    output reg [3:0] out_n0, out_n1, out_n2, out_n3;

    assign {out_n3, out_n2, out_n1, out_n0} = {in_n0, in_n1, in_n2, in_n3};
 
    /*
    assign out_n3 = in_n0;
    assign out_n2 = in_n1;
    assign out_n1 = in_n2;
    assign out_n0 = in_n3;
    */
endmodule

// Normalization
module normalization (
    in_n0, in_n1, in_n2, in_n3, 
    out_n0, out_n1, out_n2, out_n3
);

    // reg [3:0] tmp1, tmp2;
    reg [3:0] out_n0, out_n1, out_n2, out_n3;

    always@(*)begin

        out_n0 = 'd0;
        out_n1 = (in_n1 >= in_n0)?(in_n1 - (in_n0 - out_n0)):(in_n1 + ('d10-(in_n0 - out_n0)));
        out_n2 = (in_n2 >= in_n0)?(in_n2 - (in_n0 - out_n0)):(in_n2 + ('d10-(in_n0 - out_n0)));
        out_n3 = (in_n3 >= in_n0)?(in_n3 - (in_n0 - out_n0)):(in_n3 + ('d10-(in_n0 - out_n0)));
    end

    /*
    always@(*)begin

        out_n0 = 'd0;

        tmp1 = (in_n0 > out_n0)?(in_n0 - out_n0):out_n0;
        tmp2 = 'd10 - tmp1;

        out_n1 = (in_n1 >= in_n0)?(in_n1 - tmp1):(in_n1 + tmp2);
        out_n2 = (in_n2 >= in_n0)?(in_n2 - tmp1):(in_n2 + tmp2);
        out_n3 = (in_n3 >= in_n0)?(in_n3 - tmp1):(in_n3 + tmp2);

    end
    */
endmodule


// Sorting
module sort (
    in_n0, in_n1, in_n2, in_n3, 
    out_n0, out_n1, out_n2, out_n3
);

    wire [3:0] s0, s1, s2, s3, s4, s5;

    two2two_sort SORT1 (in_n0, in_n1, s3,     s1);
    two2two_sort SORT2 (in_n2, in_n3, s2,     s0);
    two2two_sort SORT3 (s3,    s2,    out_n3, s4);
    two2two_sort SORT4 (s1,    s0,    s5,     out_n0);
    two2two_sort SORT5 (s4,    s5,    out_n2, out_n1);  
endmodule


// 2-to-2 sorting 
// c1是大的 c2是小的
module two2two_sort (
    in1, in2, out_c1, out_c2     
);
    input [3:0] in1, in2;
    output [3:0] out_c1, out_c2;
    
    assign out_c1=(in1>in2)?in1:in2;  // 當in1 > in2成立，代表in2的值小於in1，設定c1存in1的值，使得c1的值是大的
    assign out_c2=(in1>in2)?in2:in1;  // 當in1 > in2成立，代表in2的值小於in1，設定c2存in2的值，使得c2的值是小的  
endmodule