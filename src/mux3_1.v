//////////////////////////////////////////MUX_3_1_MODULE/////////////////////////////////////////////////////
// folosit pentru forwarding: 00 = valoarea din ID/EX, 01 = din WB, 10 = din MEM
module mux3_1(input [31:0] ina, inb, inc,
              input [1:0] sel,
              output reg [31:0] out);

  always@(*) begin
    case(sel)
      2'b00: out = ina;
      2'b01: out = inb;
      2'b10: out = inc;
      default: out = ina;
    endcase
  end

endmodule
//////////////////////////////////////////////////////////////////////////////////////////////////////////////
