package main

import (
	"fmt"
	"os"
)

func usage() {
    fmt.Fprintln(os.Stderr, `Usage: filesafe <command> [arguments]

Commands:
  init <folder>   create a baseline of a folder
  scan            compare the folder with the baseline
  help            show this message`)
}

func main() {

	if len(os.Args) < 2 {
		fmt.Println("unknown command, Run filesafe --help")
		return
	}

	command := os.Args[1]

	switch command {
	case "--init":
		fmt.Println("init")
		return
	case "--scan":
		fmt.Println("scan")
		return
	case "--help":
		usage()
		return
	default: 
		fmt.Println("unknown command")
		usage()
		return	
	}

}
