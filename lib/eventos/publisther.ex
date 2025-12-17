defmodule Eventos.Publisher do
  @moduledoc """
  Publishes Events to external consumers
  At this moment this module does not partition subscription.

  """
  use GenStage
  require Logger

  defstruct [:output_format]

  def start_link(args) do
    GenStage.start_link(__MODULE__, args, name: __MODULE__)
  end

  def init(args) do
    # Maybe we can process number of subscriptions or some metrics
    state = %{}
    {:producer, state, [dispatcher: GenStage.BroadcastDispatcher]}
  end

  def handle_demand(_demand, state) do
    Logger.debug("#{__MODULE__}: Broadcasting")

    {:noreply, [], state}
  end

  def handle_cast({:broadcast, global_seq, event_type, event_record}, state) do
    event = format(global_seq, event_type, event_record)
    {:noreply, [event], state}
  end

  def push_event(global_seq, event_type, event_record) do
    GenStage.cast(__MODULE__, {:broadcast, global_seq, event_type, event_record})
  end

  defp format(global_seq, event_type, event_record, type \\ :json)

  defp format(global_seq, event_type, event_record, :json) do
    %{
      seq: global_seq,
      event_type: event_type,
      event_data: event_record.event_data,
      time_stamp: event_record.time_stamp,
      aggregate_id: event_record.aggregate_id,
      event_data_format: event_record.event_data_format,
      event_version: event_record.event_version,
      meta_data_format: event_record.meta_data_format,
      meta_data: event_record.meta_data
    }
    |> Eventos.JsonEncoder.encode()
    |> :erlang.iolist_to_binary()
  end

  defp format(global_seq, event_type, event_record, :erlang_bin) do
  end
end
