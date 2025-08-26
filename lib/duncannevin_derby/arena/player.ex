defmodule DuncannevinDerby.Arena.Player do
  @enforce_keys [:id, :name, :color]
  defstruct id: nil,
            name: "",
            color: "#444",
            x: 0.0,
            y: 0.0,
            # radians
            heading: 0.0,
            # px/s
            speed: 0.0,
            health: 100,
            w: 40,
            h: 22,
            last_input_seq: 0

  @max_speed 260.0
  @accel 520.0
  # rad/s at full turn
  @turn_rate 3.6
  # fractional per second
  @brake_drag 0.20
  # fractional per second
  @linear_drag 0.08

  # input = %{throttle: -1.0..1.0, turn: -1.0..1.0, brake: boolean(), seq: integer()}
  def step(%__MODULE__{} = p, input, dt) do
    throttle = clamp(input[:throttle] || 0.0, -1.0, 1.0)
    turn = clamp(input[:turn] || 0.0, -1.0, 1.0)
    brake? = input[:brake] || false

    speed = p.speed + @accel * throttle * dt
    # reverse is slower
    speed = clamp(speed, -@max_speed * 0.4, @max_speed)

    # drag
    speed = (speed * (1.0 - @linear_drag * dt)) |> max(0.0 + ((speed < 0 && speed) || 0))
    speed = if brake?, do: speed * (1.0 - @brake_drag * dt), else: speed

    heading = p.heading + @turn_rate * turn * dt
    x = p.x + :math.cos(heading) * speed * dt
    y = p.y + :math.sin(heading) * speed * dt

    %__MODULE__{
      p
      | x: x,
        y: y,
        speed: speed,
        heading: wrap_angle(heading),
        last_input_seq: max(p.last_input_seq, input[:seq] || 0)
    }
  end

  def circle_radius(%__MODULE__{w: w, h: h}), do: max(w, h) * 0.5

  defp clamp(v, lo, _hi) when v < lo, do: lo
  defp clamp(v, _lo, hi) when v > hi, do: hi
  defp clamp(v, _lo, _hi), do: v

  defp wrap_angle(a) do
    two_pi = :math.pi() * 2
    a = :erlang.float(a)
    a - two_pi * :math.floor((a + :math.pi()) / two_pi)
  end
end
