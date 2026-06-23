`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.07.2025 11:15:05
// Design Name: 
// Module Name: uart_srv32_wrapper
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


`timescale 1ns / 1ps

module uart_srv32_wrapper (
    input         clk,
    input         rst,

    // Custom memory interface (srv32-style)
    output    reg     dmem_wvalid,
    input  [31:0] dmem_waddr,
    input  [31:0] dmem_wdata,
    input     dmem_wready,

    output   reg      dmem_rvalid,
    input  [31:0] dmem_raddr,
    output reg [31:0] dmem_rdata,
    input     dmem_rready,

    // AHB-Lite interface (to UART wrapper)
    output reg         HSEL,
    output wire        HCLK,
    output reg         HWRITE,
    output reg  [1:0]  HTRANS,
    output reg  [2:0]  HSIZE,
    output reg [31:0]  HADDR,
    output reg [31:0]  HWDATA,
    input      [31:0]  HRDATA,
    input              HREADYOUT,
    input              HRESP,
    output reg        HREADYIN
);
localparam  MMIO_BASE = 4'hA;
localparam  I2C_BASE = 4'hB;
    // AHB clock and always ready from master side
    assign HCLK     = clk;
//    assign HREADYIN = 1'b1;

    localparam IDLE   = 2'b00,
//               WRITE  = 2'b01,
//               READ   = 2'b10,
               WAIT   = 2'b11;

    reg [1:0] state;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            HSEL        <= 0;
            HWRITE      <= 0;
            HTRANS      <= 2'b00;
            HSIZE       <= 3'b010; // 32-bit access
            HADDR       <= 32'b0;
            HWDATA      <= 32'b0;
//            dmem_wready <= 0;
//            dmem_rready <= 0;
              dmem_wvalid<=0;
              dmem_rvalid<=0;
              
            dmem_rdata  <= 32'b0;
            state       <= IDLE;
        end else begin
            // default fallbacks
//          dmem_wvalid<=0;
//              dmem_rvalid<=0;
            case (state)
                    IDLE: begin
        // Write condition: dmem_wvalid and MMIO address
        if (dmem_wready && (dmem_waddr[31:28]== I2C_BASE)) begin
            HSEL       <= 1'b1;
            HWRITE     <= 1'b1;
            HTRANS     <= 2'b10; // NONSEQ
            HSIZE      <= 3'b010; // 32-bit word
            HADDR      <={1'b0,dmem_waddr[30:0]};
            HWDATA     <= dmem_wdata;
            state      <= WAIT;
            HREADYIN   <= 1'b1;// Assert during transaction
            dmem_wvalid<=0;
            
        end 
       
        else if (dmem_rready && (dmem_raddr[31:28]== I2C_BASE)) begin
            HSEL       <= 1'b1;
            HWRITE     <= 1'b0;
            HTRANS     <= 2'b10;
            HSIZE      <= 3'b010;
            HADDR      <= {4'b0,dmem_raddr[27:0]};
            state      <= WAIT;
            HREADYIN   <= 1'b1;
            dmem_rvalid<=0;
        end else begin
             state      <= IDLE;
          dmem_wvalid<=0;
              dmem_rvalid<=0;
            HREADYIN    <= 1'b0;
            HSEL        <= 1'b0;
        end
    end

                WAIT: begin
                
                        HREADYIN <= 1'b0;
                    if (HREADYOUT) begin
                        if (HWRITE) begin
                           dmem_wvalid<=1;
             
                        end else begin
 
                            dmem_rdata  <= HRDATA; 
                             dmem_rvalid<=1;
                        end
                        HSEL    <= 0;
                        HTRANS  <= 2'b00;
                        state   <= IDLE;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule

