defmodule Eventos.Adapter.ETSTest do
  use ExUnit.Case
  alias Eventos.{Adapter.ETS, EventRecord}
  alias Eventos.EventFixtures

  def setup do
    :ets.delete_all_objects(:projection_global)
    :ets.delete_all_objects(:global_seq)
    :ok
  end

  describe "Stream" do
    test "insert should  successfully insert event to stream" do
      stream_name = "test_streamx"

      event = %TestEvent{name: "test", someval: "1111234"}
      event_record = TestMapper.map(event)

      assert {:ok, %EventRecord{event_version: 1}} =
               ETS.stream_insert(stream_name, event_record, 1)

      assert [{^stream_name, 1}] = :ets.lookup(:stream_sequences, stream_name)

      assert [{{^stream_name, 1}, %EventRecord{event_version: 1}}] =
               :ets.lookup(:stream_events, {stream_name, 1})
    end

    test "read_stream_forward/3 retrieves events in the correct order" do
      stream_name = "test_stream3"

      event1 = EventFixtures.test_event(TestEvent, 1)

      event2 = EventFixtures.test_event(TestEvent, 2)

      :ets.insert(:stream_events, {{stream_name, 1}, event1})
      :ets.insert(:stream_events, {{stream_name, 2}, event2})

      # Fetch events from the stream
      fetched_events = ETS.read_stream_forward(stream_name, 1, 3)

      assert length(fetched_events) == 2
      assert validate_event_record(Enum.at(fetched_events, 0), event1)
      assert validate_event_record(Enum.at(fetched_events, 1), event2)
    end

    test "append multi" do
      event1 =
        %TestEvent{name: "test1", someval: "11112345"}
        |> TestMapper.map()
        |> Map.put(:event_version, 1)

      event2 =
        %TestEvent{name: "test2", someval: "11112346"}
        |> TestMapper.map()
        |> Map.put(:event_version, 2)

      event3 =
        %TestEvent{name: "test3", someval: "11112347"}
        |> TestMapper.map()
        |> Map.put(:event_version, 3)

      assert {:ok, events} = ETS.stream_insert_multi("test_stream2", [event1, event2, event3])
    end
  end

  describe "Projection" do
    test "projection_insert should insert to  projection db  in correct shape" do
      event = %TestEvent{name: "test", someval: 123_455_555}

      {:ok, event_record} =
        TestMapper.map(event)
        |> EventRecord.set_meta_data(%{
          correlation_id: "123",
          causation_id: "123",
          client_id: "1234",
          aggregate_id: "12312321"
        })

      count = :ets.tab2list(:projection_global) |> Enum.count()
      ETS.projection_insert(:projection_global, event_record)
      assert count + 1 == :ets.tab2list(:projection_global) |> Enum.count()
    end

    test "projection read_forward result should be in correct shape" do
      event = %TestEvent{name: "test", someval: 1234}

      {:ok, event_record} =
        TestMapper.map(event)
        |> EventRecord.set_meta_data(%{
          correlation_id: "123",
          causation_id: "123",
          client_id: "1234",
          aggregate_id: "12312321"
        })

      count = :ets.tab2list(:projection_global) |> Enum.count()
      ETS.projection_insert(:projection_global, event_record)
      :timer.sleep(500)
      assert count + 1 == ETS.read_projection_forward(:projection_global, 1, 10) |> Enum.count()
    end
  end

  defp validate_event_record(fetched_event, original_event) do
    assert fetched_event.id == original_event.id
    assert fetched_event.event_type == original_event.event_type
    assert fetched_event.event_data == original_event.event_data
    assert fetched_event.event_data_format == original_event.event_data_format
    assert fetched_event.event_version == original_event.event_version
    assert fetched_event.meta_data == original_event.meta_data
    assert fetched_event.meta_data_format == original_event.meta_data_format
    assert fetched_event.time_stamp == original_event.time_stamp
  end
end
