package main

import (
	"os"
	"path/filepath"
	"strconv"
	"strings"
)

func readInput(filepath string) (s string) {
	content, _ := os.ReadFile(filepath)
	return strings.ReplaceAll(string(content), "\r\n", "\n")
}

func part1(filepath string) (result int) {
	//Get the input into an array of numbers. We'll count using an array, max size in inputs are 3 digits
	rawInput := readInput(filepath)
	numbers := strings.Split(rawInput, "\n")
	var buckets [1000]int
	for i := 0; i < len(numbers); i++ {
		num, _ := strconv.Atoi(numbers[i])
		buckets[num]++
	}

	maxIndexes := []int{0, 0, 0}
	for i := 0; i < 1000; i++ {
		if buckets[i] > buckets[maxIndexes[0]] {
			maxIndexes[2] = maxIndexes[1]
			maxIndexes[1] = maxIndexes[0]
			maxIndexes[0] = i
		} else if buckets[i] > buckets[maxIndexes[1]] {
			maxIndexes[2] = maxIndexes[1]
			maxIndexes[1] = i
		} else if buckets[i] > buckets[maxIndexes[2]] {
			maxIndexes[2] = i
		}
	}
	return maxIndexes[0] * maxIndexes[1] * maxIndexes[2]
}

func part2(filepath string) (result int) {
	//Get the input into an array of numbers. We'll count using an array, max size in inputs are 3 digits
	rawInput := readInput(filepath)
	numbers := strings.Split(rawInput, "\n")
	var buckets [1000]int
	for i := 0; i < len(numbers); i++ {
		num, _ := strconv.Atoi(numbers[i])
		buckets[num]++
	}

	maxIndexes := []int{0, 0, 0}
	for i := 0; i < 1000; i++ {
		if buckets[i] == 0 {
			continue
		}
		if maxIndexes[0] == 0 || buckets[i] < buckets[maxIndexes[0]] {
			maxIndexes[2] = maxIndexes[1]
			maxIndexes[1] = maxIndexes[0]
			maxIndexes[0] = i
		} else if buckets[i] < buckets[maxIndexes[1]] {
			maxIndexes[2] = maxIndexes[1]
			maxIndexes[1] = i
		} else if buckets[i] < buckets[maxIndexes[2]] {
			maxIndexes[2] = i
		}
	}
	return maxIndexes[0] * maxIndexes[1] * maxIndexes[2]
}

func test(function func(string) int, inputFilePath string, expect int) {
	_, filename := filepath.Split(inputFilePath)
	print("Testing \"", filename, "\": ")
	got := function(inputFilePath)
	if expect != got {
		println("✗ Expected ", expect, ", got", got)
		os.Exit(-1)
	} else {
		println("✓ Passed")
	}
}

func main() {
	test(part1, "../testcases/test1.txt", 186276)
	test(part1, "../input.txt", 65837772)
	result := part1("../input.txt")
	println("Part 1: ", result)

	test(part2, "../testcases/test1.txt", 193050)
	test(part2, "../input.txt", 49776384)
	result = part2("../input.txt")
	println("Part 2: ", result)
}
