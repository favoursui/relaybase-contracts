# Registry ABI and deployment

| Environment | Chain ID | RPC |
| --- | --- | --- |
| Development and testing | `onyx-1` | `https://rpc.onyx.testnets.gno.land:443` |
| Production and submission | `gnoland-1` | `https://rpc.gno.land:443` |

Verify the target network and Gno release before signing. [Gno network configurations](https://docs.gno.land/resources/gnoland-networks/)

## Gnome Tavern deadlines

| Milestone | Lagos time (WAT) | UTC |
| --- | --- | --- |
| Second and final GNOT batch cutoff | Dec 16, 2026, 2:00 a.m. | Dec 16, 01:00 |
| Expected payment by, for selected builds | Dec 16, 2026, 2:00 p.m. | Dec 16, 13:00 |
| Final submission deadline | Dec 18, 2026, 2:00 a.m. | Dec 18, 01:00 |

For the GNOT batch, submit Relaybase on [DoraHacks](https://dorahacks.io/hackathon/gnome-tavern/detail) and deploy on Onyx before the cutoff. Selection requires testnet GPAS clearance and initial screening. If GPAS is still processing the deployment, submit the build before the cutoff and track the pending package. The organizers send mainnet GNOT to the Onyx deployer, once per address. Retain access to that signer. Prize eligibility depends on selection.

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
2. Fund the deploying wallet through the [Onyx faucet](https://faucet.gno.land/). Confirm its balance with `gnokey query bank/balances/<your-g1-address> -remote https://rpc.onyx.testnets.gno.land:443`. Choose an owned namespace (the address namespace avoids registering a named namespace).
3. For an address namespace, run `bash scripts/prepare-onyx.sh <your-g1-address>` from the repository root. This copies the realms into an ignored `.deploy/<your-g1-address>/` directory and updates the module paths and filetest references to the deployment namespace. Confirm the public address matches your local signer, and run tests from each prepared module directory before deployment. The helper checks address shape only; it does not validate the checksum, fund the wallet, or send transactions. For a registered named namespace, update the module paths manually.
4. Deploy each prepared package with the funded signer. For Adena, follow the local browser steps below. For the CLI, use `gnokey maketx addpkg` with the matching module path, prepared directory, chain ID and RPC endpoint. Review the fees and storage deposit before signing.
5. Record the registry deployment block, realm paths and transaction receipts. Look up each exact path on [Onyx GPAS](https://gpas.onyx.testnets.gno.land/). Verify the registry opens at `https://onyx.testnets.gno.land/r/<namespace>/registry` once published. Save the testnet link and path in the DoraHacks build.
6. Call RegisterProject and CreateMonitor targeting the demo realm and DemoEvent. Verify the exact registry events and qrender output using the actual RPC.
7. Configure backend REGISTRY_PATH, GNO_CHAIN_ID, GNO_RPC_URL and INDEXER_START_HEIGHT to the verified deployment values on a fresh cursor. Enable indexing, verify projections, then configure a controlled HTTPS receiver and test delivery.

CLI reference: https://docs.gno.land/builders/getting-started/ and https://docs.gno.land/users/interact-with-gnokey/.

### Deploy with Adena on Onyx

After preparation and testing, run `node scripts/serve-onyx.mjs <your-g1-address>` from the contracts repository. The local server loads the prepared module manifests and production source into memory. Restart it after any source or deployment changes.

1. Open [the local deployment page](http://127.0.0.1:4317/) in your Adena browser and connect the displayed account on `onyx-1`.
2. Review the registry source and click **Deploy registry**. Approving in Adena broadcasts the package. Record the hash and block, then repeat with **Deploy demo**.
3. Use **Check GPAS** for each path. If a request times out, check Adena history and the package status before retrying. The page stores returned transaction receipts in that browser.
4. Stop the local server with Ctrl+C when finished.

## Production and submission

### Deploy with Adena on mainnet

For the same deployer, reuse the prepared and tested modules in `.deploy/<your-g1-address>/`. The local server compares the files with the repository sources before serving them. From the contracts repository run `node scripts/serve-mainnet.mjs <your-g1-address>` and open [the mainnet review page](http://127.0.0.1:4318/) in your Adena browser.

Select the displayed address on `gnoland-1`, connect, and review the registry package. Approval broadcasts a real transaction and uses GNOT for gas and storage. Save the registry hash and block height. If the wallet does not return a receipt, check its history and GPAS before retrying. The demo is a separate optional deployment. Stop the local server with Ctrl+C after review.

### Activate the application

1. After verifying a webhook delivery on Onyx, prepare the tested source with module paths under a namespace controlled by the mainnet signer. Deploy the registry and any demo realm used in the submission on `gnoland-1`. Record their mainnet paths, deployment transaction hashes and the registry deployment height.
2. For the production backend, use a separate database, set `GNO_CHAIN_ID=gnoland-1` and `GNO_RPC_URL=https://rpc.gno.land:443`, and set `REGISTRY_PATH` and `INDEXER_START_HEIGHT` from the mainnet deployment.
3. Build the production frontend with `NEXT_PUBLIC_GNO_CHAIN_ID=gnoland-1`, the production `NEXT_PUBLIC_API_ORIGIN`, and the deployed `NEXT_PUBLIC_REGISTRY_PATH`. Set `NEXT_PUBLIC_DEMO_PATH` if the submission uses the demo realm.
4. Check each exact path on [mainnet GPAS](https://gpas.gno.land/). Passing packages publish automatically. Open the published registry in Gnoweb and verify it renders the Relaybase registry.
5. In DoraHacks, open **My BUIDLs → Relaybase → Edit → Details**. Put these two lines at the top, replacing `<namespace>` with the verified mainnet namespace. Save and reopen the submission to check the link.

   ```text
   Mainnet deployment — https://gno.land/r/<namespace>/registry
   Mainnet realm path — gno.land/r/<namespace>/registry
   ```

6. Verify the production app with Adena on mainnet. Register a project, create a monitor, emit a demo event and confirm the receiver gets the matching transaction hash. Include the app URL and demo evidence below the mainnet details.
