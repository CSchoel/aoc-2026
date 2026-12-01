package main

import (
	"bufio"
	"fmt"
	"maps"
	"os"
	"slices"
	"strconv"

	"github.com/jessevdk/go-flags"
)

type counted struct {
	number int64
	count  int
}

func main() {
	var opts struct {
		Args struct {
			InputFile string
		} `positional-args:"yes" required:"yes"`
	}

	args, err := flags.Parse(&opts)
	if err != nil {
		panic(err)
	}
	file, err := os.Open(opts.Args.InputFile)
	if err != nil {
		panic(err)
	}
	defer file.Close()
	scanner := bufio.NewScanner(file)
	numbers := []int64{}
	for scanner.Scan() {
		number, err := strconv.ParseInt(scanner.Text(), 10, 64)
		if err != nil {
			panic(err)
		}
		numbers = append(numbers, number)
	}
	counts := make(map[int64]int)
	for _, num := range numbers {
		fmt.Println(counts[num])
		counts[num] = counts[num] + 1
	}
	sortedCounts := []counted{}
	for k, v := range maps.All(counts) {
		sortedCounts = append(sortedCounts, counted{k, v})
	}
	slices.SortFunc(sortedCounts, func(a, b counted) int { return (b.count - a.count) })
	fmt.Println(sortedCounts[0].number * sortedCounts[1].number * sortedCounts[2].number)
	if len(args) != 0 {
		panic("Unrecognized arguments")
	}
}
