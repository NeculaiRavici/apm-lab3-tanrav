//////////////////////////////////////////////EX_MODULE//////////////////////////////////////////////////////
module EX(input [31:0] IMM_EX,         //valoarea immediate in EX
          input [31:0] REG_DATA1_EX,   //valoarea registrului sursa 1
          input [31:0] REG_DATA2_EX,   //valoarea registrului sursa 2
          input [31:0] PC_EX,          //adresa instructiunii curente in EX
          input [2:0] FUNCT3_EX,       //funct3 pentru instructiunea din EX
          input [6:0] FUNCT7_EX,       //funct7 pentru instructiunea din EX
          input [4:0] RD_EX,           //adresa registrului destinatie
          input [4:0] RS1_EX,          //adresa registrului sursa 1
          input [4:0] RS2_EX,          //adresa registrului sursa 2
          input RegWrite_EX,           //semnal de scriere in bancul de registri
          input MemtoReg_EX,           //...
          input MemRead_EX,            //semnal pentru activarea citirii din memorie
          input MemWrite_EX,           //semnal pentru activarea scrierii in memorie
          input [1:0] ALUop_EX,        //semnalul de control ALUop
          input ALUSrc_EX,             //semnal de selectie intre RS2 si valoarea imediata
          input Branch_EX,             //semnal de identificare a instructiunilor de tip branch
          input [1:0] forwardA,forwardB, //semnalele de selectie pentru multiplexoarele de forwarding

          input [31:0] ALU_DATA_WB,    //valoarea calculata de ALU, prezenta in WB
          input [31:0] ALU_OUT_MEM,    //valoarea calculata de ALU, prezenta in MEM

          output ZERO_EX,              //flag-ul ZERO calculat de ALU
          output [31:0] ALU_OUT_EX,    //rezultatul calculat de ALU in EX
          output [31:0] PC_Branch_EX,  //adresa de salt calculata in EX
          output [31:0] REG_DATA2_EX_FINAL //valoarea registrului sursa 2 selectata dintre
         );                                //valorile prezente in etapele EX, MEM si WB

  wire [31:0] ALU_Source1;
  wire [31:0] ALU_Source2;
  wire [3:0] ALU_Control;

  // adresa de salt: PC + imediat (shift left 1 e deja facut in imm_gen)
  adder ADDER_PC_BRANCH(PC_EX, IMM_EX, PC_Branch_EX);

  // forwarding pentru operandul A
  mux3_1 MUX_FORWARD_A(REG_DATA1_EX,   //00: din ID/EX
                       ALU_DATA_WB,    //01: din WB
                       ALU_OUT_MEM,    //10: din MEM
                       forwardA,
                       ALU_Source1);

  // forwarding pentru operandul B (MUX_B_temp; merge si spre memoria de date la sw)
  mux3_1 MUX_FORWARD_B(REG_DATA2_EX,
                       ALU_DATA_WB,
                       ALU_OUT_MEM,
                       forwardB,
                       REG_DATA2_EX_FINAL);

  // ALUSrc: 0 = registru, 1 = imediat
  mux2_1 MUX_ALU_SRC(REG_DATA2_EX_FINAL, IMM_EX, ALUSrc_EX, ALU_Source2);

  ALUcontrol ALU_CONTROL_UNIT(ALUop_EX, FUNCT7_EX, FUNCT3_EX, ALU_Control);

  ALU ALU_UNIT(ALU_Control, ALU_Source1, ALU_Source2, ZERO_EX, ALU_OUT_EX);

endmodule
//////////////////////////////////////////////////////////////////////////////////////////////////////////////
