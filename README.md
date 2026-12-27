<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="fork/media/banner-dark-v2.png">
    <img src="fork/media/banner-light-v2.png" alt="Bifrost, community edition. The open source AI gateway, without the pages you have to pay for." width="100%">
  </picture>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache%202.0-027a55?style=flat-square" alt="Apache 2.0 license"></a>
  <a href="https://github.com/maximhq/bifrost"><img src="https://img.shields.io/badge/fork%20of-maximhq%2Fbifrost-555?style=flat-square" alt="Fork of maximhq/bifrost"></a>
  <a href="https://github.com/anxkhn/bifrost/commits/community"><img src="https://img.shields.io/github/last-commit/anxkhn/bifrost/community?style=flat-square&color=555" alt="Last commit"></a>
</p>

<p align="center">
  <a href="#before-and-after">Before and after</a> ·
  <a href="#run-it">Run it</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#what-is-removed">What is removed</a> ·
  <a href="#update-from-bifrost">Update</a>
</p>

[Bifrost](https://github.com/maximhq/bifrost) is an open source AI gateway by Maxim. You give it your provider keys, and your apps talk to one API for all of them.

Its open source dashboard also has menu items for features that need an enterprise license. They have no code behind them, only a "Book a demo" button. This fork deletes them, so everything you see is something you can use.

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="fork/media/dashboard-dark.webp">
  <img src="fork/media/dashboard-light.webp" alt="The dashboard of the community edition, with cost, requests, tokens and cache rate for the last 24 hours">
</picture>
</p>

> [!NOTE]
> This is an unofficial fork. It is not made or supported by Maxim, and it does not unlock any paid feature.

## Before and after

The same gateway with the same demo data. The main menu goes from 16 items to 11, and Governance from 11 to 3.

<table>
  <tr>
    <th width="50%">Bifrost</th>
    <th width="50%">Community edition</th>
  </tr>
  <tr>
    <td><picture><source media="(prefers-color-scheme: dark)" srcset="fork/media/menu-before-dark.webp"><img src="fork/media/menu-before-light.webp" alt="Bifrost: the Governance menu has 11 items, and a card offers a demo"></picture></td>
    <td><picture><source media="(prefers-color-scheme: dark)" srcset="fork/media/menu-after-dark.webp"><img src="fork/media/menu-after-light.webp" alt="Community edition: the Governance menu has Virtual Keys, Teams and Customers"></picture></td>
  </tr>
</table>

<details>
<summary>What a removed page looked like</summary>
<br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="fork/media/advert-dark.webp">
  <img src="fork/media/advert-light.webp" alt="The Guardrails page in Bifrost: it says that the feature is part of the enterprise license, with a Book a demo button">
</picture>
</details>

## Run it

Download the file for your system from the [latest release](https://github.com/anxkhn/bifrost/releases/latest). There are builds for Linux, Mac and Windows. Unpack it, open a terminal in that folder and start it:

```bash
BIFROST_SETUP_TOKEN=choose-a-secret ./bifrost-http
```

Or use Docker, on Intel, AMD or ARM:

```bash
docker run -p 8080:8080 -e BIFROST_SETUP_TOKEN=choose-a-secret -v bifrost-data:/app/data ghcr.io/anxkhn/bifrost
```

Docker keeps your data in the `bifrost-data` volume. If you use a folder of your own instead, user 1000 must be able to write to it.

Open http://localhost:8080 and use the setup token to make the first admin account. Then add a provider under Models, make a virtual key under Governance, and send a request:

```bash
curl http://localhost:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "x-bf-vk: YOUR_VIRTUAL_KEY" \
  -d '{"model": "openai/gpt-6.2-sol", "messages": [{"role": "user", "content": "Hello"}]}'
```

> [!IMPORTANT]
> `npx @maximhq/bifrost` and the `maximhq/bifrost` Docker image start the original, not this fork.

<details>
<summary>Build it yourself</summary>

You need Go, Node and a C compiler. `transports/go.mod` and `.nvmrc` have the versions.

```bash
git clone https://github.com/anxkhn/bifrost.git
cd bifrost
make setup-workspace
make build LOCAL=1
BIFROST_SETUP_TOKEN=choose-a-secret ./tmp/bifrost-http
```

For a Docker image, use `Dockerfile.local`. It builds with the modules in this repository, which the newest code needs.

```bash
docker build -f transports/Dockerfile.local -t bifrost-community .
```

</details>

### Check a download

GitHub builds every release from the public code with [one workflow](.github/workflows/fork-release.yml), which someone starts by hand. It first checks that no gateway file differs from Bifrost, then starts every build once before it is published. Each file has a signed record of the commit and the run that made it:

```bash
gh attestation verify FILE --repo anxkhn/bifrost
```

To see what this fork changes, run `fork/audit.sh`, or read the [comparison with Bifrost](https://github.com/maximhq/bifrost/compare/dev...anxkhn:bifrost:community).

## How it works

Bifrost is one Go program. The dashboard is a React app that is compiled into it, so there is nothing else to host.

```mermaid
flowchart TD
    apps["Your apps and coding agents"] -->|"OpenAI, Anthropic or Gemini format"| http
    you["You"] --> ui

    subgraph gateway["Bifrost"]
        ui["Dashboard<br/>(changed in this fork)"] --> http["HTTP layer"]
        http --> plugins["Plugins<br/>limits, cache, routing, logs"]
        plugins --> core["Core<br/>queues, keys, retries, fallbacks"]
    end

    http <--> db[("SQLite or Postgres<br/>settings and logs")]
    plugins --> db
    core --> providers["AI providers"]
    core --> mcp["MCP servers"]

    style gateway fill:none,stroke:#8b949e
    style ui stroke:#027a55,stroke-width:3px
```

Settings and logs are stored in SQLite or Postgres.

### What happens to a request

1. The **HTTP layer** reads the request and changes it from the OpenAI, Anthropic or Gemini format to Bifrost's own.
2. **Plugins** check the virtual key and its budget, look in the cache and apply routing rules.
3. The **core** puts the request in the queue of its provider, picks a key and sends it. It retries when that fails, then tries your fallback models.
4. The answer goes back through the plugins, which write the log and the cost.
5. Your app gets the answer in the format it used, all at once or as a stream.

Some details:

- **Each provider has its own queue and workers.** When one provider is slow or down, the others keep working.
- **Plugins run in order before a request and in reverse order after it.** A plugin can also answer by itself, for example from the cache.
- **Keys are picked by weight.** You can give one provider many keys and share the load between them.

<details>
<summary>Where things are in the code</summary>

| Folder | What it does |
|---|---|
| `core/` | The engine: providers, queues, key selection, retries, fallbacks, MCP |
| `core/providers/` | One folder for each provider |
| `framework/` | Storage for settings, logs and vectors, and streaming helpers |
| `plugins/` | Budgets and limits, semantic cache, routing, logging, telemetry |
| `transports/bifrost-http/` | The HTTP server and the API of the dashboard |
| `ui/` | The dashboard. **Only this part of the program differs from Bifrost** |
| `fork/` | The update script, the check and the list of removed files |

</details>

### How the paid pages are removed

Bifrost's paid version adds a private folder with the real pages. The open source version has adverts in the same places. This fork deletes the adverts, the routes to them and their menu items. The gateway code is not changed, so your apps see no difference.

## What is removed

| Area | Removed |
|---|---|
| Main menu | Alerting, Guardrails, Edge Control, System Health (cluster), Adaptive Routing |
| Models | Circuit Breaker |
| Governance | Users, Org Chart, Business Units, User Provisioning, Roles, Access Profiles, Projects, Audit Logs |
| Settings | API Keys |
| Connectors | Datadog, BigQuery, Kafka, Pub/Sub, Splunk, and the disabled New Relic entry |
| Dashboard | User, Business Unit and Project ranking tabs, which stay empty without the paid version |
| Other | Prompt Deployments, the "Book a demo" card, and pages that were already hidden from the menu: FinOps, Proxy, Branding and License |

**Everything else stays:** providers, fallbacks, load balancing, semantic cache, MCP, agents, plugins, routing rules, virtual keys, teams, customers, budgets, logs, Prometheus and OpenTelemetry.

> [!TIP]
> The [Bifrost docs](https://docs.getbifrost.ai) work for this fork too. Skip the pages under "Enterprise".

## Update from Bifrost

```bash
fork/sync.sh
```

It merges Bifrost's newest `dev` code, deletes the paid pages again, looks for new ones and builds the dashboard. If it finds a new paid page or a conflict, it stops and lists the files.

It commits but does not push, so you can try it first. The deleted files are listed in [`fork/removed.txt`](fork/removed.txt).

| Branch | What it is |
|---|---|
| `community` | Default. Bifrost's `dev` branch without the paid pages |
| `dev` | A copy of Bifrost's `dev` branch, without changes |

## License

[Apache 2.0](LICENSE), the same as Bifrost. Bifrost is made by [Maxim](https://github.com/maximhq), and its name and logo belong to them.
