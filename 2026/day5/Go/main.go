package main

import (
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"
)

func readInput(filepath string) (s string) {
	content, _ := os.ReadFile(filepath)
	return strings.ReplaceAll(string(content), "\r\n", "\n")
}

const (
	bksp = iota
	oct
	add
	mul
	div
	swap
)

type button struct {
	op   int
	val1 int
	val2 int
}

type state struct {
	nextButton     button
	currentValue   int
	buttonsPressed int
}

func ParseButtons(rawButtons []string) []button {

	buttons := make([]button, len(rawButtons))
	for i, v := range rawButtons {
		if v[1] == '*' {
			buttons[i].op = mul
			buttons[i].val1 = int(v[2] - '0')
		} else if v[1] == '/' {
			buttons[i].op = div
			buttons[i].val1 = int(v[2] - '0')
		} else if v == "[oct]" {
			buttons[i].op = oct
		} else if v == "[bksp]" {
			buttons[i].op = bksp
		} else if len(v) == 6 && v[2:4] == "->" {
			buttons[i].op = swap
			buttons[i].val1 = int(v[1] - '0')
			buttons[i].val2 = int(v[4] - '0')
		} else {
			buttons[i].op = add
			buttons[i].val1 = int(v[1] - '0')
		}
	}

	return buttons
}

func ModifyValue(val int, button button) (newVal int) {

	switch op := button.op; op {
	case bksp:
		newVal = val / 10
	case oct:
		oct := strconv.FormatInt(int64(val), 8)
		newVal, _ = strconv.Atoi(oct)
	case add:
		newVal = val*10 + button.val1
	case mul:
		newVal = val * button.val1
	case div:
		newVal = val / button.val1
	case swap:
		str := strconv.Itoa(val)
		str = strings.ReplaceAll(str, strconv.Itoa(button.val1), strconv.Itoa(button.val2))
		newVal, _ = strconv.Atoi(str)
	}
	return
}

func part1(filepath string) int {

	rawButtons := strings.Split(readInput(filepath), " ")
	buttons := ParseButtons(rawButtons)

	// Setup a stack to use to search through the options, pre-populating with each button next to press
	// We also need to keep track of what numbers we find
	var searchStack []state
	for _, v := range buttons {
		newState := state{nextButton: v, currentValue: 0, buttonsPressed: 0}
		searchStack = append(searchStack, newState)
	}

	numbersFound := make(map[int]int)

	// Work though the stack
	for len(searchStack) > 0 {
		var newState state
		// Pop
		newState, searchStack = searchStack[len(searchStack)-1], searchStack[:len(searchStack)-1]

		newState.buttonsPressed++
		newState.currentValue = ModifyValue(newState.currentValue, newState.nextButton)
		numbersFound[newState.currentValue] = 1

		if newState.buttonsPressed == 3 {
			continue
		}

		// Add the next buttons to check to the stack
		for _, v := range buttons {
			nextState := state{nextButton: v, currentValue: newState.currentValue, buttonsPressed: newState.buttonsPressed}
			searchStack = append(searchStack, nextState)
		}
	}

	total := 0
	for num := range numbersFound {
		total += num
	}

	return total
}

func part2(filepath string) int {

	rawButtons := strings.Split(readInput(filepath), " ")
	buttons := ParseButtons(rawButtons)

	// Setup a stack to use to search through the options, pre-populating with each button next to press
	// We also need to keep track of what numbers we find
	var searchStack []state
	for _, v := range buttons {
		newState := state{nextButton: v, currentValue: 0, buttonsPressed: 0}
		searchStack = append(searchStack, newState)
	}

	numbersFound := make(map[int]int)

	// Work though the stack
	for len(searchStack) > 0 {
		var newState state
		// Pop
		newState, searchStack = searchStack[len(searchStack)-1], searchStack[:len(searchStack)-1]

		// newState.buttonsPressed is now unused, but we'll keep the struct the same for part 1 & 2
		newState.currentValue = ModifyValue(newState.currentValue, newState.nextButton)

		_, alreadyFound := numbersFound[newState.currentValue]
		if newState.currentValue > 9999 || alreadyFound {
			continue
		}
		numbersFound[newState.currentValue] = 1

		// Add the next buttons to check to the stack
		for _, v := range buttons {
			nextState := state{nextButton: v, currentValue: newState.currentValue, buttonsPressed: newState.buttonsPressed}
			searchStack = append(searchStack, nextState)
		}
	}

	total := 0
	for num := range numbersFound {
		total += num
	}

	return total
}

func test(function func(string) int, inputFilePath string, expect int) {
	_, filename := filepath.Split(inputFilePath)
	print("Testing \"", filename, "\": ")
	startTime := time.Now()
	got := function(inputFilePath)
	elapsed := time.Since(startTime)
	if expect != got {
		println("✗ Expected ", expect, ", got", got)
		os.Exit(-1)
	} else {
		println("✓ Passed (", elapsed.Seconds(), "s)")
	}
}

func main() {
	test(part1, "../testcases/test1.txt", 4268)
	test(part1, "../input.txt", 23972)
	result := part1("../input.txt")
	println("Part 1: ", result)

	test(part2, "../testcases/test1.txt", 35332647)
	test(part2, "../input.txt", 41361389)
	result = part2("../input.txt")
	println("Part 2: ", result)
}
