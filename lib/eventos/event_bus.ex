defmodule Eventos.EventBus do
  @moduledoc """
  Genstatem implementation to broadcast events to subscribing processes. 
  """
  require Logger
  use GenStage

  def start_link(_args) do
    GenStage.start_link(__MODULE__, [], name: __MODULE__)
  end

  def init(args) do
    Process.flag(:trap_exit, true)
    {:producer, [], [dispatcher: GenStage.BroadcastDispatcher]}
  end

  def handle_demand(_demand, state) do
    events = []
    {:noreply, events, state}
  end

  def handle_cast({:broadcast, event}, state) do
    Logger.info("#{__MODULE__} Broadcasting #{inspect(event)}")
    {:noreply, [event], state}
  end

  # endure the event is a valid event record
  def push_event(event) do
    GenStage.cast(__MODULE__, {:broadcast, event})
  end
end
