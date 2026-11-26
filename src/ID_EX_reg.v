////////////////////////////////////////////ID_EX_REGISTER///////////////////////////////////////////////////
module ID_EX_reg(input clk, reset, write,
                 // WB
                 input RegWrite_in, MemtoReg_in,
                 // M
                 input MemRead_in, MemWrite_in, Branch_in,
                 // EX
                 input [1:0] ALUop_in,
                 input ALUSrc_in,
                 // date
                 input [31:0] PC_in, ALU_A_in, ALU_B_in, IMM_in,
                 input [2:0] func3_in,
                 input [6:0] func7_in,
                 input [4:0] RS1_in, RS2_in, RD_in,

                 output reg RegWrite_out, MemtoReg_out,
                 output reg MemRead_out, MemWrite_out, Branch_out,
                 output reg [1:0] ALUop_out,
                 output reg ALUSrc_out,
                 output reg [31:0] PC_out, ALU_A_out, ALU_B_out, IMM_out,
                 output reg [2:0] func3_out,
                 output reg [6:0] func7_out,
                 output reg [4:0] RS1_out, RS2_out, RD_out);

  always@(posedge clk) begin
    if(reset) begin
      {RegWrite_out, MemtoReg_out, MemRead_out, MemWrite_out, Branch_out, ALUop_out, ALUSrc_out} <= 8'b0;
      PC_out <= 32'b0; ALU_A_out <= 32'b0; ALU_B_out <= 32'b0; IMM_out <= 32'b0;
      func3_out <= 3'b0; func7_out <= 7'b0;
      RS1_out <= 5'b0; RS2_out <= 5'b0; RD_out <= 5'b0;
    end
    else if(write) begin
      RegWrite_out <= RegWrite_in; MemtoReg_out <= MemtoReg_in;
      MemRead_out <= MemRead_in; MemWrite_out <= MemWrite_in; Branch_out <= Branch_in;
      ALUop_out <= ALUop_in; ALUSrc_out <= ALUSrc_in;
      PC_out <= PC_in; ALU_A_out <= ALU_A_in; ALU_B_out <= ALU_B_in; IMM_out <= IMM_in;
      func3_out <= func3_in; func7_out <= func7_in;
      RS1_out <= RS1_in; RS2_out <= RS2_in; RD_out <= RD_in;
    end
  end

endmodule
//////////////////////////////////////////////////////////////////////////////////////////////////////////////
