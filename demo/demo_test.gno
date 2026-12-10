package demo

import "testing"

func TestInitialRender(t *testing.T) {
	if Render("") != "# Relaybase Demo\n\nSynthetic events emitted: 0" {
		t.Fatal("unexpected initial state")
	}
}
