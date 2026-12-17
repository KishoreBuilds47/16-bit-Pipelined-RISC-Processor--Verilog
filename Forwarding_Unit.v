module Forwarding_Unit(
    input wire ID_EX_valid,

    input wire[2:0] ID_EX_rs,
    input wire[2:0] ID_EX_rt,
    input wire[2:0] ID_EX_rd,
    input wire ID_EX_Mem_Write,

    input wire[2:0] EX_MEM_rd,
    input wire EX_MEM_Reg_Write,
    input wire EX_MEM_valid,

    input wire[2:0] MEM_WB_rd,
    input wire MEM_WB_Reg_Write,
    input wire MEM_WB_valid,

    output reg[1:0] ForwardA,
    output reg[1:0] ForwardB,
    output reg[1:0] Forward_Store
);

    always @(*) begin
      ForwardA = 2'b00;
      ForwardB = 2'b00;
      Forward_Store = 2'b00;
      
      //Rd - register forwarding 
      if(ID_EX_valid) begin
          if(EX_MEM_Reg_Write && EX_MEM_valid && EX_MEM_rd !=3'd0
             && ID_EX_rs == EX_MEM_rd) begin
              ForwardA = 2'b10;
          end
          else if(MEM_WB_Reg_Write && MEM_WB_valid && MEM_WB_rd !=3'd0
             && ID_EX_rs == MEM_WB_rd) begin
              ForwardA = 2'b01;
          end
          
          //Rt - register forwarding 
          if(EX_MEM_Reg_Write && EX_MEM_valid && EX_MEM_rd !=3'd0
                  && ID_EX_rt == EX_MEM_rd) begin
              ForwardB = 2'b10;
          end
          else if(MEM_WB_Reg_Write && MEM_WB_valid && MEM_WB_rd !=3'd0
                  && ID_EX_rt == MEM_WB_rd) begin
              ForwardB = 2'b01;
          end
          
          if(ID_EX_Mem_Write && EX_MEM_valid && EX_MEM_Reg_Write && ID_EX_rd != 3'd0 
                && EX_MEM_rd!=3'd0 && ID_EX_rd == EX_MEM_rd) begin
            Forward_Store = 2'b10;
          end
          else if(ID_EX_Mem_Write && MEM_WB_valid && ID_EX_rd != 3'd0 &&
                MEM_WB_Reg_Write && MEM_WB_rd!=3'd0 && ID_EX_rd == MEM_WB_rd) begin
            Forward_Store = 2'b01;
          end
      end
    end
 endmodule
        