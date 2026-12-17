
addi x5, x0, 3

loop:
    addi x5, x5, -1
    bne x5, x0, loop
    beq x5, x0, done
    jal x0, done

done:
    addi x6, x0, 1
