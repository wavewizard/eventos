defmodule Eventos.ProjectionTest do
  use ExUnit.Case, async: false
  alias Eventos.Projection
  alias Eventos.Stream
  alias Eventos.EventRecord

  @moduletag :capture_log

  setup do
    {:ok, []} = Application.ensure_all_started(:eventos)
    on_exit(fn -> Application.stop(:eventos) end)
    :ok
  end

  test "when event appended to a stream it should be inserted to global projection" do
    event_type = TestEventA
    event_data = %{name: "test", val1: "1234"}
    stream_name = "test_stream_a"

    Stream.append("test_stream", TestEventA, event_data, 1,
      correlation_id: "abc",
      causation_id: "bcs",
      client_id: "123123",
      aggregate_id: "123123"
    )

    :timer.sleep(100)

    assert [{1, TestEventA, _erec}] = Projection.read_forward(:projection_global, 1, 10)
  end

  # describe "Projection registration and event processing" do
  #   test "registers a new projection and processes initial events" do
  #     # Define a processor module for the projection
  #     defmodule TestProcessor do
  #       def process_event(event), do: :ok
  #     end

  #     # Register a projection interested in :event_a

  #     assert {:ok, pid} = Projection.register_projection(:projection1, [:event_a], TestProcessor)

  #     # Get initial version for stream1
  #     current_version = ETS.get_current_version("stream1")
  #     assert current_version == 0
  #     # Append first event to stream1
  #     event1 = %EventRecord{
  #       id: Uniq.UUID.uuid6(),
  #       event_type: :json,
  #       event_data: %{"key" => "value1"},
  #       event_data_format: :json,
  #       event_version: current_version + 1,
  #       meta_data: %{},
  #       meta_data_format: :json,
  #       correlation_id: Uniq.UUID.uuid6(),
  #       causation_id: Uniq.UUID.uuid6(),
  #       time_stamp: NaiveDateTime.utc_now()
  #     }

  #     assert {:ok, seq1} = ETS.append("stream1", event1)

  #     # Get updated version for stream1
  #     current_version = ETS.get_current_version("stream1")
  #     # Append second event to stream2
  #     event2 =
  #       event1 = %EventRecord{
  #         id: Uniq.UUID.uuid6(),
  #         event_type: :json,
  #         event_data: %{"key" => "value1"},
  #         event_data_format: :json,
  #         event_version: current_version + 1,
  #         meta_data: %{},
  #         meta_data_format: :json,
  #         correlation_id: Uniq.UUID.uuid6(),
  #         causation_id: Uniq.UUID.uuid6(),
  #         time_stamp: NaiveDateTime.utc_now()
  #       }

  #     assert {:ok, seq2} = ETS.append("stream1", event2)

  #     # Get updated version for stream1
  #     current_version = ETS.get_current_version("stream1")
  #     # Append third event to stream1
  #     event3 =
  #       event1 = %EventRecord{
  #         id: Uniq.UUID.uuid6(),
  #         event_type: :json,
  #         event_data: %{"key" => "value1"},
  #         event_data_format: :json,
  #         event_version: current_version + 1,
  #         meta_data: %{},
  #         meta_data_format: :json,
  #         correlation_id: Uniq.UUID.uuid6(),
  #         causation_id: Uniq.UUID.uuid6(),
  #         time_stamp: NaiveDateTime.utc_now()
  #       }

  #     assert {:ok, seq3} = ETS.append("stream1", event3)

  #     # Check that the projection's ETS table has the correct events
  #     projection_table = :projection_projection1
  #     assert :ets.lookup(projection_table, 1) == [{1, event1}]
  #     assert :ets.lookup(projection_table, 2) == [{2, event3}]
  #   end
  # end
end
