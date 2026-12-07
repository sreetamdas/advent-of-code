defmodule ObscuredAirfield do
  @anchors [{1, {47, 30}}, {2, {29, 59}}, {3, {56, 35}}]

  defp parse(input) do
    input
    |> String.trim()
    |> String.split("\n", trim: true)
    |> Enum.reduce(%{}, fn line, graph ->
      [id, neighbours] = String.split(line, "-", parts: 2)
      id = String.to_integer(id)

      neighbours
      |> String.split(",")
      |> Enum.map(&String.to_integer/1)
      |> Enum.reduce(graph, fn neighbour, acc ->
        acc
        |> Map.update(id, MapSet.new([neighbour]), &MapSet.put(&1, neighbour))
        |> Map.update(neighbour, MapSet.new([id]), &MapSet.put(&1, id))
      end)
    end)
  end

  defp distances(graph, start) do
    bfs(:queue.in({start, 0}, :queue.new()), graph, %{start => 0})
  end

  defp bfs(queue, graph, seen) do
    case :queue.out(queue) do
      {:empty, _queue} ->
        seen

      {{:value, {id, distance}}, rest} ->
        {queue, seen} =
          graph
          |> Map.fetch!(id)
          |> Enum.reduce({rest, seen}, fn neighbour, {queue, seen} ->
            if Map.has_key?(seen, neighbour) do
              {queue, seen}
            else
              {:queue.in({neighbour, distance + 1}, queue), Map.put(seen, neighbour, distance + 1)}
            end
          end)

        bfs(queue, graph, seen)
    end
  end

  defp peel(graph) do
    if map_size(graph) == 1 do
      graph |> Map.keys() |> hd()
    else
      boundary =
        graph
        |> Enum.filter(fn {_id, neighbours} -> MapSet.size(neighbours) < 4 end)
        |> Enum.map(fn {id, _neighbours} -> id end)

      removed = MapSet.new(boundary)

      peeled =
        graph
        |> Map.drop(boundary)
        |> Map.new(fn {id, neighbours} -> {id, MapSet.difference(neighbours, removed)} end)

      peel(peeled)
    end
  end

  defp coordinates(graph) do
    corners =
      graph
      |> Enum.filter(fn {_id, neighbours} -> MapSet.size(neighbours) == 2 end)
      |> Enum.map(fn {id, _neighbours} -> id end)

    origin = hd(corners)
    origin_dist = distances(graph, origin)

    adjacent =
      corners
      |> Enum.reject(&(&1 == origin))
      |> Enum.min_by(&Map.fetch!(origin_dist, &1))

    span = Map.fetch!(origin_dist, adjacent)
    adjacent_dist = distances(graph, adjacent)

    Map.new(graph, fn {id, _neighbours} ->
      a = Map.fetch!(origin_dist, id)
      b = Map.fetch!(adjacent_dist, id)
      x = div(a - b + span, 2)
      {id, {x, a - x}}
    end)
  end

  defp orientations do
    for swap <- [false, true], sx <- [1, -1], sy <- [1, -1] do
      fn {x, y} ->
        {u, v} = if swap, do: {y, x}, else: {x, y}
        {sx * u, sy * v}
      end
    end
  end

  defp add({x1, y1}, {x2, y2}), do: {x1 + x2, y1 + y2}
  defp subtract({x1, y1}, {x2, y2}), do: {x1 - x2, y1 - y2}

  defp orient(local, anchors) do
    [{first, absolute} | rest] = anchors

    orientations()
    |> Enum.find_value(fn transform ->
      offset = subtract(absolute, transform.(Map.fetch!(local, first)))

      if Enum.all?(rest, fn {id, target} ->
           add(transform.(Map.fetch!(local, id)), offset) == target
         end) do
        fn id -> add(transform.(Map.fetch!(local, id)), offset) end
      end
    end)
  end

  def part_1(input) do
    input
    |> parse()
    |> peel()
  end

  def part_2(input) do
    local = input |> parse() |> coordinates()
    place = orient(local, @anchors)
    place.(2026)
  end
end
