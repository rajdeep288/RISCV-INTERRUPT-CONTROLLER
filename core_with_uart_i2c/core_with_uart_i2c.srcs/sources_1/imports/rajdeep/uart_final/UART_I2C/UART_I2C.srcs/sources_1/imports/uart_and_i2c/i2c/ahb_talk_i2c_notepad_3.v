`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.03.2022 20:04:00
// Design Name: 
// Module Name: ahb_talk_i2c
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
//ahb_talk_i2c_with_read_with_interrupt

//module ahb_talk_i2c_with_read_with_interrupt_with_pointer_notepad#(parameter addr_size=32, parameter data_size=8/*32*/, parameter fifo_depth=16/*128*/,
module ahb_talk_i2c_notepad_3#(parameter addr_size=32, parameter data_size=8/*32*/, parameter fifo_depth=16/*128*/, 
parameter no_of_clk_cycle_wait_for_ahb_access=100, parameter higher_clk_freq = 50000000, parameter i2c_clk_freq = 400000,
parameter count_for_i2c_reset=1/*6*/, parameter wait_state_after_idle=1/*3*/)(
 in_hclk,in_hresetn,
out_write_operation_done,in_write_stable,in_haddr,in_hwdata,in_hwrite,out_read_data_stable,in_read_addr_stable,out_hrdata,
in_permission_state,out_no_of_operations_left,
out_i2c_enable,out_i2c_resetn,out_i2c_addr,out_i2c_rwb,out_i2c_data_wr,in_i2c_busy,
in_i2c_data_rd,in_i2c_ack_error, 
i2c_interrupt);

localparam clk_devider = higher_clk_freq / i2c_clk_freq;            //keshav_that_many_number_of_clk_cycles_in_a_single_bit

input in_hresetn; input [2:0]in_permission_state; 		output i2c_interrupt; 	reg [7:0]i2c_interrupt_status_register; 	reg [3:0]interrupt_register_address=4'b1100; 		//i.e. (C)
output reg out_write_operation_done; input in_write_stable; input [data_size-1:0]in_hwdata;  input [addr_size-1:0]in_haddr; 
input in_hwrite; output reg out_read_data_stable; input in_read_addr_stable; output reg [data_size-1:0]out_hrdata; 
input in_hclk;  output [3:0]out_no_of_operations_left;

output reg out_i2c_enable; output reg out_i2c_resetn; output reg [6:0]out_i2c_addr; output reg out_i2c_rwb; 
output reg [7:0]out_i2c_data_wr; input in_i2c_busy; input [7:0]in_i2c_data_rd; input in_i2c_ack_error;  



assign i2c_interrupt = ( i2c_interrupt_status_register[0] | i2c_interrupt_status_register[1] )  ; 		//bit_0_tx_done,  bit_1_we_hacve_received_requested_data , bit7-4_how_many_bytes_of_data_we_received_from_outside  



reg [addr_size-1:0]fifo_address[fifo_depth-1:0]; reg [data_size-1:0]fifo_data[fifo_depth-1:0];

reg [2:0]state_of_module; 
reg [2:0]read_command_from_ahb=3'b001; reg [2:0]idle_state=3'b000; reg [2:0]ahb_operations_done=3'b010;  reg [2:0]performing_i2c_operation=3'b011;



reg [6:0]fifo_pointer_run_time;  reg [6:0]fifo_pointer_run_time_with_read; 

reg [6:0]fifo_pointer_run_time_for_ahb_read; reg [6:0]fifo_pointer_run_time_for_ahb_write;
reg [6:0]fifo_pointer_run_time_in_i2c_read;  reg [6:0]fifo_pointer_run_time_in_i2c_write;

reg [6:0]fifo_pointer_static;  reg [3:0]no_of_operations_left_r;            reg [3:0]no_of_operations_left_in_write; reg [3:0]no_of_operations_left_in_read;
//reg [6:0]fifo_pointer_static;  reg [3:0]no_of_operations_left_r;            reg [3:0]no_of_operations_left_in_write; reg [3:0]no_of_operations_left_in_read;
reg [6:0]ahb_access_this_that_many_number_of_clk_cycle_before; 


reg [3:0]count_inside_reset;        reg [31:0]clk_counter; 

reg [2:0]i2c_operation_status; reg [2:0]idle_no_enable=3'b000; reg [2:0]reset_the_i2c=3'b001; reg [2:0]write_using_i2c=3'b010; reg [2:0]read_using_i2c=3'b011;

  reg [2:0]state_inside_write_i2c; reg [2:0]load_first_content=3'b001; reg [2:0]load_next_content=3'b010; reg [2:0]wait_for_busy_low=3'b011;       reg [2:0]write_operation_done=3'b100; 
  reg [2:0]idle_inside_write_i2c=3'b101; 

reg [2:0]state_inside_read_command_from_ahb; reg [2:0]idle_state_in_read_ahb_command=3'b000;
reg [2:0]ahb_is_writing_data=3'b001;  reg [2:0]ahb_is_reading_data=3'b010; 
reg [2:0]counting_number_of_wait_cycles=3'b011;  reg [2:0]putting_write_done_low=3'b100;
reg [2:0]putting_read_done_low=3'b101; 


    reg [2:0]state_inside_read_using_i2c; reg [7:0]last_control_loaded_on_i2c; 
    reg [2:0]idle_inside_read_using_i2c=3'b000; reg [2:0]load_address=3'b001;  reg[2:0]load_next_address=3'b011; reg [2:0]read_byte_wait_for_busy_low=3'b100;
    reg [2:0]read_operation_done=3'b101; 


reg [7:0]command_fifo_full_status;				//bit[0]_high=>fifo_full
reg [3:0]fifo_status_register_address=4'b1010;			//i.e. (A)


wire interrupt_status_read_request; 
assign interrupt_status_read_request = (((in_read_addr_stable) & (in_hwrite == 1'b0) ) & ( (interrupt_register_address == in_haddr[15:12]) || ( fifo_status_register_address == in_haddr[15:12]) ) );

reg [1:0]interrupt_acknowledge_state; reg [1:0]idle_in_interrupt=2'b00; reg [1:0]out_data_in_interrupt=2'b01; reg [1:0]putting_read_done_low_in_interrupt=2'b10; 




//keshav_we_are_hoping_that_at_one_time_uip_will_perform_only_one_type_of_operations
//i.e_either_read_type
//or_write_type

assign out_no_of_operations_left = no_of_operations_left_r;


always @ (posedge in_hclk )  begin 
            if(in_hresetn == 1'b0) begin 
                    state_of_module <= idle_state; clk_counter <= 'd0; fifo_pointer_run_time <= 'd0;  fifo_pointer_run_time_with_read <= 'd0; 
                    fifo_pointer_static <= 'd0; no_of_operations_left_r <= 'd0; i2c_operation_status <= reset_the_i2c; 
                    //state_inside_write_i2c <= load_first_content; 
					state_inside_write_i2c <= idle_inside_write_i2c;					//keshav_made_this_change_on_14_may
					state_inside_read_using_i2c <= idle_inside_read_using_i2c; 
					out_write_operation_done <= 1'b0; out_read_data_stable <= 1'b0; 
                    out_i2c_enable <= 1'b0; out_i2c_resetn <= 1'b1; count_inside_reset <= 'd0;
                    ahb_access_this_that_many_number_of_clk_cycle_before <= 'd0; 
                    state_inside_read_command_from_ahb <= idle_state_in_read_ahb_command ;
                    no_of_operations_left_in_write <= 'd0; no_of_operations_left_in_read <= 'd0; 
                    fifo_pointer_run_time_for_ahb_read <= 'd0; fifo_pointer_run_time_for_ahb_write <= 'd0; 
                    fifo_pointer_run_time_in_i2c_read <= 'd0;  fifo_pointer_run_time_in_i2c_write <= 'd0; 
					i2c_interrupt_status_register <= 8'h01;     //keshav_it_shows_tx_done_or_we_are_ready_to_transmit       //'d0; 
					interrupt_acknowledge_state <=idle_in_interrupt; 
					command_fifo_full_status <= 8'h00; 
            end 
            else begin 
            case(state_of_module) 
                                 idle_state : begin 	//fsm_jumps_back_to_ideal_stage_after_performing_all_i2c_operations_and_waiting_for_the_commands_or_data_to_be_read(by_ahb_or_from_ahb)
								 
													count_inside_reset <= 'd0; ahb_access_this_that_many_number_of_clk_cycle_before <='d0;
                                                    if (clk_counter == wait_state_after_idle) begin 
                                                                        state_of_module <= read_command_from_ahb; clk_counter <= 'd0; 
													end 
                                                    else begin 
                                                                clk_counter <= clk_counter + 1; state_of_module <= idle_state; 
                                                    end 
                                                    no_of_operations_left_in_write <= 'd0; no_of_operations_left_in_read <= 'd0;  
                                              end 
                   read_command_from_ahb    : begin 
                                                    
                                                          case(state_inside_read_command_from_ahb) 
                                                                        idle_state_in_read_ahb_command : begin 
                                                                                                                if( (ahb_access_this_that_many_number_of_clk_cycle_before == no_of_clk_cycle_wait_for_ahb_access)  || ( 
																												( fifo_pointer_run_time_for_ahb_write == fifo_depth ) || (fifo_pointer_run_time_for_ahb_read == fifo_depth) ) )begin 
																												
																													if ( ( fifo_pointer_run_time_for_ahb_write == fifo_depth ) || (fifo_pointer_run_time_for_ahb_read == fifo_depth) ) begin 
																																command_fifo_full_status <= 8'h01; 
																													end
																													else begin 
																																command_fifo_full_status <= 8'h00;
																													end 
																												
                                                                                                                        state_of_module <= ahb_operations_done; 
                                                                                                                        ahb_access_this_that_many_number_of_clk_cycle_before <= ahb_access_this_that_many_number_of_clk_cycle_before +1;
                                                                                                                        //fifo_pointer_run_time <= 'd0;
                                                                                                                        fifo_pointer_run_time_for_ahb_write <= 'd0;
                                                                                                                        //fifo_pointer_run_time_with_read <= 'd0; 
                                                                                                                        fifo_pointer_run_time_for_ahb_read <= 'd0; 
                                                                                                                        out_read_data_stable <= 1'b0;
                                                                                                                        out_write_operation_done <= 1'b0;
                                                                                                                        clk_counter <= 'd0;
																													 
                                                                                                                end
                                                                                                                else begin 
                                                                                                                    ahb_access_this_that_many_number_of_clk_cycle_before <= ahb_access_this_that_many_number_of_clk_cycle_before +1;
                                                                                                                    //fifo_pointer_run_time
                                                                                                                    //out_read_data_stable <= 1'b0;
                                                                                                                    //out_write_operation_done <= 1'b0;
                                                                                                                    //state_inside_read_command_from_ahb <= idle_state_in_read_ahb_command ;		//keshav_we_commented_as_we_added_if_else
                                                                                                                 
																													if(((in_read_addr_stable) & (in_hwrite == 1'b0) ) & (( interrupt_register_address == in_haddr[15:12]) || ( fifo_status_register_address == in_haddr[15:12]) )) begin 
																													
																															case(in_haddr[15:12]) 
																																	4'b1100: begin out_hrdata <= i2c_interrupt_status_register; end 
																																	4'b1010: begin out_hrdata <= command_fifo_full_status; end 
																															endcase 								//keshav_default_state_pending
																																			 
																																			out_read_data_stable <= 1'b1;
																																			out_write_operation_done <= 1'b0;
																																			state_inside_read_command_from_ahb <= putting_read_done_low; 
																																			//ahb_access_this_that_many_number_of_clk_cycle_before <= 'd0;
																													end 
																													else begin 
																													
																															if( ( fifo_pointer_run_time_for_ahb_write <    (fifo_depth -1) ) & ((in_write_stable) & (in_hwrite == 1'b1)) ) begin  
																																						state_inside_read_command_from_ahb <= ahb_is_writing_data;
																																						i2c_interrupt_status_register <= 'd0;
																																						out_read_data_stable <= 1'b0;
                                                                                                                                                        out_write_operation_done <= 1'b0; 		
																															end
																															else begin if( ( fifo_pointer_run_time_for_ahb_read <    (fifo_depth -1) ) &  ((in_read_addr_stable) & (in_hwrite == 1'b0) )) begin 
																																						state_inside_read_command_from_ahb <= ahb_is_reading_data;
																																						i2c_interrupt_status_register <= 'd0;
																																						out_read_data_stable <= 1'b0;
                                                                                                                                                        out_write_operation_done <= 1'b0; 
																																		end 
																																		else begin 
																																				state_inside_read_command_from_ahb <= idle_state_in_read_ahb_command ;
																																				out_read_data_stable <= 1'b0;
                                                                                                                                                out_write_operation_done <= 1'b0;
																																		end
																														     end 
																													end   
																												 
																												 
																														////if( fifo_pointer_run_time <    (fifo_depth -1) ) begin
																														// if( fifo_pointer_run_time_for_ahb_write <    (fifo_depth -1) ) begin 
                                                                                                                            // if((in_write_stable) & (in_hwrite == 1'b1)) begin
                                                                                                                                        // state_inside_read_command_from_ahb <= ahb_is_writing_data;
                                                                                                                            // end
                                                                                                                           
																														// end 
																														// else begin 	//if( fifo_pointer_run_time_with_read <    (fifo_depth -1) ) begin
																																	// if( fifo_pointer_run_time_for_ahb_read <    (fifo_depth -1) ) begin
																																			// if(in_read_addr_stable & (in_hwrite == 1'b0)) begin 
																																					// state_inside_read_command_from_ahb <= ahb_is_reading_data;
																																			// end
                                                                                                                          
																																	// end 
																																	
																																	// else begin 
																																			// state_inside_read_command_from_ahb <= idle_state_in_read_ahb_command ;
																																	// end 
																														// end 
                                                                                                                end             
                                                                                                                       
                                                                                                         end 
                                                                        ahb_is_writing_data          : begin  
                                                                                                                fifo_address[fifo_pointer_run_time_for_ahb_write] <= in_haddr[11:4];
                                                                                                                //fifo_address[fifo_pointer_run_time] <= in_haddr[10:3];        //keshav_from_here_we_can_control_outer_perip
                                                                                                                                                        //at_those_address_locations_of_HADDR_we_will_encode_the_i2c_slave_addr_and_rwb
                                                                                                                                                        //it_is_a_bad_thing_keshav_you_eat_that_much_of_processor_memory_space
                                                                                                                                                        //just_for_one_peripherial
                                                                                                                fifo_data[fifo_pointer_run_time_for_ahb_write] <= in_hwdata;
                                                                                                                fifo_pointer_run_time_for_ahb_write <= fifo_pointer_run_time_for_ahb_write + 1; 
                                                                                                                fifo_pointer_static <= fifo_pointer_run_time_for_ahb_write;
                                                                                                                //fifo_data[fifo_pointer_run_time] <= in_hwdata;
                                                                                                                //fifo_pointer_run_time <= fifo_pointer_run_time + 1; 
                                                                                                                //fifo_pointer_static <= fifo_pointer_run_time;
                                                                                                                ahb_access_this_that_many_number_of_clk_cycle_before <= 'd0;
                                                                                                                out_read_data_stable <= 1'b0;
                                                                                                                out_write_operation_done <= 1'b1;
                                                                                                                state_inside_read_command_from_ahb <= putting_write_done_low;
                                                                                                        end 
                                                                        putting_write_done_low       : begin 
                                                                                                                out_write_operation_done <= 1'b0; 
                                                                                                                state_inside_read_command_from_ahb <= idle_state_in_read_ahb_command;
                                                                                                       end 
                                                                        ahb_is_reading_data           : begin 
                                                                                                                 out_write_operation_done <= 1'b0; 
                                                                                                                //out_hrdata <= fifo_data[fifo_pointer_run_time_with_read];
                                                                                                                //fifo_pointer_run_time_with_read <= fifo_pointer_run_time_with_read + 1;
                                                                                                                out_hrdata <= fifo_data[fifo_pointer_run_time_for_ahb_read];
                                                                                                                fifo_pointer_run_time_for_ahb_read <= fifo_pointer_run_time_for_ahb_read + 1;
                                                                                                                ahb_access_this_that_many_number_of_clk_cycle_before <= 'd0;
                                                                                                                //fifo_pointer_static <= fifo_pointer_run_time_with_read;
                                                                                                                out_read_data_stable <= 1'b1;
                                                                                                                state_inside_read_command_from_ahb <= putting_read_done_low;
                                                                                                         end 
                                                                         putting_read_done_low         : begin 
                                                                                                                out_read_data_stable <= 1'b0;
                                                                                                                state_inside_read_command_from_ahb <= idle_state_in_read_ahb_command;
                                                                                                         end 
																				default 			   : begin 	state_inside_read_command_from_ahb <= idle_state_in_read_ahb_command;
																				                                out_read_data_stable <= 1'b0;
                                                                                                                out_write_operation_done <= 1'b0;
                                                                                                          end 
                                                                 endcase //ahb_writing_case_end 
                                                        end
                                                 
                        ahb_operations_done  :  begin	
														//in_this_stage_we_have_acknowled_all_the_commands_whether_these_areRealWriteCommands_VirtualWriteForRead_orRead_commands_after_I2c_read
														//and_up_stop_accessing_this_slave_from_last_50_cycls
														
                                                        //question_is_wheather_we_have_acknowledged_the_ahb_commands_or_we_have_received_new_commands_from_ahb
                                                        //no_of_operations_left_r <= fifo_pointer_static - fifo_pointer_run_time;  //it_tells_about_no_of_i2c_op_only
                                                        out_read_data_stable <= 1'b0;
                                                        out_write_operation_done <= 1'b0;
                                                        if(clk_counter == 5) begin 
                                                                        state_of_module <= performing_i2c_operation; clk_counter <= 'd0;
                                                                        i2c_operation_status <= reset_the_i2c; 
                                                                        no_of_operations_left_r <= (fifo_pointer_static + 1 )/*- (fifo_pointer_run_time - 1)*/;
                                                        end
                                                        else begin 
                                                                    state_of_module <= ahb_operations_done; clk_counter <= clk_counter + 1;
                                                        end 
                                                end 
                   performing_i2c_operation  :  begin  
                   
                                                    if(interrupt_status_read_request == 1'b1) begin 
														
														case(interrupt_acknowledge_state) 
																				idle_in_interrupt : begin interrupt_acknowledge_state <= out_data_in_interrupt; out_read_data_stable <= 1'b0;
																									end 
																			out_data_in_interrupt : begin 	case(in_haddr[15:12]) 
																																	4'b1100: begin out_hrdata <= i2c_interrupt_status_register; end 
																																	4'b1010: begin out_hrdata <= command_fifo_full_status; end 
																											endcase 								//keshav_default_state_pending
																			
																											//out_hrdata <= i2c_interrupt_status_register; 
																									    	out_read_data_stable <= 1'b1;
																											interrupt_acknowledge_state <= putting_read_done_low_in_interrupt; 
																									end 
															   putting_read_done_low_in_interrupt : begin out_read_data_stable <= 1'b0;
																										  interrupt_acknowledge_state <= idle_in_interrupt ; 
																									end 
																						 default  : begin interrupt_acknowledge_state <= idle_in_interrupt; out_read_data_stable <= 1'b0;
																									end
														endcase 
													end
													else begin interrupt_acknowledge_state <= out_data_in_interrupt; out_read_data_stable <= 1'b0;
													end 
                   
                   
                   
                   
                                                        case (i2c_operation_status) 
                                                        idle_no_enable      :   begin 
                                                        
                                                                                //if(fifo_pointer_static == fifo_pointer_run_time ) begin
                                                                                if((fifo_pointer_static == fifo_pointer_run_time_in_i2c_read) | (fifo_pointer_static == fifo_pointer_run_time_in_i2c_write )) begin     //keshav_it_is_stucking_here_n__single_transfer_values_of_fifo_pointer_static/run_time_are_same
                                                                                                    state_of_module <= idle_state; 
                                                                                                    out_i2c_enable <= 1'b0; 
                                                                                                    out_i2c_resetn <= 1'b1;
                                                                                                    no_of_operations_left_r <= 'd0; 
                                                                                                    i2c_operation_status <= idle_no_enable; 
                                                                                 end 
                                                                                 else begin
                                                        
                                                                                        out_i2c_enable <= 1'b0; 
                                                                                        out_i2c_resetn <= 1'b1;
                                                                                       // fifo_pointer_run_time <= 'd0;
                                                                                       //fifo_pointer_run_time_in_i2c_read <= 'd0; fifo_pointer_run_time_in_i2c_write <= 'd0;			//keshav_not_needed_they_will_be_covered_in_if_else
                                                                                        clk_counter <= 'd0;  
                                                                                            if(fifo_address[0][0] == 1'b0) begin 
                                                                                                    i2c_operation_status <= write_using_i2c;
                                                                                                    //state_inside_write_i2c <= idle_inside_write_i2c; 
                                                                                                    //fifo_pointer_run_time <= 'd0;
                                                                                                    fifo_pointer_run_time_in_i2c_read <= 'd0; fifo_pointer_run_time_in_i2c_write <= 'd0;
                                                                                            end
                                                                                            else begin if(fifo_address[0][0] == 1'b1) begin 
                                                                                                                    i2c_operation_status <= read_using_i2c; 
                                                                                                                    //fifo_pointer_run_time <= 'd0;
                                                                                                                    fifo_pointer_run_time_in_i2c_read <= 'd0; fifo_pointer_run_time_in_i2c_write <= 'd0;
                                                                                                       end
                                                                                             end 
                                                                                                        
                                                                                                     
                                                                                                 
                                                                                  end           
                                                                                end 
                                                        reset_the_i2c       :   begin   
                                                                                        out_i2c_resetn <= 1'b0;  out_i2c_enable <= 1'b0;					//keshav_enable_low(will_the_i2c_reset_question)
                                                                                                if(count_inside_reset < count_for_i2c_reset) begin 
                                                                                                            if(count_inside_reset == (count_for_i2c_reset - 1)) begin 
                                                                                                                        i2c_operation_status <= idle_no_enable;
                                                                                                                        count_inside_reset <= 'd0;
                                                                                                                        out_i2c_resetn <= 1'b1; 
                                                                                                            end 
                                                                                                            else begin 
                                                                                                                        count_inside_reset <= count_inside_reset + 1;
                                                                                                                        i2c_operation_status <= reset_the_i2c; 
                                                                                                            end
                                                                                                 end 
                                                                                                 else begin 
                                                                                                            count_inside_reset <= 'd0; 
                                                                                                            i2c_operation_status <= reset_the_i2c; 
                                                                                                 end  
                                                                                                        
                                                                                          
                                                                                end 
                                                        write_using_i2c     :   begin     
                                                                                          case(state_inside_write_i2c)  
                                                                                                idle_inside_write_i2c  : begin state_inside_write_i2c <= load_first_content; end 
                                                                                                    load_first_content : begin 
                                                                                                                                    out_i2c_enable <= 1'b1; 
                                                                                                                                    //out_i2c_addr <= fifo_address[fifo_pointer_run_time][7:1];
                                                                                                                                    //out_i2c_rwb <= fifo_address[fifo_pointer_run_time][0];
                                                                                                                                    //out_i2c_data_wr <= fifo_data[fifo_pointer_run_time];
                                                                                                                                    //fifo_pointer_run_time <= fifo_pointer_run_time + 1;
                                                                                                                                    out_i2c_addr <= fifo_address[fifo_pointer_run_time_in_i2c_write][7:1];
                                                                                                                                    out_i2c_rwb <= fifo_address[fifo_pointer_run_time_in_i2c_write][0];
                                                                                                                                    out_i2c_data_wr <= fifo_data[fifo_pointer_run_time_in_i2c_write];				
                                                                                                                                    fifo_pointer_run_time_in_i2c_write <= fifo_pointer_run_time_in_i2c_write + 1;
                                                                                                                                    clk_counter <= 'd0;
                                                                                                                                    state_inside_write_i2c <= load_next_content;
                                                                                                                            end 
                                                                                                      load_next_content : begin     
                                                                                                                                    if(clk_counter ==  (clk_devider /*(clk_devider / 9)*/ + 25)/*(clk_devider - 25)*/ /*(2*clk_devider) + 25) - 1*/) begin 
                                                                                                                                                    last_control_loaded_on_i2c <= fifo_address[fifo_pointer_run_time_in_i2c_write][7:0];
                                                                                                                                                    out_i2c_addr <= fifo_address[fifo_pointer_run_time_in_i2c_write][7:1];
                                                                                                                                                    out_i2c_rwb <= fifo_address[fifo_pointer_run_time_in_i2c_write][0];
                                                                                                                                                    out_i2c_data_wr <= fifo_data[fifo_pointer_run_time_in_i2c_write];
                                                                                                                                                    //last_control_loaded_on_i2c <= fifo_address[fifo_pointer_run_time][7:0];
                                                                                                                                                    //out_i2c_addr <= fifo_address[fifo_pointer_run_time][7:1];
                                                                                                                                                    //out_i2c_rwb <= fifo_address[fifo_pointer_run_time][0];
                                                                                                                                                    //out_i2c_data_wr <= fifo_data[fifo_pointer_run_time];
                                                                                                                                                    state_inside_write_i2c <= wait_for_busy_low;
                                                                                                                                                    clk_counter <= 'd0;
                                                                                                                                                    //fifo_pointer_run_time <= fifo_pointer_run_time + 1;
                                                                                                                                                    fifo_pointer_run_time_in_i2c_write <= fifo_pointer_run_time_in_i2c_write + 1; 
                                                                                                                                     end 
                                                                                                                                     else begin 
                                                                                                                                                    clk_counter <= clk_counter + 1;
                                                                                                                                                    state_inside_write_i2c <= load_next_content;
                                                                                                                                     end
                                                                                                                           end 
                                                                                                       wait_for_busy_low : begin        
                                                                                                                                    if((in_i2c_busy == 1'b0) ) begin            //keshav_what_if_you_read_a_single_busy_multiple_times_your_data_will_be_lost
																																												//busy_remains_active_for_one_complete_cycle_of_scl(i.e. 1/400k)
                                                                                                                                                     
                                                                                                                                                    //if((fifo_pointer_run_time == (fifo_pointer_static + 1 ))/*fifo_depth*/ | (clk_counter != 'd0)) begin
                                                                                                                                                    if((fifo_pointer_run_time_in_i2c_write == (fifo_pointer_static + 1 ))/*fifo_depth*/ | (clk_counter != 'd0)) begin 
                                                                                                                                                                            out_i2c_enable <= 1'b0; 
                                                                                                                                                                            clk_counter <= 'd0; 
                                                                                                                                                                            state_inside_write_i2c <= wait_for_busy_low; 
                                                                                                                                                                        if(clk_counter == 'd0) begin 
                                                                                                                                                                            //no_of_operations_left_r <= (fifo_pointer_static + 1 )- (fifo_pointer_run_time - 1);
                                                                                                                                                                            //fifo_pointer_run_time <= (fifo_pointer_static + 1) /*fifo_depth*/ + 1;
                                                                                                                                                                            no_of_operations_left_r <= (fifo_pointer_static + 1 )- (fifo_pointer_run_time_in_i2c_write - 1);
                                                                                                                                                                            fifo_pointer_run_time_in_i2c_write <= (fifo_pointer_static + 1) /*fifo_depth*/ + 1; 
                                                                                                                                                                        end 
                                                                                                                                                                            clk_counter <= clk_counter + 1;
                                                                                                                                                    end 
                                                                                                                                                    //else begin if (fifo_pointer_run_time == (fifo_pointer_static + 1) /*fifo_depth*/ + 1) begin
                                                                                                                                                    else begin if (fifo_pointer_run_time_in_i2c_write == (fifo_pointer_static + 1) /*fifo_depth*/ + 1) begin 
                                                                                                                                                                        state_inside_write_i2c <= write_operation_done; 
                                                                                                                                                                        //no_of_operations_left_r <= (fifo_pointer_static + 1 )- (fifo_pointer_run_time - 1);
                                                                                                                                                                        clk_counter <= 'd0;
                                                                                                                                                               end 
                                                                                                                                                               else begin 
                                                                                                                                                                    if(last_control_loaded_on_i2c[0] == 1'b1) begin 
                                                                                                                                                                                //keshav_you_have_loaded_read_address_by_chance_in_load_next_content_stage
                                                                                                                                                                            i2c_operation_status <=  read_using_i2c;   
                                                                                                                                                                            //state_inside_read_using_i2c <=  read_byte_wait_for_busy_low ;
                                                                                                                                                                            state_inside_read_using_i2c <= load_next_address;  				//keshav_we_have_loaded_one_control_info_by_chance
																																											fifo_pointer_run_time_in_i2c_read <= fifo_pointer_run_time_in_i2c_write; //keshav_added_on_14_may
																																																													 //as_read_will_also_send_from_future_locations_not_from_zero
                                                                                                                                                                            state_inside_write_i2c <= idle_inside_write_i2c ; 
                                                                                                                                                                     end 
                                                                                                                                                                    else begin 
                                                                                                                                                                    
                                                                                                                                                                            state_inside_write_i2c <= load_next_content; 
                                                                                                                                                                            clk_counter <= 'd0;
                                                                                                                                                                            //no_of_operations_left_r <= (fifo_pointer_static + 1 )- (fifo_pointer_run_time - 1);
                                                                                                                                                                            no_of_operations_left_r <= (fifo_pointer_static + 1 )- (fifo_pointer_run_time_in_i2c_write - 1);
                                                                                                                                                                    end 
                                                                                                                                                               end 
                                                                                                                                                     end 
                                                                                                                                    end 
                                                                                                                                    else begin 
                                                                                                                                                    state_inside_write_i2c <= wait_for_busy_low;
                                                                                                                                                    clk_counter <= 'd0; 
                                                                                                                                    end 
                                                                                                                             end  
                                                                                                   write_operation_done : begin     
                                                                                                                                state_inside_write_i2c <= idle_inside_write_i2c;
                                                                                                                                //state_of_module <= write_operation_done; 
                                                                                                                                state_of_module <= idle_state; 
                                                                                                                                clk_counter <= 'd0; 
                                                                                                                                no_of_operations_left_r <= 'd0/*(fifo_pointer_static + 1 )- (fifo_pointer_run_time - 1)*/;
                                                                                                                                i2c_operation_status <= idle_no_enable; 
                                                                                                                                fifo_pointer_static <= 'd0; 				//keshav-here_we_can_generate-an_interrupt_that_we_have_completed_write_operations_given_by_the_up(ahb)
                                                                                                                                i2c_interrupt_status_register[0] <= 1'b1;   //keshav_interrupt_it_shows_that_we_have_send_all_the_data(tx_interrupt_active)
																																i2c_interrupt_status_register[7:1] <= 'd0;
																																//fifo_pointer_run_time <= 'd0; 
                                                                                                                                fifo_pointer_run_time_in_i2c_write <= 'd0;
                                                                                                                          end 
																											default :      begin 
																																	state_inside_write_i2c <= idle_inside_write_i2c;
																																	//i2c_interrupt_status_register <= 'd0;
																															end 
                                                                                                  endcase //state_inside_write_i2c_end
                                                                                       end 
                                                                                       
                              
                                                                                       
                                                              read_using_i2c : begin 
                                                                                            case(state_inside_read_using_i2c) 
                                                                                  idle_inside_read_using_i2c :  begin state_inside_read_using_i2c <= load_address; end 
                                                                                                load_address :  begin 
                                                                                                                        out_i2c_enable <= 1'b1; 
                                                                                                                        //out_i2c_addr <= fifo_address[fifo_pointer_run_time][7:1];
                                                                                                                        //out_i2c_rwb <= fifo_address[fifo_pointer_run_time][0];
                                                                                                                        //fifo_pointer_run_time <= fifo_pointer_run_time + 1;
                                                                                                                        out_i2c_addr <= fifo_address[fifo_pointer_run_time_in_i2c_read][7:1];
                                                                                                                        out_i2c_rwb <= fifo_address[fifo_pointer_run_time_in_i2c_read][0];
                                                                                                                        fifo_pointer_run_time_in_i2c_read <= fifo_pointer_run_time_in_i2c_read + 1;
                                                                                                                        clk_counter <= 'd0;
                                                                                                                        state_inside_read_using_i2c <= load_next_address;
                                                                                                                 end
                                                                                           load_next_address :  begin 
                                                                                                                        if(clk_counter ==  (clk_devider/*(clk_devider / 9)*/ + 25)/*(clk_devider - 25)*/ /*(2*clk_devider) + 25) - 1*/) begin 
                                                                                                                                                    //last_control_loaded_on_i2c <= fifo_address[fifo_pointer_run_time][7:0];
                                                                                                                                                    //out_i2c_addr <= fifo_address[fifo_pointer_run_time][7:1];
                                                                                                                                                    //out_i2c_rwb <= fifo_address[fifo_pointer_run_time][0];
                                                                                                                                                    //out_i2c_data_wr <= fifo_data[fifo_pointer_run_time];    //keshav_no_need_as_read_tr_only
                                                                                                                                                    last_control_loaded_on_i2c <= fifo_address[fifo_pointer_run_time_in_i2c_read][7:0];
                                                                                                                                                    out_i2c_addr <= fifo_address[fifo_pointer_run_time_in_i2c_read][7:1];
                                                                                                                                                    out_i2c_rwb <= fifo_address[fifo_pointer_run_time_in_i2c_read][0];
                                                                                                                                                    out_i2c_data_wr <= fifo_data[fifo_pointer_run_time_in_i2c_read];    //keshav_it_is_needed_as_maybe_we_accidently_send_write_transaction
                                                                                                                                                    //state_inside_write_i2c <= read_byte_wait_for_busy_low;
                                                                                                                                                    state_inside_read_using_i2c <= read_byte_wait_for_busy_low;
                                                                                                                                                    clk_counter <= 'd0;
                                                                                                                                                    //fifo_pointer_run_time <= fifo_pointer_run_time + 1;
                                                                                                                                                    fifo_pointer_run_time_in_i2c_read <= fifo_pointer_run_time_in_i2c_read + 1; 
                                                                                                                         end 
                                                                                                                         else begin 
                                                                                                                                                    clk_counter <= clk_counter + 1;
                                                                                                                                                    state_inside_read_using_i2c <= load_next_address;
                                                                                                                         end
                                                                                                                  end 
                                                                                  read_byte_wait_for_busy_low : begin 
                                                                                                                      if((in_i2c_busy == 1'b0) ) begin 
                                                                                                                                                     //fifo_data[fifo_pointer_run_time-1] <= in_i2c_data_rd;
                                                                                                                                                     ////fifo_data[fifo_pointer_run_time-2] <= in_i2c_data_rd;      //keshav_it_should_be(-2)_here
                                                                                                                                                     fifo_data[fifo_pointer_run_time_in_i2c_read-1] <= in_i2c_data_rd;
                                                                                                                                                     //fifo_data[fifo_pointer_run_time_in_i2c_read-2] <= in_i2c_data_rd;      //keshav_it_should_be(-2)_here
                                                                                                                                                    //if((fifo_pointer_run_time == (fifo_pointer_static + 1 ))/*fifo_depth*/ | (clk_counter != 'd0)) begin
                                                                                                                                                    if((fifo_pointer_run_time_in_i2c_read == (fifo_pointer_static + 1 ))/*fifo_depth*/ | (clk_counter != 'd0)) begin 
                                                                                                                                                                            out_i2c_enable <= 1'b0; 
                                                                                                                                                                            clk_counter <= 'd0; 
                                                                                                                                                                            state_inside_read_using_i2c <= read_byte_wait_for_busy_low; 
                                                                                                                                                                        if(clk_counter == 'd0) begin 
                                                                                                                                                                            //no_of_operations_left_r <= (fifo_pointer_static + 1 )- (fifo_pointer_run_time - 1);
                                                                                                                                                                            //fifo_pointer_run_time <= (fifo_pointer_static + 1) /*fifo_depth*/ + 1;
                                                                                                                                                                            no_of_operations_left_r <= (fifo_pointer_static + 1 )- (fifo_pointer_run_time_in_i2c_read - 1);
                                                                                                                                                                            fifo_pointer_run_time_in_i2c_read <= (fifo_pointer_static + 1) /*fifo_depth*/ + 1; 
                                                                                                                                                                        end 
                                                                                                                                                                            clk_counter <= clk_counter + 1;
                                                                                                                                                    end 
                                                                                                                                                    //else begin if (fifo_pointer_run_time == (fifo_pointer_static + 1) /*fifo_depth*/ + 1) begin
                                                                                                                                                    else begin if (fifo_pointer_run_time_in_i2c_read == (fifo_pointer_static + 1) /*fifo_depth*/ + 1) begin 
                                                                                                                                                                        state_inside_read_using_i2c <= read_operation_done; 
                                                                                                                                                                        //no_of_operations_left_r <= (fifo_pointer_static + 1 )- (fifo_pointer_run_time - 1);
                                                                                                                                                                        clk_counter <= 'd0;
                                                                                                                                                               end 
                                                                                                                                                               else begin 
                                                                                                                                                                    if(last_control_loaded_on_i2c[0] == 1'b0) begin 
                                                                                                                                                                                //keshav_you_have_loaded_write_address,data_by_chance_in_load_next_address_stage
                                                                                                                                                                            i2c_operation_status <=  write_using_i2c;   
                                                                                                                                                                            state_inside_read_using_i2c <=  idle_inside_read_using_i2c ; 
                                                                                                                                                                            state_inside_write_i2c <= load_next_content ; 
																																											fifo_pointer_run_time_in_i2c_write <= fifo_pointer_run_time_in_i2c_read; //from_here_on_start_the_write_transaction
                                                                                                                                                                     end 
                                                                                                                                                                    else begin 
                                                                                                                                                                    
                                                                                                                                                                            state_inside_read_using_i2c <= load_next_address; 
                                                                                                                                                                            clk_counter <= 'd0;
                                                                                                                                                                            //no_of_operations_left_r <= (fifo_pointer_static + 1 )- (fifo_pointer_run_time - 1);
                                                                                                                                                                            no_of_operations_left_r <= (fifo_pointer_static + 1 )- (fifo_pointer_run_time_in_i2c_read - 1);		//keshav_from_here_we_can_get_the_status
                                                                                                                                                                    end 
                                                                                                                                                               end 
                                                                                                                                                     end 
                                                                                                                                    end //if_begin_end(checking_the_condition_of_busy_low)
                                                                                                                                    else begin 
                                                                                                                                                    state_inside_read_using_i2c <= read_byte_wait_for_busy_low;
                                                                                                                                                    clk_counter <= 'd0; 
                                                                                                                                    end  //else_(when_busy_is_not_low_till)
                                                                                                                end //case_statement_begin_end
                                                                                       read_operation_done :    begin 
                                                                                                                                state_inside_read_using_i2c <= idle_inside_read_using_i2c;
                                                                                                                                //state_of_module <= write_operation_done; 
                                                                                                                                state_of_module <= idle_state; 
                                                                                                                                clk_counter <= 'd0; 
                                                                                                                                no_of_operations_left_r <= 'd0/*(fifo_pointer_static + 1 )- (fifo_pointer_run_time - 1)*/;
                                                                                                                                i2c_operation_status <= idle_no_enable; 
                                                                                                                                fifo_pointer_static <= 'd0; 						//keshav_here_we_can_produce_interrupt_presenting_that_we_havecompleted_read_operations_and_data_is_available_to_read
																																											//keshav_if_we_put_fifo_pointer_static_zero_here_then_we_will_have_no_record_how_many_data
																																											//bytes_can_the_up_read_from_this-module(as_he_ordered_an_i2c_read) 
																																i2c_interrupt_status_register[1] <= 1'b1;   //keshav_interrupt_it_shows_we_have_received_all_the_requested_data
																																i2c_interrupt_status_register[7:4] <= fifo_pointer_static[3:0] + 4'b0001;			//keshav_interrupt_shows_how_many_bytes_do_we_received
																																i2c_interrupt_status_register[0] <= 1'b0;
																																i2c_interrupt_status_register[3:2] <= 2'b00; 
																																//fifo_pointer_run_time <= 'd0;
                                                                                                                                fifo_pointer_run_time_in_i2c_read <= 'd0;
                                                                                                                end 
                                                                                                   default :  begin state_inside_read_using_i2c <= idle_inside_read_using_i2c; end 
                                                                                          endcase //read_inside_i2c_case_ends 
                                                                                     end 
                                                                    
                                                                     endcase //i2c_operation_status
                                                                end 
                                           endcase //state_of_module
                            end  //else_of_hresetn_end
end     //always_block_end
                                                                                                    
endmodule
