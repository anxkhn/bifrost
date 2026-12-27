# Bifrost, community edition

A fork of [Bifrost](https://github.com/maximhq/bifrost), the open source AI gateway by Maxim, with all the paid features removed from the dashboard.

Bifrost's open source version has menu items and pages for features that need an enterprise license. They have no code behind them, only a "contact us" message. This fork deletes them, so everything you see is something you can use.

This is an unofficial fork. It is not made or supported by Maxim, and it does not unlock any paid feature.

## What is removed

| Area | Removed |
|---|---|
| Menu pages | Alerting, Guardrails, Edge Control, Cluster, Adaptive Routing, Circuit Breaker, FinOps |
| Governance | Users, Org Chart, Business Units, User Provisioning, Roles, Access Profiles, Projects, Audit Logs |
| Settings | API Keys, Proxy, Branding, License |
| Connectors | Datadog, BigQuery, Kafka, Pub/Sub, Splunk, and the disabled New Relic entry |
| Dashboard | User, Business Unit and Project ranking tabs, which are always empty without the paid version |
| Other | Prompt Deployments and the "book a demo" card |

## What stays

The gateway itself is the same code as Bifrost: one OpenAI-compatible API for many providers, fallbacks, load balancing, semantic caching, MCP, agents, plugins, routing rules, virtual keys, teams, customers, budgets, logs, Prometheus and OpenTelemetry. Only the dashboard in `ui/` is changed.

The [Bifrost docs](https://docs.getbifrost.ai) apply here too. Skip the pages under "Enterprise".

## Run it

There are no ready-made images or packages for this fork. `npx @maximhq/bifrost` and the `maximhq/bifrost` image start the original, so build this one from source. You need Go, Node and a C compiler; `.nvmrc` and `transports/go.mod` have the versions.

```bash
git clone https://github.com/anxkhn/bifrost.git
cd bifrost
make setup-workspace
make build LOCAL=1
BIFROST_SETUP_TOKEN=choose-a-secret ./tmp/bifrost-http
```

Then open http://localhost:8080. The setup token lets you make the first admin account.

## Branches

- `community` (default): Bifrost's `dev` branch with the paid pages removed.
- `dev`: a copy of Bifrost's `dev` branch, without changes.

## Update from Bifrost

```bash
fork/sync.sh
```

It merges the newest `dev`, deletes the paid pages again, looks for new ones and builds the dashboard. It stops if something needs a person. The deleted files are listed in `fork/removed.txt`.

## License

[Apache 2.0](LICENSE), the same as Bifrost. Bifrost is made by [Maxim](https://github.com/maximhq), and its name and logo belong to them.
