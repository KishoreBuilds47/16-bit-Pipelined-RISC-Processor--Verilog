module Register_File(
    input wire clock,
    input wire reset,
    input wire [2:0] rd,
    input wire [2:0] rs,
    input wire [2:0] rt,
    input wire [2:0] write_rd,
    input wire ALU_Src,
    input wire Mem_Write,
    input wire[1:0] instruction_type,
    input wire[15:0] immediate,
    input wire[15:0] Read_Data,
    input wire Read_1,
    input wire Read_2,
    input wire Reg_Write,
    output reg [15:0] rd_data,
    output reg [15:0] rs_data,
    output reg [15:0] rt_data
);
    reg [15:0] registers [0:7];
    integer i;
    
    
    always @(posedge clock or posedge reset) begin
        
        if (reset) begin
            for (i = 0; i < 8; i = i + 1)
                registers[i] <= 16'd0;
        end
        else if (Reg_Write && (write_rd != 3'd0)) begin //LOAD
            registers[write_rd] <= Read_Data; //ALU writeback
        end
    end
    
    always @(*) begin
        rs_data = 16'd0;
        rt_data = 16'd0;
        rd_data = 16'd0;
        if(Mem_Write) begin
            if(Reg_Write && write_rd != 3'd0)
                rd_data = Read_Data;
            else
                rd_data = registers[rd];
        end
        if(Read_1 && (rs!=3'd0)) begin
            if(Reg_Write && write_rd == rs)
                rs_data = Read_Data;
            else    
                rs_data = registers[rs]; //A reg 
        end
        if(Read_2 && (instruction_type==2'b00)) begin
            if(Reg_Write && write_rd == rt)
                rt_data = Read_Data;
            else
                rt_data = registers[rt];  //B reg
        end
        
        if(ALU_Src && (instruction_type==2'b01)) begin
            rt_data = immediate;  //immediate
        end
        if((instruction_type==2'b10) && Read_1&& ALU_Src) begin
            rs_data = immediate; //jump
        end
   end
endmodule