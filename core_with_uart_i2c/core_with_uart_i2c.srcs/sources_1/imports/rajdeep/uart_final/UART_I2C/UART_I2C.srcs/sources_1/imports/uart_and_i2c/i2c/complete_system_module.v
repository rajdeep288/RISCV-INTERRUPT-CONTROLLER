`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.04.2022 16:40:04
// Design Name: 
// Module Name: complete_system_module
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
 

module complete_system_module #(parameter data_size=32, parameter addr_size=32, parameter ahb_mem_perm_cmd_size=3, parameter fifo_depth=32,
parameter ahb_mem_ahb_controller_state_size=2, parameter ahb_mem_delay_clk_cycle_for_write_wait=6,
parameter ahb_mem_delay_clk_cycle_for_read_wait=6, parameter ahb_mem_delay_reg_bit_length=4, 
parameter ahb_mem_delay_clk_cycle_for_error_response_ack=8,
parameter in_clk_freq=50000000, parameter i2c_bus_freq=400000)( 
input HRESETn,
output HREADYOUT,
output HRESP,
input HREADYIN,
input [data_size-1:0]HWDATA,
output [data_size-1:0]HRDATA,
input HCLK,
input [1:0]HTRANS,
input HSEL,HWRITE,
input [addr_size-1:0]HADDR,
output sda,
output scl,
output i2c_interrupt

 );
                //keshav_we_need_to_define_one_register_that_tells_that_is_all_write_locations_are_filled_or_not
 
  wire ahb_mem_in_write_operation_done; wire ahb_mem_out_write_stable;
 wire [addr_size-1:0]ahb_mem_haddr_out; wire [data_size-1:0]ahb_mem_hwdata_out;
 wire ahb_mem_hwrite_out; wire ahb_mem_in_read_data_stable; wire ahb_mem_out_read_addr_stable;
 wire [data_size-1:0]ahb_mem_hrdata_in;

 
 
// ahb_mem #(parameter data_size = 32, parameter addr_size=32, parameter permission_cmd_size=3, parameter fifo_depth=8,
//parameter out_data_size=32, parameter out_addr_size = 32, parameter ahb_controller_state_size=2, parameter delay_clk_cycle_for_write_wait=6, 
//parameter  delay_clk_cycle_for_read_wait=6, parameter delay_reg_bit_length=4, parameter delay_clk_cycle_for_error_response_ack = 8 ) 
ahb_mem_with_read u_ahb_mem_with_read(
//ahb_mem u_ahb_mem(
.hresetn(HRESETn), .hreadyout(HREADYOUT),.hresp(HRESP), .hreadyin(HREADYIN),.hwdata(HWDATA),.hrdata(HRDATA),.hclk(HCLK),
.htrans(HTRANS),.hsel(HSEL),.hwrite(HWRITE),.haddr(HADDR),.permission_to_run(3'b001),
.in_write_operation_done(ahb_mem_in_write_operation_done),
.write_stable(ahb_mem_out_write_stable),.haddr_out(ahb_mem_haddr_out),
.hwdata_out(ahb_mem_hwdata_out),.hwrite_out(ahb_mem_hwrite_out),
.out_ahb_controller_state(),
.in_read_data_stable(ahb_mem_in_read_data_stable),
.out_read_addr_stable(ahb_mem_out_read_addr_stable),
.hrdata_in(ahb_mem_hrdata_in) );
 
 wire ahb_talk_out_i2c_resetn; wire ahb_talk_out_i2c_enable; 
 (* mark_debug = "true", keep = "true" *) wire [6:0]ahb_talk_out_i2c_addr; 
 (* mark_debug = "true", keep = "true" *) wire ahb_talk_out_i2c_rwb; 
 (* mark_debug = "true", keep = "true" *) wire [7:0]ahb_talk_out_i2c_data_wr;
 //wire [6:0]ahb_talk_out_i2c_addr; 
 //wire ahb_talk_out_i2c_rwb;
 //wire [7:0]ahb_talk_out_i2c_data_wr;
 wire ahb_talk_in_i2c_busy;
 
  wire [3:0]ahb_talk_out_no_of_operations_left; wire ahb_talk_i2c_in_i2c_ack_error;
 
 
// ahb_talk_i2c#(parameter addr_size=32, parameter data_size=32, parameter fifo_depth=8, 
//parameter no_of_clk_cycle_wait_for_ahb_access=50, parameter higher_clk_freq = 50000000, parameter i2c_clk_freq = 40000,
//parameter count_for_i2c_reset=6, parameter wait_state_after_idle=3)
ahb_talk_i2c_notepad_3 #(
//ahb_talk_i2c_notepad_2 #(
.addr_size(32), .data_size(32), .fifo_depth(32), 
.no_of_clk_cycle_wait_for_ahb_access(50), .higher_clk_freq(in_clk_freq), .i2c_clk_freq(i2c_bus_freq),
.count_for_i2c_reset(6), .wait_state_after_idle(1)) u_ahb_talk_i2c_notepad_2(
//ahb_talk_i2c_with_read_with_interrupt_with_pointer_notepad u_ahb_talk_i2c_with_read_with_interrupt_with_pointer_notepad(
//ahb_talk_i2c_with_read_with_interrupt u_ahb_talk_i2c_with_read_with_interrupt(
//ahb_talk_i2c_with_read u_ahb_talk_i2c_with_read(
//ahb_talk_i2c u_ahb_talk_i2c(
.i2c_interrupt(i2c_interrupt),
.in_hclk(HCLK),.in_hresetn(HRESETn),
.out_write_operation_done(ahb_mem_in_write_operation_done),
.in_write_stable(ahb_mem_out_write_stable),
.in_haddr(ahb_mem_haddr_out),.in_hwdata(ahb_mem_hwdata_out),.in_hwrite(ahb_mem_hwrite_out),
.out_read_data_stable(ahb_mem_in_read_data_stable),.in_read_addr_stable(ahb_mem_out_read_addr_stable),
.out_hrdata(ahb_mem_hrdata_in),
.in_permission_state(),
.out_no_of_operations_left(ahb_talk_out_no_of_operations_left),
.out_i2c_enable(ahb_talk_out_i2c_enable),
.out_i2c_resetn(ahb_talk_out_i2c_resetn),
.out_i2c_addr(ahb_talk_out_i2c_addr),
.out_i2c_rwb(ahb_talk_out_i2c_rwb),
.out_i2c_data_wr(ahb_talk_out_i2c_data_wr),
.in_i2c_busy(ahb_talk_in_i2c_busy),
.in_i2c_data_rd(),
.in_i2c_ack_error(ahb_talk_i2c_in_i2c_ack_error) );
 
//    input_clk : INTEGER := 50_000_000; --input clock speed from user logic in Hz
//    bus_clk   : INTEGER := 400_000);   --speed the i2c bus (scl) will run at in Hz
 
 i2c_master #(.input_clk(in_clk_freq),.bus_clk(i2c_bus_freq)) u_i2c_master(
 .clk(HCLK),
 .reset_n(ahb_talk_out_i2c_resetn),
 .ena(ahb_talk_out_i2c_enable),
 .addr(ahb_talk_out_i2c_addr),
 .rw(ahb_talk_out_i2c_rwb),
 .data_wr(ahb_talk_out_i2c_data_wr),
 .busy(ahb_talk_in_i2c_busy),
 .data_rd(),
 .ack_error(ahb_talk_i2c_in_i2c_ack_error),
 .sda(sda),
 .scl(scl) 
 );
 
 


 
 
 
endmodule
