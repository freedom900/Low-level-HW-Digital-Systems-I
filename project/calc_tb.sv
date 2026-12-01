module testbench();
  //inputs
  reg clk, btnc, btnl, btnr, btnd, btnu;
  reg [15:0] sw;
  //output
  wire [15:0] led;
  
  calc DUT(.clk(clk), .btnc(btnc), .btnl(btnl), .btnr(btnr), .btnu(btnu), .btnd(btnd), .sw(sw), .led(led));
  
  initial begin
    clk = 1'b1;
    btnd = 1'b1;
    btnu = 1'b1;
    #5 btnu = 1'b0; //works like a reset
  end
  
  always begin
    #10 clk = ~clk;
  end
  
  initial begin    
    $dumpfile("dump.vcd"); 
    $dumpvars(0, testbench);
    #21   
    btnl = 1'b0;
    btnc = 1'b1;
    btnr = 1'b1;
    sw = 16'h1234;
	
    #20   
    btnl = 1'b0;
    btnc = 1'b1;
    btnr = 1'b0;
    $display("op1: 0000 , op2: %h, output: %h", sw, led);
    sw = 16'h0ff0;
      

    #20    
    btnl = 1'b0;
    btnc = 1'b0;
    btnr = 1'b0;
    $display("op1: 1234 , op2: %h, output: %h", sw, led); 
    sw = 16'h324f;

    #20
    btnl = 1'b0;
    btnc = 1'b0;
    btnr = 1'b1;
    $display("op1: 0230 , op2: %h, output: %h", sw, led);
    sw = 16'h2d31;

    #20    
    btnl = 1'b1;
    btnc = 1'b0;
    btnr = 1'b0;
    $display("op1: 347f , op2: %h, output: %h", sw, led); 
    sw = 16'hffff;

    #20    
    btnl = 1'b1;
    btnc = 1'b0;
    btnr = 1'b1;
    $display("op1: 074e , op2: %h, output: %h", sw, led);
    sw = 16'h7346;

    #20    
    btnl = 1'b1;
    btnc = 1'b1;
    btnr = 1'b0;
    $display("op1: f8b1 , op2: %h, output: %h", sw, led);
    sw = 16'h0004;

    #20    
    btnl = 1'b1;
    btnc = 1'b1;
    btnr = 1'b1;
    $display("op1: 0001 , op2: %h, output: %h", sw, led);
    sw = 16'h0004;

    #20    
    btnl = 1'b1;
    btnc = 1'b0;
    btnr = 1'b1;
    $display("op1: 0010 , op2: %h, output: %h", sw, led);
    sw = 16'hffff;
    
    #20 $display("op1: 0001 , op2: %h, output: %h", sw, led);
    $finish;
  end
endmodule

