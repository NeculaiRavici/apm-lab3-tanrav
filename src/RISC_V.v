//////////////////////////////////////////////RISC-V_MODULE///////////////////////////////////////////////////
// procesorul complet: IF -> IF/ID -> ID -> ID/EX -> EX -> EX/MEM -> MEM -> MEM/WB -> WB
// + unitatea de detectie a hazardurilor (ID) + unitatea de forwarding (EX)
module RISC_V(input clk,                   //semnalul de ceas global
              input reset,                 //semnalul de reset global

              output [31:0] PC_EX,         //adresa PC in etapa EX
              output [31:0] ALU_OUT_EX,    //valoarea calculata de ALU in etapa EX
              output [31:0] PC_MEM,        //adresa de salt calculata
              output PCSrc,                //semnal de selectie pentru PC
              output [31:0] DATA_MEMORY_MEM, //valoarea citita din memoria de date in MEM
              output [31:0] ALU_DATA_WB,   //valoarea finala scrisa in etapa WB
              output [1:0] forwardA, forwardB, //semnalele de forwarding
              output pipeline_stall        //semnal de stall la detectia de hazarduri
             );

  ////////////////////////////////////////// IF ////////////////////////////////////////////////////////////
  wire [31:0] PC_IF, INSTRUCTION_IF;
  wire PC_write, IF_ID_write;

  ////////////////////////////////////////// ID ////////////////////////////////////////////////////////////
  wire [31:0] PC_ID, INSTRUCTION_ID, IMM_ID, REG_DATA1_ID, REG_DATA2_ID;
  wire [2:0] FUNCT3_ID;
  wire [6:0] FUNCT7_ID, OPCODE;
  wire [4:0] RD_ID, RS1_ID, RS2_ID;
  wire RegWrite_ID, MemtoReg_ID, MemRead_ID, MemWrite_ID, ALUSrc_ID, Branch_ID;
  wire [1:0] ALUop_ID;
  wire control_sel;
  // semnalele de control dupa multiplexorul de stall (0 cand se insereaza o bula)
  wire RegWrite_ID_m, MemtoReg_ID_m, MemRead_ID_m, MemWrite_ID_m, ALUSrc_ID_m, Branch_ID_m;
  wire [1:0] ALUop_ID_m;

  ////////////////////////////////////////// EX ////////////////////////////////////////////////////////////
  wire [31:0] IMM_EX, REG_DATA1_EX, REG_DATA2_EX, PC_Branch_EX, REG_DATA2_EX_FINAL;
  wire [2:0] FUNCT3_EX;
  wire [6:0] FUNCT7_EX;
  wire [4:0] RD_EX, RS1_EX, RS2_EX;
  wire RegWrite_EX, MemtoReg_EX, MemRead_EX, MemWrite_EX, ALUSrc_EX, Branch_EX;
  wire [1:0] ALUop_EX;
  wire ZERO_EX;

  ////////////////////////////////////////// MEM ///////////////////////////////////////////////////////////
  wire [31:0] ALU_OUT_MEM, REG_DATA2_MEM;
  wire [2:0] FUNCT3_MEM;
  wire [6:0] FUNCT7_MEM;
  wire [4:0] RD_MEM;
  wire RegWrite_MEM, MemtoReg_MEM, MemRead_MEM, MemWrite_MEM, Branch_MEM;
  wire ZERO_MEM;

  ////////////////////////////////////////// WB ////////////////////////////////////////////////////////////
  wire [31:0] ALU_OUT_WB, DATA_MEMORY_WB;
  wire [4:0] RD_WB;
  wire RegWrite_WB, MemtoReg_WB;

  /////////////////////////////////////IF Module/////////////////////////////////////
  IF instruction_fetch(clk, reset,
                       PCSrc, PC_write,
                       PC_MEM,                //adresa de salt vine din etapa MEM
                       PC_IF, INSTRUCTION_IF);

  IF_ID_reg IF_ID_REGISTER(clk, reset,
                           IF_ID_write,
                           PC_IF, INSTRUCTION_IF,
                           PC_ID, INSTRUCTION_ID);

  /////////////////////////////////////ID Module/////////////////////////////////////
  ID instruction_decode(clk,
                        PC_ID, INSTRUCTION_ID,
                        RegWrite_WB,
                        ALU_DATA_WB,
                        RD_WB,
                        IMM_ID,
                        REG_DATA1_ID, REG_DATA2_ID,
                        RegWrite_ID, MemtoReg_ID, MemRead_ID, MemWrite_ID,
                        ALUop_ID,
                        ALUSrc_ID,
                        Branch_ID,
                        FUNCT3_ID, FUNCT7_ID,
                        OPCODE,
                        RD_ID, RS1_ID, RS2_ID);

  hazard_detection HAZARD_DETECTION_UNIT(RD_EX,          //rd din ID/EX
                                         RS1_ID, RS2_ID, //rs1, rs2 din IF/ID
                                         MemRead_EX,
                                         PC_write,
                                         IF_ID_write,
                                         control_sel);

  assign pipeline_stall = control_sel;

  // MUX-ul din Fig. 2: control_sel = 1 -> toate semnalele de control devin 0 (bula)
  assign {RegWrite_ID_m, MemtoReg_ID_m, MemRead_ID_m, MemWrite_ID_m, Branch_ID_m, ALUop_ID_m, ALUSrc_ID_m} =
         control_sel ? 8'b0 :
         {RegWrite_ID, MemtoReg_ID, MemRead_ID, MemWrite_ID, Branch_ID, ALUop_ID, ALUSrc_ID};

  ID_EX_reg ID_EX_REGISTER(clk, reset, 1'b1,
                           RegWrite_ID_m, MemtoReg_ID_m,
                           MemRead_ID_m, MemWrite_ID_m, Branch_ID_m,
                           ALUop_ID_m, ALUSrc_ID_m,
                           PC_ID, REG_DATA1_ID, REG_DATA2_ID, IMM_ID,
                           FUNCT3_ID, FUNCT7_ID,
                           RS1_ID, RS2_ID, RD_ID,
                           RegWrite_EX, MemtoReg_EX,
                           MemRead_EX, MemWrite_EX, Branch_EX,
                           ALUop_EX, ALUSrc_EX,
                           PC_EX, REG_DATA1_EX, REG_DATA2_EX, IMM_EX,
                           FUNCT3_EX, FUNCT7_EX,
                           RS1_EX, RS2_EX, RD_EX);

  /////////////////////////////////////EX Module/////////////////////////////////////
  forwarding FORWARDING_UNIT(RS1_EX, RS2_EX,
                             RD_MEM, RD_WB,
                             RegWrite_MEM, RegWrite_WB,
                             forwardA, forwardB);

  EX execute(IMM_EX, REG_DATA1_EX, REG_DATA2_EX, PC_EX,
             FUNCT3_EX, FUNCT7_EX,
             RD_EX, RS1_EX, RS2_EX,
             RegWrite_EX, MemtoReg_EX, MemRead_EX, MemWrite_EX,
             ALUop_EX, ALUSrc_EX, Branch_EX,
             forwardA, forwardB,
             ALU_DATA_WB, ALU_OUT_MEM,
             ZERO_EX, ALU_OUT_EX, PC_Branch_EX, REG_DATA2_EX_FINAL);

  EX_MEM_reg EX_MEM_REGISTER(clk, reset, 1'b1,
                             RegWrite_EX, MemtoReg_EX,
                             MemRead_EX, MemWrite_EX, Branch_EX,
                             PC_Branch_EX, FUNCT3_EX, FUNCT7_EX,
                             ZERO_EX, ALU_OUT_EX, REG_DATA2_EX_FINAL, RD_EX,
                             RegWrite_MEM, MemtoReg_MEM,
                             MemRead_MEM, MemWrite_MEM, Branch_MEM,
                             PC_MEM, FUNCT3_MEM, FUNCT7_MEM,
                             ZERO_MEM, ALU_OUT_MEM, REG_DATA2_MEM, RD_MEM);

  /////////////////////////////////////MEM Module////////////////////////////////////
  data_memory DATA_MEMORY(clk,
                          MemRead_MEM, MemWrite_MEM,
                          ALU_OUT_MEM,       //adresa
                          REG_DATA2_MEM,     //valoarea scrisa (sw)
                          DATA_MEMORY_MEM);

  branch_control BRANCH_CONTROL(ZERO_MEM, ALU_OUT_MEM[0], Branch_MEM,
                                FUNCT3_MEM,
                                PCSrc);

  MEM_WB_reg MEM_WB_REGISTER(clk, reset, 1'b1,
                             RegWrite_MEM, MemtoReg_MEM,
                             DATA_MEMORY_MEM, ALU_OUT_MEM, RD_MEM,
                             RegWrite_WB, MemtoReg_WB,
                             DATA_MEMORY_WB, ALU_OUT_WB, RD_WB);

  /////////////////////////////////////WB Module/////////////////////////////////////
  // MemtoReg = 0 -> rezultatul ALU, 1 -> valoarea citita din memorie (lw)
  mux2_1 MUX_ALU_DATA(ALU_OUT_WB, DATA_MEMORY_WB, MemtoReg_WB, ALU_DATA_WB);

endmodule
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
