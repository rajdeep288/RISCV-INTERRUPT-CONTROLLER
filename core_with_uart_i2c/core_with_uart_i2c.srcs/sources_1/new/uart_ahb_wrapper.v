`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/11/2022 09:42:13 AM
// Design Name: 
// Module Name: uart_ahb_wrapper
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


module uart_ahb_wrapper #(parameter DATA_SIZE=32, parameter ADDR_SIZE=32,
parameter real in_clk_freq_in_mhz=25,parameter baud_rate=230400) (HSEL,HCLK,HRESETn,HRESP,HREADYOUT,HREADYIN,HWDATA,HRDATA,HTRANS,HWRITE,HADDR,permission_to_run,o_uart_txd,i_uart_rxd
            ,o_uart_int
    );
    input HSEL; output o_uart_int; output HRESP;
   input  HCLK,HRESETn,HREADYIN; output HREADYOUT; input [DATA_SIZE-1:0]HWDATA;
   output [DATA_SIZE-1:0]HRDATA; input [1:0]HTRANS; input HWRITE; input [ADDR_SIZE-1:0]HADDR; 
   input [2:0]permission_to_run; 
   output o_uart_txd; input i_uart_rxd; 
    
    
  wire [ADDR_SIZE-1:0]haddr_out;  wire [DATA_SIZE-1:0]hwdata_out; wire [DATA_SIZE-1:0]hrdata_in;  
wire in_write_operation_done,in_read_data_stable,write_stable,hwrite_out,o_wb_ack,out_read_addr_stable,i_wb_we,i_wb_stb; 
 
    
    
//ahb_mem_with_read #(parameter data_size = 32, parameter addr_size=32, parameter permission_cmd_size=3, parameter fifo_depth=8,
//parameter out_data_size=32, parameter out_addr_size = 32, parameter ahb_controller_state_size=2, parameter delay_clk_cycle_for_write_wait=16, 
//parameter  delay_clk_cycle_for_read_wait=16, parameter delay_reg_bit_length=4, parameter delay_clk_cycle_for_error_response_ack = 16/*8*/ ) (
ahb_mem_with_read u_ahb_mem_with_read (.hresp(HRESP),
.hresetn(HRESETn), .hreadyout(HREADYOUT), .hreadyin(HREADYIN),.hwdata(HWDATA),.hrdata(HRDATA),.hclk(HCLK),
.htrans(HTRANS),.hsel(HSEL),.hwrite(HWRITE),.haddr(HADDR),.permission_to_run(permission_to_run),
.in_write_operation_done(in_write_operation_done),
.write_stable(write_stable),.haddr_out(haddr_out),.hwdata_out(hwdata_out),.hwrite_out(hwrite_out),.out_ahb_controller_state(),
.in_read_data_stable(in_read_data_stable),.out_read_addr_stable(out_read_addr_stable),.hrdata_in(hrdata_in) );




assign in_write_operation_done = hwrite_out & write_stable & o_wb_ack;
assign in_read_data_stable = (! hwrite_out) & out_read_addr_stable & o_wb_ack;
assign i_wb_we = hwrite_out; 
assign i_wb_stb = hwrite_out ? write_stable : out_read_addr_stable; 


//uart  #(
//parameter WB_DWIDTH  = 32,
//parameter WB_SWIDTH  = 4
//)(
uart #(.in_clk_freq(in_clk_freq_in_mhz),.AMBER_UART_BAUD(baud_rate)) u_uart ( 
/*input*/                       .i_clk(HCLK),

/*input       [31:0]*/          .i_wb_adr(haddr_out),
/*input       [WB_SWIDTH-1:0]*/ .i_wb_sel(),        //unused_keshav
/*input*/                       .i_wb_we(i_wb_we),
/*output      [WB_DWIDTH-1:0]*/ .o_wb_dat(hrdata_in),
/*input       [WB_DWIDTH-1:0]*/ .i_wb_dat(hwdata_out),
/*input*/                       .i_wb_cyc(),        //unused_keshav
/*input*/                       .i_wb_stb(i_wb_stb),
/*output*/                      .o_wb_ack(o_wb_ack),
/*output*/                      .o_wb_err(),        //unused_keshav

/*output*/                      .o_uart_int(o_uart_int),          //keshav_it_is_an_output_so_we_are_not_sampling_it_rigth_now

/*input*/                       .i_uart_cts_n(1'b0),   // Clear To Send
/*output*/                      .o_uart_txd(o_uart_txd),     // Transmit data
/*output*/                      .o_uart_rts_n(),   // Request to Send
/*input*/                       .i_uart_rxd(i_uart_rxd)      // Receive data

);


      
                        
    
    
endmodule
