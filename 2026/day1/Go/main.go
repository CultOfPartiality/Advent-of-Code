package main

import (
	"os"
	"path/filepath"
	"slices"
	"strconv"
	"strings"
)

func readInput(filepath string) (s string) {
	content, _ := os.ReadFile(filepath)
	return strings.ReplaceAll(string(content), "\r\n", "\n")
}

func buildBuckets(filepath string) (buckets [1000]int) {
	//Get the input into an array of numbers. We'll count using an array, max size in inputs are 3 digits
	numbers := strings.Split(readInput(filepath), "\n")
	for _, number := range numbers {
		num, _ := strconv.Atoi(number)
		buckets[num]++
	}
	return
}

func part1(filepath string) int {

	buckets := buildBuckets(filepath)

	// Get just the non-zero indexes
	var indexes []int
	for i, v := range buckets {
		if v > 0 {
			indexes = append(indexes, i)
		}
	}
	// Sort the indexes, largest bucket to smallest
	slices.SortFunc(indexes, func(a, b int) int { return buckets[b] - buckets[a] })

	return indexes[0] * indexes[1] * indexes[2]
}

func part2(filepath string) int {

	buckets := buildBuckets(filepath)

	// Get just the non-zero indexes
	var indexes []int
	for i, v := range buckets {
		if v > 0 {
			indexes = append(indexes, i)
		}
	}
	// Sort the indexes, smallest bucket to largest
	slices.SortFunc(indexes, func(a, b int) int { return buckets[a] - buckets[b] })

	return indexes[0] * indexes[1] * indexes[2]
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
