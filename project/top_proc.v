`include "datapath.v"
`include "ram.v"
`include "rom.v"

module multicycle(input clk, rst,
                  input [31:0]instr, dReadData,
                  output reg MemWrite, MemRead,
                  output wire [31:0] PC, dAddress, dWriteData, WriteBackData);
 
  parameter[31:0] INITIAL_PC = 32'h00400000;
  parameter[6:0] LW = 7'b0000011;
  parameter[6:0] SW = 7'b0100011;
  parameter[6:0] BEQ = 7'b1100011;
  parameter[6:0] IMM = 7'b0010011;
  parameter[6:0] RTYPE = 7'b0110011;
  
  //FSM states
  parameter[2:0] IF = 3'b000;
  parameter[2:0] ID = 3'b001;
  parameter[2:0] EX = 3'b010;
  parameter[2:0] MEM = 3'b011;
  parameter[2:0] WB = 3'b100;

  wire PCSrc, loadPC, ALUSrc, RegWrite, MemToReg, Zero;
  wire [3:0] ALUCtrl;
  reg[6:0] opcode;
  reg[2:0] funct3;
  reg[7:0] funct7;
  reg[2:0] current_state, next_state;
  
  datapath U0 (.clk(clk), .rst(rst), .ALUSrc(ALUSrc),  .RegWrite(RegWrite), .MemToReg(MemToReg), .ALUCtrl(ALUCtrl), .instr(instr), .Zero(Zero), .PC(PC), .dAddress(dAddress), .dWriteData(dWriteData), .dReadData(dReadData), .WriteBackData(WriteBackData));
  
  always @(posedge clk or posedge rst) begin
    if (rst) begin
      current_state <= IF;
    end else begin
      current_state <= next_state;
    end
  end
  
  always @(current_state)
    begin:NEXT_STATE_LOGIC
      case(current_state)
        IF: next_state = ID;
        ID: next_state = EX;
        EX: next_state = MEM;
        MEM: next_state = WB;
        WB: next_state = IF;
        default: next_state = IF;
    end
  
  always @(current_state)
    begin: OUTPUT_LOGIC
      case(current_state)
        IF: begin
          loadPC = 0;
          RegWrite = 0;//it should be 1 only when in WB state
          MemRead = 0; //should only be 1 in MEM state
          MemWrite = 0; //should only be 1 in MEM state
        end
        ID: begin
          opcode = instr[6:0];
   	      funct3 = instr[14:12];
  	      funct7 = instr[31:25];
        end
        EX: begin
            case(opcode)
              LW: begin
                MemToReg = 1;
                ALUCtrl = 4'b0010; //addition
                end
              SW: begin
                ALUCtrl = 4'b0010; //addition
                end
              BEQ: begin
                ALUCtrl = 4'b0110; //substraction
                end
              IMM: begin
                case(funct3)
                  3'b000: begin 
                    if(funct7 == 7'b0100000)
                      ALUCtrl = 4'b0110; //subi
                    else
                      ALUCtrl = 4'b0010; //addi
                  end
                  3'b001: ALUCtrl = 4'b1001; //slli
                  3'b010: ALUCtrl = 4'b0111; //smaller than (slti)
                  3'b100: ALUCtrl = 4'b1101; //xori
                  3'b110: ALUCtrl = 4'b0001; //ori
                  3'b111: ALUCtrl = 4'b0000; //andi
                  3'b101: begin 
                    if(funct7 == 7'b0100000)
                      ALUCtrl = 4'b1010; //srai
                    else
                      ALUCtrl = 4'b1000; //srli
                    end
                endcase
              end
              RTYPE: begin
               case(funct3)
                  3'b000: begin 
                    if(funct7 == 7'b0100000)
                      ALUCtrl = 4'b0110; //sub
                    else
                      ALUCtrl = 4'b0010; //add
                  end
                  3'b001: ALUCtrl = 4'b1001; //sll
                  3'b010: ALUCtrl = 4'b0111; //smaller than (slt)
                  3'b100: ALUCtrl = 4'b1101; //xor
                  3'b110: ALUCtrl = 4'b0001; //or
                  3'b111: ALUCtrl = 4'b0000; //and
                  3'b101: begin 
                    if(funct7 == 7'b0100000)
                      ALUCtrl = 4'b1010; //sra
                    else
                      ALUCtrl = 4'b1000; //srl
                    end
                endcase
              end
              default: begin
                ALUCtrl = 0;
                ALUSrc = 0;
                MemToReg = 0;
              end
            endcase
          end  
        end
        
        MEM: begin
          case(opcode)
            LW: MemRead = 1;
            SW: MemWrite = 1;
            default: begin
              MemRead = 0;
              MemWrite = 0;
              end
            endcase
        end
        WB: begin
          loadPC = 1;
          MemRead = 0;
          MemWrite = 0;
          case(opcode)
            LW: RegWrite = 1;
            SW: RegWrite = 0;
            BEQ: begin
              RegWrite = 0;
              if (Zero)
                PCSrc = 1;
            end
            default: RegWrite = 1;
          endcase
        end
        default: begin
          loadPC = 0;
          RegWrite = 0;//it should be 1 only when in WB state
          MemRead = 0; //should only be 1 in MEM state
          MemWrite = 0; //should only be 1 in MEM state
        end
      endcase
    end
  end    
        
  always@(instr) begin
    case(opcode)
      LW: ALUSrc <= 1;
      SW: ALUSrc <= 1;
      IMM: ALUSrc <= 1;
      BEQ: ALUSrc <= 0;
      RTYPE: ALUSrc <= 0;
      default: ALUSrc <= 0;
    endcase
  end          
endmodule
