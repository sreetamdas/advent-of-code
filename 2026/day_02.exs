defmodule FulminatingFarmland do
  defp parse(input) do
    input
    |> String.trim()
    |> String.to_charlist()
  end

  defp rearrange(chars) do
    {r, v, b, g, y, o} =
      Enum.reduce(chars, {[], [], [], [], [], []}, fn char, {r, v, b, g, y, o} ->
        case char do
          ?r -> {[char | r], v, b, g, y, o}
          ?v -> {r, [char | v], b, g, y, o}
          ?b -> {r, v, [char | b], g, y, o}
          ?g -> {r, v, b, [char | g], y, o}
          ?y -> {r, v, b, g, [char | y], o}
          ?o -> {r, v, b, g, y, [char | o]}
        end
      end)

    [r, v, b, g, y, o] |> Enum.flat_map(&Enum.reverse/1)
  end

  defp travel(chars) do
    Enum.reduce(chars, {0, 0}, fn char, {position, total} ->
      target = index(char)
      distance = rem(target - position + 5, 6) + 1
      {target, total + distance}
    end)
    |> elem(1)
  end

  defp index(?r), do: 0
  defp index(?o), do: 1
  defp index(?y), do: 2
  defp index(?g), do: 3
  defp index(?b), do: 4
  defp index(?v), do: 5

  def part_1(input) do
    input
    |> parse()
    |> travel()
  end

  def part_2(input) do
    input
    |> parse()
    |> rearrange()
    |> travel()
  end
end
