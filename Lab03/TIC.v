module TIC (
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
    //-----------------------------------------
    //   Declaration: input and output
    //-----------------------------------------
    input clk,
          rst_n,
          in_valid_1,
          in_valid_2;

    input [2:0] in_stone,
                in_action;

    input [5:0] in_starting_pos;

    output out_valid;

    output [3:0] out_combo;


    //-----------------------------------------
    //   Declaration: FSM
    //-----------------------------------------
    parameter ST_idle               =   'd0, 
              ST_input_1            =   'd1,
              ST_input_2            =   'd2,    
              ST_lastTmp_input_2    =   'd3,
              ST_calculateCombo     =   'd4,
              ST_output             =   'd5;


    //-----------------------------------------
    //   Declaration: wire and register
    //-----------------------------------------    
    reg [5:0] cnt;                              // cnt = counter (30 cycles)
    reg [3:0] cs, ns; 
    reg [2:0] tmpStone[29:0];                   // tmpStone = in_stone
    reg [4:0] tmpAction, tmpPosition;           // tmpPosition = 0-29 = 00 01 02 03 04 05
    reg [3:0] rowComboScore, colComboScore;     //                      06 07 08 09 10 11
    integer i;                                  //                      12 13 14 15 16 17
                                                //                      18 19 20 21 22 23 
                                                //                      24 25 26 27 28 29 
                                                //
                                                // tmpPosition is one of the position in range 1 to 30.

    //-----------------------------------------
    //   Counter
    //-----------------------------------------    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cnt <= 'd0;
        
        else if (ns == ST_input_1 || ns == ST_calculateCombo || ST_output)
            cnt <= cnt + 'd1;

        else
            cnt <= 'd0;
    end

    //-------------------------------------------
    //   Receiving data: input_1 (in_stone)
    //-------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            tmpStone[29:0] <= {'d0};

        else if (ns == ST_input_1 && cnt < 'd30) begin
            tmpStone[29] <= in_stone;

            for (i = 28 ; i >= 0 ; i--)
                tmpStone[i] <= tmpStone[i+1];

        end

        else begin
            for (i = 0 ; i <= 29 ; i++) begin
                tmpStone[i] <= tmpStone[i];
            end
        end  
    end

    //-----------------------------------------------------------------------------------------------------------------
    //   Receiving data (input_2: action and position) and Refreshing tmpPosition and tmpAction (ns == ST_input_2 )
    //-----------------------------------------------------------------------------------------------------------------
    always @(posedge clk or negative rst_n) begin
        if (!rst_n) 
        begin
            tmpAction <= 'd0;
            tmpPosition <= 'd0;
        end 
        
        else if (ns == ST_input_2 && cs == ST_input_1)                          // 該clk具備 ns == ST_input_2 且 cs == ST_input_1 才會收那一個 clk 進行收資料
        begin
            tmpAction <= in_action;
            tmpPosition <= in_starting_pos[5:3] * 'd6 + in_starting_pos[2:0];   // tmpPosition is viewed as an index value ( range: 0-29 ) 
        end

        else if (ns == ST_input_2) 
        begin
            tmpAction <= in_action;

            case (tmpAction)
                // 'd0 = up          ( -'d6 )
                'd0 : tmpPosition <= (tmpPosition <= 'd5)? tmpPosition : (tmpPosition - 'd6);
                 
                // 'd1 = down        ( +'d6 )
                'd1 : tmpPosition <= (tmpPosition >= 'd24)? tmpPosition : (tmpPosition + 'd6);

                // 'd2 = left        ( -'d1 )
                'd2 : tmpPosition <= (tmpPosition == 'd0 && tmpPosition == 'd6 && tmpPosition == 'd12 && tmpPosition == 'd18 && tmpPosition == 'd24)? tmpPosition : (tmpPosition - 'd1);

                // 'd3 = right       ( +'d1 )
                'd3 : tmpPosition <= (tmpPosition == 'd5 && tmpPosition == 'd11 && tmpPosition == 'd17 && tmpPosition == 'd23 && tmpPosition == 'd29)? tmpPosition : (tmpPosition + 'd1);

                // 'd4 = upper right ( -'d5 )
                'd4 : tmpPosition <= (tmpPosition <= 'd5 && tmpPosition == 'd11 && tmpPosition == 'd17 && tmpPosition == 'd23 && tmpPosition == 'd29)? tmpPosition : (tmpPosition - 'd5);

                // 'd5 = lower left  ( +'d5 )
                'd5 : tmpPosition <= (tmpPosition >= 'd24 && tmpPosition == 'd0 && tmpPosition == 'd6 && tmpPosition == 'd12 && tmpPosition == 'd18)? tmpPosition : (tmpPosition + 'd5);

                // 'd6 = upper left  ( -'d7 )
                'd6 : tmpPosition <= (tmpPosition <= 'd5 && tmpPosition == 'd6 && tmpPosition == 'd12 && tmpPosition == 'd18 && tmpPosition == 'd24)? tmpPosition : (tmpPosition - 'd7);

                // 'd7 = lower right ( +'d7 )
                'd7 : tmpPosition <= (tmpPosition >= 'd24 && tmpPosition == 'd5 && tmpPosition == 'd11 && tmpPosition == 'd17 && tmpPosition == 'd23)? tmpPosition : (tmpPosition + 'd7);
 
                default: tmpPosition <= tmpPosition;
            endcase
        end

        else 
        begin
            tmpAction <= tmpAction;
            tmpPosition <= tmpPosition;
        end
    end


    //-------------------------------------------------
    //   Changing stone position (cs == ST_input_2)
    //-------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            ns <= ST_idle;

        else if (ns == ST_input_2 || ns == ST_lastTmp_input_2) 
        begin
            case (tmpAction)
                // up ( -'d6 )
               'd0 : begin 
                    if (tmpPosition <= 'd5) 
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition];
                        
                    else
                    begin
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition - 'd6];
                        tmpStone[tmpPosition - 'd6] <= tmpStone[tmpPosition];
                    end
               end

                // down ( +'d6 )
               'd1 : begin
                    if (tmpPosition >= 'd24) 
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition];
                        
                    else
                    begin
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition + 'd6];
                        tmpStone[tmpPosition + 'd6] <= tmpStone[tmpPosition];
                    end
               end

                // left ( -'d1 )
               'd2 : begin
                    if (tmpPosition == 'd0 && tmpPosition == 'd6 && tmpPosition == 'd12 && tmpPosition == 'd18 && tmpPosition == 'd24) 
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition];
                        
                    else
                    begin
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition - 'd1];
                        tmpStone[tmpPosition - 'd1] <= tmpStone[tmpPosition];
                    end
               end

                // right ( +'d1 )
                'd3 : begin
                    if (tmpPosition == 'd5 && tmpPosition == 'd11 && tmpPosition == 'd17 && tmpPosition == 'd23 && tmpPosition == 'd29) 
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition];
                        
                    else
                    begin
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition + 'd1];
                        tmpStone[tmpPosition + 'd1] <= tmpStone[tmpPosition];
                    end
               end

               // upper right ( -'d5 )
                'd4 : begin
                    if (tmpPosition <= 'd5 && tmpPosition == 'd11 && tmpPosition == 'd17 && tmpPosition == 'd23 && tmpPosition == 'd29) 
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition];
                        
                    else
                    begin
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition - 'd5];
                        tmpStone[tmpPosition - 'd5] <= tmpStone[tmpPosition];
                    end
               end

               // lower left  ( +'d5 )
                'd5 : begin
                    if (tmpPosition >= 'd24 && tmpPosition == 'd0 && tmpPosition == 'd6 && tmpPosition == 'd12 && tmpPosition == 'd18) 
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition];
                        
                    else
                    begin
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition + 'd5];
                        tmpStone[tmpPosition + 'd5] <= tmpStone[tmpPosition];
                    end
               end

               // upper left  ( -'d7 )
                'd6 : begin
                    if (tmpPosition <= 'd5 && tmpPosition == 'd6 && tmpPosition == 'd12 && tmpPosition == 'd18 && tmpPosition == 'd24) 
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition];
                        
                    else
                    begin
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition - 'd7];
                        tmpStone[tmpPosition - 'd7] <= tmpStone[tmpPosition];
                    end
               end

               // lower right ( +'d1 )
                'd7 : begin
                    if (tmpPosition >= 'd24 && tmpPosition == 'd5 && tmpPosition == 'd11 && tmpPosition == 'd17 && tmpPosition == 'd23) 
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition];
                        
                    else
                    begin
                        tmpStone[tmpPosition] <= tmpStone[tmpPosition + 'd7];
                        tmpStone[tmpPosition + 'd7] <= tmpStone[tmpPosition];
                    end
               end

                default: tmpStone[tmpPosition] <= tmpStone[tmpPosition];
            endcase
        end
        else 
            for (i = 0 ; i <= 29 ; i++) 
                tmpStone[i] <= tmpStone[i]; 
    end

    //==========================================
    //   Row combo score and Column combo score 
    //------------------------------------------
    //   Calculates row combo score (Row: 0-5)
    //------------------------------------------  
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) 
            rowComboScore <= 'd0;
        
        else if (ns == ST_calculateCombo && cnt == 'd0) begin
            if (tmpStone[0] == tmpStone[1] == tmpStone[2] == tmpStone[3] == tmpStone[4] == tmpStone[5])             // T T T T T T (0F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[0] == tmpStone[1] == tmpStone[2] == tmpStone[3] == tmpStone[4])                       // T T T T T F (1F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[1] == tmpStone[2] == tmpStone[3] == tmpStone[4] == tmpStone[5])                       // F T T T T T (1F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[0] == tmpStone[1] == tmpStone[2] == tmpStone[3])                                      // T T T T F F (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[1] == tmpStone[2] == tmpStone[3] == tmpStone[4])                                      // F T T T T F (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[2] == tmpStone[3] == tmpStone[4] == tmpStone[5])                                      // F F T T T T (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[0] == tmpStone[1] == tmpStone[2])                                                     // T T T F F F (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[1] == tmpStone[2] == tmpStone[3])                                                     // F T T T F F (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[2] == tmpStone[3] == tmpStone[4])                                                     // F F T T T F (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[3] == tmpStone[4] == tmpStone[5])                                                     // F F F T T T (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if ((tmpStone[0] == tmpStone[1] == tmpStone[2]) && (tmpStone[3] == tmpStone[4] == tmpStone[5]))    // T T T t t t (0F)
                rowComboScore <= rowComboScore + 'd2;
            
            else   
                rowComboScore <= rowComboScore;
        end

    //------------------------------------------
    //   Calculates row combo score (Row: 6-11)
    //------------------------------------------
        else if (ns == ST_calculateCombo && cnt == 'd1) begin
            if (tmpStone[6] == tmpStone[7] == tmpStone[8] == tmpStone[9] == tmpStone[10] == tmpStone[11])           // T T T T T T (0F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[6] == tmpStone[7] == tmpStone[8] == tmpStone[9] == tmpStone[10])                      // T T T T T F (1F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[7] == tmpStone[8] == tmpStone[9] == tmpStone[10] == tmpStone[11])                     // F T T T T T (1F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[6] == tmpStone[7] == tmpStone[8] == tmpStone[9])                                      // T T T T F F (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[7] == tmpStone[8] == tmpStone[9] == tmpStone[10])                                     // F T T T T F (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[8] == tmpStone[9] == tmpStone[10] == tmpStone[11])                                    // F F T T T T (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[6] == tmpStone[7] == tmpStone[8])                                                     // T T T F F F (3F)
                rowComboScore <= rowComboScore + 'd1;           
            else if (tmpStone[7] == tmpStone[8] == tmpStone[9])                                                     // F T T T F F (3F)
                rowComboScore <= rowComboScore + 'd1;           
            else if (tmpStone[8] == tmpStone[9] == tmpStone[10])                                                    // F F T T T F (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[9] == tmpStone[10] == tmpStone[11])                                                   // F F F T T T (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if ((tmpStone[6] == tmpStone[7] == tmpStone[8]) && (tmpStone[9] == tmpStone[10] == tmpStone[11]))  // T T T t t t (0F)
                rowComboScore <= rowComboScore + 'd2;
            
            else   
                rowComboScore <= rowComboScore;
        end

    //------------------------------------------
    //   Calculates row combo score (Row: 12-17)
    //------------------------------------------
        else if (ns == ST_calculateCombo && cnt == 'd2) begin
            if (tmpStone[12] == tmpStone[13] == tmpStone[14] == tmpStone[15] == tmpStone[16] == tmpStone[17])          // T T T T T T (0F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[12] == tmpStone[13] == tmpStone[14] == tmpStone[15] == tmpStone[16])                     // T T T T T F (1F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[13] == tmpStone[14] == tmpStone[15] == tmpStone[16] == tmpStone[17])                     // F T T T T T (1F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[12] == tmpStone[13] == tmpStone[14] == tmpStone[15])                                     // T T T T F F (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[13] == tmpStone[14] == tmpStone[15] == tmpStone[16])                                     // F T T T T F (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[14] == tmpStone[15] == tmpStone[16] == tmpStone[17])                                     // F F T T T T (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[12] == tmpStone[13] == tmpStone[14])                                                     // T T T F F F (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[13] == tmpStone[14] == tmpStone[15])                                                     // F T T T F F (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[14] == tmpStone[15] == tmpStone[16])                                                     // F F T T T F (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[15] == tmpStone[16] == tmpStone[17])                                                     // F F F T T T (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if ((tmpStone[12] == tmpStone[13] == tmpStone[14]) && (tmpStone[15] == tmpStone[16] == tmpStone[17])) // T T T t t t (0F)
                rowComboScore <= rowComboScore + 'd2;
            
            else   
                rowComboScore <= rowComboScore;
        end       
 
    //------------------------------------------
    //   Calculates row combo score (Row: 18-23)
    //------------------------------------------
        else if (ns == ST_calculateCombo && cnt == 'd3) begin
            if (tmpStone[18] == tmpStone[19] == tmpStone[20] == tmpStone[21] == tmpStone[22] == tmpStone[23])          // T T T T T T (0F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[18] == tmpStone[19] == tmpStone[20] == tmpStone[21] == tmpStone[22])                     // T T T T T F (1F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[19] == tmpStone[20] == tmpStone[21] == tmpStone[22] == tmpStone[23])                     // F T T T T T (1F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[18] == tmpStone[19] == tmpStone[20] == tmpStone[21])                                     // T T T T F F (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[19] == tmpStone[20] == tmpStone[21] == tmpStone[22])                                     // F T T T T F (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[20] == tmpStone[21] == tmpStone[22] == tmpStone[23])                                     // F F T T T T (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[18] == tmpStone[19] == tmpStone[20])                                                     // T T T F F F (3F)
                rowComboScore <= rowComboScore + 'd1;           
            else if (tmpStone[19] == tmpStone[20] == tmpStone[21])                                                     // F T T T F F (3F)
                rowComboScore <= rowComboScore + 'd1;          
            else if (tmpStone[20] == tmpStone[21] == tmpStone[22])                                                     // F F T T T F (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[21] == tmpStone[22] == tmpStone[23])                                                     // F F F T T T (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if ((tmpStone[18] == tmpStone[19] == tmpStone[20]) && (tmpStone[21] == tmpStone[22] == tmpStone[23])) // T T T t t t (0F)
                rowComboScore <= rowComboScore + 'd2;        
            else   
                rowComboScore <= rowComboScore;
        end      

    //------------------------------------------
    //   Calculates row combo score (Row: 24-29)
    //------------------------------------------
        else if (ns == ST_calculateCombo && cnt == 'd4) begin
            if (tmpStone[24] == tmpStone[25] == tmpStone[26] == tmpStone[27] == tmpStone[28] == tmpStone[29])          // T T T T T T (0F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[24] == tmpStone[25] == tmpStone[26] == tmpStone[27] == tmpStone[28])                     // T T T T T F (1F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[25] == tmpStone[26] == tmpStone[27] == tmpStone[28] == tmpStone[29])                     // F T T T T T (1F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[24] == tmpStone[25] == tmpStone[26] == tmpStone[27])                                     // T T T T F F (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[25] == tmpStone[26] == tmpStone[27] == tmpStone[28])                                     // F T T T T F (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[26] == tmpStone[27] == tmpStone[28] == tmpStone[29])                                     // F F T T T T (2F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[24] == tmpStone[25] == tmpStone[26])                                                     // T T T F F F (3F)
                rowComboScore <= rowComboScore + 'd1;           
            else if (tmpStone[25] == tmpStone[26] == tmpStone[27])                                                     // F T T T F F (3F)
                rowComboScore <= rowComboScore + 'd1;          
            else if (tmpStone[26] == tmpStone[27] == tmpStone[28])                                                     // F F T T T F (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if (tmpStone[27] == tmpStone[28] == tmpStone[29])                                                     // F F F T T T (3F)
                rowComboScore <= rowComboScore + 'd1;
            else if ((tmpStone[24] == tmpStone[25] == tmpStone[26]) && (tmpStone[27] == tmpStone[28] == tmpStone[29])) // T T T t t t (0F)
                rowComboScore <= rowComboScore + 'd2;        
            else   
                rowComboScore <= rowComboScore;
        end
        
        else if (ns == ST_idle)
            rowComboScore <= 'd0;
        else
            rowComboScore <= rowComboScore;

    end

    //--------------------------------------------------------------
    //   Calculates column combo score (Column: 0, 6, 12, 18, 24)
    //--------------------------------------------------------------  
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) 
            colComboScore <= 'd0;
        
        else if (ns == ST_calculateCombo && cnt == 'd5) begin
            if (tmpStone[0] == tmpStone[6] == tmpStone[12] == tmpStone[18] == tmpStone[24])             // T T T T T (0F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[0] == tmpStone[6] == tmpStone[12] == tmpStone[18])                        // T T T T F (1F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[6] == tmpStone[12] == tmpStone[18] == tmpStone[24])                       // F T T T T (1F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[0] == tmpStone[6] == tmpStone[12])                                        // T T T F F (2F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[6] == tmpStone[12] == tmpStone[18])                                       // F T T T F (2F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[12] == tmpStone[18] == tmpStone[24])                                      // F F T T T (2F)
                colComboScore <= colComboScore + 'd1;
            else   
                colComboScore <= colComboScore;
        end

    //--------------------------------------------------------------
    //   Calculates column combo score (Column: 1, 7, 13, 19, 25)
    //--------------------------------------------------------------  
        else if (ns == ST_calculateCombo && cnt == 'd6) begin
            if (tmpStone[1] == tmpStone[7] == tmpStone[13] == tmpStone[19] == tmpStone[25])             // T T T T T (0F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[1] == tmpStone[7] == tmpStone[13] == tmpStone[19])                        // T T T T F (1F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[7] == tmpStone[13] == tmpStone[19] == tmpStone[25])                       // F T T T T (1F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[1] == tmpStone[7] == tmpStone[13])                                        // T T T F F (2F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[7] == tmpStone[13] == tmpStone[19])                                       // F T T T F (2F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[13] == tmpStone[19] == tmpStone[25])                                      // F F T T T (2F)
                colComboScore <= colComboScore + 'd1;
            else   
                colComboScore <= colComboScore;
        end

    //--------------------------------------------------------------
    //   Calculates column combo score (Column: 2, 8, 14, 20, 26)
    //--------------------------------------------------------------  
        else if (ns == ST_calculateCombo && cnt == 'd7) begin
            if (tmpStone[2] == tmpStone[8] == tmpStone[14] == tmpStone[20] == tmpStone[26])             // T T T T T (0F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[2] == tmpStone[8] == tmpStone[14] == tmpStone[20])                        // T T T T F (1F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[8] == tmpStone[14] == tmpStone[20] == tmpStone[26])                       // F T T T T (1F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[2] == tmpStone[8] == tmpStone[14])                                        // T T T F F (2F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[8] == tmpStone[14] == tmpStone[20])                                       // F T T T F (2F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[14] == tmpStone[20] == tmpStone[26])                                      // F F T T T (2F)
                colComboScore <= colComboScore + 'd1;
            else   
                colComboScore <= colComboScore;
        end

    //--------------------------------------------------------------
    //   Calculates column combo score (Column: 3, 9, 15, 21, 27)
    //--------------------------------------------------------------  
        else if (ns == ST_calculateCombo && cnt == 'd8) begin
            if (tmpStone[3] == tmpStone[9] == tmpStone[15] == tmpStone[21] == tmpStone[27])             // T T T T T (0F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[3] == tmpStone[9] == tmpStone[15] == tmpStone[21])                        // T T T T F (1F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[9] == tmpStone[15] == tmpStone[21] == tmpStone[27])                       // F T T T T (1F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[3] == tmpStone[9] == tmpStone[15])                                        // T T T F F (2F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[9] == tmpStone[15] == tmpStone[21])                                       // F T T T F (2F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[15] == tmpStone[21] == tmpStone[27])                                      // F F T T T (2F)
                colComboScore <= colComboScore + 'd1;
            else   
                colComboScore <= colComboScore;
        end
        
    //--------------------------------------------------------------
    //   Calculates column combo score (Column: 4, 10, 16, 22, 28)
    //--------------------------------------------------------------  
        else if (ns == ST_calculateCombo && cnt == 'd9) begin
            if (tmpStone[4] == tmpStone[10] == tmpStone[16] == tmpStone[22] == tmpStone[28])             // T T T T T (0F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[4] == tmpStone[10] == tmpStone[16] == tmpStone[22])                        // T T T T F (1F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[10] == tmpStone[16] == tmpStone[22] == tmpStone[28])                       // F T T T T (1F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[4] == tmpStone[10] == tmpStone[16])                                        // T T T F F (2F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[10] == tmpStone[16] == tmpStone[22])                                       // F T T T F (2F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[16] == tmpStone[22] == tmpStone[28])                                       // F F T T T (2F)
                colComboScore <= colComboScore + 'd1;
            else   
                colComboScore <= colComboScore;
        end

    //--------------------------------------------------------------
    //   Calculates column combo score (Column: 5, 11, 17, 23, 29)
    //--------------------------------------------------------------  
        else if (ns == ST_calculateCombo && cnt == 'd10) begin
            if (tmpStone[5] == tmpStone[11] == tmpStone[17] == tmpStone[23] == tmpStone[29])             // T T T T T (0F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[5] == tmpStone[11] == tmpStone[17] == tmpStone[23])                        // T T T T F (1F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[11] == tmpStone[17] == tmpStone[23] == tmpStone[29])                       // F T T T T (1F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[5] == tmpStone[11] == tmpStone[17])                                        // T T T F F (2F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[11] == tmpStone[17] == tmpStone[23])                                       // F T T T F (2F)
                colComboScore <= colComboScore + 'd1;
            else if (tmpStone[17] == tmpStone[23] == tmpStone[29])                                       // F F T T T (2F)
                colComboScore <= colComboScore + 'd1;
            else   
                colComboScore <= colComboScore;
        end

        else if (ns == ST_idle) 
            colComboScore <= 'd0
        else
            colComboScore <= colComboScore;

    end

    //===========================================================
    //   ST_output: outputs Combo score and out_valid
    //-----------------------------------------------------------
    //   Combo score = rowComboScore + colComboScore (ST_ouput)
    //-----------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            out_combo <= 'd0;

        else if (ns == ST_ouput) 
        begin
            case (cnt)
                'd11 :      out_combo <= rowComboScore;  // According to the spec, the first cycle is for the total rwo combos 
                'd12 :      out_combo <= colComboScore;  // and the second is for the virticals.
                default:    out_combo <= out_combo;
            endcase
        end
        
        else
            out_combo <= 'd0;
    end


    //-----------------------------------------------------------
    //   out_valid = 'd1
    //-----------------------------------------------------------   
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            out_valid <= 'd0;
        
        else if (cnt >= 'd11 && ns == ST_ouput)
            out_valid <= 'd1;

        else
            out_valid <= 'd0;
        
    end


    //-----------------------------------------
    //   Flow: FSM
    //-----------------------------------------  
    always @(*) begin
        case (cs)
            ST_idle:              ns  =  (in_valid_1)?          ST_input_1 : ST_idle;
            ST_input_1:           ns  =  (in_valid_2 != 'd1)?   ST_input_2 : ST_input_1;
            ST_input_2:           ns  =  (in_valid_2)?          ST_input_2 : ST_inAction;
            ST_lastTmp_input_2:   ns  =  ST_calculateCombo;
            ST_calculateCombo:    ns  =  (cnt >= 'd11)?         ST_output  : ST_calculateCombo;
            ST_output:            ns  =  (cnt == 'd13)?         ST_idle    : ST_output;
            default:              ns  =  ST_idle;
        endcase
    end

endmodule