package registry

import (
	"strconv"
	"testing"
)

var alice = address("g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5")
var bob = address("g1vcq3xd966wryuk9pmgfy7r2c8r02sm957zv9en")

func mustPanic(t *testing.T, fn func()) {
	defer func() {
		if recover() == nil {
			t.Fatal("expected panic")
		}
	}()
	fn()
}

func TestRegistryLifecycle(t *testing.T) {
	p := register(alice, "Demo project")
	m := addMonitor(alice, p, "gno.land/r/test/demo", "Swap")
	path := "api/monitor/" + strconv.FormatInt(p, 10) + "/" + strconv.FormatInt(m, 10)
	prefix := "RB1|" + alice.String()
	if got := Render(path); got != prefix + "|1|gno.land/r/test/demo|Swap|ACTIVE|true" {
		t.Fatal(got)
	}
	mustPanic(t, func() { changeStatus(bob, p, m, "PAUSED") })
	changeStatus(alice, p, m, "PAUSED")
	changeMonitor(alice, p, m, "gno.land/r/test/demo", "Transfer")
	changeStatus(alice, p, m, "ACTIVE")
	if got := Render(path); got != prefix + "|4|gno.land/r/test/demo|Transfer|ACTIVE|true" {
		t.Fatal(got)
	}
	changeStatus(alice, p, m, "DELETED")
	if got := Render(path); got != prefix + "|5|gno.land/r/test/demo|Transfer|DELETED|true" {
		t.Fatal(got)
	}
	mustPanic(t, func() { changeStatus(alice, p, m, "ACTIVE") })
	if Render("api/monitor/0/1") != "RB1|NOT_FOUND" {
		t.Fatal("invalid id resolved")
	}
}

func TestInputValidation(t *testing.T) {
	if !validName("Relaybase 1") || validName(" ") || validName("bad|name") {
		t.Fatal("name validation")
	}
	if !validTarget("gno.land/r/test/demo") || validTarget("https://example.com") || validTarget("gno.land/r/test//demo") {
		t.Fatal("realm validation")
	}
	if !validEventType("Swap_1") || validEventType("1Swap") || validEventType("Swap|bad") {
		t.Fatal("event validation")
	}
}
