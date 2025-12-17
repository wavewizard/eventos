defmodule Eventos.Projection do
  @moduledoc """
  We dont want to loose any events for global Projection. Stream events in the table are ordered. Maybe I can get the next_event after the last_known_event in projection
      
  """
  use GenStage
  require Logger
  alias Eventos.Publisher

  defstruct [:projection_name]
  # TODO move this adapter in state
  @adapter Application.compile_env(:eventos, :adapter, Eventos.Adapter.ETS)

  # projection_name, adapter it is using (maybe projection adapter)
  def start_link(args) do
    GenStage.start_link(__MODULE__, args, name: args[:projection_name])
  end

  def init(args) do
    state = %__MODULE__{projection_name: args[:projection_name]}
    {:consumer, state, subscribe_to: [{Eventos.EventBus, max_demand: 1}]}
  end

  def handle_events(events, _from, state) do
    Logger.debug("#{__MODULE__}: Received #{inspect(events)}")

    events
    |> Enum.each(fn event -> process_event(state.projection_name, event) end)

    {:noreply, [], state}
  end

  defp process_event(projection_name, event_record) do
    case @adapter.projection_insert(projection_name, event_record) do
      {:ok, {global_seq, event_type}} ->
        Publisher.push_event(global_seq, event_type, event_record)

      {:error, reason} ->
        Logger.error(reason)
    end
  end

  def append(projection_name, event_record) do
    @adapter.projection_insert(projection_name, event_record)
  end

  def read_forward(projection_name, seq_start, max_count) do
    @adapter.read_projection_forward(projection_name, seq_start, max_count)
  end
end
