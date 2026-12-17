
`timescale 1ns/1ps

module RISC_Processor_tb;

    reg clock;
    reg reset;

    wire [15:0] debug_PC;
    wire [15:0] debug_instruction;
    wire [15:0] debug_result;
    wire debug_stall;
    wire [3:0] debug_stage_valid;

    integer cycle;
    integer errors;
    integer i;

    RISC_Processor dut (
        .clock(clock),
        .reset(reset),
        .debug_PC(debug_PC),
        .debug_instruction(debug_instruction),
        .debug_result(debug_result),
        .debug_stall(debug_stall),
        .debug_stage_valid(debug_stage_valid)
    );

    // 100 MHz clock
    always #5 clock = ~clock;


    // ------------------------------------------------
    // MAIN TEST
    // ------------------------------------------------

    initial begin

        clock = 1'b0;
        reset = 1'b1;
        errors = 0;

        $display("---------------------------------------");
        $display("       PROCESSOR RESET TEST");
        $display("---------------------------------------");


        // ============================================
        // PHASE 1: INITIAL EXECUTION
        // ============================================

        repeat(3) @(posedge clock);
        #1 reset = 1'b0;

        $display("---------------------------------------");
        $display("       INITIAL EXECUTION");
        $display("---------------------------------------");

        // Execute first seven cycles
        for(cycle = 1; cycle <= 7; cycle = cycle + 1) begin

            @(posedge clock);
            #2;

            $display(
                "Cycle=%0d PC=%h Instruction=%h Stage=%b",
                cycle,
                debug_PC,
                debug_instruction,
                debug_stage_valid
            );

        end


        // Confirm that registers contain values
        $display("---------------------------------------");
        $display("       BEFORE RESET CHECK");
        $display("---------------------------------------");

        if(dut.RF.registers[1] === 16'h0005 &&
           dut.RF.registers[2] === 16'h0003 &&
           dut.RF.registers[3] === 16'h000A) begin

            $display("PASS: Registers contain executed results");

        end
        else begin

            $display("FAIL: Initial register values incorrect");
            errors = errors + 1;

        end


        // ============================================
        // PHASE 2: ASYNCHRONOUS RESET
        // ============================================

        $display("---------------------------------------");
        $display("       ASSERTING RESET");
        $display("---------------------------------------");

        // Assert reset between clock edges
        @(negedge clock);
        #1 reset = 1'b1;

        // Allow asynchronous reset to propagate
        #1;

        // PC check
        if(debug_PC === 16'h0000) begin
            $display("PASS: PC reset to 0000");
        end
        else begin
            $display("FAIL: PC = %h", debug_PC);
            errors = errors + 1;
        end


        // Register file check
        for(i = 0; i < 8; i = i + 1) begin

            if(dut.RF.registers[i] !== 16'h0000) begin

                $display(
                    "FAIL: R%0d not cleared. Value=%h",
                    i,
                    dut.RF.registers[i]
                );

                errors = errors + 1;

            end

        end

        if(errors == 1)
            $display("Register reset check requires inspection");


        if(dut.RF.registers[0] === 16'h0000 &&
           dut.RF.registers[1] === 16'h0000 &&
           dut.RF.registers[2] === 16'h0000 &&
           dut.RF.registers[3] === 16'h0000 &&
           dut.RF.registers[4] === 16'h0000 &&
           dut.RF.registers[5] === 16'h0000 &&
           dut.RF.registers[6] === 16'h0000 &&
           dut.RF.registers[7] === 16'h0000) begin

            $display("PASS: All registers cleared");

        end


        // Pipeline check
        if(debug_stage_valid === 4'b0000) begin

            $display("PASS: Pipeline registers cleared");

        end
        else begin

            $display(
                "FAIL: Pipeline not cleared. Stage=%b",
                debug_stage_valid
            );

            errors = errors + 1;

        end


        // HALT state check
        if(dut.Halt_Taken === 1'b0) begin

            $display("PASS: HALT state cleared");

        end
        else begin

            $display("FAIL: HALT state not cleared");
            errors = errors + 1;

        end


        // ============================================
        // PHASE 3: RELEASE RESET AND RESTART
        // ============================================

        $display("---------------------------------------");
        $display("       RESTARTING PROCESSOR");
        $display("---------------------------------------");

        repeat(2) @(posedge clock);
        #1 reset = 1'b0;


        for(cycle = 1; cycle <= 25; cycle = cycle + 1) begin

            @(posedge clock);
            #2;

            $display(
                "Cycle=%0d PC=%h Instruction=%h Result=%h Stage=%b",
                cycle,
                debug_PC,
                debug_instruction,
                debug_result,
                debug_stage_valid
            );

        end


        // ============================================
        // PHASE 4: FINAL REGISTER CHECK
        // ============================================

        $display("---------------------------------------");
        $display("       FINAL REGISTER CHECK");
        $display("---------------------------------------");


        if(dut.RF.registers[0] === 16'h0000)
            $display("PASS: R0 = 0000");
        else begin
            $display("FAIL: R0 = %h", dut.RF.registers[0]);
            errors = errors + 1;
        end

        if(dut.RF.registers[1] === 16'h0007)
            $display("PASS: R1 = 0007");
        else begin
            $display("FAIL: R1 = %h", dut.RF.registers[1]);
            errors = errors + 1;
        end

        if(dut.RF.registers[2] === 16'h0008)
            $display("PASS: R2 = 0008");
        else begin
            $display("FAIL: R2 = %h", dut.RF.registers[2]);
            errors = errors + 1;
        end

        if(dut.RF.registers[3] === 16'h0009)
            $display("PASS: R3 = 0009");
        else begin
            $display("FAIL: R3 = %h", dut.RF.registers[3]);
            errors = errors + 1;
        end

        if(dut.RF.registers[4] === 16'h0009)
            $display("PASS: R4 = 0009");
        else begin
            $display("FAIL: R4 = %h", dut.RF.registers[4]);
            errors = errors + 1;
        end

        if(dut.RF.registers[5] === 16'h000B)
            $display("PASS: R5 = 000B");
        else begin
            $display("FAIL: R5 = %h", dut.RF.registers[5]);
            errors = errors + 1;
        end

        if(dut.RF.registers[6] === 16'h000D)
            $display("PASS: R6 = 000D");
        else begin
            $display("FAIL: R6 = %h", dut.RF.registers[6]);
            errors = errors + 1;
        end

        if(dut.RF.registers[7] === 16'h000F)
            $display("PASS: R7 = 000F");
        else begin
            $display("FAIL: R7 = %h", dut.RF.registers[7]);
            errors = errors + 1;
        end


        // ============================================
        // PHASE 5: HALT AND PIPELINE CHECK
        // ============================================

        $display("---------------------------------------");
        $display("          FINAL HALT CHECK");
        $display("---------------------------------------");

        if(dut.Halt_Taken === 1'b1)
            $display("PASS: HALT detected after restart");
        else begin
            $display("FAIL: HALT not detected");
            errors = errors + 1;
        end

        if(debug_PC === 16'h0014)
            $display("PASS: PC stopped at 0014");
        else begin
            $display("FAIL: PC = %h", debug_PC);
            errors = errors + 1;
        end

        if(debug_stage_valid === 4'b0000)
            $display("PASS: Pipeline drained");
        else begin
            $display("FAIL: Pipeline not empty: %b",
                     debug_stage_valid);
            errors = errors + 1;
        end


        // ============================================
        // FINAL SUMMARY
        // ============================================

        $display("---------------------------------------");
        $display("          SIMULATION SUMMARY");
        $display("---------------------------------------");

        $display("Total errors = %0d", errors);

        if(errors == 0)
            $display("ALL RESET TESTS PASSED!");
        else
            $display("RESET TEST FAILED!");

        $display("---------------------------------------");

        $finish;

    end

endmodule
