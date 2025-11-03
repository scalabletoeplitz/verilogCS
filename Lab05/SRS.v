module SRS (
    clk,
    rst_n,
    in_valid,
    in_data,
    action,

    out_valid,
    out_data,
    out_action
);
        
    //-----------------------------------------
    //   Declaration: input and output
    //-----------------------------------------
    input clk, rst_n, in_valid;
    input [7:0] in_data;
    input [1:0] action;

    output reg out_valid, out_action;
    output reg [7:0] out_data;
    
    //-----------------------------------------
    //   Declaration: FSM
    //----------------------------------------- 
    parameter   ST_IDLE     =       'd0,
                ST_ACTION   =       'd1,
                ST_RESERVE  =       'd2,
                ST_CANCEL1  =       'd3,
                ST_CHECK    =       'd4,
                ST_ERASE    =       'd5,
                ST_OUTPUT_1 =       'd6,
                ST_INPUT    =       'd7,
                ST_OUTPUT_2 =       'd8,
                ST_OUTPUT_3 =       'd9,
                ST_CANCEL2  =       'd10;

    parameter   INIT        =       'd0,
                FALSE       =       'd0,
                TRUE        =       'd1,
                ACTIVATE    =       'd0,
                UNACTIVATE  =       'd1;

    integer i;
    //-----------------------------------------
    //   Declaration: wire and register
    //-----------------------------------------   
    reg [7:0] tmp_data [4:0],
              tmp_out_data [3:0];

    reg [1:0] tmp_action;
    reg [3:0] cs, ns;

    reg CEN,
        WEN,
        OEN;

    reg [7:0] A;
    reg [32:0] D;       //?
    wire [32:0] Q;      //?

    reg [8:0] counter;  //?

    reg [0:0] flag_action;

    reg [255:0] position; // tmp_data[4]: 7-4 (row), 3-0 (column)
    
    /***************************************************/
    RA1SH SR1 ( .Q(Q), .CLK(clk), .CEN(CEN), .WEN(WEN), .A(A), .D(D), .OEN(OEN) );

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            for (i = 0 ; i <= 4 ; i=i+1)
                tmp_data[i] <= INIT;
        end

        else if (ns == ST_INPUT) begin
            tmp_data[4] <= in_data;

            for (i = 3 ; i >= 0 ; i = i - 1) 
                tmp_data[i] <= tmp_data[i+1];
        end

        else begin
            for (i = 0 ; i <= 4 ; i = i + 1) 
                tmp_data[i] <= tmp_data[i];
        end

    end

    // tmp_action
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            tmp_action <= INIT;
            
        else if (ns == ST_INPUT && counter == 'd0)
            tmp_action <= action;

        else
            tmp_action <= tmp_action;    

    end

    // counter
    always @(posedge clk or negedge rst_n) begin

        if(!rst_n)
            counter <= INIT;

        else if (ns == ST_INPUT || ns == ST_CANCEL1 || ns == ST_CHECK || ns == ST_OUTPUT2)
            counter <= counter + 'd1;

        else
            counter <= INIT;

    end

    
    //              |  out_valid  |        out_action        |   out_data    |
    //-----------------------------------------------------------------------------------------------
    //  ST_OUTPUT_1 |     'd1     | 'd0(cancel) 'd1(RESERVE) |     'd0       |  (RESERVE and CANCEL)
    //  ST_OUTPUT_2 |     'd1     |           'd1            | {tmp_data[i]} |  (CHECK)
    //  ST_OUTPUT_3 |     'd1     |           'd1            |     'd0       |  (ERASE)
    

    //out_valid
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            out_valid <= FALSE;

        else if (ns == ST_OUTPUT_1 || ns == ST_OUTPUT_2 || ns == ST_OUTPUT_3)       
            out_valid <= TRUE;

        else    
            out_valid <= FALSE;

    end

    // out_action
    always @(posedge clk or negedge) begin
        
        if (!rst_n)
            out_action <= FALSE;

        else if (ns == ST_OUTPUT_1)
            out_action <= flag_action;
          
        else if (ns == ST_OUTPUT_2 || ns ST_OUTPUT_3)    
            out_action <= TRUE;

        else 
            out_action <= FALSE;    
    end

    // out_data
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            out_data <= 'd0;

        else if (ns == ST_OUTPUT_2 && position[tmp_data[0]] == 'd0)
            out_data <= 'd0;  

        else if (ns == ST_OUTPUT_2 && position[tmp_data[0]] == 'd1)      
            begin
                case (counter)
                    'd7:
                        out_data <= Q[32:25];
                    
                    'd8:
                        out_data <= Q[24:17];

                    'd9:    
                        out_data <= Q[16:9];

                    'd10:
                        out_data <= Q[8:1];    

                    default: out_data <= 'd0;
                endcase
            end

        else     
            out_data <= 'd0;
    end

    // position
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            position <= INIT;
    
        else if (ns == ST_RESERVE && position[tmp_data[4]] == 1'b0)
            position[tmp_data[4]] <= 'd1;

        else if (ns == ST_CANCEL2 && Q == {tmp_data[0], tmp_data[1], tmp_data[2], tmp_data[3], 1'b0})    
            position[tmp_data[4]] <= 'd0;

        else if (ns == ST_ERASE)
            position <= 'd0;   

        else
            position <= INIT;   

    end


    // flag_action
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            flag_action <= INIT;

        else if (ns == ST_RESERVE) 
            begin
                if (position[tmp_data[4]] == 1'b0)
                    flag_action <= 'd1;

                else 
                    flag_action <= 'd0;    
            end   

        else if (ns == ST_CANCEL1)
            begin
                if (position[tmp_data[4]] == 1'b1)
                    flag_action <= 'd1;

                else
                    flag_action <= 'd0;    
            end

        else if (ns == ST_CANCEL2)    
            begin
                if (Q == {tmp_data[0],tmp_data[1],tmp_data[2],tmp_data[3],1'b0})
                    flag_action <= 'd1;

                else
                    flag_action <= 'd0;
            end
        
        else
            flag_action <= flag_action;    

    end


    // CEN
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            CEN <= UNACTIVATE;

        else if (ns == ST_RESERVE && position[tmp_data[4]] == 1'b0)
            CEN <= ACTIVATE;    

        else if (ns == ST_CANCEL1 && position[tmp_data[4]] == 1'b1 && counter == 'd5)  
            CEN <= ACTIVATE; 

        else if (ns == ST_CHECK)
            CEN <= ACTIVATE;    

        else
            CEN <= UNACTIVATE;

    end

    // OEN
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            OEN <= UNACTIVATE;

        else if (ns == ST_RESERVE && position[tmp_data[4]] == 1'b0)
            OEN <= ACTIVATE;    

        else if (ns == ST_CANCEL1 && position[tmp_data[4]] == 1'b1 && counter == 'd5)
            OEN <= ACTIVATE;    

        else if (ns == ST_CHECK)
            OEN <= ACTIVATE;      

        else
            OEN <= UNACTIVATE;
            
    end

    // WEN
    always @(posedge clk or negedge rst_n) begin
        
        if (!rst_n)
            WEN <= UNACTIVATE;

        else if (ns == ST_RESERVE && position[tmp_data[4]] == 1'b0)
            WEN <= ACTIVATE;

        else if (ns == ST_CANCEL1 && position[tmp_data[4]] == 1'b1 && counter == 'd5)
            WEN <= UNACTIVATE;    

        else if (ns == ST_CHECK)    
            WEN <= UNACTIVATE; 

        else
            WEN <= UNACTIVATE;
            
    end

    // A (SRAM: address)
    always @(posedge clk or negedge rst_n) begin

        if (!rst_n)
            A <= INIT;

        else if (ns == ST_RESERVE && position[tmp_data[4]] == 1'b0)
            A <= tmp_data[4];

        else if (ns == ST_CANCEL1 && position[tmp_data[4]] == 1'b1 && counter == 'd5)    
            A <= tmp_data[4];

        else 
            A <= INIT;    

    end

    // D (SRAM: data)
    always @(posedge clk or negedge rst_n) begin

        if (!rst_n)
            D <= INIT;

        else if (ns == ST_RESERVE && position[tmp_data[4]] == 1'b0)    
            D <= {tmp_data[0], tmp_data[1], tmp_data[2], tmp_data[3], 1'b0};

        else
            D <= INIT;

    end


    // FSM
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cs <= ST_IDLE;

        else
            cs <= ns;    
    end

    always @(*) begin
        case (cs)
            ST_IDLE:
                begin
                    if(in_valid == TRUE)
                        ns = ST_INPUT;
                    else
                        ns = ST_IDLE;    
                end 

            // counter = 0-3: company's name. 
            // counter = 4: company's coordinate.
            ST_INPUT: 
                begin 
                    if (counter == 'd5)
                        case (tmp_action)
                            'd0: ns = ST_RESERVE;
                            'd1: ns = ST_CANCEL1;
                            'd2: 
                                begin
                                    if (position[tmp_action[0]] == 1'b1) // has data
                                        ns = ST_CHECK;

                                    else
                                        ns = ST_OUTPUT_2;                // no data
                                end 
                            'd3: ns = ST_ERASE;
                            default: ns = ST_IDLE;
                        endcase

                    else
                        ns = ST_INPUT;    // 會讓 counter 一直 +1 直到counter == 'd5
                end

            ST_RESERVE:
                ns = ST_OUTPUT_1;

            ST_CANCEL1:
                begin
                    if (position[tmp_datap[4]] == 1'b1)
                        begin
                            if (counter == 'd7)
                                ns = ST_CANCEL2;

                            else
                                ns = ST_CANCEL1; 
                        end

                    else
                        ns = ST_OUTPUT_1;     
                end

            ST_CANCEL2:
                ns = ST_OUTPUT_1;    

            ST_CHECK:
                begin
                    if (counter == 'd7)
                        ns = ST_OUTPUT_2;
                    else
                        ns = ST_CHECK;
                end

            ST_ERASE:
                ns = ST_OUTPUT_3; 

            ST_OUTPUT1:
                ns = ST_IDLE;

            ST_OUTPUT_2:
                begin
                    if (position[tmp_data[0]] == 'd0 && counter == 'd9)
                        ns = ST_IDLE;

                    else if (position[tmp_data[0]] == 'd1 && counter == 'd11)
                        ns = ST_IDLE;

                    else  
                        ns = ST_OUTPUT_2;    
                end

            ST_OUTPUT_3    
                ns = ST_IDLE;


            default: ns = ST_IDLE;
        endcase
    end


endmodule