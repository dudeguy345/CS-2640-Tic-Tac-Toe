# CS 2640 Final Project
# Quan Cao
# Nhat Pham
# Lewis Nguyen
# Trung Tran

.include "macros.asm"

.data
intro: .asciiz "----------Tic Tac Toe----------\nTo play the game, the player must input a number from 0 to 8 in order to choose which position to play.\nThe positions are as following: \n"
menu: .asciiz "Firstly, please select your game mode: \n (1) Multiplayer \n (2) Single Player vs Bot\n"
playerStr: .asciiz "Player\n"
botStr: .asciiz "Bot\n"

tutorialBoard: .word '0', '1', '2', '3', '4', '5', '6', '7', '8'
boardArray: .word '-', '-', '-', '-', '-', '-', '-', '-', '-'
chars:      .word 'x', 'o'
	
winnerString:    .asciiz "Winner: "
drawString:      .asciiz "It's a draw!\n"
playAgainString: .asciiz "Play again? Enter 1 for Yes, 0 for No: "
thanksString:    .asciiz "Thank you for playing!\n"

.text
#Printing out the tutorial for the board locations
main:
	printStr(intro)
	printBoard(tutorialBoard)
	
#Printing the menu and getting the user's input for the mode selection
modeMenu:
	printStr(menu)
	getInt
	
	#Checking if the user's input was valid
	blt $v0, 1, modeError
	bgt $v0, 2, modeError
	
	move $s2, $v0 #Saving the valid input for mode in $s2
	j newGame
	
#Printing out the error input and prompt the user for another input
modeError: 
	printStr(errorString)
	j modeMenu

# start new game (reset board & current player)
newGame:
	# reset all 9 cells of the board to '-'
	la  $t0, boardArray 	# address of first cell
	li  $t1, '-'		# value for empty
	li  $t2, 9		# counter = 9 cells

resetBoardLoop:
	sw  $t1, 0($t0)		# store '-' into current cell
	addi $t0, $t0, 4	# move to next word
	addi $t2, $t2, -1	# decrement counter
	bgtz $t2, resetBoardLoop
	
	li  $t0, 0		#resest the bot's flag
	sw  $t0, cornerPlayed

	# print fresh board
	printBoard(boardArray)
	
	# start with player 'x'
	li  $s0, 'x'	# $s0 = current player
	
	
# main game loop
gameLoop:
	# current player plays
	play(boardArray, $s0, $s2)

	# check if current player wins
checks:
	printBoard(boardArray)
	checkWin(boardArray, $s0)
	beq $v0, 1, winnerFound		# if $v0 == 1, winner
	# check for draw (no empty '-')
	la  $t0, boardArray	# scan board
	li  $t1, '-'
	li  $t2, 9		# 9 cells

checkEmptyLoop:
	lw  $t3, 0($t0)
	beq $t3, $t1, notDraw		# found an empty cell -> not draw
	addi $t0, $t0, 4
	addi $t2, $t2, -1
	bgtz $t2, checkEmptyLoop	# keep scanning if cells left
	# if we got here, no empty cell found => draw
	j drawFound

notDraw:
	# no win and not a draw, switch player and continue
	switchPlayer($s0)
	beq $s0, 'x', gameLoop #Special case check to prevent the bot mode looping
	beq $s2, 2, botMode
	j gameLoop

# win handling
winnerFound:
	printStr(lineBreak)
	printStr(winnerString)
	beq $s2, 2, spWinStr
	
#Multiplayer win case, print out the winning player's char
	li  $v0, 11 	# print char syscall
	move $a0, $s0 	# winning player's char
	syscall
	endl
	j askNewGame
#Singleplayer win case, print out if the bot won or the player won.
spWinStr:
    	lw  $t0, chars
    	beq $s0, $t0, playerWin   # check actual current player
	#Bot win case
	printStr(botStr)
	j askNewGame
playerWin:
	printStr(playerStr)
	j askNewGame
	

# draw handling
drawFound:
	printStr(lineBreak)
	printStr(drawString)
	j askNewGame

# ask for new game or exit
askNewGame:
	printStr(playAgainString)
	getInt	# user input -> $v0
	
	beq $v0, $zero, endProgram	# if 0 -> exit

	li  $t0, 1
	beq $v0, $t0, newGame	# if 1 -> start a new game

	# if not 0 or 1, show error and ask again
	printStr(errorString)
	j askNewGame	# anything non-zero -> play again

botMode:
	botPlay(boardArray, $s0)
	j checks

endProgram:
	printStr(lineBreak)
	printStr(thanksString)
	exit
