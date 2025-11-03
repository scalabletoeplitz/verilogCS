module MS (

    // input signals
    clk,
    rst_n,
    in_valid,
    maze,
    mode,

    // output signals
    out_valid,
    maze_not_valid,
    out_x,
    out_y
);
    
    // Declaration: input and output
    input [0:0] clk,
                rst_n,
                in_valid,
                maze,
                mode;

    output reg [3:0] out_x,
                     out_y;          

    output reg [0:0] out_valid, 
                     maze_not_valid;                 

    // Declaration: parameter and integer
    parameter S0_IDLE           =           'd0,
              S1_INPUT          =           'd1,
              S2_ADJACENT       =           'd2,
              S3_DFS            =           'd3,
              S4_BFS_R          =           'd4,
              S5_BFS_D          =           'd5,
              S6_BFS_L          =           'd6,
              S7_BFS_U          =           'd7,
              S8_OUTPUT         =           'd8,
              S9_BAD_OUTPUT     =           'd9;
              


    parameter INIT = 'd0,
              WALL = 'd1;
    integer i;

    // Declaration: wire and reg
    reg [0:0] tmp_maze [224:0];
    reg [0:0] tmp_mode;
    
    reg [7:0] position;

    
    reg [296:0] bucket;               // [7:0] stores x-y coordinate, i.e., (x,y) = ([7:4],[3:0])
                                      // as a memory to store x-y coordinate.

    reg [7:0] index;                  // shifting the last x-y coordinate for the new x-y coordinate
    reg [0:0] up, right, left, down;

    reg [3:0] cs, ns;
    reg [7:0] counter;

    // maze and tmp_maze (raster scan order)
    // mode and tmp_mode
    always @(posedge clk or negedge rst_n) 
        begin
            if (!rst_n)
                begin
                    tmp_mode <= INIT;    

                    for (i = 0 ; i <= 224 ; i = i + 1)
                        tmp_maze[i] <= INIT; 
                end

            else if (ns == S1_INPUT)    
                begin
                    
                    tmp_maze[224] <= maze;

                    for (i = 224 ; i <= 1 ; i = i - 1)
                        tmp_maze[i-1] <= tmp_maze[i];
                end

            else if (ns == S1_INPUT && counter == 'd0)    
                    tmp_mode <= mode;

            else 
                begin
                    tmp_mode <= tmp_mode;

                    for (i = 0 ; i <= 224 ; i = i + 1)
                        tmp_maze[i] <= tmp_maze[i]; 
                end
        end

    // counter
    always @(posedge clk or negedge rst_n) 
        begin
            if (!rst_n) 
                counter <= INIT;

            else if (ns == S1_INPUT) 
                begin
                    counter <= counter + 'd1;
                end

            else 
                counter <= INIT;    
        end


    // FSM
    always @(posedge clk or negedge rst_n) begin
        cs <= (!rst_n)? S0_IDLE; ns;
    end

    always @(*) begin
        case (cs)
            S0_IDLE: 
                ns = (in_valid)? S1_INPUT : S0_IDLE;

            S1_INPUT:
                begin
                    if (counter == 'd225)
                        begin
                            if (tmp_maze[16] == WALL || tmp_maze[208] == WALL)
                                ns = S9_BAD_OUTPUT;
                            else
                                ns = S2_ADJACENT;    
                        end   

                    else
                        ns = S1_INPUT;     
                end

            S2_ADJACENT: 
                ns = (tmp_mode == 'd0)? S3_DFS : S4_BFS_R;

            S3_DFS:
                ns = 


            S9_BAD_OUTPUT:


            default: 
        endcase
    end







endmodule