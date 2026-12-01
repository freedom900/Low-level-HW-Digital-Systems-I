module regfile(input clk, write, 
               input [4:0]readReg1,
               input [4:0]readReg2,
               input [4:0]writeReg,
               input [31:0]writeData,
               output [31:0]readData1, 
               output [31:0]readData2);
  
  reg [31:0]registers[31:0];

  initial begin
    for (i=0; i<32; i=i+1)
      registers[i] = 32'h0;
  end
  
  always @(posedge clk) begin
    readData1 <= registers[readReg1];
    readData2 <= registers[readReg2];
    
    if (write) begin
      if (writeReg != readReg1 && writeReg != readReg2) begin
        registers[writeReg] <= writeData;
      end
    end
  end

endmodule
