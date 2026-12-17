`timescale 1ns/1ps
module RISC_Processor(
    input wire clock,
    input wire reset,
    
    output wire [15:0] debug_PC,
    output wire [15:0] debug_instruction,
    output wire [15:0] debug_result,
    output wire debug_stall,
    output wire [3:0]  debug_stage_valid
);
    
    // ------------------------------------------------------------
    // FETCH (F): PC and combinational instruction memory
    // ------------------------------------------------------------
    wire[15:0] pc_out;
    wire[15:0] IM_instruction;
    
    // ------------------------------------------------------------
    // IF/ID pipeline register ->Instruction_Memory->Decoder
    // ------------------------------------------------------------
    reg[15:0] IF_ID_instruction;
    reg[15:0] IF_ID_pc; 
    reg IF_ID_valid;

    // ------------------------------------------------------------
    // DECODE (D): decoder outputs
    // ------------------------------------------------------------
    wire[3:0] ID_opcode;
    wire[2:0] ID_rd;
    wire[2:0] ID_rs;
    wire[2:0] ID_rt;
    wire[15:0] ID_immediate;
    wire[15:0] ID_jump_addr;
    wire[1:0] ID_instruction_type;

    // ------------------------------------------------------------
    // ID/EX pipeline register ->InstructionDecoder_>ControlUnit
    // ------------------------------------------------------------
    reg[3:0] ID_EX_opcode; //CU
    
    reg[2:0] ID_EX_rd; //Carry to E2
    reg[2:0] ID_EX_rt;
    reg[2:0] ID_EX_rs;
    reg[15:0] ID_EX_immediate;
    reg[1:0] ID_EX_instruction_type;
    
    
    reg ID_EX_ALU_Src; //Carry to E2,E3 
    reg[15:0] ID_EX_rs_data;
    reg[15:0] ID_EX_rt_data;
    reg ID_EX_Reg_Write;
    
    reg ID_EX_Mem_Read; //Carry to EX
    reg ID_EX_Mem_Write;
    reg[15:0] ID_EX_rd_data;
    reg[3:0] ID_EX_ALU_Control;
    
    reg ID_EX_Mem_to_Reg; //Carry to WB
    
    reg ID_EX_Jump;  //Carry to PC
    reg ID_EX_Halt;
    reg[15:0] ID_EX_jump_addr;
    reg[15:0] ID_EX_pc;
    
    reg ID_EX_valid;
    
    wire EX_Jump;
    wire EX_Halt;
    wire[15:0] Halted_pc;
    wire[15:0] EX_jump_addr;
    wire[15:0] Branch_Target;
    wire EX_Branch;
    
    // ------------------------------------------------------------
    // E1: Control Unit
    // ------------------------------------------------------------
    wire CU_Reg_Write;
    wire CU_Mem_Read;
    wire CU_Mem_Write;
    wire CU_ALU_Src;
    wire CU_Mem_to_Reg;
    wire CU_Read_1;
    wire CU_Read_2;
    wire CU_Jump;
    wire [3:0] CU_ALU_Control;
    wire CU_Halt;
    


    // ------------------------------------------------------------
    // E2: Register File read ports
    // ------------------------------------------------------------
    wire[15:0] RF_rs_data;
    wire[15:0] RF_rt_data;
    wire[15:0] RF_rd_data;


    
    // ------------------------------------------------------------
    // E3: ALU
    // ------------------------------------------------------------
    wire [15:0] ALU_Result;
    wire ALU_Carry;
    wire ALU_Zero;
    wire [15:0] ALU_address;
    wire ALU_Negative;
    wire ALU_Overflow;
    wire ALU_Branch;

    // ------------------------------------------------------------
    // EX/MEM: Execute and Data memory 
    // ------------------------------------------------------------
    reg EX_MEM_Mem_Write;
    reg EX_MEM_Mem_Read;
    reg[15:0] EX_MEM_address;
    reg[15:0] EX_MEM_rd_data; //Write data in DM
    
    reg[15:0] EX_MEM_ALU_Result; //Carry to WB
    reg[2:0] EX_MEM_rd;
    reg EX_MEM_valid;
    reg EX_MEM_Reg_Write;
    reg EX_MEM_MEM_to_Reg;
    
    // ------------------------------------------------------------
    // DM/WB: Data memory and write-back 
    // ------------------------------------------------------------
    wire [15:0] DM_Read_Data;
    
    // ------------------------------------------------------------
    // MEM/WB: Data memory and write-back pipeline
    // ------------------------------------------------------------
    reg[15:0] MEM_WB_Read_Data;
    reg[15:0] MEM_WB_ALU_Result;
    reg[2:0] MEM_WB_rd;
    
    reg MEM_WB_valid;
    reg MEM_WB_Reg_Write;
    reg MEM_WB_Mem_to_Reg;
    
    
    // ------------------------------------------------------------
    // Hazard and control-transfer management
    // ------------------------------------------------------------
    wire [15:0] write_back = MEM_WB_Mem_to_Reg?MEM_WB_Read_Data:MEM_WB_ALU_Result;
    
    wire redirect;
    wire PC_Halt;
    wire HALT_CONFIRM;
    reg[15:0] reg_halted_pc;
    reg Halt_Taken;
    assign redirect = EX_Branch || EX_Jump;
    
    //HALT operation
    
    always @(posedge clock or posedge reset) begin
        if(reset) begin
            Halt_Taken <= 1'b0;
            reg_halted_pc <= 16'b0;
        end
        else if(!Halt_Taken && EX_Halt) begin
            Halt_Taken <= 1'b1;
            reg_halted_pc <= ID_EX_pc;
        end
    end
    
    // ------------------------------------------------------------
    // Forward Unit <_>
    // ------------------------------------------------------------
    wire[1:0] ForwardA;
    wire[1:0] ForwardB;
    
    wire[15:0] EX_MEM_forward_data;
    wire[15:0] Forwarded_rs_data;
    wire[15:0] Forwarded_rt_data;
    
    assign EX_MEM_forward_data = EX_MEM_MEM_to_Reg ? DM_Read_Data : EX_MEM_ALU_Result;
    
    assign Forwarded_rs_data = (ForwardA == 2'b10) ? EX_MEM_forward_data : 
                    (ForwardA == 2'b01) ? write_back : ID_EX_rs_data;
    
    assign Forwarded_rt_data = (ForwardB == 2'b10) ? EX_MEM_forward_data : 
                    (ForwardB == 2'b01) ? write_back : ID_EX_rt_data;
    
    wire[15:0] EX_ALU_B = ID_EX_ALU_Src ? ID_EX_immediate : Forwarded_rt_data;
    
    wire[15:0] Forwarded_Store_Data;
    wire[1:0] Forward_Store;
    
    assign Forwarded_Store_Data = (Forward_Store==2'b10) ? EX_MEM_forward_data :
            (Forward_Store==2'b01) ? write_back : ID_EX_rd_data;
    
    // ------------------------------------------------------------
    // Assign Signals 
    // ------------------------------------------------------------
    assign debug_PC          = pc_out;
    assign debug_instruction = IM_instruction;
    assign debug_result      = ALU_Result;
    assign debug_stall        = 1'b0;
    assign debug_stage_valid = {MEM_WB_valid,EX_MEM_valid,ID_EX_valid,IF_ID_valid};
    
    
    
    assign EX_Jump = ID_EX_valid && ID_EX_Jump;
    assign EX_Halt = ID_EX_valid && ID_EX_Halt;
    assign PC_Halt = EX_Halt || Halt_Taken;
    assign Halted_pc = Halt_Taken ? reg_halted_pc : ID_EX_pc;
    assign HALT_CONFIRM = EX_Halt && !Halt_Taken;
    assign EX_jump_addr = ID_EX_valid ? ID_EX_jump_addr:16'h0000;
    assign EX_Branch = ID_EX_valid && ALU_Branch;
    assign Branch_Target = ID_EX_valid ? ID_EX_pc +16'd2+ (ID_EX_jump_addr<<1) : 16'd0000;
    
    
    // Seven-instruction batch control


    //IF-ID PIPELINE
    always @(posedge clock or posedge reset) begin 
        if(reset) begin
            IF_ID_instruction <= 16'hE000;
            IF_ID_pc <= 16'd0; 
            IF_ID_valid <= 1'd0;
        end
        
        else if(redirect||PC_Halt) begin
            IF_ID_instruction <= 16'hE000;
            IF_ID_pc <= 16'd0; 
            IF_ID_valid <= 1'd0;
        end
        
        else begin
            IF_ID_instruction <= IM_instruction;
            IF_ID_pc <= pc_out; 
            IF_ID_valid <= 1'd1;
        
        
        end
    end

    //ID-EX PIPELINE
    always @(posedge clock or posedge reset) begin 
        if(reset) begin
            ID_EX_immediate <= 1'b0;
            ID_EX_ALU_Src <= 1'b0;
            ID_EX_Reg_Write <= 1'b0;
            ID_EX_Mem_Read <= 1'b0; 
            ID_EX_Mem_Write <= 1'b0;
            ID_EX_ALU_Control <= 4'd0;
            ID_EX_Mem_to_Reg <= 1'b0; 
            ID_EX_valid <= 1'b0;
            ID_EX_pc <= 16'd0;
            ID_EX_Jump <= 1'b0;
            ID_EX_Halt <= 1'b0;
            ID_EX_jump_addr <= 1'b0;
            ID_EX_rd_data <= 16'd0;
            ID_EX_rt_data <= 16'd0;
            ID_EX_rs_data <= 16'd0;
        end
        
        else if(redirect||PC_Halt) begin
            ID_EX_immediate <= 1'b0;
            ID_EX_ALU_Src <= 1'b0;
            ID_EX_Reg_Write <= 1'b0;
            ID_EX_Mem_Read <= 1'b0; 
            ID_EX_Mem_Write <= 1'b0;
            ID_EX_ALU_Control <= 4'd0;
            ID_EX_Mem_to_Reg <= 1'b0; 
            ID_EX_valid <= 1'b0;
            ID_EX_pc <= 16'd0;
            ID_EX_Jump <= 1'b0;
            ID_EX_Halt <= 1'b0;
            ID_EX_jump_addr <= 1'b0;
            ID_EX_rd_data <= 16'd0;
            ID_EX_rt_data <= 16'd0;
            ID_EX_rs_data <= 16'd0;
        end
        
        else if(IF_ID_valid) begin
            ID_EX_opcode <= ID_opcode;
            ID_EX_rd <= ID_rd;
            ID_EX_rt <= ID_rt;
            ID_EX_rs <= ID_rs;
            ID_EX_immediate <= ID_immediate;
            ID_EX_instruction_type <= ID_instruction_type;
            
            ID_EX_ALU_Src <= CU_ALU_Src;
            ID_EX_rs_data <= RF_rs_data;
            ID_EX_rt_data <= RF_rt_data;
            ID_EX_Reg_Write <= CU_Reg_Write;
            
            ID_EX_Mem_Read <= CU_Mem_Read; 
            ID_EX_Mem_Write <= CU_Mem_Write;
            ID_EX_rd_data <= RF_rd_data;
            ID_EX_ALU_Control <= CU_ALU_Control;
            
            ID_EX_Mem_to_Reg <= CU_Mem_to_Reg; 
            
            ID_EX_Jump <= CU_Jump;
            ID_EX_Halt <= CU_Halt;
            ID_EX_jump_addr <= ID_jump_addr;
            ID_EX_pc <= IF_ID_pc;
            ID_EX_valid <= 1'b1;
            
        end
        
        else begin
            ID_EX_immediate <= 1'b0;
            ID_EX_ALU_Src <= 1'b0;
            ID_EX_Reg_Write <= 1'b0;
            ID_EX_Mem_Read <= 1'b0; 
            ID_EX_Mem_Write <= 1'b0;
            ID_EX_ALU_Control <= 4'b0;
            ID_EX_Mem_to_Reg <= 1'b0; 
            ID_EX_valid <= 1'b0;
            ID_EX_pc <= 16'd0;
            ID_EX_Jump <= 1'b0;     
            ID_EX_Halt <= 1'b0;     
            ID_EX_jump_addr <= 1'b0;   
        end
    end
    
    always @(posedge clock or posedge reset) begin
        if(reset) begin
            EX_MEM_Mem_Write <= 1'd0;
            EX_MEM_Mem_Read <= 1'd0;
            EX_MEM_address <= 16'd0;
            EX_MEM_rd_data <= 16'd0;
            
            EX_MEM_ALU_Result <= 16'd0; //Carry to WB
            EX_MEM_rd <= 3'd0;
            EX_MEM_valid <= 1'd0;
            EX_MEM_Reg_Write <= 1'd0;
            EX_MEM_MEM_to_Reg <= 1'd0;
        end
        else if(ID_EX_valid) begin
            EX_MEM_Mem_Write <= ID_EX_Mem_Write;
            EX_MEM_Mem_Read <= ID_EX_Mem_Read;
            EX_MEM_address <= ALU_address;
            EX_MEM_rd_data <= Forwarded_Store_Data;
            
            EX_MEM_ALU_Result <= ALU_Result; //Carry to WB
            EX_MEM_rd <= ID_EX_rd;
            EX_MEM_valid <= 1'b1;
            EX_MEM_Reg_Write <= ID_EX_Reg_Write;
            EX_MEM_MEM_to_Reg <= ID_EX_Mem_to_Reg;
        end
        else begin
            EX_MEM_Mem_Write <= 1'd0;
            EX_MEM_Mem_Read <= 1'd0;
            EX_MEM_address <= 16'd0;
            EX_MEM_rd_data <= 16'd0;
            
            EX_MEM_ALU_Result <= 16'd0; //Carry to WB
            EX_MEM_rd <= 3'd0;
            EX_MEM_valid <= 1'd0;
            EX_MEM_Reg_Write <= 1'd0;
            EX_MEM_MEM_to_Reg <= 1'd0;
        end
    end
    
    always @(posedge clock or posedge reset) begin
      if(reset) begin
        MEM_WB_Read_Data <= 16'd0;
        MEM_WB_ALU_Result <= 16'd0;
        MEM_WB_rd <= 3'd0;
        
        MEM_WB_valid <= 1'b0;
        MEM_WB_Reg_Write <= 1'b0;
        MEM_WB_Mem_to_Reg <= 1'b0;
      end
      else if(EX_MEM_valid) begin
        MEM_WB_Read_Data <= DM_Read_Data;
        MEM_WB_ALU_Result <= EX_MEM_ALU_Result;
        MEM_WB_rd <= EX_MEM_rd;
        
        MEM_WB_valid <= 1'b1;
        MEM_WB_Reg_Write <= EX_MEM_Reg_Write;
        MEM_WB_Mem_to_Reg <= EX_MEM_MEM_to_Reg;
      end
      else begin 
        MEM_WB_Read_Data <= 16'd0;
        MEM_WB_ALU_Result <= 16'd0;
        MEM_WB_rd <= 3'd0;
        
        MEM_WB_valid <= 1'b0;
        MEM_WB_Reg_Write <= 1'b0;
        MEM_WB_Mem_to_Reg <= 1'b0;
      end
    end

    program_counter PC(
        .clock(clock),
        .reset(reset),
        .target(EX_jump_addr),
        .branch_target(Branch_Target),
        .Halted_pc(Halted_pc),
        .jump(EX_Jump),
        .Halt(PC_Halt),
        .branch(EX_Branch),
        .pc(pc_out)
    );

    Instruction_Memory IM(
        .address(pc_out),
        .instruction(IM_instruction)
    );

    Instruction_Decoder ID(
        .instruction(IF_ID_instruction),
        .opcode(ID_opcode),
        .rd(ID_rd),
        .rs(ID_rs),
        .rt(ID_rt),
        .immediate(ID_immediate),
        .jump_addr(ID_jump_addr),
        .instruction_type(ID_instruction_type)
    );


    Forwarding_Unit FU(
        .ID_EX_valid(ID_EX_valid),
        .ID_EX_rs(ID_EX_rs),
        .ID_EX_rt(ID_EX_rt),
        .ID_EX_rd(ID_EX_rd),
        .EX_MEM_rd(EX_MEM_rd),
        .EX_MEM_Reg_Write(EX_MEM_Reg_Write),
        .ID_EX_Mem_Write(ID_EX_Mem_Write),
        .EX_MEM_valid(EX_MEM_valid),
        .MEM_WB_rd(MEM_WB_rd),
        .MEM_WB_Reg_Write(MEM_WB_Reg_Write),
        .MEM_WB_valid(MEM_WB_valid),
        .ForwardA(ForwardA),
        .ForwardB(ForwardB),
        .Forward_Store(Forward_Store)
    );


    Control_Unit CU(
        .opcode(ID_opcode),
        .Reg_Write(CU_Reg_Write),
        .Mem_Read(CU_Mem_Read),
        .Mem_Write(CU_Mem_Write),
        .Mem_to_Reg(CU_Mem_to_Reg),
        .ALU_Src(CU_ALU_Src),
        .Read_1(CU_Read_1),
        .Read_2(CU_Read_2),
        .Jump(CU_Jump),
        .Halt(CU_Halt),
        .ALU_Control(CU_ALU_Control)
    );


    Register_File RF(
        .clock(clock),
        .reset(reset),
        .rd(ID_rd),
        .write_rd(MEM_WB_rd),
        .rs(ID_rs),
        .rt(ID_rt),
        .Mem_Write(CU_Mem_Write),
        .ALU_Src(CU_ALU_Src),
        .instruction_type(ID_instruction_type),
        .immediate(ID_immediate),
        .Read_Data(write_back),
        .Read_1(CU_Read_1),
        .Read_2(CU_Read_2),
        .Reg_Write(MEM_WB_Reg_Write),
        .rd_data(RF_rd_data),
        .rs_data(RF_rs_data),
        .rt_data(RF_rt_data)
        //what do to do with mem_to_reg
    );


    ALU ALU_Module(
        .A(Forwarded_rs_data),
        .B(EX_ALU_B),
        .ALU_Control(ID_EX_ALU_Control),
        .Result(ALU_Result),
        .address(ALU_address),
        .Carry(ALU_Carry),
        .Branch(ALU_Branch),
        .Zero(ALU_Zero),
        .Negative(ALU_Negative),
        .Overflow(ALU_Overflow)
    );
    

    Data_Memory DM(
        .clock(clock),
        .reset(reset),
        .Mem_Read(EX_MEM_Mem_Read),
        .Mem_Write(EX_MEM_Mem_Write),
        .address(EX_MEM_address), //STORE 
        .Write_Data(EX_MEM_rd_data),
        .Read_Data(DM_Read_Data)
    );
    
    
endmodule
