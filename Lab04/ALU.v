//synopsys translate_off 
`include "DW_sqrt.v"
`include "DW_sqrt_pipe.v"
`include "DW_div.v"
`include "DW_div_pipe.v"
//synopsys translate_on

module ALU (
    // input signals
    clk,
    rst_n,
    in_valid,
    mode,
    in_number,

    //output signals
    out_valid,
    out_number
);

    //-----------------------------------------
    //   Declaration: input and output
    //-----------------------------------------
    input clk;
    input rst_n;
    input in_valid;
    input [1:0] mode;
    input signed [4:0] in_number;

    output out_valid;
    output signed [6:0] out_number;

    integer i;
    //-----------------------------------------
    //   Declaration: wire and register
    //-----------------------------------------    
    reg signed [4:0] inValue [4:0];

    // pipelined value
    reg signed [4:0] inValue_pipe_1 [4:0],
                     inValue_pipe_2 [4:0],
                     inValue_pipe_3 [4:0],
                     inValue_pipe_4 [4:0],
                     inValue_pipe_5 [4:0];

    reg [1:0] inMode,
              mode_pipe_1,
              mode_pipe_2,
              mode_pipe_3,
              mode_pipe_4,
              mode_pipe_5,
              tmpCal_1_mode,
              tmpCal_2_mode,
              tmpCal_3_mode;

    reg [9:0] tmpCal_1 [1:0],
              tmpCal_2,
              tmpCal_3;


    // flag
    reg [0:0] flag_sorted_1, flag_sorted_2, flag_sorted_3, flag_sorted_4, flag_sorted_5,
              flag_cal_1, flag_DW_div_1, flag_DW_div_2, flag_DW_div_3;

    reg [0:0] divideMark, 
              DW_Div_Mark_1,
              DW_Div_Mark_2;

    // Wire: DW results
    wire [9:0] resultQuotient,
               resultRemainder;
    
    wire [4:0] resultSqrRoot;

    wire [0:0] resultDiv_by_0;



    //-----------------------------------------
    //   Receiving in_number into register
    //-----------------------------------------
    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n) 
        begin
            inValue <= 'd0;
            inMode <= 'd0
        end

        else if (in_valid)
        begin
            inValue[4] <= in_number;
            inMode <= mode;

            for (i = 4 ; i >= 1 ; i--) 
                inValue[i-1] <= inValue[i];
        end
        
        else
        begin
            for (i = 0 ; i <= 4 ; i++) 
                inValue[i] <= 'd0;
        end
    end   

    //-------------------------------------------
    //   INPUT
    //-------------------------------------------
    //--------------------------------------------------------------
    //   Sorting in stage1 (max value, 1/2) and pipelining (1/5)
    //--------------------------------------------------------------
    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n) 
        begin
            for (i = 0 ; i <= 4 ; i++)
            inValue_pipe_1[i] <= 'd0;
        end

        else if (flag_sorted_1)         // 要把此時clk的暫存器的值丟到下一個clk時 需要一個flag暫存器(flag_sorted_1)去activate.
        begin 
            if (inValue[0] > inValue[1]) 
            begin
                inValue_pipe_1[0] <= inValue[0];
                inValue_pipe_1[1] <= inValue[1];
            end

            else   
            begin
                inValue_pipe_1[0] <= inValue[1];
                inValue_pipe_1[1] <= inValue[0];
            end

            if (inValue[2] > inValue[3]) 
            begin
                inValue_pipe_1[2] <= inValue[2];
                inValue_pipe_1[3] <= inValue[3];
            end
            else 
            begin
                inValue_pipe_1[2] <= inValue[3];
                inValue_pipe_1[3] <= inValue[2];
            end

            inValue_pipe_1[4] <= inValue[4];
        end                 
        
        else
        begin
            for (i = 0 ; i <= 4 ; i++) 
                inValue_pipe_1[i] <= 'd0;
        end

    end


    //--------------------------------------------------------------
    //   Sorting in stage2 (max value, 2/2) and pipelining (2/5)
    //--------------------------------------------------------------
    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n) 
        begin
            for (i = 0 ; i <= 4 ; i++)
            inValue_pipe_2[i] <= 'd0;
        end

        else if (flag_sorted_2)         // 要把此時clk的暫存器的值丟到下一個clk時 需要一個flag暫存器(flag_sorted_2)去activate.
        begin 
            if (inValue_pipe_1[0] > inValue_pipe_1[2] && inValue_pipe_1[0] > inValue_pipe_1[4]) 
            begin
                inValue_pipe_2[0] <= inValue_pipe_1[0];
                inValue_pipe_2[2] <= inValue_pipe_1[2];
                inValue_pipe_2[4] <= inValue_pipe_1[4];
            end

            else if (inValue_pipe_1[2] > inValue_pipe_1[0] && inValue_pipe_1[2] > inValue_pipe_1[4])  
            begin
                inValue_pipe_2[0] <= inValue_pipe_1[2];
                inValue_pipe_2[2] <= inValue_pipe_1[0];
                inValue_pipe_2[4] <= inValue_pipe_1[4];
            end

            else 
            begin
                inValue_pipe_2[0] <= inValue_pipe_1[4];
                inValue_pipe_2[2] <= inValue_pipe_1[2];
                inValue_pipe_2[4] <= inValue_pipe_1[0];
            end

            inValue_pipe_2[1] <= inValue_pipe_1[1];
            inValue_pipe_2[3] <= inValue_pipe_1[3];
        end                 
        
        else
        begin
            for (i = 0 ; i <= 4 ; i++) 
                inValue_pipe_2[i] <= 'd0;
        end
    end


    //--------------------------------------------------------------------------
    //   Sorting in stage3 (2nd max value,1/2) (min value) and pipelining (3/5)
    //--------------------------------------------------------------------------
    always @(posedge clk or negative clk) 
    begin
        if (!rst_n)
        begin
           for (i = 0 ; i <= 4 ; i++) 
                inValue_pipe_3[i] <= 'd0;
        end

        else if (flag_sorted_3)
        begin
            if (inValue_pipe_2[1] > inValue_pipe_2[2]) 
            begin
                inValue_pipe_3[1] <= inValue_pipe_2[1];
                inValue_pipe_3[2] <= inValue_pipe_2[2];
            end
            else
            begin
                inValue_pipe_3[1] <= inValue_pipe_2[2];
                inValue_pipe_3[2] <= inValue_pipe_2[1];
            end

            if (inValue_pipe_2[3] > inValue_pipe_2[4]) 
            begin
                inValue_pipe_3[3] <= inValue_pipe_2[3];
                inValue_pipe_3[4] <= inValue_pipe_2[4];
            end
            else
            begin
                inValue_pipe_3[3] <= inValue_pipe_2[4];
                inValue_pipe_3[4] <= inValue_pipe_2[3];
            end
        end
            inValue_pipe_3[0] <= inValue_pipe_2[0];

        else
        begin
            for (i = 0 ; i <= 4 ; i++) 
                inValue_pipe_3[i] <= 'd0;
        end
    end

    //--------------------------------------------------------------
    //   Sorting in stage4 (2nd max value,2/2) and pipelining (4/5)
    //--------------------------------------------------------------
    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n)
        begin
            for (i = 0 ; i <= 4 ; i++) 
                inValue_pipe_4[i] <= 'd0;
        end    

        else if (flag_sorted_4)
        begin
            if (inValue_pipe_3[1] > inValue_pipe_3[3])
            begin
                inValue_pipe_4[1] <= inValue_pipe_3[1];
                inValue_pipe_4[3] <= inValue_pipe_3[3];
            end
            else 
            begin
                inValue_pipe_4[1] <= inValue_pipe_3[3];
                inValue_pipe_4[3] <= inValue_pipe_3[1];
            end

            if (inValue_pipe_3[2] > inValue_pipe_3[4])
            begin 
                inValue_pipe_4[2] <= inValue_pipe_3[2];
                inValue_pipe_4[4] <= inValue_pipe_3[4];
            end
            else
            begin
                inValue_pipe_4[2] <= inValue_pipe_3[4];
                inValue_pipe_4[4] <= inValue_pipe_3[2];
            end

            inValue_pipe_4[0] <= inValue_pipe_3[0];
        end
        else
        begin
            for (i = 0 ; i <= 4 ; i++) 
                inValue_pipe_4[i] <= 'd0;
        end
    end

    //--------------------------------------------------------------
    //   Sorting in stage5 (3rd and 4th value) and pipelining (5/5) 
    //--------------------------------------------------------------
    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n)
        begin
            for (i = 0 ; i <= 4 ; i++) 
                inValue_pipe_5[i] <= 'd0;
        end    

        else if (flag_sorted_5)
        begin
            if (inValue_pipe_4[2] > inValue_pipe_4[3])
            begin
                inValue_pipe_5[2] <= inValue_pipe_4[2];
                inValue_pipe_5[3] <= inValue_pipe_4[3];
            end
            else 
            begin
                inValue_pipe_5[2] <= inValue_pipe_4[3];
                inValue_pipe_5[3] <= inValue_pipe_4[2];
            end

            inValue_pipe_5[0] <= inValue_pipe_4[0];
            inValue_pipe_5[1] <= inValue_pipe_4[1];
            inValue_pipe_5[4] <= inValue_pipe_4[4];
        end
        else
        begin
            for (i = 0 ; i <= 4 ; i++) 
                inValue_pipe_5[i] <= 'd0;
        end
    end


    //--------------------------------------------------------------
    //   Calculation (1/3) 
    //--------------------------------------------------------------
    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n)
        begin
            divideMark <= 'd0;
            
            for (i = 0 ; i <= 4 ; i++)
                tmpCal_1 [i] <= 'd0; 
        end
        else if (flag_cal_1)
        begin
            case (mode_pipe_5)
                'd0:  // subtraction - done
                begin
                    tmpCal_1[0] <= inValue_pipe_5[0] - inValue_pipe_5[4];
                end

                'd1: // sqare(v) -> subtract -> sqare root
                     //
                     // (a+b)*(a-b) => a^2 - ab + ab - b^2 
                     //             => a^2 - b^2
                begin
                    tmpCal_1[0] <= (inValue_pipe_5[0] + inValue_pipe_5[1]); // (a+b)
                    tmpCal_1[1] <= (inValue_pipe_5[0] - inValue_pipe_5[1]); // (a-b)
                end

                'd2: // divide the second number by the four number
                begin

                    // +a / +b
                    if (inValue_pipe_5[1][4] == 'd0 && inValue_pipe_5[3][4] == 'd0)
                    begin
                        tmpCal_1[0] <= inValue_pipe_5[1];
                        tmpCal_1[1] <= inValue_pipe_5[3];
                        divideMark <= 'd0;
                    end

                    // -a / +b
                    else if (inValue_pipe_5[1][4] == 'd1 && inValue_pipe_5[3][4] == 'd0)
                    begin
                        tmpCal_1[0] <= ~inValue_pipe_5[1] + 'd1; // 2's complement -> not gate first and then +'d1.
                        tmpCal_1[1] <= inValue_pipe_5[3];
                        divideMark <= 'd1;
                    end

                    // +a / -b
                    else if (inValue_pipe_5[1][4] == 'd0 && inValue_pipe_5[3][4] == 'd1)
                    begin
                        tmpCal_1[0] <= inValue_pipe_5[1];
                        tmpCal_1[1] <= ~inValue_pipe_5[3] + 'd1; // 2's complement -> not gate first and then +'d1.
                        divideMark <= 'd1;
                    end
                    
                    // -a / -b
                    else if (inValue_pipe_5[1][4] == 'd1 && inValue_pipe_5[3][4] == 'd1)
                    begin
                        tmpCal_1[0] <= ~inValue_pipe_5[1] + 'd1;
                        tmpCal_1[1] <= ~inValue_pipe_5[3] + 'd1; // 2's complement -> not gate first and then +'d1.
                        divideMark <= 'd0;
                    end

                    else
                        divideMark <= 'd0;
                end

                default: 
                begin
                    for (i = 0 ; i <= 4 ; i++)
                        tmpCal_1 [i] <= 'd0; 
                end
            endcase
        end   

        else
        begin
            for (i = 0 ; i <= 4 ; i++)
                tmpCal_1 [i] <= tmpCal_1 [i]; 
        end 
    end


    DW_div_pipe #(10, 10, 0, 1, 2, 0, 1) U1 (.clk(clk),
                                             .rst_n(rst_n),
                                             .en(in_valid),
                                             .a(tmpCal_1[0]),
                                             .b(tmpCal_1[1]),
                                             .quotient(resultQuotient),
                                             .remainder(resultRemainder),
                                             .divide_by_0(resultDiv_by_0));


    //--------------------------------------------------------------
    //   Calculation (2/3) 
    //--------------------------------------------------------------
    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n)
        begin
            DW_Div_Mark_1 <= 'd0;

            for (i = 0 ; i <= 4 ; i++)
                tmpCal_2[i] <= 'd0; 
        end

        else if (flag_DW_div_1)
        begin
            case (tmpCal_1_mode)
                // subtraction        
                'd0: tmpCal_2 <= tmpCal_1[0];

                // sqare(v) -> subtract -> sqare root
                //
                // (a+b)*(a-b) => a^2 - ab + ab - b^2 
                //             => a^2 - b^2
                'd1: tmpCal_2 <= tmpCal_1[0] * tmpCal_1[1];

                'd2: 
                begin
                    tmpCal_2 <= tmpCal_1[1];
                    DW_Div_Mark_1 <= divideMark
                end
            
                default: DW_Div_Mark_1 <= 'd0;

            endcase
        end

        else
        begin
            for (i = 0 ; i <= 4 ; i++)
                tmpCal_2[i] <= tmpCal_2[i]; 
        end
    end


    //--------------------------------------------------------------
    //   Calculation (3/3) 
    //--------------------------------------------------------------
    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n)
        begin
            DW_Div_Mark_2 <= 'd0;

            for (i = 0 ; i <= 4 ; i++)
                tmpCal_3[i] <= 'd0; 
        end

        else if (flag_DW_div_2)
        begin
            case (tmpCal_2_mode)
                // subtraction: done
                'd0: tmpCal_3[0] <= tmpCal_2[0];
                
                // absolute value
                'd1: 
                begin
                    if (tmpCal_2[0][9] == 'd0)
                        tmpCal_3 <= tmpCal_2[0];
                    else
                        tmpCal_3 <= 'd0 - tmpCal_2[1];
                end

                'd2:





                default: 
            endcase
        end
    end





    //-----------------------------------------
    //  Pipelining mode 
    //-----------------------------------------
    // Gets the initial mode value
    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n) 
            inMode <= 'd0;
        
        else if (in_valid)
            inMode <= mode;
            
        else
            inMode <='d0;
    end

    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n) 
            mode_pipe_1 <= 'd0;
        
        else if (flag_sorted_1)
            mode_pipe_1 <= inMode;
            
        else
            mode_pipe_1 <='d0;
    end

    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n) 
            mode_pipe_2 <= 'd0;
        
        else if (flag_sorted_2)
            mode_pipe_2 <= mode_pipe_1;
            
        else
            mode_pipe_2 <='d0;
    end

    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n) 
            mode_pipe_3 <= 'd0;
        
        else if (flag_sorted_3)
            mode_pipe_3 <= mode_pipe_2;
            
        else
            mode_pipe_3 <='d0;
    end

    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n) 
            mode_pipe_4 <= 'd0;
        
        else if (flag_sorted_4)
            mode_pipe_4 <= mode_pipe_3;
            
        else
            mode_pipe_4 <='d0;
    end    

    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n) 
            mode_pipe_5 <= 'd0;
        
        else if (flag_sorted_5)
            mode_pipe_5 <= mode_pipe_4;
            
        else
            mode_pipe_5 <='d0;
    end    

    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n) 
            tmpCal_1_mode <= 'd0;
        
        else if (flag_cal_1)
            tmpCal_1_mode <= mode_pipe_5;
            
        else
            tmpCal_1_mode <='d0;
    end    

    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n) 
            tmpCal_2_mode <= 'd0;
        
        else if (flag_DW_div_1)
            tmpCal_2_mode <= tmpCal_1_mode;
            
        else
            tmpCal_2_mode <='d0;
    end    

    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n) 
            tmpCal_3_mode <= 'd0;
        
        else if (flag_DW_div_2)
            tmpCal_3_mode <= tmpCal_2_mode;
            
        else
            tmpCal_3_mode <='d0;
    end 



    //-----------------------------------------
    //   Flag (sorted_1~5)
    //-----------------------------------------
    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n)
            flag_sorted_1 <= 'd0;
        
        else if (in_valid)
            flag_sorted_1 <= 'd1;

        else    
            flag_sorted_1 <= 'd0;
    end

    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n)
            flag_sorted_2 <= 'd0;

        else if (flag_sorted_1)
            flag_sorted_2 <= 'd1;
        
        else
            flag_sorted_2 <= 'd0;
    end

    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n)
            flag_sorted_3 <= 'd0;

        else if (flag_sorted_2)
            flag_sorted_3 <= 'd1;
        
        else
            flag_sorted_3 <= 'd0;
    end

    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n)
            flag_sorted_4 <= 'd0;

        else if (flag_sorted_3)
            flag_sorted_4 <= 'd1;
        
        else
            flag_sorted_4 <= 'd0;
    end

    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n)
            flag_sorted_5 <= 'd0;

        else if (flag_sorted_4)
            flag_sorted_5 <= 'd1;
        
        else
            flag_sorted_5 <= 'd0;
    end

    //-----------------------------------------
    //   Flag (calculation)
    //-----------------------------------------
    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n)
            flag_cal_1 <= 'd0;    

        else if (flag_sorted_5)    
            flag_cal_1 <= 'd1;

        else       
            flag_cal_1 <= 'd0;     
    end

    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n)
            flag_DW_div_1 <= 'd0;    

        else if (flag_cal_1)    
            flag_DW_div_1 <= 'd1;
            
        else       
            flag_DW_div_1 <= 'd0;     
    end




endmodule