defmodule PerilousPier do
  defp barcodes(input) do
    input
    |> String.trim()
    |> String.split("\n", trim: true)
  end

  defp minimum_instructions(barcode) do
    chars = String.graphemes(barcode)

    known =
      chars
      |> Enum.with_index()
      |> Enum.reject(fn {char, _index} -> char == "?" end)

    Enum.find(1..length(chars), fn period -> fits?(known, period) end)
  end

  defp fits?(known, period) do
    result =
      Enum.reduce_while(known, %{}, fn {char, index}, instructions ->
        slot = rem(index, period)

        case Map.get(instructions, slot) do
          nil -> {:cont, Map.put(instructions, slot, char)}
          ^char -> {:cont, instructions}
          _other -> {:halt, :conflict}
        end
      end)

    result != :conflict
  end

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
end
