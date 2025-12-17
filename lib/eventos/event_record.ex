defmodule Eventos.EventRecord do
  @moduledoc """
  It is important that every event should include an aggregateID
  especially for the projection.
  """
  @type format :: :json | :erlang
  defstruct [
    :id,
    :event_type,
    :event_data,
    :aggregate_id,
    :event_data_format,
    :event_version,
    :meta_data_format,
    :time_stamp,
    meta_data: %{correlation_id: nil, causation_id: nil}
  ]

  @type t() :: %__MODULE__{
          id: Uniq.UUID.t(),
          event_type: :atom,
          event_data_format: map(),
          event_version: :integer,
          meta_data: map(),
          meta_data_format: format(),
          time_stamp: NaiveDateTime.t()
        }

  def add_meta_data(event_record, key, value) do
    new_meta = Map.put(event_record.meta_data, key, value)
    %{event_record | meta_data: new_meta}
  end

  def set_meta_data(event_record, meta_data) do
    %{event_record | meta_data: meta_data}
  end
end
