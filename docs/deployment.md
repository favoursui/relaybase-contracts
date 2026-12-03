# Registry ABI and deployment

Network: Onyx, chain ID onyx-1, RPC https://rpc.onyx.testnets.gno.land:443. Verify the network and installed Gno release before deploying: https://docs.gno.land/resources/gnoland-networks/.

## Public calls

- RegisterProject(name) returns a project ID.
- CreateMonitor(projectID, target, eventType) returns a monitor ID.
- UpdateMonitor(projectID, monitorID, target, eventType)
- PauseMonitor(projectID, monitorID)
- ResumeMonitor(projectID, monitorID)
- DeleteMonitor(projectID, monitorID)

Only direct wallet calls may write. Project ownership is immutable in v1. Monitor creation starts ACTIVE at version 1. Each valid update increments the version. Deletion is terminal. Project active state is always true in v1.

ProjectRegistered emits projectId, owner, name.
MonitorUpdated emits projectId, monitorId, owner, realmPath, eventType, version, status.

Render("api/monitor/<projectID>/<monitorID>") returns the backend's exact versioned snapshot:
RB1|owner|version|realmPath|eventType|status|true
or RB1|NOT_FOUND. Decimal IDs must be canonical. No private values are included.

## Testnet steps

1. Install the network-compatible gnokey and gno binaries. Create a local wallet or use Adena; never commit keys or seed phrases.
2. Fund the test wallet with faucet GNOT. Choose an owned namespace (the address namespace avoids registering a named namespace).
3. Update both gnomod.toml module paths to the actual namespace. Test again.
4. Use gnokey maketx addpkg for each package with the matching module path, directory, chain ID and RPC endpoint. Estimate fees, gas and storage deposits using the network guidance. Review the transaction before signing and broadcasting.
5. Record the registry deployment block, realm path and transaction receipt.
6. Call RegisterProject and CreateMonitor targeting the demo realm and DemoEvent. Verify the exact registry events and qrender output using the actual RPC.
7. Configure backend REGISTRY_PATH, GNO_CHAIN_ID, GNO_RPC_URL and INDEXER_START_HEIGHT to the verified deployment values on a fresh cursor. Enable indexing, verify projections, then configure a controlled HTTPS receiver and test delivery.

CLI reference: https://docs.gno.land/builders/getting-started/ and https://docs.gno.land/users/interact-with-gnokey/.

No deployment has occurred yet. Contract paths are placeholders until the wallet namespace is confirmed.
