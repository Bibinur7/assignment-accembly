# Assignment 1: Numeric Data Inspector

## A. Project Overview

This repository contains my solution for Assignment 1. I created an x86-64 NASM assembly program named `numeric_inspector.asm`.

The purpose of the **Numeric Data Inspector** is to show how integers of different sizes are stored in memory and how data transfer and arithmetic operations work using CPU registers.

**What the program does:**
- Declares initialized variables of different sizes (`1`, `2`, `4`, and `8` bytes) and a constant (`MULTIPLIER equ 3`) in `.data`.
- Loads these values from memory into 64-bit registers using `MOV` and `MOVZX`.
- Copies the loaded register values into separate reserved `.bss` variables (`saved_byte` through `saved_second`).
- Performs addition, subtraction, multiplication, unsigned division, and signed addition, storing every result in `.bss`.
- Verifies register and memory values in the SASM debugger (no console input or output is required).

---

## B. Environment and Program Structure

- **Environment:** SASM IDE, NASM assembler, x86-64 mode (`x64`), Intel syntax (`default rel` enables standard 64-bit RIP-relative memory addressing).
- **Main sections:**
  - `section .data` stores initialized variables that already have starting values.
  - `section .bss` reserves uninitialized memory space (`resq 1`) for copied values and arithmetic results.
  - `section .text` holds the executable CPU instructions.
- **Entry point:** `global main` exports the `main` symbol for the linker, and `main:` marks where execution starts. At the end, `xor rax, rax` sets the return value to `0` and `ret` exits `main`.
- **Role of registers and memory:** Memory (RAM) stores variables at numeric addresses, while registers (`RAX`, `RBX`, `RCX`, `RDX`, `R8`, `R9`) are small, fast 64-bit storage slots inside the CPU. Because x86-64 instructions cannot take two memory operands at the same time (for example, moving or adding directly from one memory variable to another) and instructions like `DIV` require specific registers (`RDX:RAX`), we load values from memory into registers, perform operations there, and write the results back to memory.

---

## C. Data Representation

### Declared Variables and Sizes

| Name | Directive | Size | Decimal | Hexadecimal | Binary (full width, grouped by byte) |
|------|-----------|------|---------|-------------|--------------------------------------|
| `byte_value` | `db` | 1 byte (8 bits) | `42` | `0x2A` | `00101010` |
| `word_value` | `dw` | 2 bytes (16 bits) | `4660` | `0x1234` | `00010010 00110100` |
| `dword_value` | `dd` | 4 bytes (32 bits) | `305419896` | `0x12345678` | `00010010 00110100 01010110 01111000` |
| `qword_value` | `dq` | 8 bytes (64 bits) | `1234605616436508552` | `0x1122334455667788` | `00010001 00100010 00110011 01000100 01010101 01100110 01110111 10001000` |
| `first_number` | `dq` | 8 bytes (64 bits) | `125` | `0x000000000000007D` | `00000000 00000000 00000000 00000000 00000000 00000000 00000000 01111101` |
| `second_number` | `dq` | 8 bytes (64 bits) | `8` | `0x0000000000000008` | `00000000 00000000 00000000 00000000 00000000 00000000 00000000 00001000` |
| `signed_number` | `dq` | 8 bytes (64 bits) | `-37` | `0xFFFFFFFFFFFFFFDB` | `11111111 11111111 11111111 11111111 11111111 11111111 11111111 11011011` |
| `MULTIPLIER` | `equ` | 0 bytes (constant) | `3` | `0x3` | `00000011` |

- **Difference between `db`, `dw`, `dd`, and `dq`:** They define how many bytes are allocated in `.data`: `db` = 1 byte (8 bits), `dw` = 2 bytes (16 bits), `dd` = 4 bytes (32 bits), and `dq` = 8 bytes (64 bits).
- **Variable vs. Constant:** A variable occupies bytes in memory at an address and its value can change at runtime. A constant defined with `equ` (`MULTIPLIER equ 3`) takes 0 bytes in memory and has no address; NASM replaces `MULTIPLIER` with `3` at assemble time.
- **Signed integers (Two's Complement):** Negative integers use two's complement. For `-37`: `+37` in 8-bit binary is `00100101`, inverting the bits gives `11011010`, and adding `1` gives `11011011` (`0xDB`). Sign-extended to 64 bits, `-37` is `0xFFFFFFFFFFFFFFDB`. Adding `8` gives `0xFFFFFFFFFFFFFFE3`, which represents `-29`.
- **Little-endian representation of `qword_value`:** In little-endian byte order, the least significant byte (`0x88`) is stored at the lowest memory address (`offset +0`) and the most significant byte (`0x11`) at the highest address (`offset +7`). So `qword_value = 0x1122334455667788` is laid out in memory from lowest to highest address as:
  `88 77 66 55 44 33 22 11`

### Data Representation Analysis (Questions 1–10)

1. **Difference between binary, decimal, and hexadecimal:** Decimal is base 10 (`0–9`) used in everyday math. Binary is base 2 (`0` and `1`) used directly by CPU hardware. Hexadecimal is base 16 (`0–9`, `A–F`) used as a compact form of binary because 1 hex digit equals 4 binary bits.
2. **Convert `42` from decimal to binary and hexadecimal:** `42 = 32 + 8 + 2`, which is `101010` in binary (`00101010` as 1 byte). Splitting into two 4-bit groups (`0010` = `2`, `1010` = `A`) gives `0x2A` in hexadecimal.
3. **Bits in byte, word, doubleword, and quadword:** Byte = `8` bits, Word = `16` bits, Doubleword = `32` bits, Quadword = `64` bits.
4. **Difference between signed and unsigned integers:** Unsigned integers store only `0` and positive values, using all bits for magnitude. Signed integers represent both negative and non-negative values in two's complement, using the leftmost (most significant) bit as the sign bit (`0` for positive/zero, `1` for negative).
5. **How a negative integer is represented in two's complement:** Write the positive number in binary (padded to the full bit width), invert every bit (`0` to `1` and `1` to `0`), and add `1`.
6. **Why x86-64 uses little-endian (with `qword_value`):** Little-endian places the lowest byte at the base address, so reading 1, 2, 4, or 8 bytes starts from the same address and preserves compatibility with earlier x86 CPUs. For `qword_value = 0x1122334455667788`, its 8 bytes in memory from lowest to highest address are `88 77 66 55 44 33 22 11`.
7. **Difference between a CPU register and a memory location:** Registers are a small set of fast 64-bit storage units inside the CPU accessed by name (such as `RAX` or `R8`). Memory locations are bytes in RAM accessed by numeric address (or label) and are much larger in total capacity but slower to read and write.
8. **What happens when loading into a 64-bit register with `MOVZX`:** `MOVZX` copies an 8-bit byte or 16-bit word into the lower bits of the 64-bit register and clears all remaining upper bits to `0`.
9. **Difference between `MOV` and `MOVZX`:** `MOV` transfers data between operands of the same size (note: in x86-64, a 32-bit `MOV` into `ECX` automatically clears the upper 32 bits of `RCX`, while 8-bit or 16-bit `MOV` leaves upper bits unchanged). `MOVZX` explicitly zero-extends a smaller 8-bit or 16-bit unsigned value into a larger register.
10. **Role of the instruction pointer and general-purpose registers:** The instruction pointer (`RIP`) holds the memory address of the next instruction to execute. General-purpose registers (`RAX`–`R15`) hold operands, intermediate results, and required inputs/outputs for instructions (such as `RDX:RAX` for `DIV` and `RAX` for return values).

---

## D. Implementation and Results

### Data Transfer and Arithmetic Instructions
- **Data transfer (Part B):** `MOVZX` zero-extends `byte_value` (`1` byte) into `RAX` and `word_value` (`2` bytes) into `RBX`. `MOV` loads `dword_value` (`4` bytes) into `ECX` (zeroing the top 32 bits of `RCX`) and loads `qword_value`, `first_number`, and `second_number` into `RDX`, `R8`, and `R9`. Each register is immediately stored into `.bss` (`saved_byte` through `saved_second`) before `RAX` and `RDX` are reused in Part C.
- **Register vs. memory operands:** `add rax, qword [second_number]` uses a memory operand (`[second_number]`), while `sub rax, r9` uses two register operands.
- **Arithmetic (Part C):**
  - `ADD`: `125 + 8 = 133` -> `sum_result`
  - `SUB`: `125 - 8 = 117` -> `diff_result`
  - `IMUL`: `125 * 8 = 1000` -> `product_result`
  - `DIV`: `xor rdx, rdx` clears `RDX` to `0`, `mov rax, r8` sets `RAX = 125`, and `div r9` divides `RDX:RAX` by `8`. Quotient `15` (`RAX`) -> `quotient_result`, remainder `5` (`RDX`) -> `remainder_result`.
  - Signed `ADD`: `-37 + 8 = -29` (`0xFFFFFFFFFFFFFFE3`) -> `signed_result`.

### Expected vs. Actual Results (at Breakpoint Line 71 `xor rax, rax`)

| `.bss` Variable | Source / Operation | Expected Value | Actual SASM Memory (`q`) | Register State at Line 71 |
|-----------------|--------------------|----------------|--------------------------|---------------------------|
| `saved_byte` | Copy `byte_value` (`0x2A`) via `MOVZX` | `0x2A` (`42`) | `{0x2a}` (`Hex`) | *(copied from `RAX` before Part C)* |
| `saved_word` | Copy `word_value` (`0x1234`) via `MOVZX` | `0x1234` (`4660`) | `{0x1234}` (`Hex`) | `rbx = 0x1234` (`4660`) |
| `saved_dword` | Copy `dword_value` (`0x12345678`) via `MOV` | `0x12345678` (`305419896`) | `{0x12345678}` (`Hex`) | `rcx = 0x12345678` (`305419896`) |
| `saved_qword` | Copy `qword_value` via `MOV` | `0x1122334455667788` | `{0x1122334455667788}` (`Hex`) | *(copied from `RDX` before `DIV`)* |
| `saved_first` | Copy `first_number` (`125`) via `MOV` | `125` | `{125}` (`Int`) | `r8 = 0x7d` (`125`) |
| `saved_second` | Copy `second_number` (`8`) via `MOV` | `8` | `{8}` (`Int`) | `r9 = 0x8` (`8`) |
| `sum_result` | `125 + 8` (`ADD`) | `133` | `{133}` (`Int`) | — |
| `diff_result` | `125 - 8` (`SUB`) | `117` | `{117}` (`Int`) | — |
| `product_result` | `125 * 8` (`IMUL`) | `1000` | `{1000}` (`Int`) | — |
| `quotient_result` | `125 / 8` quotient (`DIV`) | `15` | `{15}` (`Int`) | — |
| `remainder_result` | `125 % 8` remainder (`DIV`) | `5` | `{5}` (`Int`) | `rdx = 0x5` (`5`) |
| `signed_result` | `-37 + 8` (signed `ADD`) | `-29` (`0xFFFFFFFFFFFFFFE3`) | `{-29}` (`Int`) | `rax = 0xffffffffffffffe3` (`-29`) |

### SASM Verification Screenshots

**1. Registers at line 71 (`xor rax, rax`):**  
Shows `rbx = 0x1234`, `rcx = 0x12345678`, `r8 = 0x7d` (`125`), and `r9 = 0x8` (`8`) loaded in Part B, `rdx = 0x5` (`5`, division remainder from `DIV`), and `rax = 0xffffffffffffffe3` (`-29`, verifying the 64-bit two's complement negative result).

![SASM Registers](docs/screenshots/sasm_registers.png)

**2. Memory watches at line 71 (`xor rax, rax`):**  
Shows all 6 stored Part B copies (`saved_byte` through `saved_second` as 64-bit `q` values matching the original `.data` values) and all 6 Part C arithmetic results (`sum_result` through `signed_result`).

![SASM Memory](docs/screenshots/sasm_memory.png)

---

## E. Instructions to Assemble and Run

1. Open **SASM IDE**.
2. Go to **Settings -> Build**, set **Mode** to **`x64`** and **Assembler** to **`NASM`**, then click **OK**.
3. Open `src/numeric_inspector.asm` via **File -> Open**.
4. Click **Build -> Build** (`Ctrl+F9`) to assemble, and **Build -> Run** (`F9`) to execute.
5. To verify values, place a breakpoint on line `71` (`xor rax, rax`), press **Debug** (`F5`), press **Continue** (`F5`), and open **Debug -> Show Registers** and **Debug -> Show Memory** (select size `q` for 8-byte `.bss` variables).

---

## F. Reflection

In this assignment, I learned how an x86-64 program works at a low level using NASM and SASM. Writing the code helped me understand how memory, registers, and instructions work together: variables sit in `.data` and `.bss` in memory, instructions load values into fast CPU registers, run one operation at a time, and store results back into memory. Seeing `rax` hold `0xffffffffffffffe3` for `-29` and checking all stored `.bss` variables in the debugger made two's complement representation and register transfers much clearer to me.

One challenge I faced was checking my results without `print` statements: since the program produces no console output, it felt unusual at first to place a breakpoint at the end of `main` and check every value through the SASM `Registers` and `Memory` windows. Another tricky part was unsigned division (`DIV`), because it uses the `RDX:RAX` pair together, so I had to remember to clear `RDX` to zero (`xor rdx, rdx`) before dividing. Compared to high-level languages like Python or Java, where one line handles types and math automatically, assembly requires managing data sizes and registers by hand, which takes more effort but shows what the processor is actually doing.

---

## Repository Structure

```text
assignment1-numeric-inspector/
├── src/
│   └── numeric_inspector.asm
├── docs/
│   └── screenshots/
│       ├── sasm_registers.png
│       └── sasm_memory.png
├── README.md
└── .gitignore
```
