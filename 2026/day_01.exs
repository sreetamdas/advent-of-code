defmodule DustyShed do
  defp runs(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&String.to_integer/1)
    |> Enum.sort()
    |> Enum.chunk_by(& &1)
    |> Enum.map(fn [id | rest] -> {length(rest) + 1, id} end)
  end

  defp pick(runs, order) do
    Enum.reduce(runs, [], fn {count, id}, acc ->
      [{count, id} | acc] |> Enum.sort(order) |> Enum.take(3)
    end)
    |> Enum.map(&elem(&1, 1))
    |> Enum.product()
  end

  def part_1(input), do: input |> runs() |> pick(:desc)
  def part_2(input), do: input |> runs() |> pick(:asc)
end
