`timescale 1ns/1ps

module program_counter(
  input wire clock,
  input wire reset,
  input wire[15:0] target,
  input wire[15:0] branch_target,
  input wire[15:0] Halted_pc,
  input wire jump,
  input wire Halt,
  input wire branch,
  output reg[15:0] pc
);

  always @(posedge clock or posedge reset) begin
  if(reset) begin
    pc<=0;
  end
    
  else if(Halt) begin
    pc <= Halted_pc;
  end
  
  else if(jump) begin
    pc<= target<<1;
  end

  else if(branch) begin
    pc<= branch_target;
  end

  else begin
    pc<=pc+2;
  end
end
endmodule
