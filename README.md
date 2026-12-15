# Relaybase Contracts

Relaybase uses Onyx (`onyx-1`) for development and end-to-end testing. Production and submission use Gno mainnet (`gnoland-1`).

## Realms

- registry: public project ownership, monitor configuration, versioned lifecycle events and a read-only machine Render API.
- demo: a synthetic event emitter for testing the delivery pipeline. It does not transfer assets.

The sample module paths use the placeholder namespace relaybase. Before deployment, replace it in both gnomod.toml files with a namespace controlled by the deploying wallet. The backend REGISTRY_PATH must match the deployed registry path. No private webhook URL, key or signing secret belongs on chain.

## Tests

Use the Gno CLI and source tree matching the network release. CI builds Gno v1.9.0 from source and runs tests for both realms. To run them locally, set `GNOROOT` to the matching checkout.

```sh
export GNOROOT=/path/to/matching/gno/source
(cd registry && gno test -root-dir "$GNOROOT" .)
(cd demo && gno test -root-dir "$GNOROOT" .)
```

The tests cover registry state transitions, ownership and input validation. GnoVM filetests simulate a wallet calling the public realms and check the registry snapshot and emitted `ProjectRegistered`, `MonitorUpdated` and `DemoEvent` attributes. A live Onyx run verifies Adena signing, RPC encoding and webhook delivery.

## Deployment

See [deployment and ABI](docs/deployment.md). Do not enable the backend worker until the realm is deployed and its event encoding and qrender responses match the backend parser.

[Backend](https://github.com/favoursui/relaybase-backend) | [Frontend](https://github.com/favoursui/relaybase)
