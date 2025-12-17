defmodule TestMapper do
  alias Eventos.EventRecord

  def map(domain_event) do
    # separate data and type from domain event
    event_type = domain_event.__struct__
    event_data = Map.from_struct(domain_event) |> Map.delete(:__struct__)
    %EventRecord{event_type: event_type, event_data: event_data}
  end
end
