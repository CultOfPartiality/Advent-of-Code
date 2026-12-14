package main

import (
	"os"
	"path/filepath"
	"strings"
	"time"
)

func readInput(filepath string) (s string) {
	content, _ := os.ReadFile(filepath)
	return strings.ReplaceAll(string(content), "\r\n", "\n")
}

func part1(filepath string) int {
	code := readInput(filepath)
	currentIndex := 0
	total := 0
	for _, char := range code {
		nextIndex := strings.IndexRune("roygbv", char)
		if nextIndex == currentIndex {
			total += 6
		} else {
			total += (6 + nextIndex - currentIndex) % 6
			currentIndex = nextIndex
		}
	}
	return total
}

func part2(filepath string) int {
	code := readInput(filepath)

	currentIndex := 0 // This puts us at 'r'
	total := 0
	var instructionsRemaining [6]int
	for _, char := range code {
		instructionsRemaining[strings.IndexRune("roygbv", char)]++
	}

	for i := 0; i < len(code); i++ {
		// Work out the best jump, then decrement that instruction by 1
		bestJumpIndex := currentIndex
		for true {
			if instructionsRemaining[bestJumpIndex] > 0 {
				instructionsRemaining[bestJumpIndex]--
				break
			}
			bestJumpIndex = (bestJumpIndex + 5) % 6 //+5 is equivelant to -1
		}
		// Perform the jump, update our current location by changing the index in roygbv
		if bestJumpIndex == currentIndex {
			total += 6
		} else {
			total += (6 + bestJumpIndex - currentIndex) % 6
			currentIndex = bestJumpIndex
		}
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
	test(part1, "../testcases/test1.txt", 16)
	test(part1, "../input.txt", 3865)
	result := part1("../input.txt")
	println("Part 1: ", result)

	test(part2, "../testcases/test2.txt", 32)
	test(part2, "../testcases/test3.txt", 33)
	test(part2, "../testcases/test4.txt", 55)
	test(part2, "../testcases/test5.txt", 103)
	test(part2, "../input.txt", 6271)
	result = part2("../input.txt")
	println("Part 2: ", result)
}
