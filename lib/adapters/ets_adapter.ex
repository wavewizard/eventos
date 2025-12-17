defmodule Eventos.Adapter.ETS do
  @moduledoc """
  Eventos adapter uses ETS tables for both stream events and projection.
  Should only be used for testing puprose

  Global Projections is started with the adapter. But in the future More generic Projection implementation
  should be implemented to support custom projections.
  """
  alias Eventos.Projection
  alias Eventos.EventRecord
  require Logger
  @behaviour Eventos.Adapter

  def start(_opts) do
    # Here we can start the necessary tables, tables become adapter specific
    :ets.new(:stream_events, [:ordered_set, :public, {:keypos, 1}, :named_table])
    :ets.new(:stream_sequences, [:set, {:keypos, 1}, :public, :named_table])
    :ets.new(:projection_global, [:ordered_set, :public, {:keypos, 1}, :named_table])
    :ets.new(:global_seq, [:set, :public, {:keypos, 1}, :named_table])
    :ets.insert(:global_seq, {:global, 0})
    Projection.start_link(projection_name: :projection_global)

    {:ok, self()}
  end

  def stream_insert(stream_name, event_record, event_version) do
    current_version = get_stream_version(stream_name)

    if current_version + 1 == event_version do
      record_with_ver = %{event_record | event_version: event_version}
      seq_no = :ets.update_counter(:stream_sequences, stream_name, {2, 1}, {stream_name, 0})

      with true <- :ets.insert(:stream_events, {{stream_name, seq_no}, record_with_ver}) do
        {:ok, record_with_ver}
      else
        false -> {:error, :stream_write_error}
      end
    else
      Logger.debug(
        "expected version is #{current_version + 1}, event version is #{event_version}"
      )

      {:error, :version_mismatch}
    end
  end

  def stream_insert_multi(stream_name, event_records) do
    # Get the current stream version
    current_version = get_stream_version(stream_name)

    # Calculate the expected versions for the events
    expected_versions =
      Enum.to_list((current_version + 1)..(current_version + length(event_records)))

    # Validate that the event versions match the expected versions
    if Enum.zip(event_records, expected_versions)
       |> Enum.all?(fn {event_record, expected_version} ->
         event_record.event_version == expected_version
       end) do
      # Insert all events into the ETS table
      seq_no =
        :ets.update_counter(
          :stream_sequences,
          stream_name,
          {2, length(event_records)},
          {stream_name, 0}
        )

      # Calculate sequence numbers for each event
      seq_nos = Enum.to_list(seq_no..(seq_no + length(event_records) - 1))

      # Insert all events into the ETS table
      with true <-
             Enum.zip(seq_nos, event_records)
             |> Enum.all?(fn {seq, event_record} ->
               :ets.insert(:stream_events, {{stream_name, seq}, event_record})
             end) do
        {:ok, event_records}
      else
        false -> {:error, :stream_write_error}
      end
    else
      {:error, :version_mismatch}
    end
  end

  def read_stream_forward(stream_name, seq_start \\ 1, max_count \\ :infinity)

  def read_stream_forward(stream_name, seq_start, :infinity) do
    match_spec =
      [
        {{{:"$1", :"$2"}, :"$3"},
         [
           {:andalso, {:==, :"$1", stream_name}, {:>=, :"$2", seq_start}}
         ], [:"$3"]}
      ]

    :ets.select(:stream_events, match_spec)
  end

  def read_stream_forward(stream_name, seq_start, max_count) when is_integer(max_count) do
    seq_end = seq_start + max_count

    match_spec =
      [
        {{{:"$1", :"$2"}, :"$3"},
         [
           {:andalso, {:andalso, {:==, :"$1", stream_name}, {:>=, :"$2", seq_start}},
            {:<, :"$2", seq_end}}
         ], [:"$3"]}
      ]

    :ets.select(:stream_events, match_spec)
  end

  def get_stream_version(stream_name) do
    case :ets.lookup(:stream_sequences, stream_name) do
      [] ->
        0

      [{^stream_name, seq}] ->
        seq
    end
  end

  def projection_insert(projection_name, event_record) do
    event_type = event_record.event_type
    global_seq = :ets.update_counter(:global_seq, :global, {2, 1}, {:global, 0})

    case :ets.insert_new(projection_name, {{global_seq, event_type}, event_record}) do
      true -> {:ok, {global_seq, event_type}}
      false -> {:error, "Error writing to Projection #{projection_name}"}
    end
  end

  def read_projection_forward(projection_name, seq_start, max_count) do
    seq_end = seq_start + max_count

    match_spec =
      [
        {{{:"$1", :"$2"}, :"$3"}, [{:andalso, {:>=, :"$1", seq_start}, {:<, :"$1", seq_end}}],
         [{{:"$1", :"$2", :"$3"}}]}
      ]

    # match_spec =
    #   [
    #     {
    #       {{:"$1", :"$2"}, :"$3"},
    #       [
    #         {:andalso, {:>=, :"$1", seq_start}, {:<, :"$1", seq_end}}
    #       ],
    #       [{{:"$1", :"$2", :"$3"}}]
    #     }
    #   ]

    :ets.select(:projection_global, match_spec)
  end

  def get_all_events(stream_name) do
    :ets.match(:stream_events, {{stream_name, :"$1"}, :"$2"})
  end
end
