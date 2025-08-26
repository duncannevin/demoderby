defmodule DuncannevinDerby.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      DuncannevinDerbyWeb.Telemetry,
      {Phoenix.PubSub, name: DuncannevinDerby.PubSub},
      DuncannevinDerbyWeb.Endpoint,
      # Start our new single default arena
      {DuncannevinDerby.Arena.Server, name: DuncannevinDerby.Arena.Server}
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: DuncannevinDerby.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    DuncannevinDerbyWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
