module Control_Unit(
    input wire[3:0] opcode,
    output reg Reg_Write,
    output reg Mem_Read,
    output reg Mem_Write,
    output reg Mem_to_Reg,
    output reg ALU_Src,
    output reg Read_1,
    output reg Read_2,
    output reg Jump,
    output reg Halt,
    output reg [3:0]ALU_Control
);
    always @(*) begin
        Reg_Write  = 1'b0;
        Mem_Read   = 1'b0;
        Mem_Write  = 1'b0;
        Read_1 = 1'b0;
        Read_2 = 1'b0;
        Halt = 1'b0;
        ALU_Src    = 1'b0;
        Jump       = 1'b0;
        ALU_Control = 4'b0000;
        Mem_to_Reg = 1'b0;

        case (opcode)
            4'd0: begin 
                Read_1 = 1'b1;
                Read_2 = 1'b1;
                Reg_Write = 1'b1; 
                ALU_Control = 4'd0; 
            end // ADD
            4'd1: begin 
                Read_1 = 1'b1;
                Read_2 = 1'b1;
                Reg_Write = 1'b1; 
                ALU_Control = 4'd1; 
            end // SUB
            4'd2: begin 
                Reg_Write = 1'b1; 
                Read_1 = 1'b1;
                Read_2 = 1'b1;
                ALU_Control = 4'd2; 
            end // AND
            4'd3: begin 
                Reg_Write = 1'b1; 
                Read_1 = 1'b1;
                Read_2 = 1'b1;
                ALU_Control = 4'd3; 
            end // OR
            4'd4: begin 
                Reg_Write = 1'b1; 
                Read_1 = 1'b1;
                Read_2 = 1'b1;
                ALU_Control = 4'd4; 
            end // XOR
            4'd5: begin 
                Reg_Write = 1'b1; 
                Read_1 = 1'b1;
                ALU_Control = 4'd5; 
            end // NOT
            4'd6: begin 
                Reg_Write = 1'b1; 
                Read_1 = 1'b1;
                Read_2 = 1'b1;
                ALU_Control = 4'd6; 
            end // SLL
            4'd7: begin 
                Reg_Write = 1'b1; 
                Read_1 = 1'b1;
                Read_2 = 1'b1;
                ALU_Control = 4'd7; 
            end // SRL
            4'd8: begin 
                Reg_Write = 1'b1; 
                Read_1 = 1'b1;
                Read_2 = 1'b1;
                ALU_Src = 1'b1; 
                ALU_Control = 4'd8; 
            end // ADDI
            4'd9: begin 
                Reg_Write = 1'b1; 
                Read_1 = 1'b1;
                ALU_Src = 1'b1; 
                ALU_Control = 4'd9;
            end // MOVI (WB selects immediate)
            4'd10: begin 
                Reg_Write = 1'b1;
                Mem_Read = 1'b1; 
                Read_1 = 1'b1;
                Read_2 = 1'b1;
                ALU_Src = 1'b1;
                Mem_to_Reg = 1'b1;
                ALU_Control = 4'd10;
            end // LOAD
            4'd11: begin 
                Mem_Write = 1'b1; 
                ALU_Src = 1'b1;
                Read_1 = 1'b1;
                ALU_Control = 4'd10;
            end // STORE
            4'd12: begin 
                Read_1 = 1'b1;
                Read_2 = 1'b1;
                ALU_Control = 4'd12;
            end // BEQ
            4'd13: begin 
                Jump = 1'b1; 
            end // JMP
            4'd14: begin 
            end // NOP
            4'd15: Halt = 1'b1;
            default: begin //HALT
                 
            end
        endcase
    end
endmodule
