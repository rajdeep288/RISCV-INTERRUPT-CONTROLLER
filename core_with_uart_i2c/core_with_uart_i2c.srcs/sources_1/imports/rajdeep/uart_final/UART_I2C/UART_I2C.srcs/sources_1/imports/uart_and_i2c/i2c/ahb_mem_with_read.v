`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.03.2022 13:01:54
// Design Name: 
// Module Name: ahb_mem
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


module ahb_mem_with_read #(parameter data_size = 32, parameter addr_size=32, parameter permission_cmd_size=3, parameter fifo_depth=8,
parameter out_data_size=32, parameter out_addr_size = 32, parameter ahb_controller_state_size=2, parameter delay_clk_cycle_for_write_wait=16, 
parameter  delay_clk_cycle_for_read_wait=16, parameter delay_reg_bit_length=8, parameter delay_clk_cycle_for_error_response_ack = 16/*8*/ ) (
hresetn,hresp, hreadyout, hreadyin,hwdata,hrdata,hclk,htrans,hsel,hwrite,haddr,permission_to_run,
in_write_operation_done,
write_stable,haddr_out,hwdata_out,hwrite_out,out_ahb_controller_state,
in_read_data_stable,out_read_addr_stable,hrdata_in );

input in_write_operation_done; 
input hresetn;  output hreadyout;       //        input hresetn,hreadyout; 
input [data_size-1:0]hwdata; output reg [data_size-1:0]hrdata; output hresp;
input [addr_size-1:0]haddr; input hclk; input [1:0]htrans; input hsel;  input hreadyin; input hwrite; 
input [permission_cmd_size-1:0]permission_to_run; 
output reg write_stable; output reg [out_addr_size-1:0]haddr_out; output reg [out_data_size-1:0]hwdata_out; output reg hwrite_out; 
output [ahb_controller_state_size-1:0]out_ahb_controller_state; 

input [data_size-1:0]hrdata_in; input in_read_data_stable; output reg out_read_addr_stable;

localparam reg [permission_cmd_size-1:0]ahb_controller_can_run=3'b001;
localparam reg [permission_cmd_size-1:0]no_controller_should_run=3'b000;
localparam reg [permission_cmd_size-1:0]controller_internal_updation_state=3'b010; 

reg [1:0]tr_status_state;       reg [1:0]idle=2'b00; reg [1:0]busy=2'b01; reg [1:0]non_seq=2'b10; reg [1:0]seq=2'b11;    
reg [1:0]ahb_controller_state; 

reg [2:0]state_inside_ahb;      reg [2:0]error_state=3'b111; 
reg [2:0]idle_state=3'b000;     reg [2:0]write_data_receiving=3'b001;  reg [2:0]read_data_out=3'b010; 

reg hreadyout_r=1'b1; reg hresp_r=1'b0; 
assign hreadyout = hreadyout_r;         
assign hresp = hresp_r; 

reg [1:0]state_inside_read_tr; 
reg [1:0]addr_sent_out=2'b01;  reg [1:0]idle_for_read = 2'b00; 

reg [1:0]state_inside_write_tr;
reg [1:0]idle_for_write = 2'b00; reg [1:0]addr_sampled_out_w=2'b01; 

reg [1:0]state_inside_error_state; reg [1:0]idle_inside_error_state=2'b00;  reg [1:0]error_in_2nd_cycle=2'b01; reg [1:0]error_in_3rd_cycle=2'b10;  reg [1:0]error_in_4th_cycle=2'b11; 

reg [delay_reg_bit_length-1:0]count_for_wait_delay; 


reg [addr_size-1:0]sampled_addr; 
always @ (posedge hclk) begin 
                    if(hresetn == 1'b0) begin 
                            ahb_controller_state <= idle_state;  hreadyout_r <= 1'b1; hresp_r <= 1'b0; state_inside_ahb <= idle_state; write_stable <= 1'b0;
                            out_read_addr_stable <= 1'b0;  state_inside_read_tr <= idle_for_read; state_inside_error_state <= idle_inside_error_state; 
                            count_for_wait_delay <= 'd0; state_inside_write_tr <= idle_for_write;
                     end 
                    else begin 
                            case (permission_to_run) 
                                    no_controller_should_run  : begin 
                                                                    if((hreadyin == 1'b1) & (hsel == 1'b1) )  begin
                                                                            case(state_inside_ahb)  
                                                                                        idle_state : begin 
                                                                                                            case (htrans) 
                                                                                                                    idle : begin hreadyout_r <= 1'b1; hresp_r <= 1'b0; state_inside_ahb <= idle_state;
                                                                                                                                   count_for_wait_delay <= 'd0; 
                                                                                                                           end 
                                                                                                                 default : begin hreadyout_r <= 1'b1; 	//hreadyout_r <= 1'b0; 	//keshav_no_effect_just_to_suppress_timing_voilation
																																	state_inside_ahb <= error_state; 
                                                                                                                                    state_inside_error_state <= error_in_2nd_cycle; 
                                                                                                                                    write_stable <= 1'b0; out_read_addr_stable <= 1'b0;
                                                                                                                               //keshav_review_here
                                                                                                                                //how_will_we-get_into_error_state
                                                                                                                           end 
                                                                                                            endcase
                                                                                                     end 
                                                                                     error_state   :  begin write_stable <= 1'b0; out_read_addr_stable <= 1'b0;
                                                                                     
                                                                                                                    case (state_inside_error_state) 
                                                                                                                           idle_inside_error_state : begin  state_inside_error_state <= error_in_2nd_cycle; 
                                                                                                                                                     end 
                                                                                                                                error_in_2nd_cycle : begin 
                                                                                                                                                            hresp_r <= 1'b1; 
                                                                                                                                                            hreadyout_r <= 1'b0;
                                                                                                                                                            state_inside_error_state <= error_in_3rd_cycle;
                                                                                                                                                            state_inside_ahb <= error_state;
                                                                                                                                                      end
                                                                                                                               error_in_3rd_cycle  : begin 
                                                                                                                                                            hreadyout_r <= 1'b1; 
                                                                                                                                                            state_inside_error_state <= error_in_4th_cycle;
                                                                                                                                                            state_inside_ahb <= error_state;
                                                                                                                                                            count_for_wait_delay <= 'd0;  $display("flag_19,time=%0d",$time);
                                                                                                                                                     end 
                                                                                                                               error_in_4th_cycle  : begin  if(hreadyin == 1'b1) begin  $display("flag_18,time=%0d",$time);
                                                                                                                                                                if(count_for_wait_delay < (delay_clk_cycle_for_error_response_ack -1) ) begin 
                                                                                                                                                                            count_for_wait_delay <= count_for_wait_delay + 1; $display("flag_17,time=%0d",$time);
                                                                                                                                                                    case (htrans) 
                                                                                                                                                                                   idle  : begin $display("flag_16,time=%0d",$time);
                                                                                                                                                                                               state_inside_ahb <= idle_state; 
                                                                                                                                                                                               hreadyout_r <= 1'b1; hresp_r <= 1'b0;
                                                                                                                                                                                               state_inside_error_state <= idle; 
                                                                                                                                                                                               count_for_wait_delay <= 'd0; 
                                                                                                                                                                                          end
                                                                                                                                                                                 default  : begin  $display("flag_15,time=%0d",$time);
                                                                                                                                                                                                state_inside_error_state <= error_in_4th_cycle; 
                                                                                                                                                                                                state_inside_ahb <= error_state; 
                                                                                                                                                                                                 hresp_r <= 1'b1;
                                                                                                                                                                                             end
                                                                                                                                                                    endcase
                                                                                                                                                                 end
                                                                                                                                                                 else begin $display("flag_14,time=%0d",$time);
                                                                                                                                                                            count_for_wait_delay <= count_for_wait_delay + 1;
                                                                                                                                                                            state_inside_ahb <= idle_state; 
                                                                                                                                                                            hreadyout_r <= 1'b1;
                                                                                                                                                                            hresp_r <= 1'b0; 
                                                                                                                                                                 end
                                                                                                                                                                 
                                                                                                            
                                                                                                                                                            end
                                                                                                                                                     end 
                                                                                                                    endcase
                                                                                                     end                                                                                       
                                                                                    //  error_state : begin 
                                                                                    //                        case (htrans) 
                                                                                    //                                idle  : begin 
                                                                                    //                                            hreadyout_r <= 1'b1; hresp_r <= 1'b0;
                                                                                    //                                        end
                                                                                    //                             default  : begin 
                                                                                    //                                            hreadyout_r <= 1'b0; hresp_r <= 1'b1;
                                                                                    //                                        end
                                                                                    //                        endcase
                                                                                    //                 end
                                                                                        default   : begin 
                                                                                                            case (htrans) 
                                                                                                                    idle : begin hreadyout_r <= 1'b1; hresp_r <= 1'b0; state_inside_ahb <= idle_state;
                                                                                                                           end 
                                                                                                                 default : begin hreadyout_r <= 1'b1; //hreadyout_r <= 1'b0; 	//keshav_no_effect_just_to_suppress_timing_voilation
																																state_inside_ahb <= error_state; 
                                                                                                                                state_inside_error_state <= error_in_2nd_cycle;
                                                                                                                               //keshav_review_here
                                                                                                                                //how_will_we-get_into_error_state
                                                                                                                           end 
                                                                                                            endcase
                                                                                                     end 
                                                                                      
                                                                                      
                                                                         endcase
                                                                    end
                                                                    else begin hreadyout_r <= 1'b1; state_inside_ahb <= idle_state;
                                                                                 ahb_controller_state <= idle_state;   
                                                                                 hresp_r <= 1'b0;  write_stable <= 1'b0;
                                                                                out_read_addr_stable <= 1'b0;  state_inside_read_tr <= idle_for_read; 
                                                                                state_inside_error_state <= idle_inside_error_state;
                                                                                count_for_wait_delay <= 'd0; 
                                                                    
                                                                     
                                                                    end 
                                                                  end 
                           controller_internal_updation_state : begin       //keshav_it_needs-to_be_filled
                                                                            ahb_controller_state <= idle_state;  
                                                                            if(hsel == 1'b1) begin 
                                                                                     hreadyout_r <= 1'b0;   hresp_r <= 1'b1;  
                                                                            end 
                                                                            else begin 
                                                                                    hreadyout_r <= 1'b1; hresp_r <= 1'b0;  
                                                                            end  
                                                                            state_inside_ahb <= idle_state; write_stable <= 1'b0;
                                                                            out_read_addr_stable <= 1'b0;  state_inside_read_tr <= idle_for_read; 
                                                                            state_inside_error_state <= idle_inside_error_state; 
                                                                            count_for_wait_delay <= 'd0; state_inside_write_tr <= idle_for_write;
                                                                end 
                                    ahb_controller_can_run    : begin 
                                                                        case(state_inside_ahb) 
                                                                                      idle_state  : begin   write_stable <= 1'b0; out_read_addr_stable <= 1'b0; count_for_wait_delay <= 'd0; 
                                                                                                             
                                                                                                        if((hsel == 1'b1) /*& (hreadyin == 1'b1)*/) begin
                                                                                                            
                                                                                                                    case (htrans) 
                                                                                                                            idle : begin 
                                                                                                                                        hreadyout_r <= 1'b1; state_inside_ahb <= idle_state; hresp_r <= 1'b0; 
                                                                                                                                        count_for_wait_delay <= 'd0;  
                                                                                                                                    end
                                                                                                                        non_seq  : begin 
                                                                                                                                        if(hreadyin == 1'b1) begin 
                                                                                                                                        if(hwrite == 1'b1) begin 
                                                                                                                                                    sampled_addr <= haddr; 
                                                                                                                                                    //hreadyout_r <= 1'b1; 
                                                                                                                                                    state_inside_write_tr <= addr_sampled_out_w;  hreadyout_r <= 1'b0; 
                                                                                                                                                    state_inside_ahb <= write_data_receiving;
                                                                                                                                         end 
                                                                                                                                         else begin 
                                                                                                                                                    sampled_addr <= haddr; hreadyout_r <= 1'b0; //hreadyout_r <= 1'b1;
                                                                                                                                                    state_inside_ahb <= read_data_out;
                                                                                                                                         end
                                                                                                                                         end 
                                                                                                                                    end
                                                                                                                        default  : begin 
                                                                                                                                        hreadyout_r <= 1'b0;
                                                                                                                                        state_inside_ahb <= error_state; 
                                                                                                                                        state_inside_error_state <= error_in_2nd_cycle;
                                                                                                                                        //count_for_wait_delay <= 'd0; 
                                                                                                                                        //keshav_it_needs_to_be_updated_here
                                                                                                                                    end
                                                                                                                     endcase
                                                                                                         end 
                                                                                                         else begin 
                                                                                                                    ahb_controller_state <= idle_state;  hreadyout_r <= 1'b1; hresp_r <= 1'b0; 
                                                                                                                    state_inside_ahb <= idle_state; write_stable <= 1'b0;
                                                                                                                    out_read_addr_stable <= 1'b0;  state_inside_read_tr <= idle_for_read; 
                                                                                                                    state_inside_error_state <= idle_inside_error_state; 
                                                                                                                    count_for_wait_delay <= 'd0; 
                                                                                                                    
                                                                                                                    //hreadyout_r <= 1'b1; hresp_r <= 1'b0; 
                                                                                                         end
                                                                                                    end  
                                                                                     error_state   :  begin write_stable <= 1'b0; out_read_addr_stable <= 1'b0;
                                                                                     
                                                                                                                    case (state_inside_error_state) 
                                                                                                                           idle_inside_error_state : begin  state_inside_error_state <= error_in_2nd_cycle; 
                                                                                                                                                            //count_for_wait_delay <= 'd0; 
                                                                                                                                                            //updation_required
                                                                                                                                                             
                                                                                                                                                     end 
                                                                                                                                error_in_2nd_cycle : begin 
                                                                                                                                                            hresp_r <= 1'b1; 
                                                                                                                                                            hreadyout_r <= 1'b0;
                                                                                                                                                            state_inside_error_state <= error_in_3rd_cycle;
                                                                                                                                                            state_inside_ahb <= error_state;
                                                                                                                                                            
                                                                                                                                                      end
                                                                                                                               error_in_3rd_cycle  : begin 
                                                                                                                                                            hreadyout_r <= 1'b1; 
                                                                                                                                                            state_inside_error_state <= error_in_4th_cycle;
                                                                                                                                                            state_inside_ahb <= error_state; 
                                                                                                                                                            count_for_wait_delay <= 'd0; $display("flag_13,time=%0d",$time);
                                                                                                                                                     end 
                                                                                                                               error_in_4th_cycle  : begin  if(hreadyin == 1'b1) begin  $display("flag_12,time=%0d",$time);
                                                                                                                                                                    if(count_for_wait_delay < (delay_clk_cycle_for_error_response_ack -1) ) begin 
                                                                                                                                                                            count_for_wait_delay <= count_for_wait_delay + 1;   $display("flag_11,time=%0d",$time);  
                                                                                                                                                                            case (htrans) 
                                                                                                                                                                                         idle  : begin $display("flag_10,time=%0d",$time);
                                                                                                                                                                                                     state_inside_ahb <= idle_state; 
                                                                                                                                                                                                     hreadyout_r <= 1'b1; hresp_r <= 1'b0;
                                                                                                                                                                                                    state_inside_error_state <= idle;
                                                                                                                                                                                                       count_for_wait_delay <= 'd0;  
                                                                                                                                                                                                  end
                                                                                                                                                                                       default  : begin $display("flag_9,time=%0d",$time);
                                                                                                                                                                                                     state_inside_error_state <= error_in_4th_cycle; 
                                                                                                                                                                                                     state_inside_ahb <= error_state; 
                                                                                                                                                                                                       hresp_r <= 1'b1;
                                                                                                                                                                                                   end
                                                                                                                                                                              endcase
                                                                                                                                                                      end 
                                                                                                                                                                      else begin $display("flag_8,time=%0d",$time);
                                                                                                                                                                            count_for_wait_delay <= count_for_wait_delay + 1;
                                                                                                                                                                            state_inside_ahb <= idle_state; 
                                                                                                                                                                            hreadyout_r <= 1'b1;
                                                                                                                                                                            hresp_r <= 1'b0; 
                                                                                                                                                                      end 
                                                                                                            
                                                                                                                                                            end
                                                                                                                                                     end 
                                                                                                                    endcase
                                                                                                     end 
                                                                             write_data_receiving  :  begin 
                                                                                                         if(hsel == 1'b1) begin 
                                                                                                          if(hreadyin == 1'b1) begin  
                                                                                                            case (htrans)                   //here_it_is_correctely_sampling
                                                                                                                      idle : begin 
                                                                                                                                 //haddr_out <= sampled_addr;
                                                                                                                                 //hwrite_out <= 1'b1;
                                                                                                                                 //hwdata_out <= hwdata;
                                                                                                                                 //write_stable <= 1'b1;
                                                                                                                                 hreadyout_r <= 1'b1;
                                                                                                                                 hresp_r <= 1'b0; 
                                                                                                                                 state_inside_ahb <= idle_state; 
                                                                                                                                 count_for_wait_delay <= 'd0; 
                                                                                                                             end 
                                                                                                                   non_seq : begin 
                                                                                                                                if(hwrite == 1'b1) begin
                                                                                                                                        //haddr_out <= sampled_addr;
                                                                                                                                        //hwrite_out <= 1'b1;
                                                                                                                                        //hwdata_out <= hwdata;
                                                                                                                                        //write_stable <= 1'b1;
                                                                                                                                        sampled_addr <= haddr; 
                                                                                                                                        //hreadyout_r <= 1'b1;
                                                                                                                                        state_inside_write_tr <= addr_sampled_out_w;  hreadyout_r <= 1'b0;
                                                                                                                                        hresp_r <= 1'b0; 
                                                                                                                                        state_inside_ahb <= write_data_receiving;
                                                                                                                                 end
                                                                                                                                 else begin  
                                                                                                                                        //haddr_out <= sampled_addr;
                                                                                                                                        //hwrite_out <= 1'b1;
                                                                                                                                        //hwdata_out <= hwdata;
                                                                                                                                        //write_stable <= 1'b1;
                                                                                                                                        sampled_addr <= haddr; 
                                                                                                                                        state_inside_ahb <= read_data_out;
                                                                                                                                        state_inside_read_tr <= idle_for_read; 
                                                                                                                                        hreadyout_r <= 1'b0;
                                                                                                                                        hresp_r <= 1'b0; 
                                                                                                                                 end
                                                                                                                              end
                                                                                                                     seq   :  begin 
                                                                                                                                  if(hwrite == 1'b1) begin
                                                                                                                                        //haddr_out <= sampled_addr;
                                                                                                                                        //hwrite_out <= 1'b1;
                                                                                                                                        //hwdata_out <= hwdata;
                                                                                                                                        //write_stable <= 1'b1;
                                                                                                                                        sampled_addr <= haddr; 
                                                                                                                                        //hreadyout_r <= 1'b1;
                                                                                                                                        state_inside_write_tr <= addr_sampled_out_w;  hreadyout_r <= 1'b0;
                                                                                                                                        hresp_r <= 1'b0; 
                                                                                                                                        state_inside_ahb <= write_data_receiving;
                                                                                                                                 end
                                                                                                                                 else begin   
                                                                                                                                        hreadyout_r <= 1'b0;
                                                                                                                                        state_inside_ahb <= error_state;
                                                                                                                                        state_inside_error_state <= error_in_2nd_cycle;
                                                                                                                                 end
                                                                                                                               end 
                                                                                                                     busy  : begin 
                                                                                                                                   if(sampled_addr == haddr) begin 
                                                                                                                                            if(hwrite == 1'b1) begin
                                                                                                                                                    state_inside_ahb <= write_data_receiving;
                                                                                                                                            end
                                                                                                                                            else begin 
                                                                                                                                                    hreadyout_r <= 1'b0;
                                                                                                                                                    state_inside_ahb <= error_state;
                                                                                                                                                    state_inside_error_state <= error_in_2nd_cycle;
                                                                                                                                            end 
                                                                                                                                   end
                                                                                                                                   else begin 
                                                                                                                                      if(hwrite == 1'b1) begin
                                                                                                                                            //haddr_out <= sampled_addr;
                                                                                                                                            //hwrite_out <= 1'b1;
                                                                                                                                            //hwdata_out <= hwdata;
                                                                                                                                            //write_stable <= 1'b1;
                                                                                                                                            sampled_addr <= haddr; 
                                                                                                                                            hreadyout_r <= 1'b1;
                                                                                                                                            hresp_r <= 1'b0; 
                                                                                                                                            state_inside_ahb <= write_data_receiving;
                                                                                                                                      end
                                                                                                                                      else begin
                                                                                                                                            hreadyout_r <= 1'b0; 
                                                                                                                                            state_inside_ahb <= error_state;
                                                                                                                                            state_inside_error_state <= error_in_2nd_cycle; 
                                                                                                                                      end 
                                                                                                                                   end 
                                                                                                                               end
                                                                                                                    endcase
                                                                                                                   end      //hreadyin_if_end
                                                                                                                   
                                                                                                                   if(hreadyin == 1'b0) begin       //keshav_this_is_the_state_when_next_transfer_is_also_initiated_with_this_slave
                                                                                                                                                    case (state_inside_write_tr) 
                                                                                                                                                                idle_for_write :  begin 
                                                                                                                                                                                        state_inside_write_tr <= addr_sampled_out_w; 
                                                                                                                                                                                        state_inside_ahb <= write_data_receiving;
                                                                                                                                                                                        count_for_wait_delay <= 'd0; 
                                                                                                                                                                                  end
                                                                                                                                                                                        
                                                                                                                                                           addr_sampled_out_w  :  begin 
                                                                                                                                                                                        if (count_for_wait_delay == 'd0) begin 
                                                                                                                                                                                                    hwdata_out <= hwdata; 
                                                                                                                                                                                                    hwrite_out <= 1'b1;
                                                                                                                                                                                                    write_stable <= 1'b1; 
                                                                                                                                                                                                    haddr_out <= sampled_addr; 
                                                                                                                                                                                                    state_inside_write_tr <= addr_sampled_out_w;
                                                                                                                                                                                                    state_inside_ahb <= write_data_receiving;
                                                                                                                                                                                                    count_for_wait_delay <= count_for_wait_delay + 1;  
                                                                                                                                                                                         end 
                                                                                                                                                                                         else begin if((in_write_operation_done == 1'b1) | 
                                                                                                                                                                                                      (count_for_wait_delay < delay_clk_cycle_for_write_wait) )  begin 
                                                                                                                                                                                                                            if(in_write_operation_done == 1'b1) begin 
                                                                                                                                                                                                                                                hreadyout_r <= 1'b1; 
                                                                                                                                                                                                                                                state_inside_write_tr <= idle_for_write;
                                                                                                                                                                                                                                                write_stable <= 1'b0; 
                                                                                                                                                                                                                                                //state_inside_ahb <= write_data_receiving;
                                                                                                                                                                                                                                                state_inside_ahb <= idle_state; //after_performing_one_write_op_we_change_state_to_idle
                                                                                                                                                                                                                                                //keshav_we_are_commenting_above_line_and_adding_the_above_one
                                                                                                                                                                                                                                                //keshav_here_we_are_facing_a_problem_then_still_we_remain_in_write_data_receiving_stage
                                                                                                                                                                                                                                                //and_still_we_test_for_next_time_even_if_hsel_is_low_which_is_bad
                                                                                                                                                                                                                                                //next_transaction_should_be_sampled_only_when_hsel_is_high_for_that_slave
                                                                                                                                                                                                                                                count_for_wait_delay <= 'd0; 
                                                                                                                                                                                                                             end 
                                                                                                                                                                                                                             else begin if(count_for_wait_delay == (delay_clk_cycle_for_write_wait-1 )) begin 
                                                                                                                                                                                                                                                 hreadyout_r <= 1'b0; 
                                                                                                                                                                                                                                                 state_inside_ahb <= error_state;
                                                                                                                                                                                                                                                 state_inside_error_state <= error_in_2nd_cycle;
                                                                                                                                                                                                                                                 write_stable <= 1'b0; 
                                                                                                                                                                                                                                                 count_for_wait_delay <= count_for_wait_delay +1; 
                                                                                                                                                                                                                                         end  
                                                                                                                                                                                                                                         else begin 
                                                                                                                                                                                                                                                  count_for_wait_delay <= count_for_wait_delay + 1; 
                                                                                                                                                                                                                                          end
                                                                                                                                                                                                                             end
                                                                                                                                                                                                      end  
                                                                                                                                                                                        end 
                                                                                                                                                                                   end 
                                                                                                                                                      endcase
                                                                                                                                     end 
                                                                                                                           //end
                                                                                                                   
                                                                                                                   
                                                                                                               end //hsel_if_end    ;keshav_as_hsel_will_also_be_ow_if_master_issues_tr_only_once_exp1
                                                                                                                   else begin  
                                                                                                                                    if(hreadyin == 1'b0) begin 
                                                                                                                                                    case (state_inside_write_tr) 
                                                                                                                                                                idle_for_write :  begin 
                                                                                                                                                                                        state_inside_write_tr <= addr_sampled_out_w; 
                                                                                                                                                                                        state_inside_ahb <= write_data_receiving;
                                                                                                                                                                                        count_for_wait_delay <= 'd0; 
                                                                                                                                                                                  end
                                                                                                                                                                                        
                                                                                                                                                           addr_sampled_out_w  :  begin 
                                                                                                                                                                                        if (count_for_wait_delay == 'd0) begin 
                                                                                                                                                                                                    hwdata_out <= hwdata; 
                                                                                                                                                                                                    hwrite_out <= 1'b1;
                                                                                                                                                                                                    write_stable <= 1'b1; 
                                                                                                                                                                                                    haddr_out <= sampled_addr; 
                                                                                                                                                                                                    state_inside_write_tr <= addr_sampled_out_w;
                                                                                                                                                                                                    state_inside_ahb <= write_data_receiving;
                                                                                                                                                                                                    count_for_wait_delay <= count_for_wait_delay + 1;  
                                                                                                                                                                                         end 
                                                                                                                                                                                         else begin if((in_write_operation_done == 1'b1) | 
                                                                                                                                                                                                      (count_for_wait_delay < delay_clk_cycle_for_write_wait) )  begin 
                                                                                                                                                                                                                            if(in_write_operation_done == 1'b1) begin 
                                                                                                                                                                                                                                                hreadyout_r <= 1'b1; 
                                                                                                                                                                                                                                                state_inside_write_tr <= idle_for_write;
                                                                                                                                                                                                                                                write_stable <= 1'b0; 
                                                                                                                                                                                                                                                //state_inside_ahb <= write_data_receiving;
                                                                                                                                                                                                                                                state_inside_ahb <= idle_state; //after_performing_one_write_op_we_change_state_to_idle
                                                                                                                                                                                                                                                //keshav_we_are_commenting_above_line_and_adding_the_above_one
                                                                                                                                                                                                                                                //keshav_here_we_are_facing_a_problem_then_still_we_remain_in_write_data_receiving_stage
                                                                                                                                                                                                                                                //and_still_we_test_for_next_time_even_if_hsel_is_low_which_is_bad
                                                                                                                                                                                                                                                //next_transaction_should_be_sampled_only_when_hsel_is_high_for_that_slave
                                                                                                                                                                                                                                                count_for_wait_delay <= 'd0; 
                                                                                                                                                                                                                             end 
                                                                                                                                                                                                                             else begin if(count_for_wait_delay == (delay_clk_cycle_for_write_wait-1 )) begin 
                                                                                                                                                                                                                                                 hreadyout_r <= 1'b0; 
                                                                                                                                                                                                                                                 state_inside_ahb <= error_state;
                                                                                                                                                                                                                                                 state_inside_error_state <= error_in_2nd_cycle;
                                                                                                                                                                                                                                                 write_stable <= 1'b0; 
                                                                                                                                                                                                                                                 count_for_wait_delay <= count_for_wait_delay +1; 
                                                                                                                                                                                                                                         end  
                                                                                                                                                                                                                                         else begin 
                                                                                                                                                                                                                                                  count_for_wait_delay <= count_for_wait_delay + 1; 
                                                                                                                                                                                                                                          end
                                                                                                                                                                                                                             end
                                                                                                                                                                                                      end  
                                                                                                                                                                                        end 
                                                                                                                                                                                   end 
                                                                                                                                                      endcase
                                                                                                                                     end 
                                                                                                                           end  
                                                                                                                                                                                                                                               
                                                                                                                                                                                                                                                   
                                                                                                                                                                                                         
                                                                                                                                                                                        
                                                                                                                            //state_inside_ahb <= write_data_receiving;
                                                                                                                  
                                                                                                                //keshav_exp1_begin    
//                                                                                                                end     //hsel_if_end 
                                                                                                                
                                                                                                                
//                                                                                                                else begin     //if_hsel_is_made_low_btw_any_tr_don't
//                                                                                                                                    //show_any_error_no_one_will_read
//                                                                                                                                    //simply_jump_your_satate_to_idle
//                                                                                                                                //hreadyout_r <= 1'b0; 
//                                                                                                                                //state_inside_ahb <= error_state;
//                                                                                                                                hreadyout_r <= 1'b1; 
//                                                                                                                                state_inside_ahb <= idle_state; 
//                                                                                                                                write_stable <= 1'b0; 
//                                                                                                                                state_inside_write_tr <= idle_for_write;
//                                                                                                               end 

                                                                                                               //keshav_exp1_end 

                                                                                                           end  //case_statement_end
                                                                                    read_data_out   : begin write_stable <= 1'b0; 
                                                                                                                if(hsel == 1'b1) begin
                                                                                                                        if(hreadyin == 1'b1 ) begin 
                                                                                                                                case(htrans) 
                                                                                                                                            idle : begin 
                                                                                                                                                            state_inside_ahb <= idle; 
                                                                                                                                                            count_for_wait_delay <= 'd0; 
                                                                                                                                                   end
                                                                                                                                          busy   : begin 
                                                                                                                                                            state_inside_ahb <= read_data_out; 
                                                                                                                                                            hreadyout_r <= 1'b1; 
                                                                                                                                                            hresp_r <= 1'b0;
                                                                                                                                                   end 
                                                                                                                                         non_seq : begin 
                                                                                                                                                            if(hwrite == 1'b1) begin 
                                                                                                                                                                        sampled_addr <= haddr; 
                                                                                                                                                                        //hreadyout_r <= 1'b1; 
                                                                                                                                                                        hresp_r <= 1'b0; 
                                                                                                                                                                        state_inside_ahb <= write_data_receiving;
                                                                                                                                                                        state_inside_write_tr <= idle_for_write;  hreadyout_r <= 1'b0;
                                                                                                                                                                        out_read_addr_stable <= 1'b0; 
                                                                                                                                                            end 
                                                                                                                                                            else begin 
                                                                                                                                                                        if(hwrite == 1'b0) begin
                                                                                                                                                                                        sampled_addr <= haddr;
                                                                                                                                                                                        haddr_out <= haddr;
                                                                                                                                                                                        hreadyout_r <= 1'b0;    
                                                                                                                                                                                        hwrite_out <= 1'b0;
                                                                                                                                                                                        out_read_addr_stable <= 1'b1; 
                                                                                                                                                                                        state_inside_read_tr <= addr_sent_out;
                                                                                                                                                                                        state_inside_ahb <= read_data_out; 
                                                                                                                                                                         end 
                                                                                                                                                            end 
                                                                                                                                                    end  
                                                                                                                                          seq   :  begin  
                                                                                                                                                            if(hwrite == 1'b0) begin
                                                                                                                                                                            sampled_addr <= haddr;
                                                                                                                                                                            haddr_out <= haddr;
                                                                                                                                                                            hreadyout_r <= 1'b0; 
                                                                                                                                                                            hwrite_out <= 1'b0;
                                                                                                                                                                            out_read_addr_stable <= 1'b1; 
                                                                                                                                                                            state_inside_read_tr <= addr_sent_out;
                                                                                                                                                                            state_inside_ahb <= read_data_out; 
                                                                                                                                                            end 
                                                                                                                                                            else begin      //2nd_sequential_transaction_changed_from_read_to_write
                                                                                                                                                                    hreadyout_r <= 1'b0;
                                                                                                                                                                    state_inside_ahb <= error_state; 
                                                                                                                                                                    state_inside_error_state <= error_in_2nd_cycle;
                                                                                                                                                                    out_read_addr_stable <= 1'b0; 
                                                                                                                                                             end 
                                                                                                                                                     end 
                                                                                                                                          
                                                                                                                                
                                                                                                                                endcase
                                                                                                                         end 
                                                                                                                        else begin if(hreadyin == 1'b0) begin 
                                                                                                                        
                                                                                                                         
                                                                                                                                                case(state_inside_read_tr)
                                                                                                                                                         idle_for_read : begin 
                                                                                                                                                                           hreadyout_r <= 1'b0; 
                                                                                                                                                                           haddr_out <= sampled_addr;
                                                                                                                                                                            hwrite_out <= 1'b0; 
                                                                                                                                                                           //in_read_data_stable,
                                                                                                                                                                           out_read_addr_stable <= 1'b1; 
                                                                                                                                                                           state_inside_read_tr <= addr_sent_out;
                                                                                                                                                                           state_inside_ahb <= read_data_out; 
                                                                                                                                                                           count_for_wait_delay <= 'd0;
                                                                                                                                                                         end 
                                                                                                                                                        addr_sent_out   : begin 
                                                                                                                                                                                if(count_for_wait_delay < (delay_clk_cycle_for_read_wait-1)) begin 
                                                                                                                                                                                        if(in_read_data_stable == 1'b1) begin 
                                                                                                                                                                                            hreadyout_r <= 1'b1;
                                                                                                                                                                                            hrdata <= hrdata_in; 
                                                                                                                                                                                            out_read_addr_stable <= 1'b0; 
                                                                                                                                                                                            state_inside_read_tr <= idle_for_read;
                                                                                                                                                                                            //state_inside_ahb <= read_data_out; 
                                                                                                                                                                                            state_inside_ahb <= idle_state; 
                                                                                                                                                                                            //keshav_we_commented_one_line_above_and_add_the_above_one
                                                                                                                                                                                            //here_also_we_can't_initiate_next_read_transaction_till_we_are_not_told
                                                                                                                                                                                            //like_our_hsel_should_be_high_before_initiating_next_read_transaction
                                                                                                                                                                        
                                                                                                                                                                                        end
                                                                                                                                                                                        else begin 
                                                                                                                                                                                            count_for_wait_delay <= count_for_wait_delay + 1; 
                                                                                                                                                                                            hreadyout_r <= 1'b0; 
                                                                                                                                                                                            state_inside_read_tr <= addr_sent_out; 
                                                                                                                                                                                        end 
                                                                                                                                                                                end  
                                                                                                                                                                                else begin 
                                                                                                                                                                                            hreadyout_r <= 1'b0; 
                                                                                                                                                                                            state_inside_read_tr <= idle_for_read; 
                                                                                                                                                                                            state_inside_ahb <= error_state;
                                                                                                                                                                                            state_inside_error_state <= error_in_2nd_cycle;
                                                                                                                                                                                            out_read_addr_stable <= 1'b0;
                                                                                                                                                                                            count_for_wait_delay <= count_for_wait_delay + 1;
                                                                                                                                                                                end  
                                                                                                                                                                           end 
                                                                                                                                                 endcase
                                                                                                                                      end 
                                                                                                                         end    
                                                                                                                                    
                                                                                                                                    
                                                                                                                                
                                                                                                      end 
                                                                                                   else begin  if(hsel == 1'b0) begin       //keshav_hsel_will_be_low_as_up_now_will_address_any_other_device
                                                                                                                                            //but_we_can't_initiate_new_read_tranaction_once_it_is_completed
                                                                                                   
                                                                                                                                if(hreadyin == 1'b0) begin 
                                                                                                                        
                                                                                                                         
                                                                                                                                                case(state_inside_read_tr)
                                                                                                                                                         idle_for_read : begin 
                                                                                                                                                                           hreadyout_r <= 1'b0; 
                                                                                                                                                                           haddr_out <= sampled_addr;
                                                                                                                                                                            hwrite_out <= 1'b0; 
                                                                                                                                                                           //in_read_data_stable,
                                                                                                                                                                           out_read_addr_stable <= 1'b1; 
                                                                                                                                                                           state_inside_read_tr <= addr_sent_out;
                                                                                                                                                                           state_inside_ahb <= read_data_out; 
                                                                                                                                                                           count_for_wait_delay <= 'd0;
                                                                                                                                                                         end 
                                                                                                                                                        addr_sent_out   : begin 
                                                                                                                                                                                if(count_for_wait_delay < (delay_clk_cycle_for_read_wait-1)) begin 
                                                                                                                                                                                        if(in_read_data_stable == 1'b1) begin 
                                                                                                                                                                                            hreadyout_r <= 1'b1;
                                                                                                                                                                                            hrdata <= hrdata_in; 
                                                                                                                                                                                            out_read_addr_stable <= 1'b0; 
                                                                                                                                                                                            state_inside_read_tr <= idle_for_read;
                                                                                                                                                                                           // state_inside_ahb <= read_data_out; 
                                                                                                                                                                                            state_inside_ahb <= idle_state; 
                                                                                                                                                                                            //keshav_we_commented_one_line_above_and_add_the_above_one
                                                                                                                                                                                            //here_also_we_can't_initiate_next_read_transaction_till_we_are_not_told
                                                                                                                                                                                            //like_our_hsel_should_be_high_before_initiating_next_read_transaction
                                                                                                                                                                        
                                                                                                                                                                        
                                                                                                                                                                                        end
                                                                                                                                                                                        else begin 
                                                                                                                                                                                            count_for_wait_delay <= count_for_wait_delay + 1; 
                                                                                                                                                                                            hreadyout_r <= 1'b0; 
                                                                                                                                                                                            state_inside_read_tr <= addr_sent_out; 
                                                                                                                                                                                        end 
                                                                                                                                                                                end  
                                                                                                                                                                                else begin 
                                                                                                                                                                                            hreadyout_r <= 1'b0; 
                                                                                                                                                                                            state_inside_read_tr <= idle_for_read; 
                                                                                                                                                                                            state_inside_ahb <= error_state;
                                                                                                                                                                                            state_inside_error_state <= error_in_2nd_cycle;
                                                                                                                                                                                            out_read_addr_stable <= 1'b0;
                                                                                                                                                                                            count_for_wait_delay <= count_for_wait_delay + 1;
                                                                                                                                                                                end  
                                                                                                                                                                           end 
                                                                                                                                                 endcase
                                                                                                                                      end       //hready_0_if_end
                                                                                                                                else begin 
                                                                                                                                      hreadyout_r <= 1'b1; hresp_r <= 1'b0; 
                                                                                                                                     state_inside_ahb <= idle_state; 
                                                                                                                                       out_read_addr_stable <= 1'b0;
                                                                                                                                      count_for_wait_delay <= 'd0; 
                                                                                                                                 end 
                                                                                                   
                                                                                                   
                                                                                                   
//                                                                                                                      
                                                                                                               end          //hsel_0_if_end (inside_else)
                                                                                                   end          //else_of_hsel_end
                                                                                                   end          //read_data_out_end (inside_case_statement)
                                                                        endcase     //endcase_for_ahb_controller_can_run
                                                                  end
                                    default : begin //$display("flag1_time=%0d,hreadyin=%b,hsel=%b,in_default_permission_state",$time,hreadyin,hsel); 
                                                    if(/*(hreadyin == 1'b1)*/ & (hsel == 1'b1) )  begin //$display("flag3_time=%0d,in_default_permission_state",$time); 
                                                                            case(state_inside_ahb)  
                                                                                        idle_state : begin  if(hreadyin == 1'b1)  begin 
                                                                                                            case (htrans) 
                                                                                                                    idle : begin hreadyout_r <= 1'b1; hresp_r <= 1'b0; state_inside_ahb <= idle_state;
                                                                                                                                    count_for_wait_delay <= 'd0; 
                                                                                                                           end 
                                                                                                                 default : begin hreadyout_r <= 1'b1; //hreadyout_r <= 1'b0; 	//keshav_no_effect_just_to_suppress_timing_voilation
																																	state_inside_ahb <= error_state; 
                                                                                                                                    state_inside_error_state <= error_in_2nd_cycle; 
                                                                                                                                    write_stable <= 1'b0; out_read_addr_stable <= 1'b0;
                                                                                                                               //keshav_review_here
                                                                                                                                //how_will_we-get_into_error_state
                                                                                                                             // $display("flag2_time=%0d,in_default_permission_state",$time);  
                                                                                                                           end 
                                                                                                            endcase
                                                                                                            end 
                                                                                                     end 
                                                                                     error_state   :  begin write_stable <= 1'b0; out_read_addr_stable <= 1'b0;
                                                                                     
                                                                                                                    case (state_inside_error_state) 
                                                                                                                           idle_inside_error_state : begin  state_inside_error_state <= error_in_2nd_cycle; 
                                                                                                                                                     end 
                                                                                                                                error_in_2nd_cycle : begin 
                                                                                                                                                            hresp_r <= 1'b1; 
                                                                                                                                                            hreadyout_r <= 1'b0;
                                                                                                                                                            state_inside_error_state <= error_in_3rd_cycle;
                                                                                                                                                            state_inside_ahb <= error_state;
                                                                                                                                                      end
                                                                                                                               error_in_3rd_cycle  : begin 
                                                                                                                                                            hreadyout_r <= 1'b1; 
                                                                                                                                                            state_inside_error_state <= error_in_4th_cycle;
                                                                                                                                                            state_inside_ahb <= error_state; $display("flag_7,time=%0d",$time);
                                                                                                                                                     end 
                                                                                                                               error_in_4th_cycle  : begin  if(hreadyin == 1'b1) begin $display("flag_6,time=%0d",$time);
                                                                                                                                                                 if(count_for_wait_delay < (delay_clk_cycle_for_error_response_ack -1) ) begin 
                                                                                                                                                                            count_for_wait_delay <= count_for_wait_delay + 1;  $display("flag_5,time=%0d",$time); 
                                                                                                                                                                            case (htrans) 
                                                                                                                                                                                             idle  : begin $display("flag_4,time=%0d",$time);
                                                                                                                                                                                                            state_inside_ahb <= idle_state; 
                                                                                                                                                                                                            hreadyout_r <= 1'b1; hresp_r <= 1'b0;
                                                                                                                                                                                                              state_inside_error_state <= idle; 
                                                                                                                                                                                                            count_for_wait_delay <= 'd0; 
                                                                                                                                                                                                      end
                                                                                                                                                                                          default  : begin $display("flag_3,time=%0d",$time);
                                                                                                                                                                                                             state_inside_error_state <= error_in_4th_cycle; 
                                                                                                                                                                                                             state_inside_ahb <= error_state; 
                                                                                                                                                                                                              hresp_r <= 1'b1;
                                                                                                                                                                                                      end
                                                                                                                                                                            endcase
                                                                                                                                                                 end
                                                                                                                                                                 else begin $display("flag_2,time=%0d",$time);
                                                                                                                                                                            count_for_wait_delay <= count_for_wait_delay + 1;
                                                                                                                                                                            state_inside_ahb <= idle_state; 
                                                                                                                                                                            hreadyout_r <= 1'b1;
                                                                                                                                                                            hresp_r <= 1'b0; 
                                                                                                                                                                 end
                                                                                                            
                                                                                                                                                            end
                                                                                                                                                     end 
                                                                                                                    endcase
                                                                                                     end                                                                                       
                                                                                    //  error_state : begin 
                                                                                    //                        case (htrans) 
                                                                                    //                                idle  : begin 
                                                                                    //                                            hreadyout_r <= 1'b1; hresp_r <= 1'b0;
                                                                                    //                                        end
                                                                                    //                             default  : begin 
                                                                                    //                                            hreadyout_r <= 1'b0; hresp_r <= 1'b1;
                                                                                    //                                        end
                                                                                    //                        endcase
                                                                                    //                 end
                                                                                        default   : begin   if(hreadyin == 1'b1) begin 
                                                                                                            case (htrans) 
                                                                                                                    idle : begin hreadyout_r <= 1'b1; hresp_r <= 1'b0; state_inside_ahb <= idle_state;
                                                                                                                                    count_for_wait_delay <= 'd0; 
                                                                                                                           end 
                                                                                                                 default : begin hreadyout_r <= 1'b1;		//hreadyout_r <= 1'b0; 	//keshav_no_effect_just_to_suppress_timing_voilation
																																state_inside_ahb <= error_state; 
                                                                                                                                state_inside_error_state <= error_in_2nd_cycle;
                                                                                                                               //keshav_review_here
                                                                                                                                //how_will_we-get_into_error_state
                                                                                                                           end 
                                                                                                            endcase
                                                                                                            end 
                                                                                                     end 
                                                                                      
                                                                                      
                                                                         endcase
                                                   end
                                                   else begin hreadyout_r <= 1'b1; state_inside_ahb <= idle_state;
                                                                      ahb_controller_state <= idle_state;  
                                                                      hresp_r <= 1'b0;  write_stable <= 1'b0;
                                                                      out_read_addr_stable <= 1'b0;  state_inside_read_tr <= idle_for_read; 
                                                                      state_inside_error_state <= idle_inside_error_state;
                                                                      count_for_wait_delay <= 'd0; 
                                                                      state_inside_write_tr <= idle_for_write;  
                                                                     
                                                   end 
                                             end 
                                    
                                    
                                    
                                    
                                    
                                    
                                    
                                     
                            endcase
                        end
end

                    

endmodule
