.data

v: .word 0

.text

##this instruction can be left out for our hardware version!
la x6, v #not needed for our RISC-V

###this section starts by filling the I and W matrices. 
addi x1, x0, 0  # i = 0
addi x4, x0, 20 #matrix 1 ==> 20 elements
addi x5, x0, 15 #matrix 2 ==> 15 elements
addi x31, x0, 2 #shift for word address

# loop
loop_m1:
    sll x2, x1, x31  #i ==> word address 'SSLI does not exist'
    addi x1, x1, 1 # i = i+1    
### you can leave out the following two lines in the hardware version, 
##and replace it with following single line, as x6 is not used for us!
## sw x1, 0(x2)     
    add x3, x2, x6 #address in memory
    sw x1, 0(x3)
    bne x4, x1, loop_m1


addi x7, x0, 0 #j
loop_m2:
    sll x2, x1, x31  #i ==> word address 'SSLI does not exist'
    addi x1, x1, 1 # i = i+1   
    sub x8, x5, x7  
    addi x7, x7, 1 # j = j+1      
### you can leave out the following two lines in the hardware version, 
##and replace it with following single line, as x6 is not used for us!
## sw x8, 0(x2)     
    add x3, x2, x6 #address in memory
    sw x8, 0(x3)
    bne x5, x7, loop_m2  #return to loop m2

addi x9, x9, 0
addi x10, x10, 1

##matrix multiply
## set all registers!

# Memory layout of the matrices (all elements are 32-bit words, byte addresses, 4 bytes per element):
#   I (4x5) row-major    : I[b][c] at x20 + 4*(5*b+c)   b=0..3, c=0..4   (x20 = 0)
#   W (5x3) column-major : W[c][k] at x21 + 4*(5*k+c)   c=0..4, k=0..2   (x21 = 80)
#   O (4x3) row-major    : O[b][k] at x22 + 4*(3*b+k)   b=0..3, k=0..2   (x22 = 140)
# Reference results: O[0][0] = 185 at byte address 140; O[3][2] = 260 at byte address 184 (= 140 + 4*11).
addi x20, x0, 0  # I input address starting point
addi x21, x0, 80 # W input address starting point
addi x22, x0, 140 # O output address starting point
addi x4, x0, 5   # C loop size
addi x5, x0, 3   #k loop size
addi x11, x0, 4   #B loop size
addi x23, x0, 0  ## C loop index starts with 0
addi x24, x0, 0  ## K loop index starts with 0
addi x25, x0, 0  ## B loop index starts with 0
addi x10, x0, 0  ## acc result

####### we don't need to have the next three lines in our HW version!!
add x20, x20, x6
add x21, x21, x6
add x22, x22, x6



    addi x27, x0, 1  ##program start          

        
    addi x12, x0, 1 # starting value inside matrix I (starting from 1 to 20) 
    addi x13, x0, 15 # starting value inside matrix W (starting from 15 to 1) 

    # addi x14, x22, 0 # writepointer (matrix O) => starts at 140, + 4 next address

    addi x15, x13, 0 # reset column starting value of W (15)


    # 1 b
    # 1 k

        # x12 = value of first element in row b: I[b][0]
        # x15 = value of first element in column k: W[0][k]

        # prepare the remaining elements I[b][1-4] and W[1-4][k]

        addi x16, x12, 1 # I[b][1]
        addi x17, x15, -1 # W[1][k]

        addi x18, x12, 2 # I[b][2]
        addi x19, x15, -2 # W[2][k]

        addi x28, x12, 3 # I[b][3]
        addi x29, x15, -3 # W[3][k]

        addi x30, x12, 4 # I[b][4]
        addi x31, x15, -4 # W[4][k]

        # calculate all 5 products

        mul x6, x12, x15 # p0 = I[b][0] * W[0][k]
        mul x7, x16, x17 # p1 = I[b][1] * W[1][k]
        mul x8, x18, x19 # p2 = I[b][2] * W[2][k]
        mul x9, x28, x29 # p3 = I[b][3] * W[3][k]
        mul x10, x30, x31 # p4 = I[b][4] * W[4][k]

        # accumulate products
        add x6, x6, x7 # p0 + p1
        add x8, x8, x9 # p2 + p3
        add x10, x10, x6 #  p4 + (p0 + p1)
        add x10, x10, x8 # total sum
            
        sw x10, 0(x22) # store accumulated result O[b][k] at write pointer
        addi x15, x15, -5 # next column of W starts 5 lower !

    # 2 k
        # prepare the remaining elements I[b][1-4] and W[1-4][k]

        addi x16, x12, 1 # I[b][1]
        addi x17, x15, -1 # W[1][k]

        addi x18, x12, 2 # I[b][2]
        addi x19, x15, -2 # W[2][k]

        addi x28, x12, 3 # I[b][3]
        addi x29, x15, -3 # W[3][k]

        addi x30, x12, 4 # I[b][4]
        addi x31, x15, -4 # W[4][k]

        # calculate all 5 products

        mul x6, x12, x15 # p0 = I[b][0] * W[0][k]
        mul x7, x16, x17 # p1 = I[b][1] * W[1][k]
        mul x8, x18, x19 # p2 = I[b][2] * W[2][k]
        mul x9, x28, x29 # p3 = I[b][3] * W[3][k]
        mul x10, x30, x31 # p4 = I[b][4] * W[4][k]

        # accumulate products
        add x6, x6, x7 # p0 + p1
        add x8, x8, x9 # p2 + p3
        add x10, x10, x6 #  p4 + (p0 + p1)
        add x10, x10, x8 # total sum
            
        sw x10, 4(x22) # store accumulated result O[b][k] at write pointer
        addi x15, x15, -5 # next column of W starts 5 lower !

    # 3 k
        # prepare the remaining elements I[b][1-4] and W[1-4][k]

        addi x16, x12, 1 # I[b][1]
        addi x17, x15, -1 # W[1][k]

        addi x18, x12, 2 # I[b][2]
        addi x19, x15, -2 # W[2][k]

        addi x28, x12, 3 # I[b][3]
        addi x29, x15, -3 # W[3][k]

        addi x30, x12, 4 # I[b][4]
        addi x31, x15, -4 # W[4][k]

        # calculate all 5 products

        mul x6, x12, x15 # p0 = I[b][0] * W[0][k]
        mul x7, x16, x17 # p1 = I[b][1] * W[1][k]
        mul x8, x18, x19 # p2 = I[b][2] * W[2][k]
        mul x9, x28, x29 # p3 = I[b][3] * W[3][k]
        mul x10, x30, x31 # p4 = I[b][4] * W[4][k]

        # accumulate products
        add x6, x6, x7 # p0 + p1
        add x8, x8, x9 # p2 + p3
        add x10, x10, x6 #  p4 + (p0 + p1)
        add x10, x10, x8 # total sum
            
        sw x10, 8(x22) # store accumulated result O[b][k] at write pointer
        addi x15, x15, -5 # next column of W starts 5 lower !


    # 2 b
        addi x15, x13, 0 # reset column starting value of W (15)
        addi x12, x12, 5 # next row of I starts 5 higher !

        # 1 k

        # x12 = value of first element in row b: I[b][0]
        # x15 = value of first element in column k: W[0][k]

        # prepare the remaining elements I[b][1-4] and W[1-4][k]

        addi x16, x12, 1 # I[b][1]
        addi x17, x15, -1 # W[1][k]

        addi x18, x12, 2 # I[b][2]
        addi x19, x15, -2 # W[2][k]

        addi x28, x12, 3 # I[b][3]
        addi x29, x15, -3 # W[3][k]

        addi x30, x12, 4 # I[b][4]
        addi x31, x15, -4 # W[4][k]

        # calculate all 5 products

        mul x6, x12, x15 # p0 = I[b][0] * W[0][k]
        mul x7, x16, x17 # p1 = I[b][1] * W[1][k]
        mul x8, x18, x19 # p2 = I[b][2] * W[2][k]
        mul x9, x28, x29 # p3 = I[b][3] * W[3][k]
        mul x10, x30, x31 # p4 = I[b][4] * W[4][k]

        # accumulate products
        add x6, x6, x7 # p0 + p1
        add x8, x8, x9 # p2 + p3
        add x10, x10, x6 #  p4 + (p0 + p1)
        add x10, x10, x8 # total sum
            
        sw x10, 12(x22) # store accumulated result O[b][k] at write pointer
        addi x15, x15, -5 # next column of W starts 5 lower !

    # 2 k
        # prepare the remaining elements I[b][1-4] and W[1-4][k]

        addi x16, x12, 1 # I[b][1]
        addi x17, x15, -1 # W[1][k]

        addi x18, x12, 2 # I[b][2]
        addi x19, x15, -2 # W[2][k]

        addi x28, x12, 3 # I[b][3]
        addi x29, x15, -3 # W[3][k]

        addi x30, x12, 4 # I[b][4]
        addi x31, x15, -4 # W[4][k]

        # calculate all 5 products

        mul x6, x12, x15 # p0 = I[b][0] * W[0][k]
        mul x7, x16, x17 # p1 = I[b][1] * W[1][k]
        mul x8, x18, x19 # p2 = I[b][2] * W[2][k]
        mul x9, x28, x29 # p3 = I[b][3] * W[3][k]
        mul x10, x30, x31 # p4 = I[b][4] * W[4][k]

        # accumulate products
        add x6, x6, x7 # p0 + p1
        add x8, x8, x9 # p2 + p3
        add x10, x10, x6 #  p4 + (p0 + p1)
        add x10, x10, x8 # total sum
            
        sw x10, 16(x22) # store accumulated result O[b][k] at write pointer

        
        addi x15, x15, -5 # next column of W starts 5 lower !

    # 3 k
        # prepare the remaining elements I[b][1-4] and W[1-4][k]

        addi x16, x12, 1 # I[b][1]
        addi x17, x15, -1 # W[1][k]

        addi x18, x12, 2 # I[b][2]
        addi x19, x15, -2 # W[2][k]

        addi x28, x12, 3 # I[b][3]
        addi x29, x15, -3 # W[3][k]

        addi x30, x12, 4 # I[b][4]
        addi x31, x15, -4 # W[4][k]

        # calculate all 5 products

        mul x6, x12, x15 # p0 = I[b][0] * W[0][k]
        mul x7, x16, x17 # p1 = I[b][1] * W[1][k]
        mul x8, x18, x19 # p2 = I[b][2] * W[2][k]
        mul x9, x28, x29 # p3 = I[b][3] * W[3][k]
        mul x10, x30, x31 # p4 = I[b][4] * W[4][k]

        # accumulate products
        add x6, x6, x7 # p0 + p1
        add x8, x8, x9 # p2 + p3
        add x10, x10, x6 #  p4 + (p0 + p1)
        add x10, x10, x8 # total sum
            
        sw x10, 20(x22) # store accumulated result O[b][k] at write pointer

        
        addi x15, x15, -5 # next column of W starts 5 lower !

    # 3 b
        addi x15, x13, 0 # reset column starting value of W (15)
        addi x12, x12, 5 # next row of I starts 5 higher !

        # 1 k

        # x12 = value of first element in row b: I[b][0]
        # x15 = value of first element in column k: W[0][k]

        # prepare the remaining elements I[b][1-4] and W[1-4][k]

        addi x16, x12, 1 # I[b][1]
        addi x17, x15, -1 # W[1][k]

        addi x18, x12, 2 # I[b][2]
        addi x19, x15, -2 # W[2][k]

        addi x28, x12, 3 # I[b][3]
        addi x29, x15, -3 # W[3][k]

        addi x30, x12, 4 # I[b][4]
        addi x31, x15, -4 # W[4][k]

        # calculate all 5 products

        mul x6, x12, x15 # p0 = I[b][0] * W[0][k]
        mul x7, x16, x17 # p1 = I[b][1] * W[1][k]
        mul x8, x18, x19 # p2 = I[b][2] * W[2][k]
        mul x9, x28, x29 # p3 = I[b][3] * W[3][k]
        mul x10, x30, x31 # p4 = I[b][4] * W[4][k]

        # accumulate products
        add x6, x6, x7 # p0 + p1
        add x8, x8, x9 # p2 + p3
        add x10, x10, x6 #  p4 + (p0 + p1)
        add x10, x10, x8 # total sum
            
        sw x10, 24(x22) # store accumulated result O[b][k] at write pointer

        
        addi x15, x15, -5 # next column of W starts 5 lower !

    # 2 k
        # prepare the remaining elements I[b][1-4] and W[1-4][k]

        addi x16, x12, 1 # I[b][1]
        addi x17, x15, -1 # W[1][k]

        addi x18, x12, 2 # I[b][2]
        addi x19, x15, -2 # W[2][k]

        addi x28, x12, 3 # I[b][3]
        addi x29, x15, -3 # W[3][k]

        addi x30, x12, 4 # I[b][4]
        addi x31, x15, -4 # W[4][k]

        # calculate all 5 products

        mul x6, x12, x15 # p0 = I[b][0] * W[0][k]
        mul x7, x16, x17 # p1 = I[b][1] * W[1][k]
        mul x8, x18, x19 # p2 = I[b][2] * W[2][k]
        mul x9, x28, x29 # p3 = I[b][3] * W[3][k]
        mul x10, x30, x31 # p4 = I[b][4] * W[4][k]

        # accumulate products
        add x6, x6, x7 # p0 + p1
        add x8, x8, x9 # p2 + p3
        add x10, x10, x6 #  p4 + (p0 + p1)
        add x10, x10, x8 # total sum
            
        sw x10, 28(x22) # store accumulated result O[b][k] at write pointer

        
        addi x15, x15, -5 # next column of W starts 5 lower !

    # 3 k
        # prepare the remaining elements I[b][1-4] and W[1-4][k]

        addi x16, x12, 1 # I[b][1]
        addi x17, x15, -1 # W[1][k]

        addi x18, x12, 2 # I[b][2]
        addi x19, x15, -2 # W[2][k]

        addi x28, x12, 3 # I[b][3]
        addi x29, x15, -3 # W[3][k]

        addi x30, x12, 4 # I[b][4]
        addi x31, x15, -4 # W[4][k]

        # calculate all 5 products

        mul x6, x12, x15 # p0 = I[b][0] * W[0][k]
        mul x7, x16, x17 # p1 = I[b][1] * W[1][k]
        mul x8, x18, x19 # p2 = I[b][2] * W[2][k]
        mul x9, x28, x29 # p3 = I[b][3] * W[3][k]
        mul x10, x30, x31 # p4 = I[b][4] * W[4][k]

        # accumulate products
        add x6, x6, x7 # p0 + p1
        add x8, x8, x9 # p2 + p3
        add x10, x10, x6 #  p4 + (p0 + p1)
        add x10, x10, x8 # total sum
            
        sw x10, 32(x22) # store accumulated result O[b][k] at write pointer

        
        addi x15, x15, -5 # next column of W starts 5 lower !

    # 4 b
        addi x15, x13, 0 # reset column starting value of W (15)
        addi x12, x12, 5 # next row of I starts 5 higher !

        # 1 k

        # x12 = value of first element in row b: I[b][0]
        # x15 = value of first element in column k: W[0][k]

        # prepare the remaining elements I[b][1-4] and W[1-4][k]

        addi x16, x12, 1 # I[b][1]
        addi x17, x15, -1 # W[1][k]

        addi x18, x12, 2 # I[b][2]
        addi x19, x15, -2 # W[2][k]

        addi x28, x12, 3 # I[b][3]
        addi x29, x15, -3 # W[3][k]

        addi x30, x12, 4 # I[b][4]
        addi x31, x15, -4 # W[4][k]

        # calculate all 5 products

        mul x6, x12, x15 # p0 = I[b][0] * W[0][k]
        mul x7, x16, x17 # p1 = I[b][1] * W[1][k]
        mul x8, x18, x19 # p2 = I[b][2] * W[2][k]
        mul x9, x28, x29 # p3 = I[b][3] * W[3][k]
        mul x10, x30, x31 # p4 = I[b][4] * W[4][k]

        # accumulate products
        add x6, x6, x7 # p0 + p1
        add x8, x8, x9 # p2 + p3
        add x10, x10, x6 #  p4 + (p0 + p1)
        add x10, x10, x8 # total sum
            
        sw x10, 36(x22) # store accumulated result O[b][k] at write pointer

        
        addi x15, x15, -5 # next column of W starts 5 lower !

    # 2 k
        # prepare the remaining elements I[b][1-4] and W[1-4][k]

        addi x16, x12, 1 # I[b][1]
        addi x17, x15, -1 # W[1][k]

        addi x18, x12, 2 # I[b][2]
        addi x19, x15, -2 # W[2][k]

        addi x28, x12, 3 # I[b][3]
        addi x29, x15, -3 # W[3][k]

        addi x30, x12, 4 # I[b][4]
        addi x31, x15, -4 # W[4][k]

        # calculate all 5 products

        mul x6, x12, x15 # p0 = I[b][0] * W[0][k]
        mul x7, x16, x17 # p1 = I[b][1] * W[1][k]
        mul x8, x18, x19 # p2 = I[b][2] * W[2][k]
        mul x9, x28, x29 # p3 = I[b][3] * W[3][k]
        mul x10, x30, x31 # p4 = I[b][4] * W[4][k]

        # accumulate products
        add x6, x6, x7 # p0 + p1
        add x8, x8, x9 # p2 + p3
        add x10, x10, x6 #  p4 + (p0 + p1)
        add x10, x10, x8 # total sum
            
        sw x10, 40(x22) # store accumulated result O[b][k] at write pointer

        
        addi x15, x15, -5 # next column of W starts 5 lower !

    # 3 k
        # prepare the remaining elements I[b][1-4] and W[1-4][k]

        addi x16, x12, 1 # I[b][1]
        addi x17, x15, -1 # W[1][k]

        addi x18, x12, 2 # I[b][2]
        addi x19, x15, -2 # W[2][k]

        addi x28, x12, 3 # I[b][3]
        addi x29, x15, -3 # W[3][k]

        addi x30, x12, 4 # I[b][4]
        addi x31, x15, -4 # W[4][k]

        # calculate all 5 products

        mul x6, x12, x15 # p0 = I[b][0] * W[0][k]
        mul x7, x16, x17 # p1 = I[b][1] * W[1][k]
        mul x8, x18, x19 # p2 = I[b][2] * W[2][k]
        mul x9, x28, x29 # p3 = I[b][3] * W[3][k]
        mul x10, x30, x31 # p4 = I[b][4] * W[4][k]

        # accumulate products
        add x6, x6, x7 # p0 + p1
        add x8, x8, x9 # p2 + p3
        add x10, x10, x6 #  p4 + (p0 + p1)
        add x10, x10, x8 # total sum
            
        sw x10, 44(x22) # store accumulated result O[b][k] at write pointer
        # addi x14, x14, 4 # move write pointer to next word in matrix O
        
        # addi x15, x15, -5 # next column of W starts 5 lower !

        

    #######  STOP COUNTING CYCLES 
    addi x27, x0, 0  #indication of program end!  