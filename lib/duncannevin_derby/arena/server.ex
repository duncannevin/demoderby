defmodule DuncannevinDerby.Arena.Server do
  use GenServer
  alias DuncannevinDerby.Arena.Player
  # 50 Hz sim
  @tick_ms 20
  # broadcast ~16-17 Hz
  @broadcast_every 3
  @w 1200
  @h 800
  @channel "arena:lobby"

  # Public API
  def join(pid \\ __MODULE__, id, opts) do
    GenServer.call(pid, {:join, id, opts})
  end

  def leave(pid \\ __MODULE__, id), do: GenServer.cast(pid, {:leave, id})

  # Client sends input as it happens (20-30 Hz)
  def input(pid \\ __MODULE__, id, input), do: GenServer.cast(pid, {:input, id, input})

  # GenServer callbacks
  def start_link(opts), do: GenServer.start_link(__MODULE__, %{}, opts)

  def init(_) do
    state = %{
      # id => %Player{}
      players: %{},
      # id => latest input map
      inputs: %{},
      tick: 0
    }

    :timer.send_interval(@tick_ms, :tick)
    {:ok, state}
  end

  def handle_call({:join, id, opts}, _from, state) do
    color = opts[:color] || random_color()
    name = opts[:name] || "guest-" <> String.slice(UUID.uuid4(), 0, 4)
    {x, y} = {Enum.random(60..(@w - 60)), Enum.random(60..(@h - 60))}
    p = %Player{id: id, name: name, color: color, x: x * 1.0, y: y * 1.0}

    state = put_in(state.players[id], p)

    # tell everyone someone joined
    DuncannevinDerbyWeb.Endpoint.broadcast(@channel, "player_joined", render_player(p))

    # 🚀 broadcast a full snapshot immediately
    snapshot = %{
      t: System.monotonic_time(:millisecond),
      players: Enum.map(state.players, fn {_id, pl} -> render_player(pl) end)
    }

    DuncannevinDerbyWeb.Endpoint.broadcast(@channel, "state", snapshot)

    {:reply, %{me: render_player(p), arena: %{w: @w, h: @h}}, state}
  end

  def handle_cast({:leave, id}, state) do
    state = update_in(state.players, &Map.delete(&1, id))
    DuncannevinDerbyWeb.Endpoint.broadcast(@channel, "player_left", %{id: id})
    {:noreply, state}
  end

  def handle_cast({:input, id, input}, state) do
    {:noreply, put_in(state.inputs[id], input)}
  end

  def handle_info(:tick, %{players: players} = state) do
    dt = @tick_ms / 1000.0

    players =
      Enum.reduce(players, %{}, fn {id, p}, acc ->
        input = Map.get(state.inputs, id, %{})
        p2 = p |> Player.step(input, dt) |> clamp_to_bounds()
        Map.put(acc, id, p2)
      end)
      |> resolve_collisions()

    tick = state.tick + 1
    # broadcast snapshots every @broadcast_every ticks
    if rem(tick, @broadcast_every) == 0 do
      snapshot = %{
        t: System.monotonic_time(:millisecond),
        players: Enum.map(players, fn {_id, p} -> render_player(p) end)
      }

      DuncannevinDerbyWeb.Endpoint.broadcast(@channel, "state", snapshot)
    end

    {:noreply, %{state | players: players, tick: tick}}
  end

  # Helpers

  defp clamp_to_bounds(%Player{} = p) do
    r = Player.circle_radius(p)
    x = p.x |> min(@w - r) |> max(r)
    y = p.y |> min(@h - r) |> max(r)
    # bounce off walls: simple reflect + speed dampen
    p =
      if x != p.x or y != p.y do
        %{p | speed: p.speed * 0.6, heading: p.heading + :math.pi() * 0.5}
      else
        p
      end

    %{p | x: x, y: y}
  end

  # Never mutate the roster size here; only update players that exist.
  defp resolve_collisions(players) when map_size(players) < 2, do: players

  defp resolve_collisions(players) do
    ids = Map.keys(players)

    pairs =
      for i <- 0..(length(ids) - 2),
          j <- (i + 1)..(length(ids) - 1),
          do: {Enum.at(ids, i), Enum.at(ids, j)}

    Enum.reduce(pairs, players, fn {a, b}, acc ->
      case {Map.fetch(acc, a), Map.fetch(acc, b)} do
        {{:ok, pa}, {:ok, pb}} ->
          ra = DuncannevinDerby.Arena.Player.circle_radius(pa)
          rb = DuncannevinDerby.Arena.Player.circle_radius(pb)

          dx = pb.x - pa.x
          dy = pb.y - pa.y
          dist2 = dx * dx + dy * dy
          min_d = ra + rb

          if dist2 < min_d * min_d do
            dist = :math.sqrt(max(dist2, 0.0001))
            nx = dx / dist
            ny = dy / dist
            overlap = min_d - dist
            push = overlap / 2.0

            pa2 = %{
              pa
              | x: pa.x - nx * push,
                y: pa.y - ny * push,
                speed: pa.speed * 0.7,
                health: max(pa.health - 2, 0)
            }

            pb2 = %{
              pb
              | x: pb.x + nx * push,
                y: pb.y + ny * push,
                speed: pb.speed * 0.7,
                health: max(pb.health - 2, 0)
            }

            acc |> Map.put(a, pa2) |> Map.put(b, pb2)
          else
            acc
          end

        _missing ->
          # One went missing this tick (join/leave race). Skip safely.
          acc
      end
    end)
  end

  defp render_player(p) do
    %{
      id: p.id,
      name: p.name,
      color: p.color,
      x: p.x,
      y: p.y,
      heading: p.heading,
      speed: p.speed,
      health: p.health,
      w: p.w,
      h: p.h
    }
  end

  defp random_color do
    "#" <> (1..6 |> Enum.map(fn _ -> Enum.random("0123456789ABCDEF") end) |> to_string)
  end
end
