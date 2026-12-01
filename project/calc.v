// Code your design here
`include "alu.v"
`include "decoder.v"

module calc (input clk, btnc, btnl, btnr, btnu, btnd, 
             input [15:0]sw,
             output [15:0] led );
  
  reg [15:0] accumulator;
  wire [31:0] sign_ext_acc;
  wire [31:0] sign_ext_sw;
  wire [31:0] result;
  wire zero;
  wire [3:0] alu_op;

  alu U0 (.op1(sign_ext_acc), .op2(sign_ext_sw), .alu_op(alu_op), .zero(zero), .result(result));
  
  decoder U1 (.btnr(btnr), .btnc(btnc), .btnl(btnl), .alu_op(alu_op));
  
  always @(posedge clk)
    begin
      if (btnu)
      	accumulator <= 16'h0; 
      else if (btnd)
        accumulator <= result[15:0];      
    end
  
  assign led = accumulator;
  
  assign sign_ext_acc = { {32-16{accumulator[15]}}, accumulator };
  assign sign_ext_sw = { {32-16{sw[15]}}, sw };
endmodule
