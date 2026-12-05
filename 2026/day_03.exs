defmodule FoggyForest do
  defp parse(input) do
    trees =
      input
      |> String.trim()
      |> String.split("\n", trim: true)
      |> Enum.with_index()
      |> Enum.flat_map(fn {line, row} ->
        line
        |> String.graphemes()
        |> Enum.with_index()
        |> Enum.flat_map(fn {cell, column} ->
          if cell == "#", do: [{row, column}], else: []
        end)
      end)

    {trees, MapSet.new(trees)}
  end

  defp count(input) do
    {trees, grid} = parse(input)

    Enum.reduce(trees, {0, 0}, fn {row, column}, {aligned, all} ->
      Enum.reduce(trees, {aligned, all}, fn {row2, column2}, {a, b} ->
        down = row2 - row
        right = column2 - column

        if down > 0 and right <= 0 and
             MapSet.member?(grid, {row - right, column + down}) and
             MapSet.member?(grid, {row2 - right, column2 + down}) do
          {a + if(right == 0, do: 1, else: 0), b + 1}
        else
          {a, b}
        end
      end)
    end)
  end

  def part_1(input), do: count(input) |> elem(0)
  def part_2(input), do: count(input) |> elem(1)
end
