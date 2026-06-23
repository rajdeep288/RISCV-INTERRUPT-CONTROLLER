.global _start

_start:
 .set CSR_MINTSTATUS, 0x346
li x0,2
li x0,1
li t0, 0x169
csrw mtvec, t0
lui   t0, 0x90000
addi  t0, t0, 0x14
li   t1, 2                # cliccfg.nlbits = 2
sw   t1, 0(t0)
lui t0, 0x91000         
addi t0, t0, 0x28    # set 5th bit of ie
li t1, 0x1    # Write value to clicintie[5]
sw t1, 0(t0)

lui t0, 0x91000         
addi t0, t0, 0x38    # set 5th bit of ie
li t1, 0x1
 # Write value to clicintie[7]
sw t1, 0(t0)
lui   t0, 0x93000
addi t0, t0 , 0x38
li   t2, 0x80            # Priority = 0x80 → level = 2 if nlbits=2
sw   t2, 0(t0) #for timer

lui   t0, 0x93000
addi t0, t0 , 0x28
li   t2, 0xC0            # Priority = 0xc0 → level = 3 if nlbits=2
sw   t2, 0(t0) #for uart

lui t2, 0xa0000
li t3 , 0x10
addi t2 , t2, 0x8
sw t3,0(t2)
lui t2, 0xa0000
addi t2 , t2,0x14
li tp,0x30
sw tp,0(t2)
li x0,2
lui t2, 0xa0000
li t1, 04
sw t1 , 0(t2)
lui t2, 0xa0000
li t1, 04
sw t1 , 0(t2)
lui t2, 0xa0000
li t1, 04
sw t1 , 0(t2)
lui t2, 0xa0000
li t1, 04
sw t1 , 0(t2)
lui t2, 0xa0000
li t1, 04
sw t1 , 0(t2)
lui t2, 0xa0000
li t1, 04
sw t1 , 0(t2)
lui t2, 0xa0000
li t1, 04
sw t1 , 0(t2)
lui t2, 0xa0000
li t1, 04
sw t1 , 0(t2)
lui t2, 0xa0000
li t1, 04
sw t1 , 0(t2)
lui t2, 0xa0000
li t1, 04
sw t1 , 0(t2)
li x0,2
li x0,2
wait_rx_ready:
    lui   t0, 0xa0000        # t0 = 0xA0000000
    lw    t1, 24(t0)         # t1 = *(0xA0000018)    
       andi  t1, t1, 0x10  
    bne  t1,x0 ,wait_rx_ready  # if bit 4 == 4, loop again


li t2,1
lui   t0, 0xA0000
lw t2, 0(t0)
li x0,2
li t1, 0
li t0, 0x8;
csrw mstatus, t0
li x0,1
li t1,1
li t2,1
li t1,1
li t0,1
li x0,1
wait_Tx_int:
    lui   t0, 0xa0000        # t0 = 0xA0000000
    lw    t1, 28(t0)         # t1 = *(0xA000001C)    
       andi  t1, t1, 0x002  
    beq t1,x0 ,wait_Tx_int      
li t1,1
li t2,1
li t0, 0x8;
csrw mstatus, t0
vector_table: 
j timer_handler
j handler5
j handler5
j handler5
j handler5
j handler5
j handler5
j timer_handler       
j timer_handler      # Vector for interrupt ID 7
j handler5

handler5:
lui t2, 0xa0000
addi t2 , t2,0x14
sw zero,0(t2)
lui   t0, 0x92000
addi t2, t0, 0x28
sw   zero, 0(t2)
csrw CSR_MINTSTATUS, x0 
mret
timer_handler:   
lui   t0, 0x91000
addi t2, t0, 0x38
sw   zero, 0(t2)
csrc CSR_MINTSTATUS, x0
mret

nop 
addi x1,x1,1
li x0,1

loop:
    j loop
