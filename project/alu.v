module alu (input [31:0]op1, 
            input [31:0]op2, 
            input [3:0]alu_op,
            output wire zero,
            output reg [31:0]result);
  
  parameter[3:0] ALUOP_AND = 4'b0000; //logical and
  parameter[3:0] ALUOP_OR = 4'b0001; //logical or
  parameter[3:0] ALUOP_ADD = 4'b0010; //signed addition
  parameter[3:0] ALUOP_SUB = 4'b0110; //signed substraction
  parameter[3:0] ALUOP_SMALL = 4'b0111; //signed comparison smaller than
  parameter[3:0] ALUOP_SRL = 4'b1000; //shift right logical
  parameter[3:0] ALUOP_SLL = 4'b1001; //shift left logical
  parameter[3:0] ALUOP_SRA = 4'b1010; //shift right arithmetic
  parameter[3:0] ALUOP_XOR = 4'b1101; //logical xor

  reg [31:0] signed_op1;
  reg [31:0] signed_op2;
  reg [31:0] twos_comp;
  reg [31:0] twos_comp2;
  reg [31:0] signed_res;
  
  always @ (op1,op2)
    begin
      signed_op1 = $signed(op1);
      signed_op2 = $signed(op2);
      twos_comp = ~op1 + 1'b1;
      twos_comp2 = ~op2 + 1'b1;
  end
  
  always @(*) begin
    case(alu_op)
      ALUOP_AND   : result = op1 & op2;
      ALUOP_OR    : result = op1 | op2;
      ALUOP_ADD   : result = op1 + op2;
      ALUOP_SUB   : result = op1 - op2;
      ALUOP_SMALL : result = (twos_comp < twos_comp2) ? 32'h1 : 32'h0;
      ALUOP_SRL   : result = op1 >> op2[4:0];
      ALUOP_SLL   : result = op1 << op2[4:0];
      ALUOP_SRA   : begin
        signed_res = twos_comp >>> op2[4:0];
        result = ~signed_res + 1'b1;
      end
      ALUOP_XOR   : result = op1 ^ op2;
      default : result = 32'h0; 
    endcase
  end
  assign zero = ~(|result);
endmodule
