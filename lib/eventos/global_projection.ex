defmodule Eventos.GlobalProjection do
  require Logger
  alias Eventos.GlobalEventProducer

  # when something is written to global projection it should fire an event !!!!
  def insert_event(event_type, event_data) do
    global_seq = :ets.update_counter(:global_seq, :global, {2, 1}, {:global, 0})

    case :ets.insert_new(:projection_global, {{global_seq, event_type}, event_data}) do
      true ->
        # Insert successful, fire the event
        GlobalEventProducer.notify({global_seq, event_data})
        # GenStage.cast(Eventos.GlobalEventProducer, {:event, {global_seq, event_data}})
        :ok

      false ->
        # Insert failed, handle accordingly
        {:error, :insert_failed}
    end

    :ets.insert_new(:projection_global, {{global_seq, event_type}, event_data})
  end

  def read_events(start_seq, end_seq) do
    # convert incoming projection name to 
    match_spec =
      [
        {{{:"$1", :"$2"}, :"$3"},
         [
           {:andalso, {:>=, :"$1", start_seq}, {:<, :"$1", end_seq}}
         ], [{{:"$1", :"$3"}}]}
      ]

    :ets.select(:projection_global, match_spec)
  end
end
