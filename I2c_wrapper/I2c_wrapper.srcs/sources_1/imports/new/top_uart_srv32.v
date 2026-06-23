module top_uart_srv32 #(
    parameter data_size = 32,
    parameter addr_size = 32
)(
    // Custom protocol interface (e.g., RISC-V core)
    input  wire                  clk,
    input  wire                  rst,
    output  wire                  dmem_wvalid,
    input  wire [addr_size-1:0]  dmem_waddr,
    input  wire [data_size-1:0]  dmem_wdata,
    input wire                  dmem_wready,
    output wire                  dmem_rvalid,
    input  wire [addr_size-1:0]  dmem_raddr,
    output wire [data_size-1:0]  dmem_rdata,
    input  wire                  dmem_rready,

    // I2C physical interface
    output wire                  sda,
    output wire                  scl,
    output wire                  i2c_interrupt
);

    // AHB-Lite bus signals (internal wires)
    wire                  HRESETn;
    wire                  HREADYOUT;
    wire                  HRESP;
    wire                  HREADYIN;
    wire [data_size-1:0]  HWDATA;
    wire [data_size-1:0]  HRDATA;
    wire                  HCLK;
    wire [1:0]            HTRANS;
    wire                  HSEL;
    wire                  HWRITE;
    wire [addr_size-1:0]  HADDR;

    // Instantiate the AHB-to-I2C wrapper (adapter)
    uart_srv32_wrapper adapter (
        .clk          (clk),
        .rst          (rst),
        .dmem_wvalid  (dmem_wvalid),
        .dmem_waddr   (dmem_waddr),
        .dmem_wdata   (dmem_wdata),
        .dmem_wready  (dmem_wready),
        .dmem_rvalid  (dmem_rvalid),
        .dmem_raddr   (dmem_raddr),
        .dmem_rdata   (dmem_rdata),
        .dmem_rready  (dmem_rready),
        .HSEL         (HSEL),
        .HWRITE       (HWRITE),
        .HTRANS       (HTRANS),
        .HSIZE        (),         // Connect as needed or leave unconnected if not used
        .HADDR        (HADDR),
        .HWDATA       (HWDATA),
        .HRDATA       (HRDATA),
        .HREADYOUT    (HREADYOUT),
        .HRESP        (HRESP),
        .HREADYIN     (HREADYIN)
    );

    // Instantiate the complete I2C system module
    complete_system_module u_complete_system_module (
        .HRESETn      (HRESETn),
        .HREADYOUT    (HREADYOUT),
        .HRESP        (HRESP),
        .HREADYIN     (HREADYIN),
        .HWDATA       (HWDATA),
        .HRDATA       (HRDATA),
        .HCLK         (clk),        // Use the same clock as the adapter
        .HTRANS       (HTRANS),
        .HSEL         (HSEL),
        .HWRITE       (HWRITE),
        .HADDR        (HADDR),
        .sda          (sda),
        .scl          (scl),
        .i2c_interrupt(i2c_interrupt)
    );

    // Generate HRESETn from rst (active low)
    assign HRESETn = ~rst;

endmodule