# Implement `ibex_compressed_decoder` in ibex

This folder holds a large design, lowRISC/ibex (https://github.com/lowRISC/ibex), with the body of one module, `ibex_compressed_decoder`, removed. `ibex_compressed_decoder.v` keeps only the module header: its parameters and ports. Write the body so the module behaves exactly as described below.

The rest of the design is in `design/` and is read-only: read it to see how `ibex_compressed_decoder` is used.

It is instantiated in `design/ibex_if_stage.v` (module `ibex_if_stage`).

Graded at parameter values: `RV32ZC = 3`, `ResetAll = 1'b0` (the defaults in the header). The module only has to be correct at these values.

The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so packages, enums and structs appear as plain parameters and bit vectors.

## Purpose

`ibex_compressed_decoder` sits in the instruction fetch stage. It turns a fetched word into a 32-bit RISC-V instruction:

- It expands 16-bit RVC (Zca) and Zcb instructions into their 32-bit equivalents.
- It passes uncompressed instructions through unchanged.
- It sequences the multi-instruction Zcmp operations (`cm.push`, `cm.pop`, `cm.popretz`, `cm.popret`, `cm.mvsa01`, `cm.mva01s`), emitting one 32-bit instruction per step.
- It flags illegal compressed encodings.

All outputs are combinational functions of the inputs and three internal registers.

## Parameters

| Name | Meaning | Graded value |
|---|---|---|
| `RV32ZC` | Which compressed extensions are enabled. 0 = Zca only; 1 = Zca+Zcb; 2 = Zca+Zcmp; 3 = Zca+Zcb+Zcmp. Zcb decoding is enabled for 1 or 3, Zcmp for 2 or 3. | 3 (everything enabled) |
| `ResetAll` | If 1, the Zcmp helper registers (register-list counter and SP offset) are also asynchronously reset to 0. If 0, they have no reset. | 0 |

If Zcmp is disabled, `gets_expanded_o` is always 0 and `valid_i` and `id_in_ready_i` are unused. If a disabled extension's encoding is seen, it is illegal and `instr_o = instr_i`.

## Ports

| Group | Port | Meaning |
|---|---|---|
| Clock/reset | `clk_i`, `rst_ni` | Clock (rising edge) and asynchronous active-low reset. |
| Input instruction | `instr_i` | Fetched instruction word. A compressed instruction is in bits [15:0]. |
| | `valid_i` | `instr_i` is valid. |
| Handshake/control | `id_in_ready_i` | The next stage consumes `instr_o` this cycle. |
| | `flush_expanded_i` | Abort any Zcmp sequence (synchronous). |
| Outputs | `instr_o` | Decompressed or passed-through instruction. |
| | `is_compressed_o` | The input is a 16-bit instruction. |
| | `gets_expanded_o` | Expansion status: 0 = not expanded; 1 = expanded (intermediate step); 2 = expanded, commit (this step must be atomic with the following ones); 3 = expanded, last step. |
| | `illegal_instr_o` | Illegal compressed instruction. |

## Behaviour

### General rules

- `is_compressed_o` is 1 exactly when `instr_i[1:0]` is not 3. It does not depend on anything else.
- Defaults, used wherever nothing below overrides them: `instr_o = instr_i` (all 32 bits), `illegal_instr_o = 0`, internal expansion status = 0, and all three registers keep their values (next = current).
- `gets_expanded_o` equals the internal expansion status when `valid_i = 1`, and 0 otherwise.
- `instr_o` and `illegal_instr_o` are **not** gated by `valid_i`.
- When `instr_i[1:0] = 3`, all defaults apply.
- Decoding depends only on `instr_i[15:0]` when compressed. `instr_i[31:16]` appears only in the pass-through `instr_o`.

### Notation

- c[…] means bits of `instr_i`.
- r1' = 5-bit register {01, c[9:7]} (x8–x15). r2' = {01, c[4:2]}.
- RD = c[11:7]. RS2 = c[6:2].
- simm6 = {c[12], c[6:2]}, sign-extended to the stated width.
- Instruction formats, MSB first:
  - I(imm12, rs1, f3, rd, op)
  - R(f7, rs2, rs1, f3, rd, op)
  - S(imm12, rs2, rs1, f3) = {imm[11:5], rs2, rs1, f3, imm[4:0], 0x23}
- Opcodes: LOAD 0x03, STORE 0x23, OP-IMM 0x13, OP 0x33, LUI 0x37, BRANCH 0x63, JAL 0x6F, JALR 0x67.

"Illegal" with no expansion listed means `illegal_instr_o = 1` and `instr_o = instr_i`. Where an expansion **and** an illegal condition are both listed, `instr_o` still carries the expansion and only the flag is set.

### Quadrant 0 (c[1:0] = 0), selected by c[15:13]

| c[15:13] | Operation | `instr_o` / flag |
|---|---|---|
| 0 | c.addi4spn | I({00, c[10:7], c[12:11], c[5], c[6], 00}, 2, 0, r2', OP-IMM). Also illegal if c[12:5] = 0. |
| 2 | c.lw | I({00000, c[5], c[12:10], c[6], 00}, r1', 2, r2', LOAD) |
| 6 | c.sw | S({00000, c[5], c[12:10], c[6], 00}, r2', r1', 2) |
| 4 | Zcb loads/stores | see next table |
| 1, 3, 5, 7 | | illegal |

For c[15:13] = 4:

| c[12:10] | c[6] | Operation | `instr_o` |
|---|---|---|---|
| 0 | any | c.lbu | I({10 zeros, c[5], c[6]}, r1', 4, r2', LOAD) |
| 1 | 0 | c.lhu | I({10 zeros, c[5], 0}, r1', 5, r2', LOAD) |
| 1 | 1 | c.lh | I({10 zeros, c[5], 0}, r1', 1, r2', LOAD) |
| 2 | any | c.sb | S({10 zeros, c[5], c[6]}, r2', r1', 0) |
| 3 | 0 | c.sh | S({10 zeros, c[5], 0}, r2', r1', 1) |
| 3 | 1 | | illegal |
| 4–7 | any | | illegal |

### Quadrant 1 (c[1:0] = 1)

| c[15:13] | Operation | `instr_o` / flag |
|---|---|---|
| 0 | c.addi / c.nop | I(simm6 to 12 bits, RD, 0, RD, OP-IMM). Never illegal. |
| 1, 5 | c.jal, c.j | Bit 31 = c[12]; bits 30:21 = {c[8], c[10:9], c[6], c[7], c[2], c[11], c[5:3]}; bits 20:12 = nine copies of c[12]; bits 11:7 = {0000, NOT c[15]} (x1 for code 1, x0 for code 5); opcode JAL. |
| 2 | c.li | I(simm6 to 12 bits, 0, 0, RD, OP-IMM) |
| 3 | c.lui (RD ≠ 2) | {simm6 sign-extended to 20 bits, RD, LUI} |
| 3 | c.addi16sp (RD = 2) | I({c[12], c[12], c[12], c[4:3], c[5], c[2], c[6], 0000}, 2, 0, 2, OP-IMM) |
| 3 | both of the above | Also illegal if {c[12], c[6:2]} = 0 (the expansion is still output). |
| 4 | ALU group | see below |
| 6, 7 | c.beqz, c.bnez | Bit 31 = c[12]; bits 30:25 = {c[12], c[12], c[12], c[6], c[5], c[2]}; rs2 (24:20) = 0; rs1 (19:15) = r1'; f3 (14:12) = {00, c[13]}; bits 11:8 = {c[11:10], c[4:3]}; bit 7 = c[12]; opcode BRANCH. |

ALU group (c[15:13] = 4), selected by c[11:10]:

- **0 or 1 (c.srli / c.srai):** I({0, c[10], 00000, c[6:2]}, r1', 5, r1', OP-IMM). Also illegal if c[12] = 1 (expansion still output).
- **2 (c.andi):** I(simm6 to 12 bits, r1', 7, r1', OP-IMM).
- **3:** selected by {c[12], c[6:5]}, with rd = rs1 = r1':

| {c[12], c[6:5]} | Operation | `instr_o` |
|---|---|---|
| 000 | c.sub | R(0x20, r2', r1', 0, r1', OP) |
| 001 | c.xor | R(0, r2', r1', 4, r1', OP) |
| 010 | c.or | R(0, r2', r1', 6, r1', OP) |
| 011 | c.and | R(0, r2', r1', 7, r1', OP) |
| 100, 101 | | illegal |
| 110 | c.mul | R(0x01, r2', r1', 0, r1', OP) |
| 111 | unary group | by c[4:2], below |

| c[4:2] | Operation | `instr_o` |
|---|---|---|
| 0 | c.zext.b | I(0x0FF, r1', 7, r1', OP-IMM) |
| 1 | c.sext.b | I(0x604, r1', 1, r1', OP-IMM) |
| 2 | c.zext.h | I(0x080, r1', 4, r1', **OP**) |
| 3 | c.sext.h | I(0x605, r1', 1, r1', OP-IMM) |
| 5 | c.not | I(0xFFF, r1', 4, r1', OP-IMM) |
| 4, 6, 7 | | illegal |

### Quadrant 2 (c[1:0] = 2)

| c[15:13] | Operation | `instr_o` / flag |
|---|---|---|
| 0 | c.slli | I({0000000, c[6:2]}, RD, 1, RD, OP-IMM). Also illegal if c[12] = 1. |
| 2 | c.lwsp | I({0000, c[3:2], c[12], c[6:4], 00}, 2, 2, RD, LOAD). Also illegal if RD = 0. |
| 4, c[12]=0, RS2≠0 | c.mv | R(0, RS2, 0, 0, RD, OP) |
| 4, c[12]=0, RS2=0 | c.jr | I(0, RD, 0, 0, JALR). Also illegal if RD = 0. |
| 4, c[12]=1, RS2≠0 | c.add | R(0, RS2, RD, 0, RD, OP) |
| 4, c[12]=1, RS2=0, RD=0 | c.ebreak | 0x00100073 |
| 4, c[12]=1, RS2=0, RD≠0 | c.jalr | I(0, RD, 0, 1, JALR) |
| 5 | Zcmp | see below |
| 6 | c.swsp | S({0000, c[8:7], c[12:9], 00}, RS2, 2, 2) |
| 1, 3, 7 | | illegal |

For c.swsp, the 12-bit immediate is {0000, c[8:7], c[12], c[11:9], 00}.

## Zcmp expansion (quadrant 2, c[15:13] = 5)

### Selection by c[12:8]

| c[12:8] | c[6:5] | Operation (group) |
|---|---|---|
| 11000 | any | cm.push (PUSH) |
| 11010 | any | cm.pop (POP) |
| 11100 | any | cm.popretz (POP) |
| 11110 | any | cm.popret (POP) |
| 011xx | 01 | cm.mvsa01 (MOVE) |
| 011xx | 11 | cm.mva01s (MOVE) |
| 011xx | 00 or 10 | illegal; status 0; state holds |
| anything else | any | illegal; status 0; state holds |

For PUSH and POP: rlist field = c[7:4] and spimm = c[3:2].

### Helper values

- **Initial list value R** (5 bits): equals c[7:4], except that 15 becomes 16.
- **reg(n)**, for a 5-bit list value n: n = 4 → x1; n = 5 or 6 → n+3 (x8, x9); n = 7…16 → n+11 (x18…x27); every other n (0–3, 17–31) → x0.
- **stack_adj** (7 bits, from the raw field c[7:4], not from R) = base + 16·spimm. Base is 16 for 4–7, 32 for 8–11, 48 for 12–14, 64 for 15, and 0 for 0–3.
- **W** = stack_adj / 4 (5 bits).
- **STORE(n, k)** = S(−4·k as 12-bit two's complement, reg(n), 2, 2), where k is an unsigned 5-bit value. This is `sw reg(n), -4k(sp)`.
- **LOAD(n, k)** = I(4·k zero-extended, 2, 2, reg(n), LOAD). This is `lw reg(n), 4k(sp)`.
- **SPADJ** = I(stack_adj zero-extended, 2, 0, 2, OP-IMM).
  - **Important:** the immediate is always **positive, for cm.push as well as for the pops**. The graded reference never negates it, even though push would architecturally decrement sp (and the original SystemVerilog source suggests a negation). Reproduce the positive value.
- **MV(dst, src)** = I(0, src, 0, dst, OP-IMM).
- **sreg(f)**, for a 3-bit field f: the 5-bit number {f[2:1] ≠ 0, f[2:1] = 0, f[2:0]}. So f = 0, 1 → x8, x9 and f = 2…7 → x18…x23.

### State

| Register | Width | Reset (`ResetAll`=0) | Update |
|---|---|---|---|
| FSM state `cm_state_q` | 3 bits (8 states) | asynchronously to IDLE | each rising clock edge: IDLE if `flush_expanded_i`, otherwise the next state |
| list counter `cm_rlist_q` | 5 | none | each rising clock edge loads its next value, regardless of `rst_ni` and `flush_expanded_i` |
| SP word offset `cm_sp_offset_q` | 5 | none | same as the list counter |

States, in order: IDLE, PUSH_STORE, PUSH_SP, POP_LOAD, POP_SP, POP_ZERO, POP_RET, MV_SECOND. The encoding is not visible at any output.

There is one state register shared by all groups. The behaviour in a cycle is chosen by the **current** `instr_i` group together with the current state. The instruction is not latched, so rlist, spimm, register fields and pop variant are all read live.

In the tables below:

- "status" is the internal expansion status.
- "go" means `valid_i` AND `id_in_ready_i`.
- "rdy" means `id_in_ready_i` alone.
- `illegal_instr_o` is 0 unless stated.
- Anything not listed holds its value.
- All counter arithmetic wraps modulo 32.

### PUSH group (status 1 unless stated)

| State | `instr_o` | Next values |
|---|---|---|
| IDLE, R ≤ 3 | STORE(R, 1), `illegal_instr_o`=1 | list ← R; state stays IDLE |
| IDLE, R = 4 | STORE(4, 1) | list ← 4; offset holds; if go → PUSH_SP |
| IDLE, R > 4 | STORE(R, 1) | list ← R−1; offset ← 2; if go → PUSH_STORE |
| PUSH_STORE | STORE(list, offset) | if rdy: list ← list−1, offset ← offset+1, and if the current list = 4 → PUSH_SP |
| PUSH_SP | SPADJ | if rdy: status 3, → IDLE |
| any other state | `instr_i` (default) | → IDLE unconditionally |

### POP group (all three variants; status 1 unless stated)

| State | `instr_o` | status | Next values |
|---|---|---|---|
| IDLE, R ≤ 3 | LOAD(R, W−1), `illegal_instr_o`=1 | 1 | list ← R; offset ← W−1; stays IDLE |
| IDLE, R = 4 | LOAD(4, W−1) | 1 | list ← 4; offset ← W−1; if go → POP_SP |
| IDLE, R > 4 | LOAD(R, W−1) | 1 | list ← R−1; offset ← W−2; if go → POP_LOAD |
| POP_LOAD | LOAD(list, offset) | 1 | if rdy: list ← list−1, offset ← offset−1, and if the current list = 4 → POP_SP |
| POP_SP | SPADJ | 2; but 3 if rdy and the instruction is cm.pop | if rdy: cm.popretz → POP_ZERO; cm.popret → POP_RET; cm.pop → IDLE |
| POP_ZERO | 0x00000513 (`addi a0, x0, 0`) | 2 | if rdy → POP_RET |
| POP_RET | 0x00008067 (`jalr x0, 0(ra)`) | 1; 3 if rdy | if rdy → IDLE |
| any other state | `instr_i` (default) | 1 | → IDLE unconditionally |

POP_ZERO and POP_RET behave as listed for whichever POP-group instruction is currently present, including cm.pop.

### MOVE group

| State | cm.mvsa01 `instr_o` | cm.mva01s `instr_o` | status | Next |
|---|---|---|---|---|
| IDLE | MV(sreg(c[9:7]), x10) | MV(x10, sreg(c[9:7])) | 2 | if go → MV_SECOND |
| MV_SECOND | MV(sreg(c[4:2]), x11) | MV(x11, sreg(c[4:2])) | 1; 3 if rdy | if rdy → IDLE |
| any other state | `instr_i` | `instr_i` | 1 | → IDLE unconditionally |

The MOVE group never changes the list counter or offset. There is no check for equal source fields.

## Timing

- Decoding has zero latency; every output is combinational.
- The first step of a sequence is output in the same cycle the cm instruction appears with the state in IDLE. The state advances at the next edge only if go.
- Later steps advance on `id_in_ready_i` alone. `valid_i` = 0 does not stop the FSM; it only forces `gets_expanded_o` to 0.
- While not ready, the same step is repeated.
- After the last step is accepted (status 3), the state is IDLE in the next cycle.
- `flush_expanded_i` does not affect the current cycle's outputs. It forces IDLE at the next edge, overriding any transition. The counter and offset still take their next values.

## Corner cases

- A non-Zcmp instruction (including uncompressed ones, illegal c[12:8] values, and MOVE encodings with c[6:5] = 00 or 10) arriving mid-sequence leaves all state unchanged. The sequence can resume later.
- Switching Zcmp group mid-sequence returns the state to IDLE even with `valid_i` = 0 and `id_in_ready_i` = 0. That cycle outputs `instr_i` with `illegal_instr_o` = 0.
- In IDLE, PUSH and POP update the counter and offset next values even without go, and even for reserved rlist values.
- The reserved-rlist illegal flag is raised only in IDLE, not in continuation states.
- During reset the state is IDLE, and outputs still decode `instr_i` combinationally.

## Submodules

None. The module is self-contained.

## Where it is used

`design/ibex_if_stage.v`, module `ibex_if_stage`, instance `compressed_decoder_i`, passing through `RV32ZC` and `ResetAll`.

| Port | Connection |
|---|---|
| `clk_i`, `rst_ni` | stage clock and reset |
| `valid_i` | `fetch_valid & ~fetch_err` |
| `id_in_ready_i` | `id_in_ready_i & ~pc_set_i` |
| `instr_i` | `if_instr_rdata` |
| `flush_expanded_i` | `flush_expanded` |
| `instr_o` | `instr_decompressed` |
| `is_compressed_o` | `instr_is_compressed` |
| `gets_expanded_o` | `instr_gets_expanded` |
| `illegal_instr_o` | `illegal_c_insn` |

Downstream, these outputs feed the IF/ID pipeline signals. When dummy instruction insertion is enabled and active, they are overridden there.

---

## Files

Edit: `ibex_compressed_decoder.v`. Only these files are graded.
Read-only (restored before grading): `design/ibex_alu.v`, `design/ibex_branch_predict.v`, `design/ibex_controller.v`, `design/ibex_core.v`, `design/ibex_counter.v`, `design/ibex_cs_registers.v`, `design/ibex_csr.v`, `design/ibex_decoder.v`, `design/ibex_dummy_instr.v`, `design/ibex_ex_block.v`, `design/ibex_fetch_fifo.v`, `design/ibex_icache.v`, `design/ibex_id_stage.v`, `design/ibex_if_stage.v`, `design/ibex_load_store_unit.v`, `design/ibex_multdiv_fast.v`, `design/ibex_multdiv_slow.v`, `design/ibex_pmp.v`, `design/ibex_prefetch_buffer.v`, `design/ibex_wb_stage.v`, `design/prim_buf.v`, `design/prim_lfsr.v`, `design/prim_secded_inv_28_22_dec.v`, `design/prim_secded_inv_28_22_enc.v`, `design/prim_secded_inv_39_32_dec.v`, `design/prim_secded_inv_39_32_enc.v`.

## Interface of `ibex_compressed_decoder`

| port | dir | width | note |
|---|---|---|---|
| `clk_i` | in | 1 | clock, rising edge |
| `rst_ni` | in | 1 | reset, active low |
| `valid_i` | in | 1 |  |
| `id_in_ready_i` | in | 1 |  |
| `instr_i` | in | 32 |  |
| `flush_expanded_i` | in | 1 |  |
| `instr_o` | out | 32 | |
| `is_compressed_o` | out | 1 | |
| `gets_expanded_o` | out | 2 | |
| `illegal_instr_o` | out | 1 | |

## Testing

    iverilog -g2012 -s tb -o sim public_tb.v ibex_compressed_decoder.v design/ibex_alu.v design/ibex_branch_predict.v design/ibex_controller.v design/ibex_core.v design/ibex_counter.v design/ibex_cs_registers.v design/ibex_csr.v design/ibex_decoder.v design/ibex_dummy_instr.v design/ibex_ex_block.v design/ibex_fetch_fifo.v design/ibex_icache.v design/ibex_id_stage.v design/ibex_if_stage.v design/ibex_load_store_unit.v design/ibex_multdiv_fast.v design/ibex_multdiv_slow.v design/ibex_pmp.v design/ibex_prefetch_buffer.v design/ibex_wb_stage.v design/prim_buf.v design/prim_lfsr.v design/prim_secded_inv_28_22_dec.v design/prim_secded_inv_28_22_enc.v design/prim_secded_inv_39_32_dec.v design/prim_secded_inv_39_32_enc.v && vvp sim

It prints `PASS` or the mismatching cycles. Grading also runs hidden tests and a Yosys formal
equivalence check against the reference, so passing the public tests is not enough on its own.
