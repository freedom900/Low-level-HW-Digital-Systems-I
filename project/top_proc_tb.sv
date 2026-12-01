module testbench();
  //inputs
  reg clk, rst, we;
  reg [8:0] addr;
  reg [31:0] din, instr, dReadData;
  //output
  wire MemWrite, MemRead;
  wire [31:0] PC, dAddress, dWriteData, WriteBackData, dout;
  
  multicycle U0(.clk(clk), .rst(rst), .instr(instr), .dReadData(dReadData), .MemWrite(MemWrite), .MemRead(MemRead), .PC(PC), .dAddress(dAddress), .dWriteData(dWriteData), .WriteBackData(WriteBackData));
  
  INSTRUCTION_MEMORY U1 (.clk(clk), .addr(PC), .dout(instr)); //rom
  DATA_MEMORY U2 (.clk(clk), .we(we), .addr(PC), .din(instr),  .dout(dReadData)); //ram

  datapath U3 (.clk(clk), .rst(rst), .ALUSrc(ALUSrc),  .RegWrite(RegWrite), .MemToReg(MemToReg), .ALUCtrl(ALUCtrl), .instr(instr), .Zero(Zero), .PC(PC), .dAddress(dAddress), .dWriteData(dWriteData), .dReadData(dReadData), .WriteBackData(WriteBackData));
 
  initial begin
    clk = 1'b1;
    rst = 1'b1;
    #5 rst = 1'b0; //works like a reset
  end
  
  always begin
    #10 clk = ~clk;
  end
  
  initial begin    
    $dumpfile("dump.vcd"); 
    $dumpvars(0, testbench);
    we = 1;
        
    #400 $finish;
  end
endmodule
