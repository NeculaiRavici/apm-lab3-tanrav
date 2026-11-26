////////////////////////////////////////////FORWARDING_MODULE////////////////////////////////////////////////
module forwarding(input [4:0] rs1,        //adresa registrului sursa 1 in etapa EX
                  input [4:0] rs2,        //adresa registrului sursa 2 in etapa EX
                  input [4:0] ex_mem_rd,  //adresa registrului destinatie in etapa MEM
                  input [4:0] mem_wb_rd,  //adresa registrului destinatie in etapa WB
                  input ex_mem_regwrite,  //semnalul de control RegWrite in etapa MEM
                  input mem_wb_regwrite,  //semnalul de control RegWrite in etapa WB
                  output reg [1:0] forwardA,forwardB); //semnalele de selectie a multiplexoarelor
                                                       //ce vor alege valoarea ce trebuie bypassata
  always@(*) begin
    // operandul A
    if(ex_mem_regwrite && (ex_mem_rd != 5'b0) && (ex_mem_rd == rs1))
      forwardA = 2'b10;                    //hazard EX: valoarea vine din MEM (cea mai recenta)
    else if(mem_wb_regwrite && (mem_wb_rd != 5'b0) && (mem_wb_rd == rs1))
      forwardA = 2'b01;                    //hazard MEM: valoarea vine din WB
    else
      forwardA = 2'b00;

    // operandul B
    if(ex_mem_regwrite && (ex_mem_rd != 5'b0) && (ex_mem_rd == rs2))
      forwardB = 2'b10;
    else if(mem_wb_regwrite && (mem_wb_rd != 5'b0) && (mem_wb_rd == rs2))
      forwardB = 2'b01;
    else
      forwardB = 2'b00;
  end

endmodule
//////////////////////////////////////////////////////////////////////////////////////////////////////////////
