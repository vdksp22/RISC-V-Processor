addi x1, x0, 0
addi x2, x0, 10
addi x3, x2, 5
add  x4, x2, x3
sw   x4, 0(x1)
lw   x5, 0(x1)
addi x6, x5, 1
add  x7, x6, x4
addi x8, x0, 8
add  x9, x7, x8