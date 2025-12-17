defmodule Eventos.Adapters.InMemory do
  @moduledoc """
  An in-memory EventStore adapter implementation. It uses two  ets tables to store events in streams.
  First  table is used to store streams.
  Second table is used as an index.
  When a new event is going to be appended, it calculates the hash of the full stream  using :erlang.phash2, then it  insert the event to the stream with key =   {stream_hash, stream_name}  to the first table. Then  the full stream is partitioned based on  delimiter key defined in configuration. Each partition is hashed together with its parent  hash and inserted to index table with  {partition_hash, partition_name} as index key and hash of the full stream as its value. This way we can be ensure that each partition is uniquely hashed under specific namespace.  


  """
  alias Eventos.EventRecord
  @behaviour EventStore.Adapter

  @db Application.compile_env(:eventos, :table)
  @delimiter Application.compile_env(:eventos, :delimiter)

  @doc """
  Starts the adapter, 
  """

  def start_link(_args) do
    table = Application.get_env(:eventos, :table)

    index_table = index_of(table)

    :ets.new(table, [:set, :public, :named_table])
    :ets.new(index_table, [:bag, :public, :named_table])

    case {ensure_table_created(table), ensure_table_created(index_table)} do
      {:ok, :ok} -> :ok
      _ -> raise "Failed to create tables"
    end
  end

  def append(stream_id, event) do
    stream_key = get_stream_key(stream_id)

    with {:ok, stream_version} <- get_stream_version(stream_key),
         {:expected, :ok} <- {:expected, expected?(stream_version, event.event_version)},
         {:ok, event_record} <- update_stream(stream_key, event) do
      {:ok, event_record}
    else
      :no_stream -> insert(stream_key, event)
      {:expected, {:error, actual}} -> {:error, "expected version is #{actual + 1}"}
    end
  end

  def get_stream_info(stream_id) do
    :ets.lookup(@db, get_stream_key(stream_id))
  end

  @doc """
  Reads stream events forward
  """
  def read_stream_forward(stream_id, from_event_version) do
    # this will give me the whole events.
    :ets.lookup(@db, stream_id)
  end

  defp get_stream_key(stream_id) do
    {:erlang.phash2(stream_id), stream_id}
  end

  defp get_stream_version(stream_key) do
    case :ets.lookup_element(@db, stream_key, 2, nil) do
      x when is_number(x) -> {:ok, x}
      nil -> :no_stream
    end
  end

  defp expected?(stream_version, event_version) do
    cond do
      event_version == stream_version + 1 -> :ok
      true -> {:error, stream_version}
    end
  end

  @doc """
  Inserts event to specified stream.
  Before any event inserted to a stream it needs validate stream version.
  """
  defp insert({_stream_hash, _stream_id} = stream_key, event) do
    with {:main_db, true} <- {:main_db, create_stream(stream_key, event)},
         {:index_db, true} <- {:index_db, create_partitions(stream_key)} do
      {:ok, event}
    else
      _ -> {:error, "db write error"}
    end
  end

  defp create_stream(stream_key, event) do
    :ets.insert(@db, {stream_key, 0, event})
  end

  defp create_partitions({stream_hash, stream_id} = _stream_key) do
    partitions = String.split(stream_id, @delimiter)
    hashes = create_dynamic_hashes(partitions)

    indexes =
      hashes
      |> Enum.map(fn {hash, partition} -> {{hash, partition}, stream_hash} end)

    :ets.insert(index_of(@db), indexes)
  end

  defp update_stream(stream_key, event) do
    events = :ets.lookup_element(@db, stream_key, 3)
    IO.puts("adding stream with #{inspect(events)}")
    updated_events = [event | events]

    case :ets.update_element(@db, stream_key, [{2, event.event_version}, {3, updated_events}]) do
      true -> {:ok, event}
      _ -> {:error, "cannot update the stream"}
    end
  end

  defp update_partition(partition_key, stream_hash) do
  end

  defp index_of(table) do
    (Atom.to_string(table) <> "_indexes") |> String.to_atom()
  end

  defp ensure_table_created(table) do
    case :ets.info(table) do
      :undefined -> :ets.new(table, [:set, :public, :named_table])
      _ -> :ok
    end
  end

  def create_dynamic_hashes(partitions) do
    Enum.reduce(partitions, [], fn partition, acc ->
      hash = :erlang.phash2(partition)

      combined_hash =
        case acc do
          [] -> {hash, partition}
          [{prev_hash, _} | _] -> {:erlang.phash2(<<prev_hash::32, hash::32>>), partition}
        end

      [combined_hash | acc]
    end)
    |> Enum.reverse()
  end
end
