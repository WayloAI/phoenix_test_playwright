defmodule PhoenixTest.Playwright.PortTest do
  use ExUnit.Case, async: true

  alias PhoenixTest.Playwright.Port, as: PlaywrightPort

  describe "parse/2" do
    test "decodes frames across partial headers, partial payloads, and combined frames" do
      payload = ~s({"method":"event","id":1})
      frame = <<byte_size(payload)::unsigned-little-integer-size(32)>> <> payload
      chunks = for split <- [1, 2, 3, 4, 9], do: split_at(frame, split)
      [header, rest] = split_at(frame, 2)

      results = Enum.map(chunks ++ [[frame <> frame], [frame <> header, rest]], &parse_chunks/1)

      message = %{method: :event, id: 1}

      assert results ==
               List.duplicate({:ok, [message]}, 5) ++ List.duplicate({:ok, [message, message]}, 2)
    end
  end

  defp split_at(frame, size) do
    <<first::binary-size(^size), rest::binary>> = frame
    [first, rest]
  end

  defp parse_chunks(chunks) do
    task =
      Task.async(fn ->
        initial = {%{port: :test_port, remaining: 0, buffer: ""}, []}

        {_state, messages} =
          Enum.reduce(chunks, initial, fn chunk, {state, messages} ->
            {state, decoded} = PlaywrightPort.parse(state, {:test_port, {:data, chunk}})
            {state, messages ++ decoded}
          end)

        messages
      end)

    Task.yield(task, 1_000) || Task.shutdown(task, :brutal_kill)
  end
end
