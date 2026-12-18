# 16-Bit Pipelined RISC CPU in VHDL

A 16-bit RISC processor with a **6-stage pipeline and data forwarding**, written from scratch in VHDL. It has its own 17-instruction ISA, eight 16-bit registers, and a unified instruction/data memory. It runs in simulation and on an FPGA. Register `com` is wired to a 16-bit output port so results show up on real hardware, for example on LEDs.

The repository ships with an example program that computes the Fibonacci sequence and writes it to memory.

---

## Highlights

- **6-stage pipeline:** Fetch → Decode → Register Read → Execute → Memory Access → Write Back
- **Data forwarding** from three later pipeline stages to the ALU inputs, so most read-after-write hazards need no stall
- **Custom 16-bit ISA** with 17 instructions: arithmetic, logic, shifts, set-less-than, immediates, load/store, conditional branches and halt
- **8 × 16-bit register file**, including a hard-wired zero register and a memory-mapped output register
- **Hardware-ready:** clock sources can be switched between simulation, an on-board 100 MHz clock (divided to 50 MHz to meet timing), or an external slow clock such as an Arduino, so you can step through instructions visibly
- **Self-halting:** the `END` instruction stops the CPU clock

---

## Architecture

```mermaid
flowchart LR
    PC[Program Counter] --> IF[Fetch<br/>mem_src]
    IF -- IF/ID --> ID[Decode<br/>decoder_src]
    ID -- ID/RR --> RR[Register Read<br/>regfile_src]
    RR -- RR/EX --> EX[Execute<br/>alu_src]
    EX -- EX/MA --> MA[Memory Access<br/>mem_src]
    MA -- MA/WB --> WB[Write Back<br/>regfile_src]
    EX -. forward .-> EX
    MA -. forward .-> EX
    WB -. forward .-> EX
    EX -- branch taken --> PC
```

| Module | File | Role |
|---|---|---|
| `CPU_top_module` | `CPU_top_module.vhd` | Top level: component wiring, pipeline registers, control signals, multiplexers, forwarding logic, clock selection |
| `pc_src` | `pc_src.vhd` | Program counter. Increments every cycle and adds a signed offset when a branch is taken |
| `decoder_src` | `decoder_src.vhd` | Splits the instruction into opcode, register selects and immediate, and selects the ALU operation |
| `regfile_src` | `reg_src.vhd` | 8 × 16-bit register file with two read ports and one write port. Exposes `com` on the top-level port |
| `alu_src` | `alu_src.vhd` | Registered ALU: ADD, SUB, AND, OR, XOR, NOT, SLL, SRL. Generates Zero and Negative flags |
| `mem_src` | `mem_src.vhd` | Unified 128 × 16-bit memory with separate instruction and data ports (a von Neumann memory accessed like Harvard). Holds the program |
| `const_pckg` | `const_pckg.vhd` | Shared constants: opcodes, ALU ops, register names, flag indices, memory size |

### Pipeline and forwarding

Each stage is separated by pipeline registers. In the code they are named by their stage pair, e.g. `rrex_*` = Register Read → Execute and `exma_*` = Execute → Memory Access. The opcode and destination register travel with each instruction, so every stage generates its own control signals from the opcode it currently holds.

Before the Execute stage, the forwarding unit compares both source registers of the instruction with the destination registers of the three instructions ahead of it (EX/MA, MA/WB and the stage after write-back). It then selects the newest value: an ALU result, or loaded memory data for `LW`.

### Registers

| Index | Name | Usage |
|---|---|---|
| 0 | `r0` | Always reads 0. Writing to it puts `X` into the register so the error is obvious in simulation |
| 1–4 | `r1`–`r4` | General purpose |
| 5–6 | `t1`, `t2` | Temporaries |
| 7 | `com` | General purpose and **mirrored to the `com_reg_out` port** |

---

## Instruction Set

All instructions are 16 bits wide. The upper 5 bits are the opcode.

### Encoding formats

```
R-type      | opcode[15:11] | rd[10:8] | ra[7:5] | rb[4:2] | -- [1:0] |
I-type      | opcode[15:11] | rd[10:8] |        imm8[7:0]             |
Load        | opcode[15:11] | rd[10:8] | ra[7:5] |     imm5[4:0]      |
Store/Branch| opcode[15:11] | rb[10:8] | ra[7:5] |  imm5 / off5[4:0]  |
```

### Instructions

| Opcode | Mnemonic | Format | Operation |
|---|---|---|---|
| `00000` | `NOP`  | –      | No operation |
| `00001` | `ADD`  | R      | `rd = ra + rb` |
| `00010` | `SUB`  | R      | `rd = ra - rb` |
| `00011` | `OR`   | R      | `rd = ra \| rb` |
| `00100` | `XOR`  | R      | `rd = ra ^ rb` |
| `00101` | `AND`  | R      | `rd = ra & rb` |
| `00110` | `NOT`  | R      | `rd = ~ra` |
| `00111` | `SLL`  | R      | `rd = ra << rb` (logical) |
| `01000` | `SRL`  | R      | `rd = ra >> rb` (logical) |
| `01001` | `SLT`  | R      | `rd = (ra < rb) ? 1 : 0` (signed, from the N flag of `ra - rb`) |
| `01010` | `BEQ`  | Branch | `if ra == rb: PC = PC_branch + off5` |
| `01011` | `BNE`  | Branch | `if ra != rb: PC = PC_branch + off5` |
| `01100` | `LW`   | Load   | `rd = mem[ra (+ imm5)]` (see *Known issues*) |
| `01101` | `SW`   | Store  | `mem[ra + imm5] = rb` |
| `01110` | `ADDI` | I      | `rd = rd + imm8` |
| `01111` | `SUBI` | I      | `rd = rd - imm8` |
| `10000` | `END`  | –      | Halt: stops the CPU clock |

- `imm8` and `imm5` are zero-extended. The branch offset `off5` is a signed 5-bit value (−16 … +15), relative to the address of the branch instruction.
- Branches are resolved in the Memory Access stage, using the Zero flag of `ra - rb` from the ALU.

---

## Writing programs

There is no assembler. Programs are written directly into the memory initialisation in `mem_src.vhd`, using the constants from `const_pckg.vhd`:

```vhdl
0 => OPCODE_ADDI & REG_R1  & "00010100",               -- r1 = 20
4 => OPCODE_ADD  & REG_R4  & REG_R1 & REG_R3 & "00",   -- r4 = r1 + r3
9 => OPCODE_SW   & REG_COM & REG_R3 & "00000",         -- mem[r3] = com
```

Memory cells that are not part of the program are initialised with `END`.

### Pipeline rules for software

The CPU has no hazard-detection unit, so the program has to avoid the hazards that forwarding cannot cover:

1. **After a branch, insert 4 `NOP`s.** Following instructions are already in the pipeline before the branch is decided.
2. **After an `LW`, do not use the loaded register in the next instruction.** Insert a `NOP` or reorder the code (load-use hazard).
3. **End a program with 3 `NOP`s before `END`.** Otherwise the clock stops before the last results are written back.

### Example: Fibonacci sequence

The program included in `mem_src.vhd` computes the Fibonacci numbers and stores them in consecutive memory cells starting at address 100. In simulation, the expected sequence appears in memory:

```
mem[100..119] = 1 1 2 3 5 8 13 21 34 55 89 144 233 377 610 987 1597 2584 4181 6765 ...
```

A second, commented-out program is included for hardware demos. It increments `com` forever, so you can watch the output port count up.

---

## Getting started

### Simulation

1. Create a new project and add all `.vhd` files. Set `CPU_top_module` as the top module.
2. Make sure the **simulation clock** process at the bottom of `CPU_top_module.vhd` is active and the other clock sources are commented out (this is the default).
3. Run a behavioural simulation. Add the `memory` signal of `mem_src` and the `registers` signal of `regfile_src` to the waveform, because they are not shown by default.

### Running on an FPGA

1. In the `CPU_top_module` entity, uncomment the `clk_in` port.
2. At the bottom of the file, comment out the simulation clock and choose one clock source:
   - **Internal clock divider:** halves the board's 100 MHz clock to 50 MHz to meet timing.
   - **External clock:** for example an Arduino generating a slow clock, so each instruction can be followed by eye.
3. Add a constraints file (`.xdc`) that maps `clk_in` and the 16 bits of `com_reg_out` to your board's pins, e.g. to the LEDs.
4. Synthesise, implement and program the board.

---

## Known issues and limitations

- **`LW` ignores its immediate offset.** In the ALU input multiplexer in `CPU_top_module.vhd`, `OPCODE_SW` is checked twice and `OPCODE_LW` is missing. `LW` therefore currently always loads from `mem[ra]`.
- **Forwarding of load data from the stage after write-back** uses `rwid_memdata`, which is never updated in the pipeline-register process.
- **Simulation does not finish after `END`.** The simulation clock process has no `wait` in its halted branch, so the simulator loops forever at the same time step.
- Small immediates: `ADDI`/`SUBI` take values 0–255, and load/store offsets are 0–31.
- Memory size is 128 words (`MEM_SIZE` in `const_pckg.vhd`), although addresses are 16 bits wide.
- No hazard-detection unit and no branch prediction: control and load-use hazards are handled in software with `NOP`s.

---

## Repository structure

```
.
├── CPU_top_module.vhd   # top level, pipeline, control, forwarding, clocking
├── alu_src.vhd          # ALU
├── const_pckg.vhd       # opcodes, ALU ops, register names, constants
├── decoder_src.vhd      # instruction decoder
├── mem_src.vhd          # memory and the program
├── pc_src.vhd           # program counter
└── reg_src.vhd          # register file
```
