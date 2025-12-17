defmodule Eventos.GlobalEventProducer do
  use GenStage
  require Logger

  def start_link(init \\ []) do
    GenStage.start_link(__MODULE__, init, name: __MODULE__)
  end

  def init(_init) do
    Process.flag(:trap_exit, true)
    Logger.info("Global Event Producer is starting")
    {:producer, [], [dispatcher: GenStage.BroadcastDispatcher]}
  end

  @impl GenStage
  def handle_demand(_demand, state) do
    events = []
    {:noreply, events, state}
  end

  def handle_cast({:push_event, event}, state) do
    Logger.debug("#{__MODULE__} Broadcasting #{inspect(event)}")
    {:noreply, [event], state}
  end

  def notify(event) do
    GenStage.cast(__MODULE__, {:push_event, event})
  end
end
