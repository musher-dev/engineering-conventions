package internal

import "testing"

func TestConsoleURL(t *testing.T) {
	if ConsoleURL != "https://consolv.example.dev" {
		t.Fatalf("ConsoleURL = %q", ConsoleURL)
	}
}
