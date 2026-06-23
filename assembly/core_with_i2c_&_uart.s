.global _start

_start:

li x0,2
li x0,2
li t1, 04
lui t2, 0xa0000
sw t1 , 0(t2)
li x0,2
li x0,2
wait_rx_ready:
    lui   t0, 0xa0000        # t0 = 0xA0000000
    lw    t1, 24(t0)         # t1 = *(0xA0000018)
    andi  t1, t1, 0x10       # mask bit 4
    bne  t1,x0 ,wait_rx_ready  # if bit 4 == 4, loop again


li t2,1
lui   t0, 0xA0000
lw t2, 0(t0)
li t1, 55
lui t2, 0xb0000
sw t1 , 0(t2)
li x0,2
li x0,2
loop:
    j loop
