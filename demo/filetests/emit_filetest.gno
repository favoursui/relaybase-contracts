// PKGPATH: gno.land/r/relaybase/main

package main

import "testing"
import "gno.land/r/relaybase/demo"

func main(cur realm) {
	testing.SetRealm(testing.NewUserRealm("g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5"))
	println(demo.EmitDemo(cross(cur), "relaybase_smoke"))
	println(demo.Render(""))
}

// Output:
// 1
// # Relaybase Demo
//
// Synthetic events emitted: 1

// Events:
// [
//   {
//     "type": "DemoEvent",
//     "attrs": [
//       {
//         "key": "reference",
//         "value": "relaybase_smoke"
//       },
//       {
//         "key": "sender",
//         "value": "g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5"
//       },
//       {
//         "key": "sequence",
//         "value": "1"
//       }
//     ],
//     "pkg_path": "gno.land/r/relaybase/demo"
//   }
// ]
