package main

import (
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"
)

type lightInfo struct {
	name           int
	connections    [4]int
	distFromCorner int
}

func readInput(filepath string) (s string) {
	content, _ := os.ReadFile(filepath)
	return strings.ReplaceAll(string(content), "\r\n", "\n")
}

func part1(filepath string) int {
	//Build the grid
	grid := make([]lightInfo, 0, 20)
	//TODO need to create lights for any connections too!!!
	for rule := range strings.SplitSeq(readInput(filepath), "\n") {
		var light lightInfo
		parts := strings.Split(rule, "-")
		light.name, _ = strconv.Atoi(parts[0])
		light.distFromCorner = -1
		for i, conn := range strings.Split(parts[1], ",") {
			light.connections[i], _ = strconv.Atoi(conn)
		}
		if light.name >= len(grid) {
			padExtras := (light.name + 1) - len(grid)
			grid = append(grid, make([]lightInfo, padExtras)...)
		}
		grid[light.name] = light
	}
	//Build up the unspecified connections
	for i, light := range grid {
		if i == 0 {
			continue
		}
		for _, conn := range light.connections {
			if conn == 0 {
				continue
			}
			for i := 0; i < 4; i++ {
				if grid[conn].connections[i] == 0 {
					grid[conn].connections[i] = light.name
					break
				}
			}
		}
	}

	var searchSpace []int
	for _, light := range grid {
		if light.connections[1] != 0 && light.connections[2] == 0 { //corner
			light.distFromCorner = 0
			searchSpace = append(searchSpace, light.name)
		}
	}

	for len(searchSpace) > 0 {
		var lightName int
		lightName, searchSpace = searchSpace[len(searchSpace)-1], searchSpace[:len(searchSpace)-1]
		light := grid[lightName]

		for _, conn := range light.connections {
			if conn == 0 {
				continue
			}
			connection := grid[conn]
			if connection.distFromCorner == -1 {
				connection.distFromCorner = light.distFromCorner + 1
				searchSpace = append(searchSpace, connection.name)
			}
		}
	}

	return 1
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
	test(part1, "../testcases/test1.txt", 6)
	test(part1, "../input.txt", 7968)
	result := part1("../input.txt")
	println("Part 1: ", result)

	// test(part2, "../testcases/test2.txt", 16)
	// test(part2, "../input.txt", 1978)
	// result = part2("../input.txt")
	// println("Part 2: ", result)
}
