module RX(rx,dataout,buadcnt,rx_busy,rx_done,rx_error,rst_n,clk);
  input rx,rst_n,clk;
  input [7:0] buadcnt;
  output reg [7:0] dataout;
  output reg rx_done,rx_busy,rx_error;
  
  reg rx_idle,sam_pul,rst;
  reg [1:0] pst;
  reg [2:0] i;
  reg [7:0] count;
  reg [7:0] data;
  reg [7:0] value;
  localparam Idle = 2'b00, Start = 2'b01 ,Recieve = 2'b10, Stop = 2'b11;

  always @(posedge clk) begin  // Runs -> Data , dataout , pst , count , rx_busy , rx_done , rx_idle , rx_error , i , value
    
    if(!rst_n || rst) begin  // Reset everything before starting machine
      data <= 8'b0;
      dataout <= 8'b0;
      pst <= Idle;
      i <= 3'b0;
      rst <= 1'b0;
      count <= 8'b0;
      value <= 8'b0;
      rx_busy <= 1'b0;
      rx_done <= 1'b0;
      rx_idle <= 1'b0;
      rx_error <= 1'b0;
    end else begin
      
      count <= count + 1'b1;  //Internal clock for generating buad pulses

      if(count == value) begin  // Checking for half pulse and recording data
        count <= 8'h0;
      end

      if(!rx && !rx_busy) begin  // For starting recieving process rx_idle starts the fsm
        rx_idle <= 1'b1;  
      end

      //Initialise Sampling time -> Value half of original " buad pulse "
      if(pst == Start) value <= buadcnt / 2;
      else if (pst == Recieve || pst == Stop) value <= buadcnt;

      if(sam_pul) begin   // FSM run by Sam_pul (generated at middle of datapulse)
        case(pst)
          Idle : begin
            rst <= 1'b0;
            rx_done <= 1'b0;
            rx_busy <= 1'b0;
            if(rx_idle) begin
              pst <= Start;
            end
          end
          Start : begin
            rx_busy <= 1'b1;
            rx_idle <= 1'b0;
            if(!rx) pst <= Recieve;
            else pst <= Idle;
          end
          Recieve : begin
            data[i] <= rx;
            if(i < 7) i <= i + 1;
            else i <= 0;
            if(i == 7) pst <= Stop;
          end
          Stop : begin
            rx_done <= 1'b1;
            dataout <= data;
            rx_busy <= 1'b0;
            if(rx) pst <= Idle;
            else rst <= 1'b1;
          end
        endcase
      end
    end
  end

  always @(*) begin  // Runs ->  sam_pul 
    sam_pul = 1'b0;

    if(count == value) sam_pul = 1'b1;  // Generates the sam_pul on which FSM runs 
    else sam_pul = 1'b0;

  end
endmodule
