module buadgnr(clk,rst_n,buadcnt,pulse);
  input clk,rst_n;
  input [7:0] buadcnt;       // Expects no.of clk cycles required for generating buad tick .. != " Buad rate "
  output reg pulse;

  reg [7:0] count;

  always @(posedge clk) begin
    if(!rst_n) count <= 8'h0;
    else if( count != buadcnt ) begin
      count <= count + 1'b1;
    end else if( count == buadcnt ) begin
      count <= 8'h0;
    end
  end

  always @(*) begin
    if(count == buadcnt) pulse = 1'b1;
    else pulse = 1'b0;
  end
endmodule
