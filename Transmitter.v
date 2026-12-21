module TX(datain,tx_start,Tx,buad,tx_busy,tx_done,rst_n,clk);
  input [7:0] datain;
  input buad,tx_start,rst_n,clk;
  output reg Tx,tx_busy,tx_done;

  localparam Idle = 2'b00 , Start = 2'b01 , Transmit = 2'b10 , Stop = 2'b11;
  reg tx_pending;
  reg [1:0] nxt;
  reg [7:0] data;
  reg [2:0] i;

  always @(posedge clk) begin
    if(!rst_n) begin
      pst <= Idle;
      Tx <= 1'b1;
      i <= 0;
      tx_busy <= 0;
      tx_done <= 0;
      tx_pending <= 0;
      data <= 0;
    end else begin

      if(tx_start && !tx_busy) begin
        data <= datain;
        tx_pending <= 1'b1;
      end
    
      if(buad) begin 
        case(pst)
        Idle : begin 
          tx_done <= 1'b0;
          Tx <= 1'b1;  
          if(tx_pending) pst <= Start;
        end
        Start : begin
          Tx <= 1'b0;
          tx_pending <= 1'b0;
          tx_busy <= 1'b1;
          pst <= Transmit;
        end
        Transmit : begin 
          Tx <= data[i];
          i <= (i < 7 ? i + 1 : 0);
          if(i == 7) pst <= Stop; 
        end
        Stop : begin 
          tx_done <= 1'b1;
          tx_busy <= 1'b0;
          Tx <= 1'b1;
          pst <= Idle;
        end
        endcase
      end
    end
  end
endmodule
