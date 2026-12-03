defmodule FoggyForest do
  def part_1(input) do
    count(input) |> elem(0)
  end

  def part_2(input) do
    count(input) |> elem(1)
  end

  defp count(input) do
    lines = String.trim(input) |> String.split("\n", trim: true)
    h = length(lines)
    w = String.length(hd(lines))
    rows = List.to_tuple(lines)

    by_row =
      lines
      |> Enum.map(fn line ->
        line
        |> String.graphemes()
        |> Enum.with_index()
        |> Enum.flat_map(fn {cell, column} -> if cell == "#", do: [column], else: [] end)
      end)
      |> List.to_tuple()

    count_rows(0, h, w, rows, by_row, {0, 0})
  end

  # A side always goes down (dr > 0) and never right (dc <= 0). Rotating it
  # 90 degrees gives the other two corners, so each square is visited once.
  # k == 0 means the side is vertical and the square is grid-aligned.
  defp count_rows(r, h, _w, _rows, _by_row, acc) when r >= h - 1, do: acc

  defp count_rows(r, h, w, rows, by_row, acc) do
    acc = count_columns(elem(by_row, r), r, h, w, rows, by_row, acc)
    count_rows(r + 1, h, w, rows, by_row, acc)
  end

  defp count_columns([], _r, _h, _w, _rows, _by_row, acc), do: acc

  defp count_columns([column | rest], r, h, w, rows, by_row, acc) do
    acc = count_below(r + 1, column, r, h, w, rows, by_row, acc)
    count_columns(rest, r, h, w, rows, by_row, acc)
  end

  defp count_below(r2, _column, _r, h, _w, _rows, _by_row, acc) when r2 >= h, do: acc

  defp count_below(r2, column, r, h, w, rows, by_row, acc) do
    drop = r2 - r

    if column + drop >= w do
      acc
    else
      acc = count_upper(elem(by_row, r2), column, r, r2, drop, h - 1 - r2, rows, acc)
      count_below(r2 + 1, column, r, h, w, rows, by_row, acc)
    end
  end

  defp count_upper([], _column, _r, _r2, _drop, _max_k, _rows, acc), do: acc

  defp count_upper([c2 | _], column, _r, _r2, _drop, _max_k, _rows, acc) when c2 > column,
    do: acc

  defp count_upper([c2 | rest], column, r, r2, drop, max_k, rows, {aligned, all}) do
    k = column - c2

    if k <= max_k and :binary.at(elem(rows, r + k), column + drop) == ?# and
         :binary.at(elem(rows, r2 + k), c2 + drop) == ?# do
      count_upper(rest, column, r, r2, drop, max_k, rows, {
        aligned + if(k == 0, do: 1, else: 0),
        all + 1
      })
    else
      count_upper(rest, column, r, r2, drop, max_k, rows, {aligned, all})
    end
  end
end
