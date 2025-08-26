defmodule DuncannevinDerbyWeb.UserSocket do
  use Phoenix.Socket, connect_info: [:peer_data, :x_headers]

  channel "arena:*", DuncannevinDerbyWeb.ArenaChannel

  @impl true
  def connect(_params, socket, _info), do: {:ok, socket}

  @impl true
  def id(_socket), do: nil
end
