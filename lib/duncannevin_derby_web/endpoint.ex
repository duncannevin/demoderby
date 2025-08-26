defmodule DuncannevinDerbyWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :duncannevin_derby

  socket "/socket", DuncannevinDerbyWeb.UserSocket,
    websocket: [connect_info: [:peer_data, :x_headers]],
    longpoll: false

  # Request/telemetry plumbing
  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]

  plug Plug.Parsers,
    parsers: [:urlencoded, :json],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library()

  plug Plug.MethodOverride
  plug Plug.Head

  plug CORSPlug, origin: ["https://localhost.duncannevin:4200"]

  # If you have APIs that use sessions, keep fetch_session; otherwise remove.
  # plug Plug.Session, store: :cookie, key: "_duncannevin_derby_key", signing_salt: "..."

  plug DuncannevinDerbyWeb.Router
end
