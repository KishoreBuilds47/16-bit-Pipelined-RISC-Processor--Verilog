module Instruction_Decoder(
    input wire[15:0] instruction,
    output reg [3:0] opcode,
    output reg [2:0] rd,
    output reg [2:0] rs,
    output reg [2:0] rt,
    output reg [15:0] immediate,
    output reg [15:0] jump_addr,
    output reg [1:0] instruction_type
);
    always @(*) begin
        opcode = instruction[15:12];
        rd = 3'd0;
        rs = 3'd0;
        rt = 3'd0;
        immediate = 16'd0;
        jump_addr = 12'd0;
        instruction_type = 2'b11;

        case (opcode)
            // R-type: opcode, rd, rs, rt, 3 reserved bits
            4'd0, 4'd1, 4'd2, 4'd3, 4'd4, 4'd5, 4'd6, 4'd7: begin
                instruction_type = 2'b00;
                rd = instruction[11:9];
                rs = instruction[8:6];
                rt = instruction[5:3];
            end

            // I-type: ADDI
            4'd8: begin
                instruction_type = 2'b01;
                rd = instruction[11:9];
                rs = instruction[8:6];
                immediate = {{10{instruction[5]}}, instruction[5:0]};
            end

            // MOVI: 9-bit immediate
            4'd9: begin
                instruction_type = 2'b01;
                rd = instruction[11:9];
                immediate = {7'd0, instruction[8:0]};
            end
            
            //Store, Load
            4'd11,4'd10: begin 
                instruction_type = 2'b01;
                rd = instruction[11:9];
                rs = instruction[8:6];
                immediate = {10'd0, instruction[5:0]};
            end
            
            // BEQ: rs, rt, 6-bit word offset
            4'd12: begin
                instruction_type = 2'b00;
                rs = instruction[11:9];
                rt = instruction[8:6];
                jump_addr = {{10{instruction[5]}}, instruction[5:0]};
            end

            // JMP: 8-bit address
            4'd13: begin
                instruction_type = 2'b10;
                jump_addr = {8'd0,instruction[7:0]};
            end

            // NOP
            4'd14: instruction_type = 2'b11;
            

            default: instruction_type = 2'b11;
        endcase
    end
endmodule
