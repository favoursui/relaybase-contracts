// PKGPATH: gno.land/r/relaybase/main

package main

import "testing"
import "gno.land/r/relaybase/registry"

func main(cur realm) {
	testing.SetRealm(testing.NewUserRealm("g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5"))
	project := registry.RegisterProject(cross(cur), "Relaybase smoke")
	monitor := registry.CreateMonitor(cross(cur), project, "gno.land/r/relaybase/demo", "DemoEvent")
	println(project, monitor)
	println(registry.Render("api/monitor/1/1"))
}

// Output:
// 1 1
// RB1|g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5|1|gno.land/r/relaybase/demo|DemoEvent|ACTIVE|true

// Events:
// [
//   {
//     "type": "ProjectRegistered",
//     "attrs": [
//       {
//         "key": "projectId",
//         "value": "1"
//       },
//       {
//         "key": "owner",
//         "value": "g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5"
//       },
//       {
//         "key": "name",
//         "value": "Relaybase smoke"
//       }
//     ],
//     "pkg_path": "gno.land/r/relaybase/registry"
//   },
//   {
//     "type": "MonitorUpdated",
//     "attrs": [
//       {
//         "key": "projectId",
//         "value": "1"
//       },
//       {
//         "key": "monitorId",
//         "value": "1"
//       },
//       {
//         "key": "owner",
//         "value": "g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5"
//       },
//       {
//         "key": "realmPath",
//         "value": "gno.land/r/relaybase/demo"
//       },
//       {
//         "key": "eventType",
//         "value": "DemoEvent"
//       },
//       {
//         "key": "version",
//         "value": "1"
//       },
//       {
//         "key": "status",
//         "value": "ACTIVE"
//       }
//     ],
//     "pkg_path": "gno.land/r/relaybase/registry"
//   }
// ]
