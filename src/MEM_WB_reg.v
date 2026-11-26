////////////////////////////////////////////MEM_WB_REGISTER//////////////////////////////////////////////////
module MEM_WB_reg(input clk, reset, write,
                  // WB
                  input RegWrite_in, MemtoReg_in,
                  // date
                  input [31:0] data_in,   //valoarea citita din memoria de date
                  input [31:0] alu_in,    //rezultatul ALU
                  input [4:0] rd_in,

                  output reg RegWrite_out, MemtoReg_out,
                  output reg [31:0] data_out,
                  output reg [31:0] alu_out,
                  output reg [4:0] rd_out);

  always@(posedge clk) begin
    if(reset) begin
      RegWrite_out <= 1'b0; MemtoReg_out <= 1'b0;
      data_out <= 32'b0; alu_out <= 32'b0; rd_out <= 5'b0;
    end
    else if(write) begin
      RegWrite_out <= RegWrite_in; MemtoReg_out <= MemtoReg_in;
      data_out <= data_in; alu_out <= alu_in; rd_out <= rd_in;
    end
  end

endmodule
//////////////////////////////////////////////////////////////////////////////////////////////////////////////
