defmodule Eventos.Stream do
  alias Eventos.EventRecord
  @adapter Application.compile_env(:eventos, :adapter, Eventos.Adapter.ETS)

  defstruct [:partitions, :aggregate_id]

  def append(
        stream_name,
        event,
        event_version \\ 1,
        opts \\ [correlation_id: nil, causation_id: nil]
      )
      when is_struct(event) do
    event_record =
      %Eventos.EventRecord{
        id: Uniq.UUID.uuid6(),
        event_data: Map.delete(event, :__struct__),
        event_type: Atom.to_string(event.__struct__),
        event_version: event_version,
        # we can also put other meta here
        time_stamp: DateTime.utc_now()
      }
      |> EventRecord.set_meta_data(Enum.into(opts, %{}))

    case @adapter.stream_insert(stream_name, event_record, event_version) do
      {:ok, event_record} ->
        Eventos.EventBus.push_event(event_record)
        {:ok, event_record}

      {:error, reason} ->
        {:error, reason}
    end
  end

  def append_multi(
        stream_name,
        events,
        starting_event_version,
        opts \\ [correlation_id: nil, causation_id: nil]
      )
      when is_list(events) and is_integer(starting_event_version) do
    # Validate that all events are structs
    if Enum.all?(events, &is_struct/1) do
      # Get the current stream version
      current_version = @adapter.get_stream_version(stream_name)

      # Validate that the starting_event_version matches the current stream version
      if starting_event_version == current_version + 1 do
        # Calculate the expected versions for the events
        expected_versions =
          Enum.to_list(starting_event_version..(starting_event_version + length(events) - 1))

        # Create event records with the correct versions
        event_records =
          Enum.zip(events, expected_versions)
          |> Enum.map(fn {event, version} ->
            %Eventos.EventRecord{
              id: Uniq.UUID.uuid6(),
              event_data: Map.delete(event, :__struct__),
              event_type: Atom.to_string(event.__struct__),
              # Set the event_version explicitly
              event_version: version,
              time_stamp: DateTime.utc_now()
            }
            |> EventRecord.set_meta_data(Enum.into(opts, %{}))
          end)

        # Attempt to insert all events in a single transaction
        case @adapter.stream_insert_multi(stream_name, event_records) do
          {:ok, event_records} ->
            # Push all events to the event bus
            Enum.each(event_records, &Eventos.EventBus.push_event/1)

            # Return the event records
            {:ok, event_records}

          {:error, reason} ->
            {:error, reason}
        end
      else
        # Version mismatch: the starting_event_version does not match the current stream version
        {:error, :version_mismatch}
      end
    else
      {:error, :invalid_events}
    end
  end

  def read_forward(stream_name, start_seq, end_seq, mapper \\ :raw)

  def read_forward(stream_name, start_seq, max_count, :raw) do
    @adapter.read_stream_forward(stream_name, start_seq, max_count)
  end

  def read_forward(stream_name, start_seq, max_count, mapfun) when is_function(mapfun) do
    @adapter.read_stream_forward(stream_name, start_seq, max_count)
    |> Enum.map(fn record -> mapfun.(record) end)
  end
end
