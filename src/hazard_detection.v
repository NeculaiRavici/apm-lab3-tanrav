/////////////////////////////////////////HAZARD_DETECTION_MODULE/////////////////////////////////////////////
// load-use: instructiunea din EX e lw si scrie un registru citit de instructiunea din ID -> 1 ciclu de stall
module hazard_detection(input [4:0] rd,    //adresa registrului destinatie in etapa EX
                        input [4:0] rs1,   //adresa registrului sursa 1 decodificat in etapa ID
                        input [4:0] rs2,   //adresa registrului sursa 2 decodificat in etapa ID
                        input MemRead,     //semnalul de control MemRead din etapa EX
                        output reg PCwrite,    //semnalul PCwrite ce controleaza scrierea in registrul PC
                        output reg IF_IDwrite, //semnal de controleaza scrierea in registrul de pipeline IF_ID
                        output reg control_sel); //semnal transmis spre unitatea de control

  always@(*) begin
    if(MemRead && ((rd == rs1) || (rd == rs2))) begin
      PCwrite     = 1'b0;   //PC ramane pe loc
      IF_IDwrite  = 1'b0;   //IF/ID ramane pe loc
      control_sel = 1'b1;   //in ID/EX intra o bula (semnale de control = 0)
    end
    else begin
      PCwrite     = 1'b1;
      IF_IDwrite  = 1'b1;
      control_sel = 1'b0;
    end
  end

endmodule
//////////////////////////////////////////////////////////////////////////////////////////////////////////////
