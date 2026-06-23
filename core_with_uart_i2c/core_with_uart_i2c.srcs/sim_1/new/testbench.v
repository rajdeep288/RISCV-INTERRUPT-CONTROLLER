`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 28.06.2025 18:13:36
// Design Name: 
// Module Name: testbench
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module testbench();  
    reg clk;
    reg resetb;

    reg stall;
  //  wire exception;
//    reg interrupt;
    wire imem_ready;
    reg  imem_valid;
    wire [31:0] imem_addr;
    reg  imem_rresp;
    wire  [31:0] imem_rdata;

    wire dmem_wready;
    reg  dmem_wvalid;
    wire [31:0] dmem_waddr;
    wire [31:0] dmem_wdata;
    wire [3:0]  dmem_wstrb;

    wire dmem_rready;
    reg  dmem_rvalid;
    wire [31:0] dmem_raddr;
    reg  dmem_rresp;
    reg  [31:0] dmem_rdata;
    //wire [31:0] ex_irq;
    reg [31:0] instr_mem [0:1024];
    reg i_uart_rxd;
    wire o_uart_txd;
    wire sda;
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

   
//    initial begin
//        resetb = 0;
//        stall = 0;
//        interrupt = 0;
       
//        imem_valid = 1;
//        imem_rresp = 1;
//    // Load instructions
//instr_mem[0] = 32'h00800113; // li x2, 8 (addi x2, x0, 8)
//instr_mem[1] = 32'h30012073; // csrs mstatus, x2

////instr_mem[2] = 32'h70001113; // li x2, 0x800 (addi x2, x0, 0x800)
//instr_mem[2] = 32'h08000193;  // li x3, 0x800 → ADDI x3, x0, 0x800
//instr_mem[3] = 32'h3041a073;  // csrrs mie, x3 → CSRRS x0, 0x304, x3



//        dmem_wvalid = 0;
//        dmem_rvalid = 0;
//        dmem_rresp = 1;
//        dmem_rdata = 32'h00000000;
//     imem_rdata =32'b0;
//        #20;
//        resetb = 1;
////        imem_rdata = instr_mem[0];
////        #50 imem_rdata = instr_mem[1];
////       #50 imem_rdata = instr_mem[2];
////   #50 imem_rdata = instr_mem[3];
////       #50 imem_rdata = 32'h00300e13;  
////       #50 imem_rdata = 32'h346e1073;//mintstatus
//////       #50 imem_rdata = 32'h00a00193;      
//////       #50 imem_rdata = 32'h006102b3;
////         #50 imem_rdata=  32'h 900002b7;
////        #50 imem_rdata=    32'h 01428293;
////        #50 imem_rdata=    32'h 00100313;
////         #50 imem_rdata=   32'h 0062a023;
//#50 imem_rdata=   32'h900002b7;
//#50 imem_rdata=   32'h00828293;
//#10 imem_rdata=   32'h00800313;
//#50 imem_rdata=   32'h0062a023;

//        #100 
//        interrupt =1 ;
        
//        #200;
//        $finish;
//    end
    initial begin
        $readmemh("ex.hex", instr_mem);
    end
//reg [31:0] imem_rdata_;
  assign imem_rdata = instr_mem[imem_addr >> 2];


 
    // DUT instantiation
    top uut (
        .clk(clk),
        .resetb(resetb),

        .stall(stall),
//        .exception(exception),
//        .interrupt(interrupt),

        .imem_ready(imem_ready),
        .imem_valid(imem_valid),
        .imem_addr(imem_addr),
        .imem_rresp(imem_rresp),
        .imem_rdata(imem_rdata),

        .dmem_wready(dmem_wready),
        .dmem_wvalid(dmem_wvalid),
        .dmem_waddr(dmem_waddr),
        .dmem_wdata(dmem_wdata),
        .dmem_wstrb(dmem_wstrb),

        .dmem_rready(dmem_rready),
        .dmem_rvalid(dmem_rvalid),
        .dmem_raddr(dmem_raddr),
        .dmem_rresp(dmem_rresp),
        .dmem_rdata(dmem_rdata),
        .o_uart_txd(o_uart_txd),
        .i_uart_rxd(i_uart_rxd),
        .sda(sda)
//        .ex_irq(ex_irq) // external interrupt to clic module 

        
    );
    initial begin
 

        // Initial values
        resetb = 0;
        stall = 0;
    

        imem_valid = 1;
        imem_rresp = 1;

        dmem_wvalid = 1;
        dmem_rvalid = 0;
        dmem_rresp  = 1;
       i_uart_rxd =1;
//imem_rdata_ =32'h00200013;
        #20;
       resetb = 1;
        dmem_wvalid=1;
          dmem_rvalid = 1;
          
////        imem_rdata_ = 32'h00400393;
////        #10
////        imem_rdata_ = 32'ha0000337;
////        #10 
////         imem_rdata_ = 32'h00732023;
////        #10 
        
#150
@(posedge clk) 
//     //   imem_rdata_ =32'h00200013;
    // Simulate incoming serial data
 uart_rx_send_byte(8'h55);
 #50
  uart_rx_send_byte(8'h33);
  #50
   uart_rx_send_byte(8'h44);
    #50
  uart_rx_send_byte(8'h33);
  #50
   uart_rx_send_byte(8'h44);
    #50
  uart_rx_send_byte(8'h33);
  #50
   uart_rx_send_byte(8'h44);
    #50
  uart_rx_send_byte(8'h33);
  #50
   uart_rx_send_byte(8'h44);
//        // Wait for internal logic to process RX
//        #1800;
//      dmem_wvalid = 0;
//     dmem_rvalid = 1;    
// //      repeat(10) @(posedge clk);
   
//        @(posedge clk);
//    // imem_rdata_ = 32'h00032383;
//        #10 
////    dmem_raddr  = 32'h0000_0000; // 
        #100000
        $finish;
        
      end  
        
            // === RX Line Serial Send Task ===
    task uart_rx_send_byte(input [7:0] data);
        integer i;
        begin
            // Start bit
            i_uart_rxd = 0;
            #200; 

            // Data bits (LSB first)
            for (i = 0; i < 8; i = i + 1) begin
                i_uart_rxd = data[i];
                repeat (30) @(posedge clk);
            end
            #100
            // Stop bit
            i_uart_rxd = 1;
            repeat (30) @(posedge clk);

          
        end
    endtask



    




endmodule
