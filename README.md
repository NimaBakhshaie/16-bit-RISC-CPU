# 16-bit RISC CPU

A 16-bit processor written in Verilog for the Terasic DE1-SoC FPGA board. Step through a program one instruction at a time with a pushbutton and watch the program counter, decoded instruction, and all eight register values update on a VGA monitor.

## Demonstration
![](docs/operation.gif)
## Architecture

- **CPU datapath** — An 8-bit program counter addresses a 16-word instruction ROM. The control unit decodes each 16-bit instruction, selects the ALU operation and operands, and routes the result to the destination register.
- **Register file and ALU** — Eight writable 16-bit registers (`R0`–`R7`) with two read ports and one write port. The ALU implements addition, subtraction, bitwise AND, and bitwise OR.
- **Execution** — Each CPU clock edge writes back the current instruction's result and advances the program counter. `HALT` holds the program counter at the current address.
- **VGA display** — The board's 50 MHz clock drives separate display logic. The rendering modules draw the register values, instruction mnemonic and applicable register operands, and program counter onto a 640 × 480 display.

## Instruction set

The opcode occupies bits `[15:12]`. The table lists operands in the order they appear in the instruction word. Arithmetic results wrap to 16 bits, and `LDI` zero-extends its 9-bit immediate.

| Opcode | Instruction | Operation |
| :---: | --- | --- |
| `0x0` | `NOP` | Advance the PC with no change to register values |
| `0x1` | `ADD Ra, Rb, Rd` | `Rd = Ra + Rb` |
| `0x2` | `SUB Ra, Rb, Rd` | `Rd = Ra - Rb` |
| `0x3` | `LD Ra, Rd` | Copy `Ra` to `Rd` |
| `0x4` | `LDI Rd, imm9` | Load the immediate into `Rd` |
| `0x5` | `AND Ra, Rb, Rd` | `Rd = Ra & Rb` |
| `0x6` | `OR Ra, Rb, Rd` | `Rd = Ra \| Rb` |
| `0xF` | `HALT` | Hold the PC with no change to register values |

| Instruction format | `[15:12]` | `[11:9]` | `[8:6]` | `[5:3]` | `[2:0]` |
| --- | --- | --- | --- | --- | --- |
| `ADD`, `SUB`, `AND`, `OR` | Opcode | `Ra` | `Rb` | `Rd` | Unused |
| `LD` | Opcode | `Ra` | `Rd` | Unused | Unused |
| `LDI` | Opcode | `Rd` | `imm9[8:6]` | `imm9[5:3]` | `imm9[2:0]` |
| `NOP`, `HALT` | Opcode | Unused | Unused | Unused | Unused |

For example, `0x1898` encodes `ADD R4, R2, R3`, which writes the sum of `R4` and `R2` into `R3`.

## Build and run on the DE1-SoC

You need Quartus Prime with Cyclone V device support, a DE1-SoC board, a USB cable for the board's USB-Blaster port, and a VGA monitor and cable. The project was created with **Quartus Prime Lite 18.1** and targets the **Cyclone V 5CSEMA5F31C6**.

1. Clone or download this repository and open [16-bit-RISC-CPU.qpf](16-bit-RISC-CPU.qpf) in Quartus. The `top` revision already includes the device and pin assignments in [top.qsf](top.qsf).
2. Select **Processing → Start Compilation** to build `output_files/top.sof`.
3. Connect the board to your computer and the VGA monitor, then power it on. In **Tools → Programmer**, select the board's USB-Blaster hardware and use JTAG mode. Load the compiled `output_files/top.sof`, check **Program/Configure**, and click **Start**.
4. Press **KEY[1]** to reset the PC and clear the registers. Press and release **KEY[0]** to execute the displayed instruction and see the next instruction on the monitor.

### Included demo

The program in [rom.mif](rom.mif) exercises all eight opcodes. After 11 steps from reset, the PC reaches `0B`, the screen shows `HALT`, and `R0` holds `FF9C` (−100 in 16-bit two's complement). The PC stays at `0B` until reset.

| Register | R0 | R1 | R2 | R3 | R4 | R5 | R6 | R7 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Final value (hex) | `FF9C` | `0064` | `0190` | `0258` | `00C8` | `00C8` | `0080` | `01D8` |

To run a different program on the board, edit the 16-bit instruction words in [rom.mif](rom.mif), then recompile and program the FPGA with the new `.sof`.

## Source and simulation

| Source | What it contains |
| --- | --- |
| [top.v](top.v) | Board inputs, CPU datapath wiring, and VGA write arbitration |
| [program_counter.v](program_counter.v), [rom.v](rom.v), [rom.mif](rom.mif) | Instruction addressing, ROM, and demo program |
| [control_unit.v](control_unit.v), [register.v](register.v), [alu.v](alu.v) | Instruction decoding, register file, and arithmetic and logic |
| [register_display.v](register_display.v), [instruction_display.v](instruction_display.v), [program_counter_vga.v](program_counter_vga.v) | VGA rendering for register values, the decoded instruction, and the PC |
| [vga_adapter_REAL/](vga_adapter_REAL/) | VGA adapter used by the Quartus build |
| [testbenches/](testbenches/) | ModelSim testbenches and waveform scripts |
| [vga_desim/display_mif/](vga_desim/display_mif/) | Standalone VGA display demo for DESim |

To try a module test in ModelSim, set the working directory to its testbench folder and run its Tcl script. For example, from the repository root:

```tcl
cd testbenches/ALU
do testbench.tcl
```

The module test scripts use the simulation sources under `testbenches/`. The [top-level testbench](testbenches/TOP/) uses the earlier `top` port list and requires updating to simulate the current VGA-enabled top level.
