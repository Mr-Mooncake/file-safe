package handlers

import (
	"errors"
	"flag"
	"fmt"
)

// Init handles "filesafe init [--force] <folder>".
// args is everything after the word "init".
func Init(args []string) error {
	// 1. Create a parser for the init command.
	fs := flag.NewFlagSet("init", flag.ContinueOnError)

	// 2. Define the flags before parsing. force is a pointer; read it with *force.
	force := fs.Bool("force", false, "overwrite an existing baseline")

	// 3. Parse: fills in *force and keeps the leftover arguments (the folder).
	if err := fs.Parse(args); err != nil {
		return err
	}

	// Exactly one folder must be left over after the flags.
	if fs.NArg() != 1 {
		return errors.New("init needs exactly one folder, e.g. filesafe init testdata/sample")
	}
	folder := fs.Arg(0)

	// TODO (sessions 4-8): walk the folder, hash each file and save the baseline.
	fmt.Printf("init: folder=%q force=%v\n", folder, *force)
	return nil
}
