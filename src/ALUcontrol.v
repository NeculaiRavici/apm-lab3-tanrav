//////////////////////////////////////////ALU_CONTROL_MODULE/////////////////////////////////////////////////
// ALUop vine din control_path: 00 = lw/sw, 01 = branch, 10 = R-type, 11 = I-type aritmetic
module ALUcontrol(input [1:0] ALUop,
                  input [6:0] funct7,
                  input [2:0] funct3,
                  output reg [3:0] ALUinput);

  always@(*) begin
    case(ALUop)
      2'b00: ALUinput = 4'b0010;                               //ld, sd (lw, sw) -> add
      2'b01: case(funct3)                                      //branch
               3'b000, 3'b001: ALUinput = 4'b0110;             //beq, bne  -> sub
               3'b100, 3'b101: ALUinput = 4'b1000;             //blt, bge  -> slt
               3'b110, 3'b111: ALUinput = 4'b0111;             //bltu, bgeu -> sltu
               default:        ALUinput = 4'b0000;
             endcase
      2'b10: case(funct3)                                      //R-type
               3'b000: ALUinput = funct7[5] ? 4'b0110 : 4'b0010; //sub : add
               3'b111: ALUinput = 4'b0000;                     //and
               3'b110: ALUinput = 4'b0001;                     //or
               3'b100: ALUinput = 4'b0011;                     //xor
               3'b101: ALUinput = funct7[5] ? 4'b1001 : 4'b0101; //sra : srl
               3'b001: ALUinput = 4'b0100;                     //sll
               3'b010: ALUinput = 4'b1000;                     //slt
               3'b011: ALUinput = 4'b0111;                     //sltu
               default: ALUinput = 4'b0000;
             endcase
      2'b11: case(funct3)                                      //I-type (nu exista subi: funct7 e imediat)
               3'b000: ALUinput = 4'b0010;                     //addi
               3'b111: ALUinput = 4'b0000;                     //andi
               3'b110: ALUinput = 4'b0001;                     //ori
               3'b100: ALUinput = 4'b0011;                     //xori
               3'b101: ALUinput = funct7[5] ? 4'b1001 : 4'b0101; //srai : srli
               3'b001: ALUinput = 4'b0100;                     //slli
               3'b010: ALUinput = 4'b1000;                     //slti
               3'b011: ALUinput = 4'b0111;                     //sltiu
               default: ALUinput = 4'b0000;
             endcase
      default: ALUinput = 4'b0000;
    endcase
  end

endmodule
//////////////////////////////////////////////////////////////////////////////////////////////////////////////
