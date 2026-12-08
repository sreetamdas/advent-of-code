defmodule WordPass do
  def parse(input) do
    [seed, start, length] =
      input
      |> String.split("\n", trim: true)
      |> Enum.map(fn line -> line |> String.split(": ") |> List.last() end)

    {seed, String.to_integer(start), String.to_integer(length)}
  end

  defp compute_pass(seed, start, len) do
    Stream.unfold({seed, 0}, fn
      {_seed, nil} ->
        nil

      {current_seed, step} ->
        next_seed = current_seed <> String.reverse(String.slice(current_seed, step, step + 1))

        if String.length(next_seed) >= start + len - 1 do
          {next_seed, {next_seed, nil}}
        else
          {next_seed, {next_seed, step + 1}}
        end
    end)
  end

  defp extended_length(seed_len, steps), do: seed_len + div(steps * (steps + 1), 2)

  defp step_for(pos, seed_len) do
    guess = Float.ceil((-1 + :math.sqrt(1 + 8 * (pos - seed_len))) / 2) |> trunc()

    adjust_step(guess, pos, seed_len)
  end

  defp adjust_step(n, pos, seed_len) do
    cond do
      n > 0 and extended_length(seed_len, n - 1) > pos -> adjust_step(n - 1, pos, seed_len)
      extended_length(seed_len, n) <= pos -> adjust_step(n + 1, pos, seed_len)
      true -> n
    end
  end

  defp char_at(seed, seed_len, pos) when pos < seed_len, do: String.at(seed, pos)

  defp char_at(seed, seed_len, pos) do
    n = step_for(pos, seed_len)
    previous = extended_length(seed_len, n - 1)
    char_at(seed, seed_len, 2 * n - 2 - (pos - previous))
  end

  def part_1(input) do
    {seed, start, len} = parse(input)

    compute_pass(seed, start, len)
    |> Enum.to_list()
    |> List.last()
    |> String.slice(start - 1, len)
  end

  def part_2(input) do
    {seed, start, len} = parse(input)
    first = start + 100_000_000_000_000 - 1
    seed_len = String.length(seed)

    0..(len - 1)
    |> Enum.map(&char_at(seed, seed_len, first + &1))
    |> Enum.join()
  end
end
