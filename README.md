# 16-bit Pipelined RISC Processor

A 16-bit pipelined RISC processor designed and implemented using **Verilog HDL** and simulated in **Xilinx Vivado**.

The project focuses on understanding processor architecture, instruction execution, pipelining, data forwarding, control-flow handling, and functional verification.

## Features

- 16-bit instruction and data width.
- Five-stage pipeline architecture:
  - Instruction Fetch (IF)
  - Instruction Decode (ID)
  - Execute (EX)
  - Memory Access (MEM)
  - Write Back (WB)
- 8 general-purpose registers.
- Byte-addressed program counter with 2-byte instruction alignment.
- Arithmetic and logical operations.
- Shift operations.
- Immediate instructions.
- Load and Store operations.
- Conditional branching and unconditional jumps.
- HALT instruction with pipeline draining.
- Pipeline flushing for control-flow changes.
- Data forwarding to handle RAW data dependencies.
- Register-file write-back bypassing.
- Asynchronous reset and processor restart support.

## Instruction Set Architecture

The processor supports the following instructions:

| Opcode | Instruction | Description |
|---|---|---|
| 0 | ADD | Addition |
| 1 | SUB | Subtraction |
| 2 | AND | Bitwise AND |
| 3 | OR | Bitwise OR |
| 4 | XOR | Bitwise XOR |
| 5 | NOT | Bitwise NOT |
| 6 | SLL | Shift Left Logical |
| 7 | SRL | Shift Right Logical |
| 8 | ADDI | Add Immediate |
| 9 | MOVI | Move Immediate |
| 10 | LOAD | Load from Data Memory |
| 11 | STORE | Store to Data Memory |
| 12 | BEQ | Branch if Equal |
| 13 | JMP | Unconditional Jump |
| 14 | NOP | No Operation |
| 15 | HALT | Halt Processor |

## Architecture

The processor follows a five-stage pipeline design.

1. **IF – Instruction Fetch:** Fetches instructions from instruction memory using the program counter.
2. **ID – Instruction Decode:** Decodes instructions, generates control signals, and reads register operands.
3. **EX – Execute:** Performs ALU operations, calculates memory addresses, and evaluates branch conditions.
4. **MEM – Memory Access:** Performs data memory read and write operations.
5. **WB – Write Back:** Writes execution results or loaded data back into the register file.

Pipeline registers are used between successive stages to maintain instruction and control information.

## Hazard Handling

### Data Hazards
- EX/MEM forwarding.
- MEM/WB forwarding.
- STORE data forwarding.
- LOAD result forwarding.
- Write-back to instruction-decode bypassing.

### Control Hazards
- Pipeline flushing on taken branches and jumps.
- Wrong-path instruction removal.
- HALT handling with pipeline draining.

## Memory Organization

- Instruction Memory: 128 × 16-bit.
- Data Memory: 128 × 16-bit.
- Program Counter: 16-bit, byte-addressed.
- Instructions are 16 bits wide and aligned to even byte addresses.
- Instruction memory is initialized using `program.mem`.

## Verification

The processor has been tested using custom Verilog testbenches in **Vivado XSim**.

Verification includes:

- Arithmetic and logical instruction execution.
- Immediate operations and signed values.
- Shift operations and boundary cases.
- LOAD and STORE functionality.
- Memory address boundary conditions.
- Data forwarding across pipeline stages.
- RAW dependency handling.
- Branch and jump execution.
- Pipeline flushing.
- HALT and pipeline draining.
- Asynchronous reset and processor restart.

The completed functional test cases have passed with zero reported errors.

## Tools Used

- Verilog HDL
- Xilinx Vivado
- Vivado XSim Simulator

## Repository Structure

```text
16-bit-Pipelined-RISC-Processor/
│
├── RTL/
│   ├── RISC_Processor.v
│   ├── ALU.v
│   ├── Control_Unit.v
│   ├── Instruction_Decoder.v
│   ├── Register_File.v
│   ├── Instruction_Memory.v
│   ├── Data_Memory.v
│   ├── Program_Counter.v
│   └── Forwarding_Unit.v
│
├── Testbench/
│   └── RISC_Processor_tb.v
│
├── Programs/
│   └── program.mem
│
└── README.md
```

*The directory structure above is a suggested organization; adjust filenames and folders to match the actual repository.*

## Future Improvements

- Synthesis and FPGA implementation.
- Timing analysis and optimization.
- Hardware resource utilization analysis.
- Further architectural and performance improvements.

## Author

S.Kishore Naik

## Conclusion

Developed a processor-design project to explore computer architecture and RTL design using Verilog HDL.
