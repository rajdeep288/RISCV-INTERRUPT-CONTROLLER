`timescale 1ns / 1ps
module UART_SRV(
    input wire clk, //OK
    input wire resetb, //OK

    input  wire             wready, //OK
    output wire             wvalid, //OK
    input  wire     [31: 0] waddr,  //OK
    input  wire     [31: 0] wdata,  //OK
    input  wire     [ 3: 0] wstrb,  //OK

    input  wire             rready, //OK
    output wire             rvalid, //OK
    input  wire     [31: 0] raddr,  //OK
    output wire             rresp,  //OK
    output wire     [31: 0] rdata,  //OK
    output wire             uart_interrupt,   //OK

    output wire            o_uart_txd, // TX not used in this module
    input  wire            i_uart_rxd  // RX not used in this module;
);

    wire hsel;
    wire [31:0] haddr;
    wire [31:0] hwdata;
    wire        hwrite;
    wire [1:0]  htrans;
    reg         hreadyin;
    wire        hreadyout;
    wire [31:0] hrdata;
    wire       hresp_n;
    reg         READYOUT_PREV;
    reg         rready_delayed;
    reg         rready_delay;
    reg         hreadyout_prev;
    reg         wready_delay;
    reg         wready_delayed;
 reg [1:0] state;
 localparam IDLE = 2'b00, READ = 2'b01, WRITE = 2'b10;

//assign hreadyin = rready || wready;

    // Control FSM
    always @(posedge clk or negedge resetb) begin
        if (!resetb) state <= IDLE;
        else case (state)
            IDLE: begin
                    if (wready) state <= WRITE;        // Write has priority
                    else if (rready) state <= READ;
                    end     
            // WRITE: if (hready) state <= IDLE;
            // READ:  if (hready) state <= IDLE;
            WRITE:begin 
            if (wvalid && wready) state <= IDLE;
            else state <= IDLE; 
            end
                
            READ:begin
              if (rvalid && rready_delay) state <= IDLE;
              end
            default: state <= IDLE; // Default case to handle unexpected states
        endcase
    end


 
     assign hsel = ((state == WRITE && waddr[31:28] == 4'ha) ||
               (state == READ  && raddr[31:28] == 4'ha)); // Select the UART address range (0xA0000000 to 0xAFFFFFFF)
               
    assign htrans = (state != IDLE) ? 2'b10 : 2'b00; // NONSEQ when active
    assign rresp = ~hresp_n; // Invert the response signal
    assign haddr = (state == WRITE) ? waddr :
               (state == READ)  ? raddr : 32'h0;
    assign hwdata = wdata;
    assign rdata  = hrdata;
    assign hwrite = (state == WRITE);
    assign rvalid = hreadyout & ~hreadyout_prev & rready;
    assign wvalid = hreadyout & ~hreadyout_prev & wready;
  // assign wvalid = hreadyout & wready;

    always @(posedge clk or negedge resetb )begin
        if(wready) hreadyin <= wready & ~wready_delayed;
        else if(rready) hreadyin <= rready & ~rready_delayed;
        else hreadyin <= 1'b0;
    end
    


    always @(posedge clk or negedge resetb) begin
        if(!resetb)
            hreadyout_prev <= 1'b0;           
        else hreadyout_prev <= hreadyout;
    end
    
    always @(posedge clk or negedge resetb)begin
    wready_delayed <= wready;
    end
    
    
    always @(posedge clk or negedge resetb)begin
    wready_delay <= wready_delayed;
    end
    
    
    always @(posedge clk or negedge resetb)begin
    rready_delayed <= rready;
    end
    
    
    always @(posedge clk or negedge resetb)begin
    rready_delay <= rready_delayed;
    end
      
    



uart_ahb_wrapper #(
    .DATA_SIZE(32),
    .ADDR_SIZE(32),
    .in_clk_freq_in_mhz(25),
    .baud_rate(230400)
) u_uart_ahb_wrapper (
    .HSEL(hsel),
    .HCLK(clk),
    .HRESETn(resetb),
    .HRESP(hresp_n),
    .HREADYOUT(hreadyout),
    .HREADYIN(hreadyin),
    .HWDATA(hwdata),
    .HRDATA(hrdata),
    .HTRANS(htrans),
    .HWRITE(hwrite),
    .HADDR(haddr),
    .permission_to_run(3'b001), 
    .o_uart_txd(o_uart_txd), // TX not used in this module
    .i_uart_rxd(i_uart_rxd), // RX not used in this module
    .o_uart_int(uart_interrupt)  // Interrupt not used in this module
);

endmodule