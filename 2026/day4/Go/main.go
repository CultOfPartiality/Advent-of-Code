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

func foldUntilValid(barcode string) (length int) {

	length = 0
	for true {
		length++
		valid := true
		for colIndex := 0; colIndex < length; colIndex++ {
			var pot byte = '?'
			for chunkIndex := colIndex; chunkIndex < len(barcode); chunkIndex += length {
				if barcode[chunkIndex] == '?' {
					continue
				}
				if pot == '?' {
					pot = barcode[chunkIndex]
				} else if pot != barcode[chunkIndex] {
					valid = false
					break
				}
			}
			if !valid {
				break
			}
		}
		if valid {
			break
		}
	}

	return
}

func part1(filepath string) int {
	lines := strings.Split(readInput(filepath), "\n")
	total := 0
	for _, barcode := range lines {
		total += foldUntilValid(barcode)
	}
	return total
}

func part2(filepath string) int {
	barcode := strings.ReplaceAll(readInput(filepath), "\n", "")
	return foldUntilValid(barcode)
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
	test(part1, "../input.txt", 7968)
	result := part1("../input.txt")
	println("Part 1: ", result)

	test(part2, "../testcases/test2.txt", 16)
	test(part2, "../input.txt", 1978)
	result = part2("../input.txt")
	println("Part 2: ", result)
}
