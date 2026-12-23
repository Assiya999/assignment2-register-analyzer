REPORT

Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations



\## A. Project Overview

This project implements an x86-64 NASM assembly program (`register\_analyzer.asm`) and analyzes it using the SASM debugger. The purpose of the Register and Memory Operations Analyzer is to demonstrate how general-purpose and special-purpose registers work, how data is accessed in memory using different addressing modes, how arithmetic instructions affect processor flags (`ZF`, `CF`, `SF`, `OF`), and how bitwise logical instructions (`AND`, `OR`, `XOR`, `NOT`) manipulate individual bits.



Implemented functionality:

\* Loading declared `.data` values (`dq`, `db`, `dw`) into general-purpose registers and observing sub-register relationships (`RAX`, `EAX`, `AX`, `AH`, `AL`, etc.).

\* Inspecting special-purpose registers (`RIP`, `RFLAGS`, `RSP`, `RBP`) and segment registers (`CS`, `DS`, `SS`, `ES`) conceptually during debugging.

\* Demonstrating register, immediate, direct, register-indirect, based-indexed, and displacement/indexed memory addressing over a 64-bit integer array (`numbers`).

\* Testing processor flags (`ZF`, `CF`, `SF`, `OF`) with subtraction and addition operations and recording actual debugger results.

\* Executing `AND`, `OR`, `XOR`, and `NOT` bitwise operations on 8-bit operands (`0x3C` and `0x0F`) and storing results in memory.



\---



\## B. Register Organization



\### General-Purpose Registers and Sizes

In x86-64 architecture, general-purpose registers (such as `RAX`, `RBX`, `RCX`, `RDX`) are 64 bits wide and are used for arithmetic, logical operations, data transfer, loop counters, and addressing. Each 64-bit register can be accessed in smaller sub-register views:

\* \*\*64-bit:\*\* full register (`RAX`, `RBX`, `RCX`, `RDX`).

\* \*\*32-bit:\*\* lower half (`EAX`, `EBX`, `ECX`, `EDX`).

\* \*\*16-bit:\*\* lower half of the 32-bit register (`AX`, `BX`, `CX`, `DX`).

\* \*\*8-bit:\*\* lower byte (`AL`, `BL`, `CL`, `DL`) and upper byte of the 16-bit register (`AH`, `BH`, `CH`, `DH`).



When writing to `AL` or `AX`, only the corresponding lower 8 or 16 bits of `RAX` change while upper bits remain preserved. However, in x86-64, writing to a 32-bit sub-register such as `EAX` automatically \*\*zero-extends\*\* the result into the full 64-bit `RAX` register, clearing the upper 32 bits to zero.



\### Special-Purpose and Segment Registers

\* \*\*RIP (Instruction Pointer):\*\* holds the memory address of the next instruction to be fetched and executed. As instructions execute sequentially (or jump/branch), `RIP` updates to point to the following instruction.

\* \*\*RFLAGS (Processor Flags):\*\* 64-bit status/control register containing individual flags such as `ZF`, `CF`, `SF`, and `OF` that reflect instruction outcomes or control CPU behavior.

\* \*\*RSP (Stack Pointer):\*\* points to the current top of the stack and shifts as values are pushed or popped.

\* \*\*RBP (Base Pointer):\*\* traditionally used as a frame reference pointer for stack frames and local variables/arguments.

\* \*\*Segment Registers (`CS`, `DS`, `SS`, `ES`):\*\* legacy/architectural segment selectors (Code, Data, Stack, Extra segments). In standard 64-bit flat mode / SASM programs, these are observed conceptually and should not be manually modified in user code.



\### SASM Register Screenshots

\* https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-42-19.jpg
https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-42-40.jpg

\* https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-42-48.jpg
https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-42-56.jpg



\---



\## C. Addressing Modes



\### Addressing Modes Implemented

1\. \*\*Register Addressing:\*\* both source and destination operands are registers (e.g., `mov rax, rbx`). Fast because data stays inside CPU registers.

2\. \*\*Immediate Addressing:\*\* a constant value encoded directly in the instruction is moved into a destination operand (e.g., `mov rcx, 100`, `mov rdx, 0x1234`).

3\. \*\*Direct Memory Addressing:\*\* accesses memory using a symbolic label/address directly (e.g., `mov rax, \[numbers]`).

4\. \*\*Register Indirect Addressing:\*\* loads an address into a base register (`lea rbx, \[numbers]`) and dereferences memory through `\[rbx]` (e.g., `mov rdx, \[rbx]`, `mov \[indirect\_res], rdx`).

5\. \*\*Based-Indexed Addressing:\*\* combines a base register and an index register scaled by element size (e.g., `mov rax, \[rbx + rcx\*8]`).

6\. \*\*Displacement and Indexed Addressing:\*\* combines a base/label, an index register, a scale factor, and/or a constant byte displacement (e.g., `mov rax, \[numbers + 8]`, `mov rax, \[numbers + rcx\*8]`).



\### Effective Address Calculation \& Element Size

Because each element of `numbers dq 10, 20, 30, 40, 50` is a 64-bit quadword (\*\*8 bytes\*\*), accessing element `i` requires a byte offset of `i \* 8`. In general, the effective address follows:



$$\\text{Effective Address} = \\text{Base} + (\\text{Index} \\times \\text{Scale}) + \\text{Displacement}$$



where `Scale` is `1`, `2`, `4`, or `8` (here `8` for `qword` elements).



\### SASM Memory \& Addressing Screenshots

https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-43-06.jpg

https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-43-12.jpg

https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-43-16.jpg

https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-43-22.jpg

https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-43-30.jpg



\---



\## D. Processor Flags



\### Flag Definitions

\* \*\*ZF (Zero Flag):\*\* set to `1` when an arithmetic or logical operation produces a result of `0`; otherwise `0`.

\* \*\*CF (Carry Flag):\*\* set to `1` when an unsigned addition produces a carry-out or an unsigned subtraction requires a borrow; otherwise `0`.

\* \*\*SF (Sign Flag):\*\* equals the most significant bit (MSB — the sign bit in two's complement) of the result (`1` if negative/MSB is 1, `0` otherwise).

\* \*\*OF (Overflow Flag):\*\* set to `1` when signed two's complement arithmetic overflows the representable signed range for the operand width.



\### Signed Overflow vs. Unsigned Carry

\* \*\*Unsigned Carry (`CF`)\*\* applies to unsigned interpretation and tracks borrow/carry across the boundary of the operand width (for example, `3 - 5` wraps around and sets `CF = 1`).

\* \*\*Signed Overflow (`OF`)\*\* applies to signed two's complement arithmetic and occurs when the sign of the result contradicts what is valid for the operands' signs (for example, adding `1` to signed 8-bit max `+127` (`0x7F`) yields `0x80` (`-128` in signed 8-bit), setting `OF = 1` and `SF = 1`, while `CF = 0`).



\### Flag Results Table



| Operation | Result (Hex / Dec) | ZF | CF | SF | OF |
| :--- | :--- | :---: | :---: | :---: | :---: |
| `25 - 25` (`sub rax, 25`) | `0x0` (`0`) | 1 | 0 | 0 | 0 |
| `3 - 5` (16-bit `sub ax, 5`) | `0xFFFE` | 0 | 1 | 1 | 0 |
| `127 + 1` (8-bit `add al, 1`) | `0x80` | 0 | 0 | 1 | 1 |



\### SASM Flags Screenshots

\* https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-43-35.jpg

\* https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-43-39.jpg

\* https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-43-44.jpg



\---



\## E. Bitwise Operations



\### Operations Overview

Using `bit\_a = 0x3C` (`0011 1100b`) and `bit\_b = 0x0F` (`0000 1111b`) in 8-bit `AL`:

\* \*\*AND:\*\* sets a bit to `1` only if \*both\* corresponding bits in operand A and operand B are `1` (used for masking bits).

\* \*\*OR:\*\* sets a bit to `1` if \*at least one\* corresponding bit in operand A or operand B is `1` (used for setting bits).

\* \*\*XOR:\*\* sets a bit to `1` if corresponding bits in operand A and operand B \*differ\* (`1` vs `0` or `0` vs `1`); `0` if they match (used for toggling bits or comparing differences).

\* \*\*NOT:\*\* inverts every bit (`0 -> 1`, `1 -> 0`) of the single operand. The `NOT` instruction \*\*does not\*\* modify processor flags (`ZF`, `CF`, `SF`, `OF`) in x86.



\### Bitwise Operations Table (Hex \& 8-bit Binary)



| Operation | Operand A | Operand B | Result |
| :--- | :--- | :--- | :--- |
| \*\*AND\*\* | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x0C` (`00001100`) |
| \*\*OR\*\* | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x3F` (`00111111`) |
| \*\*XOR\*\* | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x33` (`00110011`) |
| \*\*NOT\*\* | `0x3C` (`00111100`) | — | `0xC3` (`11000011`) |



\### SASM Bitwise Screenshots

https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-43-48.jpg

https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-43-53.jpg

https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-43-57.jpg

https://github.com/Assiya999/assignment2-register-analyzer/blob/main/docs/screenshots/photo_2026-12-23_18-44-01.jpg



\---



\## F. Instructions to Compile and Run



\### Environment Configuration

\* \*\*OS:\*\* Windows (x86-64 environment)

\* \*\*IDE \& Debugger:\*\* SASM configured for x86-64 with NASM assembler and GDB debugger.

\* \*\*Source File:\*\* [`register\_analyzer.asm`](https://github.com/Assiya999/assignment2-register-analyzer/tree/main)



\### Open, Assemble, and Run in SASM

1\. Launch \*\*SASM\*\* and open `register\_analyzer.asm`.

2\. Verify SASM mode is set to \*\*x64\*\* in settings if needed.

3\. Click \*\*Build\*\* to assemble and link the program.

4\. Click \*\*Run\*\* to execute, or use \*\*Debug\*\* to inspect registers, memory, and flags step by step.



\---



\## G. Reflection



Working with `register\_analyzer.asm` in SASM made the relationship between register widths and memory layout much clearer, especially seeing how `EAX` clears the upper 32 bits of `RAX` while `AL` and `AX` only alter lower bytes, and how `RIP` advances through instructions during debugging. Using different addressing modes—from direct labels to `lea` and `\[base + index\*scale + disp]` with 8-byte scaling for 64-bit integers—showed how clean array indexing maps onto raw byte addresses.



Inspecting processor flags right after each arithmetic instruction highlighted why breakpoints must be placed immediately after the target operation and why unsigned borrow (`CF`) and signed overflow (`OF`) behave differently even on the same bit patterns. Bitwise operations (`AND`, `OR`, `XOR`, `NOT`) demonstrated low-level bit masking, toggling, and inversion, while the main practical challenge during debugging was keeping track of when values are committed to registers or memory variables versus when the debugger pauses before an instruction executes.

