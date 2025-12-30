.data
lineBreak: .asciiz "\n"
space: .asciiz " "
separator: .asciiz "|"
boardDashRow: .asciiz "-------------"
empty: .word '-'
playerTurnStr: .asciiz "Player's turn."
botTurnStr: .asciiz "Bot's turn: \n"
promptString: .asciiz " Please input a number from 0 to 8 to play: "
leftParen: .asciiz "("
rightParen: .asciiz ")"
errorString: .asciiz "Invalid input detected! Please try again.\n"
cornerPlayed: .word 0 #flag if the bot played in one of the corners

# Macro to print a string, %str: an address to the string
.macro printStr(%str)
	li $v0, 4
	la $a0, %str
	syscall
.end_macro

# Macro to get an integer from the user, the value is stored in $v0
.macro getInt
	li $v0, 5
	syscall
.end_macro

# Macro to print a char, %reg: the register with the address of the char
.macro printCharRegAdd(%reg)
lw $a0, (%reg)
li $v0, 11
syscall
.end_macro

#Macro to print a char, %reg: the register with the value of the char
.macro printChar(%reg)
move $a0, %reg
li $v0, 11
syscall
.end_macro

# Macro to exit the program
.macro exit
	li $v0, 10
	syscall
.end_macro

# Macro to print a line break
.macro endl
printStr(lineBreak)
.end_macro

# %boardArr: array with the board data, $t0: outer loop increment, 
# $t1: check if row is dash or char row, $t2: array address, $t3: charRow loop increment 
.macro printBoard(%boardArr)
	li $t0, 0
	la $t2, %boardArr
loop:
	rem $t1, $t0, 2
	beq $t1, 0, dashRow
	beq $t1, 1, charRow
dashRow:
	printStr(boardDashRow)
	j incLoop
charRow:
	li $t3, 0
	printStr(separator)
charLoop:
	printStr(space)
	printCharRegAdd($t2)
	printStr(space)
	printStr(separator)
	addi $t2, $t2, 4
	addi $t3, $t3, 1
	blt $t3, 3, charLoop
	
	j incLoop
incLoop:
	endl
	addi $t0, $t0, 1
	blt $t0, 7, loop
.end_macro

# %boardArr: address to the array with the board data, %char: a register loaded with the character to play,
# $t0: shifted index for the char in the board arrary, $t1: the character at the inputted index in the board,
# $t2: the empty char to check if the location in the array is empty or not.
.macro play(%boardArr, %char, %mode) 
getInput:
	beq %mode, 2, printPlayer #Printing "Player's turn" instead of their symbol if in bot mode
	printStr(leftParen)
	printChar(%char)
	printStr(rightParen)
	
printPrompt:
	printStr(promptString)
	getInt
	sll $t0, $v0, 2
	
	blt $t0, $zero, error
	bgt $t0, 32, error
	
	lw $t1, %boardArr($t0)
	lw $t2, empty
	beq $t1, $t2, playChar
error:
	printStr(errorString)
	j getInput
	
printPlayer:
	printStr(playerTurnStr)
	j printPrompt
	
playChar:
	move $t2, %char
	sw $t2, %boardArr($t0)
	
.end_macro

#Check for moves for the bot to win or block the player's winning move, stores the index of the location to play in $v0, -1 if none applicable, %boardArr: board array address, %char: char literal of the character to check
.macro checkToPlay(%boardArr, %char)
	#Loading the entire board onto temporary arrays
	lw $t0, %boardArr
	lw $t1, %boardArr+4
	lw $t2, %boardArr+8
	lw $t3, %boardArr+12
	lw $t4, %boardArr+16
	lw $t5, %boardArr+20
	lw $t6, %boardArr+24
	lw $t7, %boardArr+28
	lw $t8, %boardArr+32
	
	lw $t9, empty
	li $s1, %char
	li $v0, -1
	
	#Row checks
row12:
	beq $t1, $t2, empRow0
row02:
	beq $t0, $t2, empRow1
row01:
	beq $t0, $t1, empRow2
	
row45:
	beq $t4, $t5, empRow3
row35:
	beq $t3, $t5, empRow4
row34:
	beq $t3, $t4, empRow5
	
row78:
	beq $t7, $t8, empRow6
row68:
	beq $t6, $t8, empRow7
row67:
	beq $t6, $t7, empRow8
	
	#Column checks
col36:
	beq $t3, $t6, empCol0
col06:
	beq $t0, $t6, empCol3
col03:
	beq $t0, $t3, empCol6
	
col47:
	beq $t4, $t7, empCol1
col17:
	beq $t1, $t7, empCol4
col14:
	beq $t1, $t4, empCol7
	
col58:
	beq $t5, $t8, empCol2
col28:
	beq $t2, $t8, empCol5
col25:
	beq $t2, $t5, empCol8
	
	#Diagonal checks
diag48:
	beq $t4, $t8, diagEmp0
diag08:
	beq $t0, $t8, diagEmpL4
diag04:
	beq $t0, $t4, diagEmp8
	
diag46:
	beq $t4, $t6, diagEmp2
diag26:
	beq $t2, $t6, diagEmpR4
diag24:
	beq $t2, $t4, diagEmp6
	
	j done #Jumping to done to finish the macro if there is nothing to play

	#Checking to play in the location by seeing if the 2 locations surrounding it are empty and the location itself is not, move onto the next check otherwise.
	
#Further row checks
empRow0:
	bne $t0, $t9, row02
	bne $t1, $s1, row02
	li $v0, 0
	j done
	
empRow1:
	bne $t1, $t9, row01
	bne $t0, $s1, row01
	li $v0, 1
	j done
	
empRow2:
	bne $t2, $t9, row45
	bne $t1, $s1, row45
	li $v0, 2
	j done

empRow3:
	bne $t3, $t9, row35
	bne $t4, $s1, row35
	li $v0, 3
	j done

empRow4:
	bne $t4, $t9, row34
	bne $t3, $s1, row34
	li $v0, 4
	j done
empRow5:
	bne $t5, $t9, row78
	bne $t3, $s1, row78
	li $v0, 5
	j done
empRow6:
	bne $t6, $t9, row68
	bne $t7, $s1, row68
	li $v0, 6
	j done
empRow7:
	bne $t7, $t9, row67
	bne $t6, $s1, row67
	li $v0, 7
	j done
empRow8:
	bne $t8, $t9, col36
	bne $t7, $s1, col36
	li $v0, 8
	j done
#Further column checks
empCol0:
	bne $t0, $t9, col06
	bne $t3, $s1, col06
	li $v0, 0
	j done
empCol3:
	bne $t3, $t9, col03
	bne $t0, $s1, col03
	li $v0, 3
	j done
empCol6:
	bne $t6, $t9, col47
	bne $t3, $s1, col47
	li $v0, 6
	j done
empCol1:
	bne $t1, $t9, col17
	bne $t4, $s1, col17
	li $v0, 1
	j done
empCol4:
	bne $t4, $t9, col14
	bne $t1, $s1, col14
	li $v0, 4
	j done
empCol7:
	bne $t7, $t9, col58
	bne $t1, $s1, col58
	li $v0, 7
	j done
empCol2:
	bne $t2, $t9, col28
	bne $t5, $s1, col28
	li $v0, 2
	j done
empCol5:
	bne $t5, $t9, col25
	bne $t2, $s1, col25
	li $v0, 5
	j done
empCol8:
	bne $t8, $t9, diag48
	bne $t2, $s1, diag48
	li $v0, 8
	j done
#Further diagonal checks
diagEmp0:
	bne $t0, $t9, diag08
	bne $t4, $s1, diag08
	li $v0, 0
	j done
diagEmpL4:
	bne $t4, $t9, diag04
	bne $t0, $s1, diag04
	li $v0, 4
	j done
diagEmp8:
	bne $t8, $t9, diag46
	bne $t0, $s1, diag46
	li $v0, 8
	j done
diagEmp2:
	bne $t2, $t9, diag26
	bne $t4, $s1, diag26
	li $v0, 2
	j done
diagEmpR4:
	bne $t4, $t9, diag24
	bne $t2, $s1, diag24
	li $v0, 4
	j done
diagEmp6:
	bne $t6, $t9, done
	bne $t2, $s1, done
	li $v0, 6
	j done

done:	
.end_macro
# Generates random number to determine bot's move, answer is stored in $t4
.macro generateRandomNumber
	li $v0, 42 	# code for random num
	li $a1, 9 	# range 0 to 8
	syscall 	# num stored in $a0
	move $t4, $a0 	# storage purposes
.end_macro

# Bot's move
.macro botPlay(%boardArr, %char) 
	printStr(botTurnStr)
#Checking for moves that will make the bot win
	checkToPlay(%boardArr, 'o')
	bne $v0, -1, playCheckedChar
	
#Checking for moves that will block the player's winning move
	checkToPlay(%boardArr, 'x')
	bne $v0, -1, playCheckedChar

#Checking to play the center and 1 corner
	#Loading in the empty character and the address of the board for the move commands ahead
	lw  $t8, empty
	la  $t0, %boardArr

	# take center if free
	lw  $t1, 16($t0)
	beq $t1, $t8, playCenter

	# if corner already played -> random
	lw  $t2, cornerPlayed
	bne $t2, $zero, randomMove

cornerRetry:
	#Generating a random number and truncating it to the range 0-3
	generateRandomNumber
	rem $t4, $t4, 4

	#Cases to randomly select a corner to play
	beq $t4, 0, tryC0
	beq $t4, 1, tryC2
	beq $t4, 2, tryC6
	j tryC8
#Checking if the randomly selected corner is free, if not then choose another random corner
tryC0:
	lw  $t1, 0($t0)
	beq $t1, $t8, playC0
	j cornerRetry

tryC2:
	lw  $t1, 8($t0)
	beq $t1, $t8, playC2
	j cornerRetry

tryC6:
	lw  $t1, 24($t0)
	beq $t1, $t8, playC6
	j cornerRetry

tryC8:
	lw  $t1, 32($t0)
	beq $t1, $t8, playC8
	j cornerRetry

#Choosing a random location to play
randomMove:
getRNG:
	generateRandomNumber
	sll $t4, $t4, 2
	lw $t1, %boardArr($t4)
	lw $t2, empty
	beq $t1, $t2, playCharRand
	j getRNG
#Playing in the random location
playCharRand:
	move $t2, %char
	sw $t2, %boardArr($t4)
	j done
#Playing in the checked cases
playCheckedChar:
	move $t2, %char
	sll $v0, $v0, 2
	sw $t2, %boardArr($v0)
	j done
#Playing in the center and corners
playCenter:
	sw  %char, 16($t0)
	j done
playC0:
	sw  %char, 0($t0)
	j setCornerPlayed
playC2:
	sw  %char, 8($t0)
	j setCornerPlayed
playC6:
	sw  %char, 24($t0)
	j setCornerPlayed
playC8:
	sw  %char, 32($t0)
setCornerPlayed:
	li  $t3, 1
	sw  $t3, cornerPlayed
done:
.end_macro

# %reg: register that stores the player character ('x' or 'o')
.macro switchPlayer(%reg)
	li $t0, 'x'              # compare with 'x'
	beq %reg, $t0, switchToO # if current == 'x', go to 'o'
	li %reg, 'x'             # otherwise set to 'x'
	j switchDone

switchToO:
	li %reg, 'o'             # set to 'o'

switchDone:
.end_macro

# %boardArr: board array label
# %char: player char to check ('x' or 'o')
# Returns: $v0 = 1 if win, 0 if no win
.macro checkWin(%boardArr, %char)
	la  $t0, %boardArr	# base address of board
	move $t9, %char		# char we are checking for
	
	# load all 9 cells
	lw $t1, 0($t0)	# index 0
	lw $t2, 4($t0)	# index 1
	lw $t3, 8($t0)	# index 2
	lw $t4, 12($t0)	# index 3
	lw $t5, 16($t0)	# index 4
	lw $t6, 20($t0)	# index 5
	lw $t7, 24($t0)	# index 6
	lw $t8, 28($t0)	# index 7
	lw $s1, 32($t0)	# index 8

	# assume no win
	li $v0, 0

checkRow1:
	bne $t1, $t9, checkRow2
	bne $t2, $t9, checkRow2
	bne $t3, $t9, checkRow2
	li $v0, 1
	j checkWinEnd

checkRow2:
	bne $t4, $t9, checkRow3
	bne $t5, $t9, checkRow3
	bne $t6, $t9, checkRow3
	li $v0, 1
	j checkWinEnd

checkRow3:
	bne $t7, $t9, checkCol1
	bne $t8, $t9, checkCol1
	bne $s1, $t9, checkCol1
	li $v0, 1
	j checkWinEnd

checkCol1:
	bne $t1, $t9, checkCol2
	bne $t4, $t9, checkCol2
	bne $t7, $t9, checkCol2
	li $v0, 1
	j checkWinEnd

checkCol2:
	bne $t2, $t9, checkCol3
	bne $t5, $t9, checkCol3
	bne $t8, $t9, checkCol3
	li $v0, 1
	j checkWinEnd

checkCol3:
	bne $t3, $t9, checkDiag1
	bne $t6, $t9, checkDiag1
	bne $s1, $t9, checkDiag1
	li $v0, 1
	j checkWinEnd

checkDiag1:
	bne $t1, $t9, checkDiag2
	bne $t5, $t9, checkDiag2
	bne $s1, $t9, checkDiag2
	li $v0, 1
	j checkWinEnd

checkDiag2:
	bne $t3, $t9, noWin
	bne $t5, $t9, noWin
	bne $t7, $t9, noWin
	li $v0, 1
	j checkWinEnd

noWin:
	li $v0, 0

checkWinEnd:
.end_macro






