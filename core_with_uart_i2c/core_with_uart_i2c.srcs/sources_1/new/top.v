// Copyright © 2020 Kuoping Hsu
// Three pipeline stage RV32IM RISCV processor
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights 
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

// ============================================================
// RISC-V top module
// ============================================================
module top #(
    parameter RV32M = 1,
    parameter RV32E = 0,
    parameter RV32B = 0,
    parameter RV32C = 0,
    parameter NUM_INTERRUPTS=32
)(
    input                   clk,
    input                   resetb,

    input                   stall,
    output                  exception,

    // interrupt
    input                   interrupt,

    // interface of instruction RAM
    output                  imem_ready,
    input                   imem_valid,
    output          [31: 0] imem_addr,
    input                   imem_rresp,
    input           [31: 0] imem_rdata,

    // interface of data RAM
    output                  dmem_wready,
    input                   dmem_wvalid,
    output          [31: 0] dmem_waddr,
    output          [31: 0] dmem_wdata,
    output          [ 3: 0] dmem_wstrb,

    output                  dmem_rready,
    input                   dmem_rvalid,
    output          [31: 0] dmem_raddr,
    input                   dmem_rresp,
    input           [31: 0] dmem_rdata,
    output o_uart_int,
    output o_uart_txd,
    input  i_uart_rxd,
    output sda
);

    `include                "opcode.vh"

    wire                    timer_irq;
    wire                    timer_en;

    wire                    twready;
    wire                    twvalid;
    wire            [31: 0] twaddr;
    wire            [31: 0] twdata;
    wire            [ 3: 0] twstrb;

    wire                    trready;
    wire                    trvalid;
    wire            [31: 0] traddr;
    wire                    trresp;
    wire            [31: 0] trdata;

    wire                    dwready;
    wire                    dwvalid;
    wire            [31: 0] dwaddr;
    wire            [31: 0] dwdata;
    wire            [ 3: 0] dwstrb;

    wire                    drready;
    wire                    drvalid;
    wire            [31: 0] draddr;
    wire                    drresp;
    wire            [31: 0] drdata;
    reg                [1:0]     data_sel;
    wire                    sw_irq;
    // added by me
    wire                    irq_valid;
    wire             [4:0]  irq_id;
    wire              [7:0] irq_level;
    wire                    clic_irq;
    wire                imem_valid_;
    wire                [31:0]   urdata;
    
   wire [NUM_INTERRUPTS-1:0] ex_irq;
   
   assign ex_irq[5] = o_uart_int;
        // Adapter and UART wrapper interface
    wire        HSEL;
    wire        HWRITE;
    wire [31:0] HADDR;
    wire [31:0] HWDATA;
    wire [ 1:0] HTRANS;
    wire [31:0] HRDATA;
    wire        HREADYOUT;
    wire        HRESP;
    wire        HREADYIN;
    wire        irq;
    wire        rready;
    wire        wready;
    wire [31:0] rdata;
    wire uwvalid;
    wire urvalid;
    wire iwvalid;
    wire irvalid;
    wire [31:0]irdata;
    wire urready;
    wire uwready;
    wire [3:0]MUX_SEL_VALID;
    wire urresp;
    //

   // assign dmem_wready      = dwready && (dwaddr[31:28] != CLINT_BASE);
   // assign dwvalid          = (dwaddr[31:28] == CLINT_BASE) ? twvalid : (dwaddr[31:28]== MMIO_BASE)?uwvalid: (dwaddr[31:28]== I2C_BASE)?iwvalid:dmem_wvalid;
    assign dmem_waddr       = dwaddr;
    assign dmem_wdata       = dwdata;
    assign dmem_wstrb       = dwstrb;

 //   assign dmem_rready      = drready && (draddr[31:28] != CLINT_BASE);
 //   assign drvalid          = (draddr[31:28] == CLINT_BASE) ? trvalid :(draddr[31:28] == MMIO_BASE) ?urvalid: (draddr[31:28] == I2C_BASE) ?irvalid:dmem_rvalid;
    assign dmem_raddr       = draddr;
 //   assign drresp           = 1'b1; // FIXME dmem_rresp;
  //  assign drdata           = (data_sel== 2'b00) ? irdata : (data_sel== 2'b01) ? urdata: dmem_rdata; // FIXME
   assign imem_valid_           = imem_ready ;

//always @(posedge clk or negedge resetb)
//begin
//    if (!resetb)
//        data_sel            <= 1'b0;
//    else
//        data_sel            <= (draddr[31:28] == I2C_BASE) ? 2'b00 : (draddr[31:28] == MMIO_BASE)?2'b01:2'b10;
//end


  srv32_decoder top_decoder(
.HWADDR(dwaddr),
.HRADDR(draddr), 
. HRREADY(drready),
 .HWREADY(dwready),
 . HRREADY_S0(dmem_rready), // GIVEN TO DATA MEMORY
   .HRREADY_S1(), // GIVEN TO INSTRUCTION MEMORY
  .HRREADY_S2(trready), // GIVEN TO CLIC
 . HRREADY_S3(urready), // GIVEN TO UART
 . HWREADY_S0(dmem_wready), // GIVEN TO DATA MEMORY
  .HWREADY_S1(), // GIVEN TO INSTRUCTIOn MEMORY
  .HWREADY_S2(twready), // GIVEN TO CLIC
 . HWREADY_S3(uwready), // GIVEN TO UART
  . MUX_SEL(MUX_SEL_VALID)
  );

 SRV32_MUX top_mux (
 .HCLK(clk),
.HRESETn(resetb),

 .MUX_SEL(MUX_SEL_VALID),
 .HREADY((drready|dwready)),
 
 
. HRVALID_S0(dmem_rvalid),
. HRVALID_S1(),
. HRVALID_S2(trvalid),
. HRVALID_S3(urvalid),
. HRVALID_NOMAP(1'b0),

. HWVALID_S0(dmem_wvalid),
. HWVALID_S1(),
. HWVALID_S2(twvalid),
. HWVALID_S3(uwvalid),
. HWVALID_NOMAP(1'b0),

 //READ DATA FROM ALL THE SLAVES  
 . HRDATA_S0(dmem_rdata),		
 . HRDATA_S1(32'b0),
 . HRDATA_S2(trdata),
 . HRDATA_S3(urdata),
 . HRDATA_NOMAP(32'b0),
 
  .HRESP_S0(dmem_rresp),
  .HRESP_S1(),
  .HRESP_S2(trresp),
  .HRESP_S3(urresp),
  .HRESP_NOMAP(1'b1),
  
  //MULTIPLEXED HREADY & HRDATA TO MASTER
 .HRVALID(drvalid),
  .HWVALID(dwvalid),
  .HRESP(drresp),
 .HRDATA(drdata)
 );
    riscv #(
        .RV32M (RV32M),
        .RV32E (RV32E),
        .RV32B (RV32B),
        .RV32C (RV32C)
    ) riscv (
        .clk                (clk),
        .resetb             (resetb),

        .stall              (stall),
        .exception          (exception),

//        .timer_irq          (timer_irq),
//        .sw_irq             (sw_irq),
//        .interrupt          (interrupt),
        .timer_en           (timer_en),
        .imem_ready         (imem_ready),
        .imem_valid         (imem_valid_),
        .imem_addr          (imem_addr),
        .imem_rresp         (imem_rresp),
        .imem_rdata         (imem_rdata),

        .dmem_wready        (dwready),
        .dmem_wvalid        (dwvalid),
        .dmem_waddr         (dwaddr),
        .dmem_wdata         (dwdata),
        .dmem_wstrb         (dwstrb),

        .dmem_rready        (drready),
        .dmem_rvalid        (drvalid),
        .dmem_raddr         (draddr),
        .dmem_rresp         (drresp),
        .dmem_rdata         (drdata),
        //
        .irq_valid(irq_valid),
        .irq_level(irq_level),
        .irq_id(irq_id),
        .clic_irq(clic_irq)
      
        //
    );

//     assign twready          = dwready ;// edited by me
      
  // assign twready          = dwready && (dwaddr[31:28] == CLINT_BASE);//actual
    assign twaddr           = dwaddr;
    assign twdata           = dwdata;
    assign twstrb           = dwstrb;

 //   assign trready          = drready && (draddr[31:28] == CLINT_BASE);
    assign traddr           = draddr;

    CLIC #(
        .RV32M (RV32M),
        .RV32E (RV32E),
        .RV32B (RV32B),
        .RV32C (RV32C),
        .NUM_INTERRUPTS(NUM_INTERRUPTS)
    ) clic(
        .clk                (clk),
        .resetb             (resetb),

        .wready             (twready),
        .wvalid             (twvalid),
        .waddr              (twaddr),
        .wdata              (twdata),
        .wstrb              (twstrb),
        .timer_en           (timer_en),
        .rready             (trready),
        .rvalid             (trvalid),
        .raddr              (traddr),
        .rresp              (trresp),
        .rdata              (trdata),

//        .timer_irq          (timer_irq),
//        .sw_irq             (sw_irq),
//        .ex_irq             (ex_irq)
        .irq_valid(irq_valid),
        .irq_id(irq_id),
        .irq_level(irq_level),
        .clic_irq(clic_irq),
        .ex_irq(ex_irq)
//        .sw_irq(sw_irq),
    );
//    uart_srv32_wrapper adapter (
//        .clk          (clk),
//        .rst          (~resetb),
//        .dmem_wvalid  (uwvalid),
//        .dmem_waddr   (dwaddr),
//        .dmem_wdata   (dwdata),
//        .dmem_wready  (dwready ),
//        .dmem_rvalid  (urvalid),
//        .dmem_raddr   (draddr),
//        .dmem_rdata   (drdata),
//        .dmem_rready  (drready),
//        .HSEL         (HSEL),
//        .HWRITE       (HWRITE),
//        .HTRANS       (HTRANS),
//        .HADDR        (HADDR),
//        .HWDATA       (HWDATA),
//        .HRDATA       (HRDATA),
//        .HREADYOUT    (HREADYOUT),
//        .HRESP        (HRESP),
//        .HREADYIN     (HREADYIN)
//    );

//  uart_ahb_wrapper #(
//        .in_clk_freq_in_mhz(25),
//        .baud_rate(230400)
//    ) uart_wrapper (
//        .HSEL              (HSEL),
//        .HCLK              (clk),
//        .HRESETn           (resetb),
//        .HRESP             (HRESP),
//        .HREADYOUT         (HREADYOUT),
//        .HREADYIN          (HREADYIN),
//        .HWDATA            (HWDATA),
//        .HRDATA            (HRDATA),
//        .HTRANS            (HTRANS),
//        .HWRITE            (HWRITE),
//        .HADDR             (HADDR),
//        .permission_to_run (3'b001),
//       .o_uart_txd        (o_uart_txd),
//        .i_uart_rxd        (i_uart_rxd),
//        .o_uart_int        (o_uart_int)
//    );
UART_SRV uart_srv_inst (
    .clk             (clk),
    .resetb          (resetb),

    .wready          (uwready),
    .wvalid          (uwvalid),
    .waddr           (dwaddr),
    .wdata           (dwdata),
    .wstrb           (dwstrb),

    .rready          (urready),
    .rvalid          (urvalid),
    .raddr           (draddr),
    .rresp           (urresp),
    .rdata           (urdata),

    .uart_interrupt  (o_uart_int),  
    .o_uart_txd      (o_uart_txd),          
    .i_uart_rxd      (i_uart_rxd)        
);


//// _i2c_____________________________________________________________________________________
//I2C_SRV i2c_srv_inst (
//    .clk             (clk),
//    .resetb          (resetb),

//    .wready          (dwready),
//    .wvalid          (iwvalid),
//    .waddr           (dwaddr),
//    .wdata           (dwdata),
//    .wstrb           (dwstrb),

//    .rready          (drready),
//    .rvalid          (irvalid),
//    .raddr           (draddr),
//    .rresp           (drresp),
//    .rdata           (irdata),

////    .i2c_interrupt   (ex_irq[6]),   // Connect to 7th external interrupt (adjust index as needed)
//    .sda             (sda),            // Not used here, leave unconnected or connect as needed
//    .scl             ()         // Not used here, tied low or connect if needed
//);



//////____________________________________________________________________________________
////I2C WRAPPER
//top_uart_srv32 i2c_srv_inst (
//    .clk             (clk),
//    .rst         (~resetb),

//    .dmem_wready          (dwready),
//    .dmem_wvalid          (iwvalid),
//    .dmem_waddr           (dwaddr),
//    .dmem_wdata           (dwdata),
////    .dmem_wstrb           (dwstrb),

//    .dmem_rready          (drready),
//    .dmem_rvalid          (irvalid),
//    .dmem_raddr           (draddr),
////    .dmem_rresp           (drresp),
//    .dmem_rdata           (irdata),

////    .i2c_interrupt   (ex_irq[6]),   // Connect to 7th external interrupt (adjust index as needed)
//    .sda             (sda)        
// //   .scl             ()         
//);



   
   

endmodule
