module Data_Memory(
    input  wire clock,
    input  wire reset,
    input  wire Mem_Read,
    input  wire Mem_Write,
    input  wire [15:0] address,
    input  wire [15:0] Write_Data,
    output wire [15:0] Read_Data
);
    reg [15:0] memory [0:127];
    integer i;

    initial begin
        for (i = 0; i < 128; i = i + 1)
            memory[i] = 16'd0;
    end

    always @(posedge clock) begin
        if (!reset && Mem_Write &&
            address[0] == 1'b0 && address[15:8] == 8'd0) begin
            memory[address[7:1]] <= Write_Data;
        end //STORE
    end

    assign Read_Data =
        (Mem_Read && address[0] == 1'b0 && address[15:8] == 8'd0)
        ? memory[address[7:1]]
        : 16'd0; //LOAD
endmodule
