module Instruction_Memory(
    input wire[15:0] address,
    output reg[15:0] instruction
);
    reg [15:0] memory [0:127];
    integer i;

    initial begin
        for (i = 0; i < 128; i = i + 1)
            memory[i] = 16'hE000; // NOP by default
        $readmemh("program.mem", memory);
    end
    always @(*) begin
        if(address[0]==1'b0 && address[15:8] == 8'd0) begin
            instruction = memory[address[7:1]];
        end
        else instruction = 16'hE000;
    end
        
endmodule