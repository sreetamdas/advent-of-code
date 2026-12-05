defmodule RhythmicFactory do
  defp parse_buttons(input) do
    input
    |> String.trim()
    |> String.split()
    |> Enum.map(&parse_button/1)
  end

  defp parse_button(button) do
    case String.slice(button, 1, String.length(button) - 2) do
      "oct" ->
        fn value ->
          Integer.to_string(value, 8) |> String.to_integer()
        end

      "bksp" ->
        fn value ->
          if value < 10, do: 0, else: div(value, 10)
        end

      "*" <> factor ->
        factor = String.to_integer(factor)
        fn value -> value * factor end

      "/" <> divisor ->
        divisor = String.to_integer(divisor)
        fn value -> div(value, divisor) end

      inner ->
        parse_number_or_replace(inner)
    end
  end

  defp parse_number_or_replace(inner) do
    case String.split(inner, "->") do
      [from, to] ->
        fn value ->
          value
          |> Integer.to_string()
          |> String.replace(from, to)
          |> String.to_integer()
        end

      [digits] ->
        number = String.to_integer(digits)

        fn value ->
          if value == 0 do
            number
          else
            (Integer.to_string(value) <> digits) |> String.to_integer()
          end
        end
    end
  end

  defp press(values, buttons) do
    for value <- values, button <- buttons, do: button.(value)
  end

  defp all_reachable(buttons), do: search(MapSet.new([0]), buttons)

  defp search(seen, buttons) do
    next =
      seen
      |> press(buttons)
      |> Enum.filter(&(&1 < 10000))
      |> MapSet.new()
      |> MapSet.difference(seen)

    if MapSet.size(next) == 0 do
      seen
    else
      search(MapSet.union(seen, next), buttons)
    end
  end

  def part_1(input) do
    buttons = parse_buttons(input)

    1..3
    |> Enum.reduce({MapSet.new([0]), MapSet.new([0])}, fn _press, {level, reachable} ->
      next = level |> press(buttons) |> MapSet.new()
      {next, MapSet.union(reachable, next)}
    end)
    |> elem(1)
    |> Enum.sum()
  end

  def part_2(input) do
    input
    |> parse_buttons()
    |> all_reachable()
    |> Enum.sum()
  end
end
