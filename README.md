# Lucrarea 3 — procesor RISC-V pipeline complet (IF, ID, EX, MEM, WB + hazard + forwarding)

Pornit din solutia oficiala a lucrarii 2 (arhiva `RISC_V_IF_ID.zip`, care are deja `control_path` si `ID` cu unitatea de control).
Totul e in `src/`. Proiectul Vivado: Tools → Run Tcl Script → `create_project.tcl` (simularea implicita e `RISC_V_TB` din `test_riscv.v`).

| Cerinta | Fisier | Ce face |
|---|---|---|
| 1 | `ALUcontrol.v` | ALUop (00 lw/sw, 01 branch, 10 R, 11 I) + funct3 + funct7[5] → codul pe 4 biti din tabel |
| 2 | `ALU.v` | and/or/add/sub/xor/srl/sll/sra/sltu/slt; `zero = (out == 0)` |
| 3 | `EX.v` (+ `mux3_1.v`) | 2 mux-uri de forwarding (00 ID/EX, 01 WB, 10 MEM) → mux ALUSrc → ALU; sumator PC_EX + IMM_EX = PC_Branch_EX |
| 4 | `data_memory.v` | 1024×32 (4KB), adresa = `address[11:2]`, scriere sincrona, citire asincrona cand `mem_read=1` |
| 5 | `hazard_detection.v` | daca `MemRead_EX && (rd_EX == rs1_ID \|\| rd_EX == rs2_ID)` → PCwrite=0, IF_IDwrite=0, control_sel=1 |
| 6 | `forwarding.v` | hazard EX (din MEM) are prioritate fata de hazard MEM (din WB), rd ≠ x0 |
| 7 | `ID_EX_reg.v`, `EX_MEM_reg.v`, `MEM_WB_reg.v` | registrele de pipeline cu campurile WB / M / EX din figuri |
| 8 | `RISC_V.v` + `test_riscv.v` | top-ul complet; numele instantelor ca in Vivado din PDF (`RV`, `instruction_fetch`, `ID_EX_REGISTER`, `DATA_MEMORY`, `MUX_ALU_DATA`...) |

Fisiere luate neschimbate din arhiva: `adder`, `mux2_1`, `PC`, `instruction_memory`, `IF`, `IF_ID_reg`, `control_path`, `registers`, `imm_gen`, `ID`, `branch_control`, `code.mem`.

## Cum sunt legate etapele
- **ID**: semnalele de control trec printr-un MUX: daca `control_sel=1` (stall) in ID/EX intra 0 pe toate (bula). `pipeline_stall = control_sel`.
- **EX → MEM**: `PC_Branch_EX` ajunge in EX/MEM ca `PC_MEM`, iar de acolo direct in IF ca adresa de salt.
- **MEM**: `branch_control` calculeaza PCSrc din Branch_MEM, funct3_MEM, ZERO_MEM si ALU_OUT_MEM[0] (tabelul din PDF; blt/bge folosesc slt, bltu/bgeu sltu).
- **WB**: `MUX_ALU_DATA` alege ALU (MemtoReg=0) sau memoria (MemtoReg=1, lw) → `ALU_DATA_WB` → bancul de registri.

## Rezultatul simularii (verificat cu Icarus, identic cu figura din PDF)
| t (ns) | PC_EX | ALU_OUT_EX | PC_MEM | DATA_MEMORY_MEM | ALU_DATA_WB | fA | fB |
|---|---|---|---|---|---|---|---|
| 25–35 | 00 | 1 | 0 | X | 0 | 0 | 0 |
| 35–45 | 04 | 2 | 0 | X | 0 | 0 | 0 |
| 45–55 | 08 | 0 | 5 | X | 1 | **2** | **1** |
| 55–65 | 0c | 3 | 8 | X | 2 | **1** | **1** |
| 65–75 | 10 | 9 | d | X | 0 | 0 | **2** |
| 75–85 | 14 | 8 | 14 | X | 3 | 0 | 0 |
| 85–95 | 18 | 12 | 1c | 3 | 9 | 0 | 0 |
| 95–105 | 1c | X | 74 | 3 | 3 | 0 | 0 |
| 105–115 | 20 | X | X | 3 | 12 | 0 | 0 |

PCSrc = 0 si pipeline_stall = 0 tot timpul. Final: x1=2, x2=1, x3=0, x4=3, x12=3, DataMemory[2]=3.

## Detalii de stiut la prezentare
- **De ce fA/fB**: `and x3,x1,x2` ia x1 din MEM (addi, fA=2) si x2 din WB (add, fB=1). `ori x4,x1,1` ia x1 din WB (fA=1); fB=1 tot acolo pentru ca bitii 24:20 ai imediatului (=1) arata ca rs2=x1 — nu conteaza, ALUSrc=1 alege imediatul. `sw x4,4(x5)` ia x4 din MEM (fB=2) — valoarea care se scrie in memorie vine tot din mux-ul de forwarding.
- **PC_MEM nu e doar la branch**: sumatorul calculeaza mereu PC+IMM, deci apar 5, 8, d... Conteaza doar cand PCSrc=1.
- **sw x4,4(x5)**: adresa 5+4 = 9 → cuvantul 9>>2 = 2, de aceea DataMemory[2] = 3. `lw x12,8(x0)` citeste acelasi cuvant (8>>2 = 2).
- **DATA_MEMORY_MEM e X pana la lw**: citirea se face doar cand `mem_read=1`, iar valoarea ramane dupa (asa e si in figura).
- **beq x18,x0**: ALU face 0x12 − 0 = 0x12 ≠ 0 → saltul nu se face; PC_MEM = 0x18 + 0x5c = 0x74.
- **Dupa 0x1c e X**: code.mem are doar 7 instructiuni.
- **Bancul de registri** (din arhiva) face bypass scriere→citire in acelasi ciclu, deci nu trebuie forwarding din WB spre ID.

## Test suplimentar (nu e cerut): stall + salt luat
`addi x7,x0,7; sw x7,0(x0); lw x5,0(x0); add x6,x5,x5; beq x6,x6,8`:
- `add` dupa `lw` pe x5 → **pipeline_stall=1 un ciclu**, PC ramane la 0x10, in EX intra o bula, apoi `add` ia x5 din WB → x6 = 0xE.
- `beq x6,x6,8` → PCSrc=1 cand e in MEM, PC sare la 0x10+8 = 0x18.
- Nu exista flush (IF.Flush din Fig. 1 nu e cerut), deci cele 3 instructiuni de dupa branch intra in pipeline si se executa; la noi erau nop-uri.
