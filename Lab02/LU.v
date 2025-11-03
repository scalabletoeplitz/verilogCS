module LU (
    clk,
    rst_n, 
    in_valid, in_data,
    out_valid, invertible, decomposable,
    out_l, out_u
);

    // declaration of input and output
    input [0:0] in_valid, in_data;
    output reg [0:0] invertible, decomposable;
    output reg [2:0] out_l, out_u;



    // finite state machine (FSM)
    // permutation => PA=LU
    // invertible = nonsingular => A=LU
    reg [3:0] cs, ns;
    parameter  ST_idle              =   'd0, 
               ST_receivingData     =   'd1, 
               ST_invertible        =   'd2,
               ST_permutation       =   'd3,
               ST_luFactorization   =   'd4, 
               ST_output            =   'd5;



    // FSM
    always@(*)begin 
        case(cs)
            ST_idle:            ns = (in_valid)? ST_receivingData : ST_idle;
            ST_receivingData:   ns = (cnt < 'd9)? ST_receivingData : ST_idle;

            ST_invertible:      if (detValue==1) begin ns=ST_permutation; end 
                                else begin {out_valid, invertible, decomposable} <= {'d1, 'd0, 'd0}; end

            ST_permutation:     ns = (cnt == 'd2)? ST_luFactorization : ST_permutation;
            ST_luFactorization: ns = (cnt == 'd6)? ST_output : ST_luFactorization;
            ST_output:          ns = (cnt == 'd15)? ST_idle : ST_output;

            default:            ns = ST_idle;
        endcase
    end

    // State = permutation and luFatorization
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n)
            cs <= ST_idle;

        //matrixA[0]=='d0 && matrixA[3]!='d1
        else if (ns==ST_permutation)begin
            case (cnt)

                'd0: begin 
                    if ({matrixA[0],matrixA[3]} = {'d0,'d1}) begin

                        for (int i=0; i<3; i++) begin
                            matrixA[i] <= matrixA[i+3];
                            matrixA[i+3] <= matrixA[i];
                        end
                            
                        //{matrixA[0], matrixA[1], matrixA[2]} <= {matrixA[3], matrixA[4], matrixA[5]};
                        //{matrixA[3], matrixA[4], matrixA[5]} <= {matrixA[0], matrixA[1], matrixA[2]};
                    end
                    else if ({matrixA[0],matrixA[6]} = {'d0,'d1})begin 
                    
                        for (int i=0; i<3; i++) begin
                            matrixA[i] <= matrixA[i+6];
                            matrixA[i+6] <= matrixA[i];
                        end

                        //{matrixA[0], matrixA[1], matrixA[2]} <= {matrixA[6], matrixA[7], matrixA[8]};
                        //{matrixA[6], matrixA[7], matrixA[8]} <= {matrixA[0], matrixA[1], matrixA[2]};
                    end
                    else
                        {matrixA[0], matrixA[1], matrixA[2]} <= {matrixA[0], matrixA[1], matrixA[2]};
                end

                'd1: begin
                    if ({matrixA[0],matrixA[3],matrixA[4],matrixA[7]} = {'d0,'d0,'d0,'d1} || {matrixA[3],matrixA[4],matrixA[7]} = {'d0,'d0,'d1}) begin

                        for (int i=3; i<6; i++) begin 
                            matrixA[i] <= matrixA[i+3];
                            matrixA[i+3] <= matrixA[i];
                        end

                        //{matrixA[3], matrixA[4], matrixA[5]} <= {matrixA[6], matrixA[7], matrixA[8]};
                        //{matrixA[6], matrixA[7], matrixA[8]} <= {matrixA[3], matrixA[4], matrixA[5]};
                    end
                    else
                        {matrixA[0], matrixA[1], matrixA[2]} <= {matrixA[0], matrixA[1], matrixA[2]};
                end

                default: begin 
                    for (int i=0; i<6; i++) 
                        matrixA[i] <= matrixA[i];
                end
            endcase

        end else if (ns == ST_luFactorization) begin
          case (cnt)

            'd2: begin
                if (matrixA[3] != 'd0) begin 
                    L21 <= matrixA[3];

                    if (matrixA[0][2:2] == 'd0)
                        {matrix[3],matrix[4],matrix[5]} <= {(matrix[3]-matrix[0]), (matrix[4]-matrix[1]), (matrix[5]-matrix[2])};    
                    else
                        {matrix[3],matrix[4],matrix[5]} <= {(matrix[3]+matrix[0]), (matrix[4]+matrix[1]), (matrix[5]+matrix[2])};    
                end
                else 
                    L21 <= 'd0;
             end

            'd3: begin
                if (matrixA[6] != 'd0) begin
                    L31 <= matrixA[6];

                    if (matrixA[6][2:2] == 'd0) 
                        {matrix[6],matrix[7],matrix[8]} <= {(matrix[6]-matrix[0]), (matrix[7]-matrix[1]), (matrix[8]-matrix[2])};
                    else
                        {matrix[6],matrix[7],matrix[8]} <= {(matrix[6]+matrix[0]), (matrix[7]+matrix[1]), (matrix[8]+matrix[2])};   
                    
                end else
                    L31 <= 'd0;
             end

            'd4: begin
                if (matrixA[7] != 'd0) begin 
                    L32 <= matrixA[7];

                    if (matrixA[7][2:2] == 'd0) 
                        {matrixA[7],matrixA[8]} <= {(matrixA[7]-matrixA[4]), (matrixA[8]-matrixA[5])};
                    else
                        {matrixA[7],matrixA[8]} <= {(matrixA[7]+matrixA[4]), (matrixA[8]+matrixA[5])};
                end 
                else
                    L32 <= 'd0;                   
            end

            default: {L21,L31,L32} <= {'d0};
          endcase 
        end
        else begin
            for (int i=0; i<8; i++)
                matrixA[i] <= matrixA[i];
        end

    end

    // lower triangular matrix = matrixI + (L21, L31, L32) 
    always @(posedge clk or negative rst_n) begin
        if (!rst_n)
            matrixI [8:0] <= {'d1, 'd0, 'd0,
                              'd0, 'd1, 'd0,
                              'd0, 'd0, 'd1};

        else if (ns == ST_idle)
            matrixI [8:0] <= {'d1, 'd0, 'd0,
                              'd0, 'd1, 'd0,
                              'd0, 'd0, 'd1};

        else if (ns == ST_luFactorization && cnt == 'd5) begin
            matrixI [3] <= matrixA[0]*L21;
            matrixI [6] <= matrixA[0]*L31;
            matrixI [7] <= matrixA[6]*L32;

         end 

         else begin
            for (int i=0; i<=8; i++)
                matrixI[i] <= matrixI[i];
         end
    end


    // State = output
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) 
            {out_valid, invertible, decomposable, out_l, out_u} <= {'d0};
        
        else if (ns == ST_output) begin
            {out_valid, invertible, decomposable} <= {'d1};


            // cnt: 0-1 -> permutation
            //      2-4 -> luFactorzation
            //        5 -> lower triangular matrix in line 150
            //     6-14 -> output lower and upper triangular matrices


            case(cnt) 
                'd6: {out_u, out_l} <= {matrixA[0], matrixI[0]};
                'd7: {out_u, out_l} <= {matrixA[1], matrixI[1]};
                'd8: {out_u, out_l} <= {matrixA[2], matrixI[2]};
                'd9: {out_u, out_l} <= {matrixA[3], matrixI[3]};
                'd10:{out_u, out_l} <= {matrixA[4], matrixI[4]};
                'd11:{out_u, out_l} <= {matrixA[5], matrixI[5]};
                'd12:{out_u, out_l} <= {matrixA[6], matrixI[6]};
                'd13:{out_u, out_l} <= {matrixA[7], matrixI[7]};
                'd14:{out_u, out_l} <= {matrixA[8], matrixI[8]};
                
                default: {out_valid, invertible, decomposable} <= {'d1};
            endcase
            
        end

    end
    

    // Counter
    reg [3:0] cnt;

    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) 
            cnt <= 'd0;

        else if(ns==ST_receivingData || n ==ST_invertible || ns==ST_permutation || ns==ST_luFactorization || ns==ST_output) 
            cnt <= cnt + 'd1;

        else 
            cnt <= 'd0;
    end



    // State = IDLE
    always@(posedge clk or negedge rst_n)
        cs <= (!rst_n)?ST_idle:ns;
 
    // State =  receivingData
    reg signed [2:0] matrixA [8:0], 
                     L21, L31, L32,
                     matrixI [8:0];                 

    always@(posedge clk or negedge rst_n) begin
        if(!rst_n)begin
            for(int i='d0; i<9; i++)  
                matrixA [i] <= 'd0;
            
            {L21, L31, L32} <= {'d0, 'd0, 'd0};

            matrixI [8:0] <= {'d1, 'd0, 'd0,
                              'd0, 'd1, 'd0,
                              'd0, 'd0, 'd1};
        end 

        else if (ns == ST_receivingData && cnt < 'd9) begin
            matrixA[8] <= in_data;

            for (int i='d8; i >= 1; i--)
                matrixA[i-1] <= matrixA[i];                     // cnt = 0, matrixA[0] <= matrixA[1]='d0 ; ...; matrix[7] <= matrixA[8] ( matrixA[8] = in_data )

        end
        else 
        
        begin
            for (int i =0 ; i<=8;i++) 
                matrixA[i] <= matrixA[i];
        end


    end

    // State = inertible (calculates the determinant value)
    reg [0:0] detValue;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) 
            detValue <= 'd0;

        else if (ns==ST_invertible)
            detValue <= ((matrixA[0] & matrixA[4] & matrixA[8]) + (matrixA[1] & matrixA[5] & matrixA[6]) + (matrixA[2] & matrixA[3] & matrixA[7]) !=
                         (matrixA[2] & matrixA[4] & matrixA[6]) + (matrixA[1] & matrixA[3] & matrixA[8]) + (matrixA[0] & matrixA[5] & matrixA[7]));
        else   
            detValue <= detValue;
    end
    
endmodule