defmodule Eventos.Projection.Consumer do
  use GenStage

  def start_link({projection_name, interested_events, processor_module}) do
    GenStage.start_link(__MODULE__, {projection_name, interested_events, processor_module},
      name: via_tuple(projection_name)
    )
  end

  def init({projection_name, interested_events, processor_module}) do
    table_name = :"projection_#{projection_name}"
    :ets.new(table_name, [:set, :protected, :named_table])
    last_global_seq = 0
    projection_seq = 1

    state =
      {last_global_seq, projection_seq, projection_name, interested_events, processor_module,
       table_name}

    {:consumer, state, subscribe_to: [{Eventos.Producer, max_demand: 1}]}
  end

  def handle_events(
        events,
        _from,
        {last_global_seq, projection_seq, projection_name, interested_events, processor_module,
         table_name}
      ) do
    events
    |> Enum.filter(fn event -> event.type in interested_events end)
    |> Enum.reduce({[], projection_seq}, fn event, {acc, seq} ->
      :ets.insert(table_name, {seq, event})
      processor_module.process_event(event)
      {[event | acc], seq + 1}
    end)
    |> then(fn {events, new_seq} ->
      new_state =
        {last_global_seq, new_seq, projection_name, interested_events, processor_module,
         table_name}

      {:noreply, events, new_state}
    end)
  end

  defp via_tuple(projection_name) do
    {:via, Registry, {Eventos.Projection.Registry, projection_name}}
  end
end
