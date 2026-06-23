`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.04.2022 18:03:13
// Design Name: 
// Module Name: complete_system_module_tb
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


module complete_system_module_tb();
    
    
    reg tb_hresetn; wire tb_hreadyout; wire /*reg*/ tb_hreadyin; reg [31:0]tb_hwdata;
    wire [31:0]tb_hrdata; reg tb_hclk=1'b0; reg [1:0]tb_htrans; 
    reg tb_hsel; reg tb_hwrite; reg [31:0]tb_haddr;
    wire tb_sda;
    wire tb_scl; 
    
reg [1:0]idle=2'b00;  reg [1:0]busy=2'b01; reg [1:0]non_seq=2'b10; reg [1:0]seq=2'b11;     
reg tb_hready_old; 
assign tb_hreadyin = tb_hready_old; 
always @(negedge tb_hclk) begin
            tb_hready_old <= tb_hreadyout ;  
end 
    
 always begin #5; tb_hclk = ~ tb_hclk; end 
    
    
//complete_system_module #(parameter data_size=32, parameter addr_size=32, parameter ahb_mem_perm_cmd_size=3, parameter fifo_depth=8,
//parameter ahb_mem_ahb_controller_state_size=2, parameter ahb_mem_delay_clk_cycle_for_write_wait=6,
//parameter ahb_mem_delay_clk_cycle_for_read_wait=6, parameter ahb_mem_delay_reg_bit_length=4, 
//parameter ahb_mem_delay_clk_cycle_for_error_response_ack=8)(
complete_system_module u_complete_system_module(
/*input*/ .HRESETn(tb_hresetn),
/*output_input*/ .HREADYOUT(tb_hreadyout),
/*input*/ .HREADYIN(tb_hreadyin),
/*input [data_size-1:0]*/.HWDATA(tb_hwdata),
/*input [data_size-1:0]*/.HRDATA(tb_hrdata),
/*input*/ .HCLK(tb_hclk),
/*input [1:0]*/.HTRANS(tb_htrans),
/*input*/ .HSEL(tb_hsel),
/*input*/ .HWRITE(tb_hwrite),
/*input [addr_size-1:0]*/.HADDR(tb_haddr),
/*inout*/ .sda(tb_sda),
/*output*/.scl(tb_scl)

 );
    
   
   initial begin  tb_hwrite = 1'b1; 

repeat (5) begin 


tb_hresetn = 1'b1;#12; /*tb_hreadyin = 1'b0;*/  tb_haddr <= 32'h000000_04/*ff*/;  tb_hwdata = 32'h000000_ff;  #28; tb_hresetn = 1'b0; #134; tb_hresetn = 1'b1; #30; tb_hsel = 1'b0; #20; 
tb_hsel = 1'b1; #20; /*tb_hreadyin = 1'b1;*/ #20; /*tb_hwrite = 1'b0;*/ #20; 
tb_haddr <= 32'h000000_04; tb_hwrite = 1'b1; /*~tb_hwrite ;*/   tb_hsel = 1'b1; /*tb_hreadyin = 1'b1;*/ tb_htrans = non_seq; 
//tb_hrdata = ~ tb_hrdata;
//tb_hrdata_in = ~ tb_hrdata_in; 
#10; 
tb_hwdata = 32'h000000_44;
tb_haddr <= 32'h000000_08/*04*/;  //tb_permission_to_run = 3'b010;
#10; 
 tb_hwdata = 32'h000000_88; 
tb_haddr <= 32'h000000_0c/*04*/;// tb_htrans = idle;  //tb_permission_to_run = 3'b001; 
#10;
tb_hwdata = 32'h000000_cc; 
tb_haddr <= 32'h000000_14/*04*/;  
#10;
tb_hwdata = 32'h000000_14;
tb_haddr <= 32'h000000_18/*04*/;  tb_htrans = non_seq;
#10;
tb_hwdata = 32'h000000_18;
tb_haddr <= 32'h000000_1c/*04*/; tb_htrans = idle;   
#10;
tb_hwdata = 32'h000000_1c; 
tb_haddr <= 32'h000000_20/*04*/;  
#10;
tb_hwdata = 32'h000000_20; tb_hsel=1'b0;   repeat (20) begin @(posedge tb_hclk) ; end 
tb_haddr <= 32'h000000_24/*04*/;              //till_here_all_values_are_stored
#14;
tb_hwdata = 32'h000000_24;
tb_haddr <= 32'h000000_28/*04*/;
#10;
tb_hwdata = 32'h000000_28; tb_hsel=1'b1;
tb_haddr <= 32'h000000_2c/*04*/;              //here_we_deselct_the_slave i.e. hsel=1'b0 
#10;                        
tb_hwdata = 32'h000000_2c;
tb_haddr <= 32'h000000_30/*04*/; tb_hsel = 1'b1; 
#10;                         
tb_hwdata = 32'h000000_30;
tb_haddr <= 32'h000000_34/*04*/; tb_hsel = 1'b1;
#10;
tb_hwdata = 32'h000000_34; tb_htrans = idle; 
tb_haddr <= 32'h000000_38/*04*/;tb_hsel = 1'b1; 
#10;
tb_hwdata = 32'h000000_38;
tb_haddr <= 32'h000000_3c/*04*/;  tb_htrans = non_seq; 
#10;
tb_hwdata = 32'h000000_3c;
tb_haddr <= 32'h000000_40/*04*/;              //here_we_deselct_the_slave i.e. hsel=1'b0 
#10;                        tb_hsel = 1'b1; 
tb_hwdata = 32'h000000_40;
tb_haddr <= 32'h000000_44/*04*/;
#10;                        tb_hsel = 1'b1; 
tb_hwdata = 32'h000000_44;
tb_haddr <= 32'h000000_48/*04*/; tb_htrans = idle; 
#10;
tb_hwdata = 32'h000000_48; 
tb_haddr <= 32'h000000_4c/*04*/;
#10;
tb_hwdata = 32'h000000_4c; tb_hsel = 1'b0; 
tb_haddr <= 32'h000000_50/*04*/;
#10;
tb_htrans= non_seq;
tb_hwrite = 1'b0;
tb_haddr <= 32'h000000_1c/*04*/;
//tb_hwdata = 32'h000000_50; tb_hsel = 1'b0; 
//tb_haddr <= 32'h000000_54/*04*/;
//#10;
//tb_hwdata = 32'h000000_54; tb_hsel = 1'b0; 
//tb_haddr <= 32'h000000_58/*04*/;
//#10;
//tb_hwdata = 32'h000000_58; tb_hsel = 1'b0; 
//tb_haddr <= 32'h000000_5c/*04*/;
//#10;
//tb_hwdata = 32'h000000_5c; tb_hsel = 1'b0; 
//tb_haddr <= 32'h000000_60/*04*/;
//#10;
//tb_hwdata = 32'h000000_60; tb_hsel = 1'b0; 
//tb_haddr <= 32'h000000_64/*04*/;
//#10;
//tb_hwdata = 32'h000000_64; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_68/*04*/; 
//#10;
//tb_hwdata = 32'h000000_68; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_6c/*04*/;
//#10;
//tb_hwdata = 32'h000000_6c; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_70/*04*/;
//#10;
//tb_hwdata = 32'h000000_70; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_74/*04*/;
//#10;
//tb_hwdata = 32'h000000_74; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_78/*04*/;
//#10;
//tb_hwdata = 32'h000000_78; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_7c/*04*/;
//#10;
//tb_hwdata = 32'h000000_7c; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_80/*04*/;
//#10;
//tb_hwdata = 32'h000000_80; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_84/*04*/; tb_htrans = non_seq;
//#10;
//tb_hwdata = 32'h000000_84; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_88/*04*/;
//#10;
//tb_hwdata = 32'h000000_88; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_8c/*04*/;
//#10;
//tb_hwdata = 32'h000000_8c; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_90/*04*/;
//#10;
//tb_hwdata = 32'h000000_90; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_94/*04*/;
//#10;
//tb_hwdata = 32'h000000_94; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_98/*04*/;
//#10;
//tb_hwdata = 32'h000000_98; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_9c/*04*/;
//#10;
//tb_hwdata = 32'h000000_9c; tb_hsel = 1'b1; tb_htrans = idle; 
//tb_haddr <= 32'h000000_a0/*04*/;
//#30;
//tb_hwdata = 32'h000000_a0; tb_hsel = 1'b0;  repeat (51) begin @(posedge tb_hclk) ; end 
//tb_haddr <= 32'h000000_a4/*04*/;
//#14;
//tb_hwdata = 32'h000000_a4; tb_hsel = 1'b1;  tb_htrans = non_seq; 
//tb_haddr <= 32'h000000_a8/*04*/;
//#10;
//tb_hwdata = 32'h000000_a8; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_ac/*04*/;
//#10;
//tb_hwdata = 32'h000000_ac; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_b0/*04*/;
//#10;
//tb_hwdata = 32'h000000_b4; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_b8/*04*/;
//#10;
//tb_hwdata = 32'h000000_b8; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_bc/*04*/;
//#10;
//tb_hwdata = 32'h000000_bc; tb_hsel = 1'b1; 
//tb_haddr <= 32'h000000_c0/*04*/;


#20; 

#191660; 
end 

end 
   
   
   
   
    
    
endmodule
