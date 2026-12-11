package handlers

import (
	"errors"
	"flag"
	"fmt"
)

// Scan handles "filesafe scan".
// args is everything after the word "scan".
func Scan(args []string) error {
	// 1. Create a parser for the scan command.
	fs := flag.NewFlagSet("scan", flag.ContinueOnError)

	// 2. Define flags here before parsing. None yet; later sessions add
	//    --full (session 16) and --json (session 18).

	// 3. Parse.
	if err := fs.Parse(args); err != nil {
		return err
	}

	// scan takes no folder: it checks whatever the baseline recorded.
	if fs.NArg() != 0 {
		return errors.New("scan takes no folder; it scans what the baseline recorded")
	}

	// TODO (sessions 9-11): load the baseline, rebuild the current state, compare and print.
	fmt.Println("scan: not implemented yet")
	return nil
}
