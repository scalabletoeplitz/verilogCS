module WLS (
    // input signals
    clk,
    rst_n,
    in_valid,
    in_data,
    action,

    // output signals
    out_valid,
    out_data,
    out_action
);
    

    //-----------------------------------------
    //   Declaration: input and output
    //-----------------------------------------
    // out_action: 'd1 -> input action is valid
    //             'd0 -> input action is invalid


    input clk;
    input rst_n;
    input in_valid;
    input [7:0] in_data;
    input [1:0] action;

    output out_valid;
    output [7:0] out_data;

    output out_action; 
                       

    integer i;


    //-----------------------------------------
    //   Declaration: FSM
    //----------------------------------------- 
    parameter   initilize   =   'd0,
                false       =   'd0,
                true        =   'd1;  

    parameter   IDLE            =    'd0,
                INPUT           =    'd1,
                ACTION          =    'd2,

                SIGN_CHECK      =    'd3,
                SIGN_IN         =    'd4,
                SIGN_OUT        =    'd5,
                CHECKING        =    'd6,
            
                ERASE           =    'd7,
                OUTPUT          =    'd8,
                MEMMORY_INIT    =    'd9;


    
    //-----------------------------------------
    //   Declaration: wire and register
    //-----------------------------------------    
    reg [7:0] tmp_inData [3:0];
    reg [1:0] tmp_action;
    reg [2:0] counter;
    reg [3:0] cs, ns, cycleNum;
    reg [6:0] conter_design;

    reg [31:0] tmp_outData [2:0],
               tmp_resultQ [2:0];

    wire [7:0] memory_Q;

    //-----------------------------------------
    //   Declaration: memory
    //-----------------------------------------    
    reg [0:0] OEN, 
              CEN,
              WEN;

    reg [32:0] D,
               Q; 

    reg [7:0] A;    

    //-----------------------------------------
    //   Receving Data: tmp_inData, tmp_action
    //-----------------------------------------    
    always @(posedge clk or negedge rst_n) 
        begin
            if (!rst_n) 
                begin
                    tmp_action <= initilize;
                    for (i = 'd0 ; i < 'd4 ; i = i + 'd1)
                        tmp_inData[i] <= initilize;
                end

            else if (ns == INPUT)
                begin
                    tmp_action    <=   action;
                    tmp_inData[3] <=   in_data;

                    for(i = 'd3 ; i >= 'd1 ; i = i - 'd1)
                        tmp_inData[i-1] <= tmp_inData[i];
                end

            else
                begin
                    tmp_action <= tmp_action;
                    for (i = 'd0 ; i < 'd4 ; i = i +'d1) 
                        tmp_inData[i] <= tmp_inData[i];
                end
        end

    //-----------------------------------------
    //   Counter
    //----------------------------------------- 
    always @(posedge clk or negedge rst_n) 
        begin
            if (!rst_n)
                counter <= initilize;

            else if (ns == CHECKING || ns == OUTPUT)    
                counter <= counter + 'd1;
                
            else   
                counter <= counter;     
        end


    //-----------------------------------------
    //   Counter for Design
    //----------------------------------------- 
    always @(posedge clk or negedge rst_n) 
        begin
            if (!rst_n)
                conter_design <= initilize;
            
            else if (ns == MEMMORY_INIT || 
                     ns == ACTION       ||
                     ns == SIGN_CHECK   ||
                     ns == SIGN_IN      ||
                     ns == SIGN_OUT     ||
                     ns == ERASE        ||
                     ns == CHECKING)

                conter_design <= conter_design + 'd1;

            else
                conter_design <= conter_design;
        end

    //-----------------------------------------
    //   SRAM Module
    //----------------------------------------- 
    RA1SH R1(
        .Q(memory_Q),
        .CLK(clk),
        .CEN(CEN),
        .WEN(WEN),
        .A(A),
        .D(D),
        .OEN(OEN)
    );

    //------------------------------------------------------
    //		MEMORY CONTROL-CEN, WEN, OEN (Enable Negative)                         
    //------------------------------------------------------
    // CEN
    always @(posedge clk or negedge rst_n) 
        begin
            if (!rst_n)
                CEN <= true;

            else if (ns == SIGN_CHECK || ns == SIGN_IN || ns == SIGN_OUT || 
                     ns == CHECKING || ns == ERASE || ns == MEMMORY_INIT)
                CEN <= false; // (Enable Negative -> false activates)  

            else 
                CEN <= true;       
        end

    // OEN
    always @(posedge clk or negedge rst_n) 
        begin
            if (!rst_n)
                OEN <= true;
            
            else if (ns == SIGN_CHECK || ns == SIGN_IN || ns == SIGN_OUT || 
                     ns == CHECKING || ns == ERASE || ns == MEMMORY_INIT)
                OEN <= false; // (Enable Negative -> false activates)  
            
            else
                OEN <= true;
        end

    // WEN
    always @(posedge clk or negedge rst_n) 
        begin
            if (!rst_n)
                WEN <= true;
            
            else if (ns == SIGN_IN || ns == SIGN_OUT || ns == ERASE || ns == MEMMORY_INIT)
                WEN <= false; // (Enable Negative -> false activates)   

            else if (ns == SIGN_CHECK || ns == CHECKING)    
                WEN <= true;
            
            else
                WEN <= true;
        end

    //------------------------------------------------------
    //		MEMORY CONTROL-A, D, Q                      
    //------------------------------------------------------
    // MEMORY A (ADDRESS)
    always @(posedge clk or negedge rst_n) 
        begin
            if (!rst_n)
                A <= initilize;
            
            else if (ns == MEMMORY_INIT)
                A <= conter_design;

            else if (ns == SIGN_CHECK || ns == SIGN_IN || ns == SIGN_OUT)
                A <= in_value[4];

            else if (ns == CHECKING)
                begin
                    case (counter)
                        'd0 : // mid value
                            A <= in_value[4];

                        'd1 : // max value
                            A <= (in_value[4]=='d255)? 'd1 : in_value[4] + 'd1;

                        'd2 : // min value
                            A <= (in_value[4]=='d0)? 'd255 : in_value[4] - 'd1;

                        default: A <= A;
                    endcase
                end

            else if (ns == ERASE)
                A <= in_value[4];

            else 
                A <= A;    
        end


    // in_value[i] is 8-bit where i equals 0 to 3.
    // MEMORY D (DATA)
    always @(posedge clk or negedge rst_n) 
        begin
            if (!rst_n)
                D <= initilize;

            else if (ns == MEMMORY_INIT)
                D <= initilize;

            else if (ns == SIGN_IN)
                D <= {in_value[0],in_value[1],in_value[2],in_value[3],'d0};

            else if (ns == SIGN_OUT)
                D <= {'d0};

            else if (ns == CHECKING)
                D <= {'d0};

            else if (ns == ERASE)
                D <= initilize;
        
            else 
                D <= D;
        end

    // MEMORY Q (OUTPUT)
    always @(posedge clk or negedge rst_n) 
        begin
            if (!rst_n)
                begin
                    memory_Q <= initilize;

                    for (i = 'd0 ; i < 'd3 ; i = i + 'd1)
                        tmp_resultQ[i] <= initilize;
                end

            else if (ns == SIGN_CHECK)
                begin
                    case (tmp_action)
                        'd0 :                        // SIGN_IN = inserts data
                            ns <= (memory_Q == 'd0)? SIGN_IN : OUTPUT;              
                                                               // out_action = 'd0

                        'd1 :                        // SIGN_OUT = outputs inseted Q;  out_action = 'd1
                            ns <= (memory_Q != 'd0)? SIGN_OUT : OUTPUT;       *
                                                                // out_action = 'd0
                        default: ns <= IDLE;
                    endcase
                end    

            else if (ns == CHECKING)
                begin
                    case (counter)
                        'd0 :                                   // memory_Q[32:1] gets values from the 32th to 1th positions 
                            tmp_resultQ[0] <= memory_Q[32:1];   // tmp_result_Q[0] -> mid value
                                                                // tmp_result_Q[1] -> max value
                        'd1 :                                   // tmp_result_Q[2] -> min value
                            tmp_resultQ[1] <= memory_Q[32:1];

                        'd2 :
                            tmp_resultQ[2] <= memory_Q[32:1];

                        default: 
                            begin
                                for (i = 'd0 ; i < 'd3 ; i = i + 'd1)
                                    tmp_resultQ[i] <= tmp_resultQ[i];
                            end
                    endcase
                end

            else
                D <= D;

        end



    //--------------------------------------------------
    //   DETERMINE OUPUT_DATA's CYCLES in ST_CHECKING
    //--------------------------------------------------   
    always @(posedge clk or negedge rst_n) 
        begin
            if (!rst_n)
                begin
                    conter_design <= initilize;

                    for (i = 'd0 ; i < 'd3 ; i = i + 'd1)
                        tmp_outData[i] <= initilize; 
                end
			//------------------------------------	
			// 		tmp_outData[0] -> small
			// 		tmp_outData[1] -> mid			
			// 		tmp_outData[2] -> large
			//------------------------------------
            else if (ns == CHECKING && counter == 'd3)
                begin
                    if (tmp_result_Q[0] == 'd0 && tmp_result_Q[1] == 'd0 && tmp_result_Q[2] == 'd0)
                        begin
                            
                        end

                end






        end



    //-----------------------------------------
    //   FSM
    //-----------------------------------------    
    always @(posedge clk or negedge rst_n) 
        cs <= (!rst_n)? IDLE : ns;


    always @(*) 
        begin
            case (cs)
                IDLE    :   ns <= (in_valid)? INPUT : IDLE;
                INPUT   :   ns <= (in_valid)? INPUT : IDLE;
                MEMMORY_INIT:   ns <= (conter_design < 'd256)? MEMMORY_INIT : IDLE;

                ACTION  :   
                    begin
                        case (tmp_action)
                            'd0 : ns    <= SIGN_CHECK;
                            'd1 : ns    <= SIGN_CHECK;
                            'd2 : ns    <= CHECKING;
                            'd3 : ns    <= ERASE;
                            default: ns <= IDLE;
                        endcase
                    end

                SIGN_CHECK  :
                    begin
                        case (tmp_action)
                            'd0 : ns    <= SIGN_IN;
                            'd1 : ns    <= SIGN_OUT;
                            default: ns <= IDLE;
                        endcase
                    end

                SIGN_IN :   ns <= OUTPUT;
                SIGN_OUT:   ns <= OUTPUT;
                CHECKING:   ns <= (counter < 'd4)? CHECKING : OUTPUT;
                ERASE   :   ns <= (conter_design < 'd256)? ERASE : IDLE;
                OUTPUT  :   ns <= (counter)

                default: 
            endcase    
        end






   


endmodule
