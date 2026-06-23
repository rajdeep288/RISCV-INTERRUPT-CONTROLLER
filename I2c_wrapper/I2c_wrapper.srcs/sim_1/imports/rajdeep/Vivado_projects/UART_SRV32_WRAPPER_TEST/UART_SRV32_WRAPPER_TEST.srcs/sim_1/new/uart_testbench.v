`timescale 1ns / 1ps

module tb_top_uart;

    reg clk;
    reg rst;

    // Custom bus signals (like srv32)
    wire         dmem_wvalid;
    reg  [31:0] dmem_waddr;
    reg  [31:0] dmem_wdata;
    reg        dmem_wready;

    wire         dmem_rvalid;
    reg  [31:0] dmem_raddr;
    wire [31:0] dmem_rdata;
    reg        dmem_rready;

    // UART lines
    wire o_uart_txd;
    reg  i_uart_rxd;

    // Instantiate the top module
    top_uart_srv32 uut (
        .clk           (clk),
        .rst           (rst),
        .dmem_wvalid   (dmem_wvalid),
        .dmem_waddr    (dmem_waddr),
        .dmem_wdata    (dmem_wdata),
        .dmem_wready   (dmem_wready),
        .dmem_rvalid   (dmem_rvalid),
        .dmem_raddr    (dmem_raddr),
        .dmem_rdata    (dmem_rdata),
        .dmem_rready   (dmem_rready)
//        .o_uart_txd    (o_uart_txd),
//        .i_uart_rxd    (i_uart_rxd)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
      dmem_rready=0;
      dmem_wready=0;
        dmem_waddr  = 0;
        dmem_wdata  = 0;
        dmem_raddr  = 0;
        i_uart_rxd  = 1;

        // Reset
        #20;
        rst = 0;
        #20;
//             @(posedge clk);
//        dmem_wvalid = 1;
//        dmem_waddr  = 32'hA0000014;  // Base address mapped to TX FIFO
//        dmem_wdata  = 32'h00000030;  // ASCII 'A'

//        @(posedge clk);
//        dmem_wvalid = 0;
//        #20
//                 @(posedge clk);
//        dmem_wvalid = 1;
//        dmem_waddr  = 32'hA0000008;  // Base address mapped to TX FIFO
//        dmem_wdata  = 32'h00000010;  // ASCII 'A'

//        @(posedge clk);
//        dmem_wvalid = 0;

//#40
        // === Transmit a byte 0x41 ('A') to UART ===
        @(posedge clk);
        dmem_wready = 1;
        dmem_waddr  = 32'hA0000000;  // Base address mapped to TX FIFO
        dmem_wdata  = 32'h00000041;  // ASCII 'A'
#20
        @(posedge clk);
        dmem_wready = 0;
        #40
              @(posedge clk);
        dmem_wready = 1;
        dmem_waddr  = 32'hA0000014;  // Base address mapped to TX FIFO
        dmem_wdata  = 32'h00000055;  // ASCII 'A'
#20
        @(posedge clk);
        dmem_wready = 1;
        #40
         dmem_wready = 0;
          dmem_waddr  = 32'h0;
//              @(posedge clk);
//        dmem_wvalid = 1;
//        dmem_waddr  = 32'hA000000c;  // Base address mapped to TX FIFO
//        dmem_wdata  = 32'h00000055;  // ASCII 'A'
//#20
//        @(posedge clk);
//        dmem_wvalid = 0;
        
//        @(posedge clk);
//        dmem_wvalid = 1;
//        dmem_waddr  = 32'hA0000000;  // Base address mapped to TX FIFO
//        dmem_wdata  = 32'h00000042;  // ASCII 'A'

//        @(posedge clk);
//        dmem_wvalid = 0;
// #20
//        @(posedge clk);
//        dmem_wvalid = 1;
//        dmem_waddr  = 32'hA0000000;  // Base address mapped to TX FIFO
//        dmem_wdata  = 32'h00000044;  // ASCII 'A'

//        @(posedge clk);
//        dmem_wvalid = 0;
//        // Wait and observe serial TX
//        repeat (100) @(posedge clk);

//        // === Simulate Receive Byte: 0x55 ===
//        uart_rx_send_byte(8'h55);  // Simulate incoming serial data

//        // Wait for internal logic to process RX
//        #100;
//        uart_rx_send_byte(8'h58);
//        #100
//        uart_rx_send_byte(8'h54);
//        #200

//        // === Read RX FIFO ===
////        @(posedge clk);
////        dmem_rvalid = 1;
////        dmem_raddr  = 32'h90000004; // RX FIFO mapped here

////        @(posedge clk);
////        dmem_rvalid = 0;

////        repeat (10) @(posedge clk);
////////        $display("Read back: %h", dmem_rdata);
#53005
     @(posedge clk) dmem_rready = 1;  
    dmem_raddr  = 32'hA000_0000; // UART data register address
  
#220
dmem_rready = 0;  
dmem_wready = 1;
    dmem_raddr  = 32'hA000_0000;
    
    // 4. Wait for HREADYOUT to go high (transaction complete)
//  #10 dmem_rvalid = 1; 
//   repeat(10) @(posedge clk);
//     #10 dmem_rvalid = 1;  
//        @(posedge clk);
   
//    dmem_raddr  = 32'h0000_0000; // UART data register address
  

//    // 4. Wait for HREADYOUT to go high (transaction complete)
//  #10 dmem_rvalid = 1; 
//   repeat(10) @(posedge clk);
//     #10 dmem_rvalid = 1;  
//        @(posedge clk);
   
//    dmem_raddr  = 32'h0000_0000; // UART data register address
  

//    // 4. Wait for HREADYOUT to go high (transaction complete)
//  #10 dmem_rvalid = 1; 
   //repeat(100) @(posedge clk);
   #193945;
        $finish;
    end

//    // === RX Line Serial Send Task ===
//    task uart_rx_send_byte(input [7:0] data);
//        integer i;
//        begin
//            // Start bit
//            i_uart_rxd = 0;
//            #200;  // One bit duration at ~9600 baud with 10ns clk

//            // Data bits (LSB first)
//            for (i = 0; i < 8; i = i + 1) begin
//                i_uart_rxd = data[i];
//                repeat (30) @(posedge clk);
//            end

//            // Stop bit
//            i_uart_rxd = 1;
//            repeat (30) @(posedge clk);

//            // Idle
//            #(2000);
//        end
//    endtask

endmodule
