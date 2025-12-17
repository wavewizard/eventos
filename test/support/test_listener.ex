defmodule TestListener do
  use GenStage

  def start_link(args) do
    GenStage.start_link(Robotem.Exchanger, args)
  end

  def init(args) do
    # This will subscribe to eventos.publisher
    # TODO, implement connection instead dependency
    {:consumer, args, [subscribe_to: [Eventos.Publisher]]}
  end

  def handle_events(events, _from, state) do
    # We will look at the registered evens and fire them
    # events = EventRegistry.get_runners(events |> List.first())
    Logger.info("#{__MODULE__} received event is #{inspect(events)}")

    events
    |> Enum.each(fn event -> handle_event(event) end)

    {:noreply, [], state}
  end

  defp handle_event(event) do
    IO.puts("handled the #{inspect(event)}")
  end
end
