`timescale 1ns / 1ps

module top_uart_srv32 (
    input  wire        clk,
    input  wire        rst,

    // Custom protocol interface (to be driven by TB)
    input  wire        dmem_wvalid,
    input  wire [31:0] dmem_waddr,
    input  wire [31:0] dmem_wdata,
    output wire        dmem_wready,

    input  wire        dmem_rvalid,
    input  wire [31:0] dmem_raddr,
    output wire [31:0] dmem_rdata,
    output wire        dmem_rready,

    // UART physical I/O
    input  wire        i_uart_rxd,
    output wire        o_uart_txd,
    output wire        o_uart_int
);

    // Internal AHB-Lite bus signals
    wire        HSEL;
    wire        HWRITE;
    wire [1:0]  HTRANS;
    wire [2:0]  HSIZE;
    wire [31:0] HADDR;
    wire [31:0] HWDATA;
    wire [31:0] HRDATA;
    wire        HREADYOUT;
    wire        HRESP;
    wire        HREADYIN;

    // === main wrapper instantiation ===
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
        .HSIZE        (HSIZE),
        .HADDR        (HADDR),
        .HWDATA       (HWDATA),
        .HRDATA       (HRDATA),
        .HREADYOUT    (HREADYOUT),
        .HRESP        (HRESP),
        .HREADYIN     (HREADYIN)
    );

    // === UART AHB Wrapper instantiation ===
    uart_ahb_wrapper #(
        .in_clk_freq_in_mhz(25),
        .baud_rate(230400)
    ) uart_wrapper (
        .HSEL              (HSEL),
        .HCLK              (clk),
        .HRESETn           (~rst),
        .HRESP             (HRESP),
        .HREADYOUT         (HREADYOUT),
        .HREADYIN          (HREADYIN),
        .HWDATA            (HWDATA),
        .HRDATA            (HRDATA),
        .HTRANS            (HTRANS),
        .HWRITE            (HWRITE),
        .HADDR             (HADDR),
        .permission_to_run (3'b001),
        .o_uart_txd        (o_uart_txd),
        .i_uart_rxd        (i_uart_rxd),
        .o_uart_int        (o_uart_int)
    );

endmodule
