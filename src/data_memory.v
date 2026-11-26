////////////////////////////////////////////DATA_MEMORY_MODULE///////////////////////////////////////////////
// 4KB = 1024 cuvinte de 32 biti; scriere sincrona, citire asincrona
module data_memory(input clk,
                   input mem_read,    //semnal de activare a citirii din memorie
                   input mem_write,   //semnal de activare a scrierii in memorie
                   input [31:0] address,    //adresa de scriere/citire
                   input [31:0] write_data, //valoarea scrisa in memorie
                   output reg [31:0] read_data //valoarea citita din memorie
                  );

  reg [31:0] DataMemory [0:1023];
  wire [31:0] address_small = {22'b0, address[11:2]}; //adresa de cuvant (address >> 2, pe 10 biti)

  integer i;
  initial begin
    for (i = 0; i < 1024; i = i + 1)
      DataMemory[i] = 32'b0;
  end

  always@(posedge clk) begin
    if(mem_write)
      DataMemory[address_small] <= write_data;
  end

  always@(*) begin
    if(mem_read)
      read_data = DataMemory[address_small];
  end

endmodule
//////////////////////////////////////////////////////////////////////////////////////////////////////////////
