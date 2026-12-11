package main

import (
	"errors"
	"flag"
	"fmt"
	"os"

	"file-safe/internal/handlers"
)

func usage() {
	fmt.Fprintln(os.Stderr, `Usage: filesafe <command> [arguments]

Commands:
  init [--force] <folder>   create a baseline of a folder
  scan                      compare the folder with the baseline
  help                      show this message`)
}

func main() {
	if len(os.Args) < 2 {
		usage()
		os.Exit(2)
	}

	command := os.Args[1]
	args := os.Args[2:] // everything after the command, passed to its handler

	var err error
	switch command {
	case "init":
		err = handlers.Init(args)
	case "scan":
		err = handlers.Scan(args)
	case "help", "-h", "--help":
		usage()
		return
	default:
		fmt.Fprintln(os.Stderr, "unknown command:", command)
		usage()
		os.Exit(2)
	}

	if err != nil {
		// "filesafe init -h" asks for help: the flag package has already printed it.
		if errors.Is(err, flag.ErrHelp) {
			return
		}
		fmt.Fprintln(os.Stderr, "error:", err)
		os.Exit(2)
	}
}
