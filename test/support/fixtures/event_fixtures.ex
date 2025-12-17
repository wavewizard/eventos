defmodule Eventos.EventFixtures do
  alias Eventos.EventRecord

  def test_event(event_type, version) do
    %EventRecord{
      id: Uniq.UUID.uuid6(),
      event_type: event_type,
      event_data: %{"key" => "value"},
      event_data_format: :json,
      event_version: version,
      meta_data: %{correlation_id: 1, causation_id: 2, client_id: "1234", aggregate_id: "12342"},
      meta_data_format: :json,
      time_stamp: NaiveDateTime.utc_now()
    }
  end
end
