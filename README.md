# DuncannevinDerby

Real‑time multiplayer “derby” arena built with Elixir/Phoenix Channels. Clients connect over WebSocket, join the lobby, and exchange high‑frequency input/state updates with a server‑side physics loop.

– App namespace: `DuncannevinDerby.*`
– Web namespace: `DuncannevinDerbyWeb.*`


## Features

- Real‑time arena loop at 50 Hz with batched state broadcasts (~16 Hz)
- Phoenix Channels on `/socket` with topic `arena:lobby`
- Simple vehicle physics (throttle/turn/brake) and collision handling
- Stateless HTTP API surface (Channels only) with CORS configured
- HTTPS in development and production via Bandit


## Tech Stack

- Elixir `~> 1.14`
- Phoenix `~> 1.7.20` (Channels, PubSub, LiveDashboard in dev)
- Bandit HTTP server
- CORSPlug, Gettext, Jason


## Getting Started

Prerequisites:

- Elixir & Erlang installed (Elixir 1.14+)
- Optional: self‑signed or local TLS certs for dev (see Dev HTTPS below)

Setup and run:

1) Install deps:

   - `mix deps.get` (alias `mix setup` may be present in some envs)

2) Start the server:

   - `mix phx.server`
   - or `iex -S mix phx.server` for an interactive shell

Dev HTTPS: this project runs HTTPS on port 4000 in dev. Either provide your certs at:

- `priv/cert/demo.duncannevin.com.pem`
- `priv/cert/demo.duncannevin.com-key.pem`

Or adjust `config/dev.exs` for your local cert paths or to use plain HTTP.

Default dev URL: `https://demo.duncannevin.com:4000`


## WebSocket API

Channel: `/socket` using Phoenix Channels.

- Topic: `arena:lobby`
- Connect: no params required; join can include `name` and `color`.

Join

Request (join params):

```
{ "name": "alice", "color": "#FF00AA" }
```

Response:

```
{
  "me": { "id": "<uuid>", "name": "alice", "color": "#FF00AA", "x": 123.0, "y": 456.0, ... },
  "arena": { "w": 1200, "h": 800 }
}
```

Incoming events (from server):

- `state`: periodic snapshot `{ t, players: [player...] }`
- `player_joined`: `{ id, name, color, ... }`
- `player_left`: `{ id }`

Outgoing events (from client):

- `input` with payload:

```
{ "input": { "throttle": -1.0..1.0, "turn": -1.0..1.0, "brake": true|false, "seq": <int> } }
```

Minimal JS client example (Phoenix JS):

```
import { Socket } from "phoenix"

const socket = new Socket("wss://demo.duncannevin.com:4000/socket")
socket.connect()

const chan = socket.channel("arena:lobby", { name: "driver-01", color: "#33CC66" })
chan.join().receive("ok", (resp) => console.log("joined:", resp))

// send input at ~20–30 Hz
function sendInput(i) {
  chan.push("input", { input: i })
}

chan.on("state", (s) => console.log("state", s))
chan.on("player_joined", (p) => console.log("join", p))
chan.on("player_left", (p) => console.log("left", p))
```


## Configuration

Key dev settings (`config/dev.exs`):

- `DuncannevinDerbyWeb.Endpoint.https`: HTTPS on port 4000 with local certs
- `url` and `check_origin`: hosts set for local domains
- LiveDashboard enabled under `/dev/dashboard` in dev

Runtime/production (`config/runtime.exs`):

- `PHX_SERVER=true` to enable server for releases
- `SECRET_KEY_BASE` required
- `PHX_HOST` and `PORT` configure URL and bind port
- `DNS_CLUSTER_QUERY` optional for clustering


## Project Structure

- `lib/duncannevin_derby`: core application and Arena logic
- `lib/duncannevin_derby/arena`: `Server` (GenServer loop) and `Player`
- `lib/duncannevin_derby_web`: web layer (endpoint, router, channels)
- `config/`: environment configs (`dev.exs`, `test.exs`, `runtime.exs`)
- `priv/`: certificates and static assets
- `test/`: ExUnit tests and support modules


## Development

- Format: `mix format`
- Lint (dialyzer/etc) if configured in your environment
- Live reload is effectively disabled (no assets pipeline here)


## Testing

- Run tests: `mix test`
- Options: `mix test --seed 0 --trace` for deterministic verbose runs
- Coverage: `mix test --cover`


## Deployment

Using Mix releases:

1) Set env vars: `SECRET_KEY_BASE`, `PHX_HOST`, `PORT`, and `PHX_SERVER=true`
2) Build release: `MIX_ENV=prod mix release`
3) Run: `PORT=4000 PHX_SERVER=true _build/prod/rel/duncannevin_derby/bin/duncannevin_derby start`

TLS: configure `https` in runtime config or terminate TLS at a proxy/load balancer.


## Security Notes

- Do not hardcode secrets. Use env vars via `config/runtime.exs`.
- `check_origin` is enabled; keep it aligned with your frontend origins.
- CORS is restricted to trusted hosts in `Endpoint` (`CORSPlug`).


## License

Proprietary – internal project. Update this section if licensing changes.
