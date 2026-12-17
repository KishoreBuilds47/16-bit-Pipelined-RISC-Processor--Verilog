module ALU(
    input  wire [15:0] A,
    input  wire [15:0] B,
    input  wire [3:0]  ALU_Control,
    output reg  [15:0] Result,
    output reg[15:0] address,
    output reg Carry,
    output reg Branch,
    output wire Zero,
    output wire Negative,
    output wire Overflow
);
    
    always @(*) begin
        Result = 16'd0;
        Carry  = 1'b0;
        Branch = 1'b0;
        address = 16'b0;
        case (ALU_Control)
            4'd0: {Carry, Result} = {1'b0, A} + {1'b0, B}; // ADD
            4'd1: {Carry, Result} = {1'b0, A} + {1'b0, ~B} + 17'd1; //SUB
            4'd2: Result = A & B;  // AND
            4'd3: Result = A | B;  // OR
            4'd4: Result = A ^ B;  // XOR
            4'd5: Result = ~A;  // NOT A
            4'd6: Result = A << B[3:0]; // SLL
            4'd7: Result = A >> B[3:0]; //SRL
            4'd8: {Carry, Result} = {1'b0, A} + {1'b0, B}; // ADDI B-rt(immediate)
            4'd9: Result = B;
            4'd10: {Carry, address} = {1'b0, A} + {1'b0, B}; //LOAD,STORE
            4'd12: begin //BEQ r1,r2,imm
                if(A==B) begin
                    Branch = 1'b1;
                end
            end
            4'd13: begin //JUMP
            end        
            4'd14: begin //NOP
            end
            4'd15: begin //Halt
            end
            default: Result = 16'd0;
        endcase
    end

    assign Zero = (Result == 16'd0);
    assign Negative = Result[15];
    assign Overflow = ((ALU_Control == 4'b0000) || (ALU_Control == 4'd8)) ? ((~(A[15] ^ B[15])) & (Result[15] ^ A[15])) :
        (ALU_Control == 4'b0001) ? ((A[15] ^ B[15]) & (Result[15] ^ A[15])) : 1'b0;
endmodule
