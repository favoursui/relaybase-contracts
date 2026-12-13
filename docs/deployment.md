# Registry ABI and deployment

| Environment | Chain ID | RPC |
| --- | --- | --- |
| Development and testing | `onyx-1` | `https://rpc.onyx.testnets.gno.land:443` |
| Production and submission | `gnoland-1` | `https://rpc.gno.land:443` |

Verify the target network and Gno release before signing. [Gno network configurations](https://docs.gno.land/resources/gnoland-networks/)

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
3. For an address namespace, run `bash scripts/prepare-onyx.sh <your-g1-address>` from the repository root. This copies the realms into an ignored `.deploy/<your-g1-address>/` directory and updates the module paths and filetest references to the deployment namespace. Confirm the public address matches your local signer, and run tests from each prepared module directory before deployment. The helper checks address shape only; it does not validate the checksum, fund the wallet, or send transactions. For a registered named namespace, update the module paths manually.
4. Use gnokey maketx addpkg for each package with the matching module path, prepared directory, chain ID and RPC endpoint. Estimate fees, gas and storage deposits using the network guidance. Review the transaction before signing and broadcasting.
5. Record the registry deployment block, realm path and transaction receipt.
6. Call RegisterProject and CreateMonitor targeting the demo realm and DemoEvent. Verify the exact registry events and qrender output using the actual RPC.
7. Configure backend REGISTRY_PATH, GNO_CHAIN_ID, GNO_RPC_URL and INDEXER_START_HEIGHT to the verified deployment values on a fresh cursor. Enable indexing, verify projections, then configure a controlled HTTPS receiver and test delivery.

CLI reference: https://docs.gno.land/builders/getting-started/ and https://docs.gno.land/users/interact-with-gnokey/.

## Production and submission

1. After verifying a webhook delivery on Onyx, prepare the tested source with module paths under a namespace controlled by the mainnet signer. Deploy the registry and any demo realm used in the submission on `gnoland-1`. Record their mainnet paths, deployment transaction hashes and the registry deployment height.
2. For the production backend, use a separate database, set `GNO_CHAIN_ID=gnoland-1` and `GNO_RPC_URL=https://rpc.gno.land:443`, and set `REGISTRY_PATH` and `INDEXER_START_HEIGHT` from the mainnet deployment.
3. Build the production frontend with `NEXT_PUBLIC_GNO_CHAIN_ID=gnoland-1`, the production `NEXT_PUBLIC_API_ORIGIN`, and the deployed `NEXT_PUBLIC_REGISTRY_PATH`. Set `NEXT_PUBLIC_DEMO_PATH` if the submission uses the demo realm.
4. Verify the submitted app with Adena on mainnet. For an end-to-end demo, register a project, create a monitor, emit a demo event and confirm the production receiver gets the matching transaction hash. Use the production app URL and mainnet realm links in the submission.
