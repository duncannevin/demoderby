defmodule DuncannevinDerbyWeb.ArenaChannel do
  use Phoenix.Channel
  alias DuncannevinDerby.Arena.Server, as: Arena

  @impl true
  def join("arena:lobby", params, socket) do
    id = UUID.uuid4()
    name = params["name"] || "driver-" <> String.slice(id, 0, 4)
    color = params["color"]
    %{me: me, arena: arena} = Arena.join(Arena, id, name: name, color: color)
    {:ok, %{me: me, arena: arena}, assign(socket, :player_id, id)}
  end

  @impl true
  def handle_in("input", %{"input" => input}, socket) do
    Arena.input(Arena, socket.assigns.player_id, symbolize(input))
    {:noreply, socket}
  end

  @impl true
  def terminate(_reason, socket) do
    Arena.leave(Arena, socket.assigns.player_id)
    :ok
  end

  defp symbolize(m) when is_map(m) do
    Map.new(m, fn {k, v} ->
      atom =
        if is_binary(k) do
          try do
            String.to_existing_atom(k)
          rescue
            ArgumentError -> nil
          end
        else
          k
        end

      {atom, v}
    end)
    |> Enum.reject(fn {k, _} -> is_nil(k) end)
    |> Map.new()
  end
end
