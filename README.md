# Assignment 1: Numeric Data Inspector

## A. Project Overview
This assignment covers assembly basics, data representation and NASM syntax. The Numeric Data Inspector (`src/numeric_inspector.asm`) shows how values of different sizes are stored in memory and processed in x86-64 registers.

Implemented: data declarations (`db`, `dw`, `dd`, `dq`, `equ`), loading with `MOV`/`MOVZX`, storing into `.bss`, addition, subtraction, multiplication, unsigned division and signed addition. There is no input or output; results are checked in the debugger.


**Environment:** SASM IDE, NASM assembler, x64 mode, Intel (NASM) syntax.

- `.data` holds initialized variables.
- `.bss` reserves uninitialized space (`resb`, `resw`, `resd`, `resq`).
- `.text` holds the instructions.
- `global main` makes the label `main` visible to the linker; `main:` is where execution of our code begins. `ret` returns to the C runtime that called it.

The program uses .data for initialized variables, .bss for uninitialized storage and .text for instructions. The main label is the entry point, and ret returns control to the runtime.

## C. Data Representation

| Variable | Directive | Size (bytes) | Decimal | Hexadecimal |
|---|---|---|---|---|
| byte_value | db | 1 | 42 | 0x2A |
| word_value | dw | 2 | 4660 | 0x1234 |
| dword_value | dd | 4 | 305419896 | 0x12345678 |
| qword_value | dq | 8 | 1234605616436508552 | 0x1122334455667788 |
| first_number | dq | 8 | 125 | 0x7D |
| second_number | dq | 8 | 8 | 0x08 |
| signed_number | dq | 8 | -37 | 0xFFFFFFFFFFFFFFDB |

Binary: 42 = `00101010`, 0x1234 = `00010010 00110100`, 125 = `01111101`, 8 = `00001000`.

db, dw, dd and dq allocate 1, 2, 4 and 8 bytes respectively. Here `MULTIPLIER equ 3` is declared as such a constant.

### Questions
**1. Binary, decimal, hexadecimal.** They are positional systems with bases 2 (digits 0–1), 10 (0–9) and 16 (0–9, A–F). One hex digit equals exactly 4 bits, so hex is a compact way to write binary.

**2. Converting 42.** Repeated division by 2 gives remainders 0,1,0,1,0,1; read in reverse: `101010`. 42 = 32 + 8 + 2. In hex, 42 = 2·16 + 10 = `0x2A`.

**3. Sizes.** Byte: 8 bits, word: 16, doubleword: 32, quadword: 64.

**4. Signed and unsigned.** Unsigned integers are zero or positive (8 bits: 0 to 255). Signed integers can be negative (8 bits: -128 to 127). The bits are the same; the instructions and flags used decide the interpretation.

**5. Two's complement.** Write the positive value, invert all bits and add 1. For -37 in 8 bits: `00100101` → `11011010` → `11011011` = `0xDB`. In 64 bits the upper bits are filled with ones: `0xFFFFFFFFFFFFFFDB`. Adding 8 gives `0xFFFFFFFFFFFFFFE3` = -29.

**6. Little-endian.** x86-64 keeps the byte order of its predecessors (8086 and earlier Intel processors) for compatibility. The least significant byte is stored at the lowest address, so the low byte, word or doubleword of a value can be read from the same starting address. For `qword_value = 0x1122334455667788`:

| Address offset | +0 | +1 | +2 | +3 | +4 | +5 | +6 | +7 |
|---|---|---|---|---|---|---|---|---|
| Byte | 88 | 77 | 66 | 55 | 44 | 33 | 22 | 11 |

**7. Register and memory location.** A register is inside the CPU, is referred to by name and is very fast; there are few of them. A memory location is in RAM, is referred to by address and is slower, but there are very many.

**8. MOVZX into a 64-bit register.** The source byte or word is copied into the low bits and all remaining upper bits become 0. So `0x2A` becomes `0x000000000000002A`.

**9. MOV and MOVZX.** `MOV` copies between operands of the same size. `MOVZX` copies a smaller (8 or 16 bit) source into a larger register and zero-extends it. There is no `movzx r64, r/m32`: writing a 32-bit register with `MOV` already clears the upper 32 bits.

**10. Instruction pointer and general-purpose registers.** `RIP` holds the address of the next instruction. The CPU fetches it, advances `RIP`, decodes and executes. Jumps, calls and returns change `RIP`. General-purpose registers hold operands, addresses and results.



### Data transfer
- `movzx rax, byte [byte_value]` and `movzx rbx, word [word_value]` load with zero extension.
- `mov ecx, [dword_value]` loads a doubleword and clears the upper half of `rcx`.
- `mov rdx, [qword_value]` loads a quadword.
- `mov r8, [first_number]` and `mov r9, [second_number]` load the two numbers.
- `al`, `bx` and `ecx` are used to store 1, 2 and 4 bytes.

x86-64 `MOV` cannot take two memory operands, so values go memory → register → memory.

### Arithmetic
- `add`, `sub` and `imul` work on a copy of the first number in `rax`, so `r8` keeps 125.
- `div r9` divides `RDX:RAX` by `r9`. `RDX` is cleared first; the quotient goes to `RAX` and the remainder to `RDX`.
- Signed addition uses the same `add`, because two's complement works for both.

### Results

| Item | Expected | Actual |
|---|---|---|
| byte_copy | 0x2A | 0x2A |
| word_copy | 0x1234 | 0x1234 |
| dword_copy | 0x12345678 | 0x12345678 |
| qword_copy | 0x1122334455667788 | 0x1122334455667788 |
| first_copy / second_copy | 125 / 8 | 125 / 8 |
| sum_result | 133 | 133 |
| diff_result | 117 | 117 |
| product_result | 1000 | 1000 |
| quotient_result | 15 | 15 |
| remainder_result | 5 | 5 |
| signed_result | -29 | -29 |

### Screenshots
![Registers after loading](<docs/screenshots/Screenshot 2026-12-16 at 16.59.12.png>)
![Stored values in memory](<docs/screenshots/Screenshot 2026-12-16 at 17.01.56.png>)
![Arithmetic results](<docs/screenshots/Screenshot 2026-12-16 at 20.19.07.png>)

## E. Instructions to Assemble and Run
1. Install SASM (it includes NASM).
2. In **Settings → Build**, select **NASM** and **x64** mode.
3. Open `src/numeric_inspector.asm`.
4. Press **Build**, then **Run**. The program prints nothing and exits with code 0.
5. To verify, set breakpoints on `mov [byte_copy], al` and `xor eax, eax`, press **Debug**, then continue to each one.
6. Enable **Show registers** and **Show memory**, and add the variable names with the matching size (b, w, d, q).

## F. Reflection
This assignment helped me understand how programs work at a low level. In assembly, every operation is explicit: values are loaded into registers, processed and stored back in memory.
The most challenging parts were preparing RDX before division, selecting the correct register sizes and understanding negative numbers in hexadecimal.
Assembly requires careful control of data sizes, registers and memory operations
