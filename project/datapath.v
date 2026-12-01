`include "alu.v"
`include "regfile.v"

module datapath (input clk, rst, PCSrc, ALUSrc, RegWrite, MemToReg, loadPC,
                 input [3:0] ALUCtrl,
                 input [31:0]instr,
                 output Zero,
                 output [31:0] PC, dAddress, dWriteData, dReadData, WriteBackData);
  
  parameter[31:0] INITIAL_PC = 32'h00400000;
  parameter[6:0] LW = 7'b0000011;
  parameter[6:0] SW = 7'b0100011;
  parameter[6:0] BEQ = 7'b1100011;
  parameter[6:0] IMM = 7'b0010011;
  
  wire [31:0] op1, op2, result, readData1, readData2;
  wire zero, write;
  wire [3:0] alu_op;
  wire [4:0] readReg1, readReg2, writeReg;
  reg [31:0] signExtImmI, signExtImmS, signExtImmB, branch_offset;
  reg [6:0] opcode;

  //Instantiation
  alu U0 (.op1(readData1), .op2(op2), .alu_op(ALUCtrl), .zero(Zero), .result(result));
  
  regfile U1 (.clk(clk), .write(write), .readReg1(readReg1), .readReg2(readReg2), .writeReg(writeReg), .writeData(dWriteData), .readData1(readData1), .readData2(readData2));
  
  //Reset PC to initial value
  always @ (posedge clk or posedge rst) begin
    if (rst) begin
      PC <= INITIAL_PC;
    end
  end
  
  //PC
  always @(posedge clk) begin
    if (loadPC) begin
      if (PCSrc)
        PC <= PC + branch_offset;
      else
        PC <= PC + 4;
    end
  end
  
  //Register file
  always @(instr) begin
    if (RegWrite) begin
      readReg1 <= instr[19:15];
      readReg2 <= instr[24:20];
      writeReg <= instr[11:7];
    end
  end
  
  //Immediate Generation
  always @(instr) begin
    opcode = instr[6:0];
    signExtImmI <= { {20{instr[31]}}, instr[31:20] }; //I-type
    signExtImmS <= { {20{instr[31]}}, instr[31:25], instr[11:7] }; //S-type
    signExtImmB <= { {19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0 }; //B-type
  end
  
  //ALU
  always @* begin
    if(ALUSrc) begin
      case(opcode)
        LW: op2 <= signExtImmI;
        IMM: op2 <= signExtImmI;
        SW: op2 <= signExtImmS;
        default: op2 <= signExtImmI;
      endcase
    end else begin
      op2 <= readData2;
    end
  end
  
  //Branch target
  always @(signExtImmB) begin
    branch_offset  = signExtImmB << 1;
  end
  
  //Write back
  always @(posedge clk) begin
    if (MemToReg) begin
      dWriteData <= dReadData;
    end else begin
      dWriteData <= result;
    end
    WriteBackData = dWriteData;
  end
  
endmodule