`timescale 1ns/1ps

module RISC_Processor_tb;

    reg clock;
    reg reset;

    wire [15:0] debug_PC;
    wire [15:0] debug_instruction;
    wire [15:0] debug_result;
    wire debug_stall;
    wire [3:0] debug_stage_valid;

    integer errors;
    integer checks_passed;
    integer executed_count;
    integer watchdog;
    integer i;

    reg run_checks;

    // Forwarding coverage
    integer exmem_forward_count;
    integer memwb_forward_count;
    integer forwarding_priority_count;

    integer store_exmem_count;
    integer store_memwb_count;

    integer load_to_alu_count;
    integer load_to_store_count;

    integer wb_id_rs_count;
    integer wb_id_rt_count;
    integer wb_id_store_count;

    // Control-flow coverage
    integer taken_branch_count;
    integer not_taken_branch_count;
    integer jump_count;

    RISC_Processor dut (
        .clock(clock),
        .reset(reset),
        .debug_PC(debug_PC),
        .debug_instruction(debug_instruction),
        .debug_result(debug_result),
        .debug_stall(debug_stall),
        .debug_stage_valid(debug_stage_valid)
    );

    always #5 clock = ~clock;


    // ============================================================
    // REPORTING TASKS
    // ============================================================

    task pass_check;
        input [8*100-1:0] message;
        begin
            checks_passed = checks_passed + 1;
            $display("PASS: %0s", message);
        end
    endtask


    task fail_check;
        input [8*100-1:0] message;
        begin
            errors = errors + 1;
            $display("FAIL: %0s", message);
        end
    endtask


    task check_result;
        input [15:0] expected;
        begin
            if (debug_result !== expected) begin
                errors = errors + 1;
                $display(
                    "FAIL: EX PC=%04h Expected=%04h Actual=%04h",
                    dut.ID_EX_pc, expected, debug_result
                );
            end
            else begin
                checks_passed = checks_passed + 1;
                $display(
                    "PASS: EX PC=%04h Result=%04h",
                    dut.ID_EX_pc, debug_result
                );
            end
        end
    endtask


    task check_address;
        input [15:0] expected;
        begin
            if (dut.ALU_address !== expected) begin
                errors = errors + 1;
                $display(
                    "FAIL: EX PC=%04h Expected address=%04h Actual=%04h",
                    dut.ID_EX_pc, expected, dut.ALU_address
                );
            end
            else begin
                checks_passed = checks_passed + 1;
                $display(
                    "PASS: EX PC=%04h Address=%04h",
                    dut.ID_EX_pc, dut.ALU_address
                );
            end
        end
    endtask


    task check_nop;
        begin
            if (dut.ID_EX_Reg_Write ||
                dut.ID_EX_Mem_Read ||
                dut.ID_EX_Mem_Write ||
                dut.ID_EX_Jump ||
                dut.ID_EX_Halt) begin

                errors = errors + 1;
                $display(
                    "FAIL: NOP generated a control signal at PC=%04h",
                    dut.ID_EX_pc
                );

            end
            else begin
                checks_passed = checks_passed + 1;
                $display(
                    "PASS: NOP has no side effects at PC=%04h",
                    dut.ID_EX_pc
                );
            end
        end
    endtask


    task check_register;
        input integer reg_number;
        input [15:0] expected;

        begin
            if (dut.RF.registers[reg_number] !== expected) begin
                errors = errors + 1;
                $display(
                    "FAIL: R%0d Expected=%04h Actual=%04h",
                    reg_number,
                    expected,
                    dut.RF.registers[reg_number]
                );
            end
            else begin
                checks_passed = checks_passed + 1;
                $display(
                    "PASS: R%0d = %04h",
                    reg_number,
                    expected
                );
            end
        end
    endtask


    task check_memory;
        input integer word_index;
        input [15:0] expected;

        begin
            if (dut.DM.memory[word_index] !== expected) begin
                errors = errors + 1;
                $display(
                    "FAIL: DM[%0d] Expected=%04h Actual=%04h",
                    word_index,
                    expected,
                    dut.DM.memory[word_index]
                );
            end
            else begin
                checks_passed = checks_passed + 1;
                $display(
                    "PASS: DM[%0d] = %04h",
                    word_index,
                    expected
                );
            end
        end
    endtask


    // ============================================================
    // EX-STAGE CHECKING AND COVERAGE COLLECTION
    // ============================================================

    always @(negedge clock) begin

        if (run_checks && !reset) begin

            // ----------------------------------------------------
            // Execute-stage checks
            // ----------------------------------------------------

            if (dut.ID_EX_valid) begin

                executed_count = executed_count + 1;

                case (dut.ID_EX_pc)

                    16'h0000: check_result(16'h0004);
                    16'h0002: check_result(16'h0007);
                    16'h0004: check_result(16'h0008);

                    16'h0006: check_result(16'h000C);
                    16'h0008: check_result(16'h0004);
                    16'h000A: check_result(16'h0000);
                    16'h000C: check_result(16'h000C);
                    16'h000E: check_result(16'h000C);

                    16'h0010: check_result(16'hFFF7);
                    16'h0012: check_result(16'h0080);
                    16'h0014: check_result(16'h0000);

                    16'h0016: check_result(16'h0027);
                    16'h0018: check_result(16'h0007);

                    16'h001A: check_result(16'h0055);
                    16'h001C: check_result(16'h0033);
                    16'h001E: check_result(16'h0088);

                    16'h0020: check_result(16'h0123);
                    16'h0022: check_address(16'h0002);
                    16'h0024: check_address(16'h0002);
                    16'h0026: check_result(16'h0246);

                    16'h0028: check_address(16'h0004);
                    16'h002A: check_address(16'h0004);
                    16'h002C: check_result(16'h048C);

                    16'h002E: check_address(16'h0006);
                    16'h0030: check_address(16'h0006);
                    16'h0032: check_result(16'h0918);

                    16'h0034: check_nop;

                    16'h0036: check_result(16'h005A);
                    16'h0038: check_nop;
                    16'h003A: check_address(16'h0008);
                    16'h003C: check_address(16'h0008);

                    16'h003E: check_address(16'h000A);
                    16'h0040: check_address(16'h000A);

                    16'h0042: check_result(16'h0077);
                    16'h0044: check_nop;
                    16'h0046: check_nop;

                    16'h0048: check_address(16'h000C);
                    16'h004A: check_address(16'h000C);

                    16'h004C: check_result(16'h0035);
                    16'h004E: check_nop;
                    16'h0050: check_nop;

                    16'h0052: check_result(16'h0158);

                    16'h0054: check_result(16'h0005);
                    16'h0056: check_result(16'h0005);

                    16'h0058: begin
                        if (dut.EX_Branch !== 1'b1)
                            fail_check("BEQ at PC 0058 was not taken");
                        else
                            pass_check("BEQ at PC 0058 was taken");
                    end

                    // These are wrong-path instructions.
                    16'h005A: fail_check("Wrong-path instruction at 005A executed");
                    16'h005C: fail_check("Wrong-path instruction at 005C executed");

                    16'h005E: check_result(16'h0011);
                    16'h0060: check_result(16'h0006);

                    16'h0062: begin
                        if (dut.EX_Branch !== 1'b0)
                            fail_check("BEQ at PC 0062 should not be taken");
                        else
                            pass_check("BEQ at PC 0062 was not taken");
                    end

                    16'h0064: check_result(16'h0022);

                    16'h0066: begin
                        if (dut.EX_Jump !== 1'b1)
                            fail_check("JMP at PC 0066 was not asserted");
                        else
                            pass_check("JMP at PC 0066 executed");
                    end

                    // Wrong path after JMP.
                    16'h0068: fail_check("Wrong-path instruction at 0068 executed");
                    16'h006A: fail_check("Wrong-path instruction at 006A executed");

                    16'h006C: check_result(16'h0033);
                    16'h006E: check_nop;

                    16'h0070: check_result(16'h0100);
                    16'h0072: check_result(16'h0055);
                    16'h0074: check_address(16'h0100);
                    16'h0076: check_address(16'h0100);

                    16'h0078: check_result(16'h007F);
                    16'h007A: check_result(16'h0066);
                    16'h007C: check_address(16'h007F);
                    16'h007E: check_address(16'h007F);

                    16'h0080: check_result(16'h00FE);
                    16'h0082: check_result(16'h00AB);
                    16'h0084: check_address(16'h00FE);
                    16'h0086: check_address(16'h00FE);

                    16'h0088: check_nop;

                    default: begin
                    end

                endcase


                // ------------------------------------------------
                // Forwarding coverage
                // ------------------------------------------------

                if ((dut.ForwardA == 2'b10) ||
                    (dut.ForwardB == 2'b10))
                    exmem_forward_count = exmem_forward_count + 1;

                if ((dut.ForwardA == 2'b01) ||
                    (dut.ForwardB == 2'b01))
                    memwb_forward_count = memwb_forward_count + 1;


                // EX/MEM priority when both stages contain
                // a newer and older value for the same register.

                if (dut.ForwardA == 2'b10 &&
                    dut.EX_MEM_valid &&
                    dut.MEM_WB_valid &&
                    dut.EX_MEM_Reg_Write &&
                    dut.MEM_WB_Reg_Write &&
                    dut.EX_MEM_rd == dut.ID_EX_rs &&
                    dut.MEM_WB_rd == dut.ID_EX_rs)
                    forwarding_priority_count =
                        forwarding_priority_count + 1;


                if (dut.ID_EX_Mem_Write &&
                    dut.Forward_Store == 2'b10)
                    store_exmem_count = store_exmem_count + 1;

                if (dut.ID_EX_Mem_Write &&
                    dut.Forward_Store == 2'b01)
                    store_memwb_count = store_memwb_count + 1;


                if (dut.EX_MEM_valid &&
                    dut.EX_MEM_MEM_to_Reg &&
                    ((dut.ForwardA == 2'b10) ||
                     (dut.ForwardB == 2'b10)))
                    load_to_alu_count = load_to_alu_count + 1;


                if (dut.ID_EX_Mem_Write &&
                    dut.EX_MEM_valid &&
                    dut.EX_MEM_MEM_to_Reg &&
                    dut.Forward_Store == 2'b10)
                    load_to_store_count = load_to_store_count + 1;


                // ------------------------------------------------
                // Branch and jump coverage
                // ------------------------------------------------

                if (dut.ID_EX_opcode == 4'd12) begin

                    if (dut.EX_Branch)
                        taken_branch_count = taken_branch_count + 1;
                    else
                        not_taken_branch_count =
                            not_taken_branch_count + 1;

                end

                if (dut.EX_Jump)
                    jump_count = jump_count + 1;

            end


            // ----------------------------------------------------
            // Write-back to ID bypass coverage
            // ----------------------------------------------------

            if (dut.IF_ID_valid &&
                dut.MEM_WB_valid &&
                dut.MEM_WB_Reg_Write &&
                dut.MEM_WB_rd != 3'd0) begin

                if (dut.CU_Read_1 &&
                    dut.ID_rs != 3'd0 &&
                    dut.ID_rs == dut.MEM_WB_rd)
                    wb_id_rs_count = wb_id_rs_count + 1;

                if (dut.CU_Read_2 &&
                    dut.ID_instruction_type == 2'b00 &&
                    dut.ID_rt != 3'd0 &&
                    dut.ID_rt == dut.MEM_WB_rd)
                    wb_id_rt_count = wb_id_rt_count + 1;

                if (dut.CU_Mem_Write &&
                    dut.ID_rd != 3'd0 &&
                    dut.ID_rd == dut.MEM_WB_rd)
                    wb_id_store_count = wb_id_store_count + 1;

            end

        end

    end


    // ============================================================
    // MAIN TEST SEQUENCE
    // ============================================================

    initial begin

        clock = 1'b0;
        reset = 1'b1;
        run_checks = 1'b0;

        errors = 0;
        checks_passed = 0;
        executed_count = 0;

        watchdog = 0;

        exmem_forward_count = 0;
        memwb_forward_count = 0;
        forwarding_priority_count = 0;

        store_exmem_count = 0;
        store_memwb_count = 0;

        load_to_alu_count = 0;
        load_to_store_count = 0;

        wb_id_rs_count = 0;
        wb_id_rt_count = 0;
        wb_id_store_count = 0;

        taken_branch_count = 0;
        not_taken_branch_count = 0;
        jump_count = 0;


        $display("==================================================");
        $display("  16-BIT PIPELINED RISC PROCESSOR");
        $display("  COMPREHENSIVE SELF-CHECKING REGRESSION");
        $display("==================================================");


        // --------------------------------------------------------
        // PHASE 1: INITIAL EXECUTION
        // --------------------------------------------------------

        $display("\n[PHASE 1] Initial execution and asynchronous reset");

        repeat (3) @(posedge clock);

        @(negedge clock);
        #1 reset = 1'b0;


        // Allow initial instructions to execute.

        repeat (7) @(posedge clock);
        #1;


        if (dut.RF.registers[1] !== 16'h0008 ||
            dut.RF.registers[2] !== 16'h0004)
            fail_check("Initial instructions did not execute correctly");
        else
            pass_check("Initial instructions executed correctly");


        // --------------------------------------------------------
        // PHASE 2: ASYNCHRONOUS RESET
        // --------------------------------------------------------

        $display("\n[PHASE 2] Asynchronous reset verification");

        @(negedge clock);
        #1 reset = 1'b1;

        #1;

        if (debug_PC !== 16'h0000)
            fail_check("PC did not reset asynchronously");
        else
            pass_check("PC reset asynchronously");


        if (debug_stage_valid !== 4'b0000)
            fail_check("Pipeline did not clear during reset");
        else
            pass_check("All pipeline stages cleared");


        if (dut.Halt_Taken !== 1'b0)
            fail_check("HALT state did not clear during reset");
        else
            pass_check("HALT state cleared");


        for (i = 0; i < 8; i = i + 1) begin

            if (dut.RF.registers[i] !== 16'h0000) begin
                errors = errors + 1;
                $display(
                    "FAIL: Register R%0d did not clear",
                    i
                );
            end
            else begin
                checks_passed = checks_passed + 1;
                $display("PASS: Register R%0d cleared", i);
            end

        end


        // Clear counters so the complete restart is measured.

        executed_count = 0;

        exmem_forward_count = 0;
        memwb_forward_count = 0;
        forwarding_priority_count = 0;

        store_exmem_count = 0;
        store_memwb_count = 0;

        load_to_alu_count = 0;
        load_to_store_count = 0;

        wb_id_rs_count = 0;
        wb_id_rt_count = 0;
        wb_id_store_count = 0;

        taken_branch_count = 0;
        not_taken_branch_count = 0;
        jump_count = 0;


        // --------------------------------------------------------
        // PHASE 3: RESTART COMPLETE PROGRAM
        // --------------------------------------------------------

        $display("\n[PHASE 3] Restarting complete program");

        repeat (2) @(posedge clock);

        @(negedge clock);
        #1 reset = 1'b0;

        run_checks = 1'b1;


        // Watchdog: wait for HALT and complete pipeline drain.

        watchdog = 0;

        while (!((dut.Halt_Taken === 1'b1) &&
                 (debug_stage_valid === 4'b0000)) &&
                watchdog < 300) begin

            @(negedge clock);
            watchdog = watchdog + 1;

        end

        #1;


        if (watchdog >= 300) begin

            fail_check("Processor timed out before HALT and pipeline drain");

        end
        else begin

            pass_check("HALT detected and pipeline completely drained");

        end


        // --------------------------------------------------------
        // PHASE 4: HALT VERIFICATION
        // --------------------------------------------------------

        $display("\n[PHASE 4] HALT and PC stability");

        if (dut.Halt_Taken !== 1'b1)
            fail_check("HALT was not recorded");
        else
            pass_check("HALT state recorded");


        if (dut.reg_halted_pc !== 16'h008A)
            fail_check("Incorrect HALT PC");
        else
            pass_check("HALT PC is 008A");


        if (debug_PC !== 16'h008A)
            fail_check("PC did not stop at HALT instruction");
        else
            pass_check("PC stopped at HALT instruction");


        if (debug_instruction !== 16'hF000)
            fail_check("HALT instruction is not present at held PC");
        else
            pass_check("HALT instruction remains at held PC");


        if (debug_stage_valid !== 4'b0000)
            fail_check("Pipeline is not empty after HALT");
        else
            pass_check("Pipeline is empty after HALT");


        repeat (3) begin

            @(posedge clock);
            #1;

            if (debug_PC !== 16'h008A)
                fail_check("PC changed after HALT");
            else
                pass_check("PC remains stable after HALT");

            if (debug_stage_valid !== 4'b0000)
                fail_check("Pipeline became active after HALT");
            else
                pass_check("Pipeline remains drained");

        end


        // --------------------------------------------------------
        // PHASE 5: FINAL REGISTER CHECK
        // --------------------------------------------------------

        $display("\n[PHASE 5] Final register verification");

        check_register(0, 16'h0000);
        check_register(1, 16'h00FE);
        check_register(2, 16'h00AB);
        check_register(3, 16'h0000);
        check_register(4, 16'h0000);
        check_register(5, 16'h00AB);
        check_register(6, 16'h005A);
        check_register(7, 16'h005A);


        // --------------------------------------------------------
        // PHASE 6: FINAL DATA MEMORY CHECK
        // --------------------------------------------------------

        $display("\n[PHASE 6] Data memory verification");

        check_memory(1, 16'h0123);
        check_memory(2, 16'h0246);
        check_memory(3, 16'h048C);
        check_memory(4, 16'h005A);
        check_memory(5, 16'h005A);
        check_memory(6, 16'h0077);
        check_memory(127, 16'h00AB);

        // Invalid address writes must not alter these words.

        check_memory(0, 16'h0000);
        check_memory(63, 16'h0000);


        // --------------------------------------------------------
        // PHASE 7: PIPELINE AND HAZARD COVERAGE
        // --------------------------------------------------------

        $display("\n[PHASE 7] Forwarding and hazard coverage");

        $display("EX/MEM forwarding       : %0d", exmem_forward_count);
        $display("MEM/WB forwarding       : %0d", memwb_forward_count);
        $display("Forwarding priority     : %0d", forwarding_priority_count);

        $display("STORE EX/MEM forwarding : %0d", store_exmem_count);
        $display("STORE MEM/WB forwarding : %0d", store_memwb_count);

        $display("LOAD-to-ALU forwarding  : %0d", load_to_alu_count);
        $display("LOAD-to-STORE forwarding: %0d", load_to_store_count);

        $display("WB-to-ID RS bypass      : %0d", wb_id_rs_count);
        $display("WB-to-ID RT bypass      : %0d", wb_id_rt_count);
        $display("WB-to-ID STORE bypass   : %0d", wb_id_store_count);


        if (exmem_forward_count > 0)
            pass_check("EX/MEM forwarding exercised");
        else
            fail_check("EX/MEM forwarding was not exercised");


        if (memwb_forward_count > 0)
            pass_check("MEM/WB forwarding exercised");
        else
            fail_check("MEM/WB forwarding was not exercised");


        if (forwarding_priority_count > 0)
            pass_check("EX/MEM forwarding priority exercised");
        else
            fail_check("EX/MEM forwarding priority not exercised");


        if (store_exmem_count > 0)
            pass_check("STORE EX/MEM forwarding exercised");
        else
            fail_check("STORE EX/MEM forwarding not exercised");


        if (store_memwb_count > 0)
            pass_check("STORE MEM/WB forwarding exercised");
        else
            fail_check("STORE MEM/WB forwarding not exercised");


        if (load_to_alu_count > 0)
            pass_check("LOAD-to-ALU forwarding exercised");
        else
            fail_check("LOAD-to-ALU forwarding not exercised");


        if (load_to_store_count > 0)
            pass_check("LOAD-to-STORE forwarding exercised");
        else
            fail_check("LOAD-to-STORE forwarding not exercised");


        if (wb_id_rs_count > 0)
            pass_check("WB-to-ID RS bypass exercised");
        else
            fail_check("WB-to-ID RS bypass not exercised");


        if (wb_id_rt_count > 0)
            pass_check("WB-to-ID RT bypass exercised");
        else
            fail_check("WB-to-ID RT bypass not exercised");


        if (wb_id_store_count > 0)
            pass_check("WB-to-ID STORE bypass exercised");
        else
            fail_check("WB-to-ID STORE bypass not exercised");


        // --------------------------------------------------------
        // PHASE 8: CONTROL FLOW COVERAGE
        // --------------------------------------------------------

        $display("\n[PHASE 8] Branch, jump and flushing coverage");

        $display("Taken branches     : %0d", taken_branch_count);
        $display("Not-taken branches : %0d", not_taken_branch_count);
        $display("Jumps              : %0d", jump_count);


        if (taken_branch_count == 1)
            pass_check("Taken BEQ executed exactly once");
        else
            fail_check("Unexpected taken BEQ count");


        if (not_taken_branch_count == 1)
            pass_check("Not-taken BEQ executed exactly once");
        else
            fail_check("Unexpected not-taken BEQ count");


        if (jump_count == 1)
            pass_check("JMP executed exactly once");
        else
            fail_check("Unexpected JMP count");


        // There are 70 instructions in the file.
        // Four instructions are deliberately on wrong paths.
        // They must not reach the EX stage.

        if (executed_count == 66) begin
            $display("PASS: Exactly 66 instructions reached EX");
            checks_passed = checks_passed + 1;
        end
        else begin
            $display(
                "FAIL: Expected 66 EX instructions, observed %0d",
                executed_count
            );
            errors = errors + 1;
        end


        // --------------------------------------------------------
        // FINAL SUMMARY
        // --------------------------------------------------------

        $display("\n==================================================");
        $display("                FINAL TEST SUMMARY");
        $display("==================================================");

        $display("Total checks passed : %0d", checks_passed);
        $display("Total errors        : %0d", errors);

        if (errors == 0)
            $display("RESULT: ALL REGRESSION TESTS PASSED");
        else
            $display("RESULT: REGRESSION TEST FAILED");

        $display("==================================================");

        $finish;

    end

endmodule
