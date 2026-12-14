package main

import (
	"maps"
	"os"
	"path/filepath"
	"slices"
	"strings"
	"time"
)

func readInput(filepath string) (s string) {
	content, _ := os.ReadFile(filepath)
	return strings.ReplaceAll(string(content), "\r\n", "\n")
}

func part1(filepath string) int {
	lines := strings.Split(readInput(filepath), "\n")
	width := len(lines[0])
	total := 0

	//Store the location of each tree
	trees := make(map[int]bool)
	for y, row := range lines {
		for x, val := range row {
			if val == '#' {
				trees[y*width+x] = true
			}
		}
	}

	//Foreach tree, check along x for another tree
	for key := range trees {
		x := key % width
		y := key / width

		for x2 := x + 1; x2 < width; x2++ {
			//Find the top right tree
			if !trees[y*width+x2] {
				continue
			}
			sideLength := x2 - x
			//Bottom left
			if !trees[(y+sideLength)*width+x] {
				continue
			}
			//Bottom right
			if !trees[(y+sideLength)*width+x2] {
				continue
			}

			//If we get here, it must be a square
			total++
		}
	}
	return total
}

func InvalidCoord(x int, y int, width int, height int) bool {
	return x < 0 || x >= width || y < 0 || y >= height
}

func part2(filepath string) int {
	lines := strings.Split(readInput(filepath), "\n")
	height := len(lines)
	width := len(lines[0])
	total := 0

	//Store the location of each tree
	trees := make(map[int]bool)
	for y, row := range lines {
		for x, val := range row {
			if val == '#' {
				trees[y*width+x] = true
			}
		}
	}
	keys := slices.Collect(maps.Keys(trees))

	//Foreach tree, compare against every other tree.
	for i1 := 0; i1 < len(trees); i1++ {
		for i2 := i1 + 1; i2 < len(trees); i2++ {
			x1, y1 := keys[i1]%width, keys[i1]/width
			x2, y2 := keys[i2]%width, keys[i2]/width

			//We're looking for the top or top right of a square, so ignore verticals (since they'll have a matching horizontal)
			//Points also need to be aligned for a top right edge. We'll swap 1 and 2 to make 1 the top left point
			if x1 == x2 ||
				!(x1 < x2 && y1 <= y2) && !(x1 > x2 && y1 >= y2) {
				continue
			}
			if x1 > x2 {
				x1, x2 = x2, x1
				y1, y2 = y2, y1
			}

			//We now know we've got a unique top or top right edge. Check for the two lower trees
			//The x and y values can't be outside the map
			//Once we know the coordinates are valid, those points still need to be trees
			dx, dy := max(x1-x2, x2-x1), max(y1-y2, y2-y1) //No absolute integer function?
			x3, y3 := x2-dy, y2+dx
			x4, y4 := x1-dy, y1+dx
			if InvalidCoord(x3, y3, width, height) ||
				InvalidCoord(x4, y4, width, height) {
				continue
			}
			if !trees[y3*width+x3] || !trees[y4*width+x4] {
				continue
			}

			//If we get here: it's a valid square!
			total++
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
	test(part1, "../testcases/test1.txt", 1)
	test(part1, "../testcases/test2.txt", 1)
	test(part1, "../testcases/test3.txt", 2)
	test(part1, "../testcases/test4.txt", 5)
	test(part1, "../testcases/test5.txt", 30)
	test(part1, "../input.txt", 275)
	result := part1("../input.txt")
	println("Part 1: ", result)

	test(part2, "../testcases/test2_1.txt", 1)
	test(part2, "../testcases/test2_2.txt", 1)
	test(part2, "../testcases/test2_3.txt", 6)
	test(part2, "../testcases/test2_5.txt", 196)
	test(part2, "../input.txt", 906)
	result = part2("../input.txt")
	println("Part 2: ", result)
}
