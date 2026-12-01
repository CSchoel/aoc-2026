# Christopher's solution for the 2026 Advent of Code challenge

For this year's challenge, I'm diving deeper in [Go](https://go.dev/) since it's the DevOps language and all that.
I might also dip my toes into [Crystal](https://crystal-lang.org/) (because I miss Ruby) and [Mojo](https://mojolang.org/) (because GPU programming is cool).

## Installation

Follow the official [installation instructions](https://go.dev/doc/install) or find a `go` package for your favorite operating system.

## Compiling and running an existing solution

Each exercise will be a separate [Cargo](https://doc.rust-lang.org/cargo/) package.
As such, the easiest way to run the example is the following:

```bash
cd chris/dayXX
go run modulename.go
```

## Creating a new exercise

```bash
DAY=chris/dayXX
mkdir -p $DAY
cd $DAY
go mod init aoc2026/modulename
```
