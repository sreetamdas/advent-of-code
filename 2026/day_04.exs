defmodule PerilousPier do
  def part_1(input) do
    input
    |> barcodes()
    |> Enum.map(&minimum_instructions/1)
    |> Enum.sum()
  end

  def part_2(input) do
    input
    |> barcodes()
    |> Enum.join()
    |> minimum_instructions()
  end

  defp barcodes(input) do
    input
    |> String.trim()
    |> String.split("\n", trim: true)
  end

  defp minimum_instructions(barcode) do
    chars = String.graphemes(barcode)

    Enum.find(1..length(chars), fn period -> fits?(chars, period) end)
  end

  defp fits?(chars, period) do
    chars
    |> Enum.with_index()
    |> Enum.reject(fn {char, _index} -> char == "?" end)
    |> Enum.group_by(fn {_char, index} -> rem(index, period) end)
    |> Enum.all?(fn {_slot, entries} ->
      entries
      |> Enum.map(fn {char, _index} -> char end)
      |> Enum.uniq()
      |> length() == 1
    end)
  end
end
