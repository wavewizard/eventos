defmodule Eventos.StreamTest do
  use ExUnit.Case
  alias Eventos.Stream
  alias Eventos.EventRecord
  doctest Eventos.Stream

  test "append should append the event to db" do
    event = %TestEvent{name: "test", someval: "1234"}
    stream_name = "test_stream_a"

    meta = [
      client_id: "1234",
      aggregate_id: "AAABBBCCC",
      correlation_id: "AAABBBCC",
      causation_id: "1232302302"
    ]

    assert {:ok, %EventRecord{event_version: 1}} =
             Stream.append(stream_name, event, 1, meta)
  end

  test "append should insert the event with provided metadata" do
    event = %TestEvent{name: "test", someval: "1234"}
    stream_name = "test_stream_z"
    meta_data = [correlation_id: "spec_corr", causation_id: "345"]

    assert {:ok, seq} = Stream.append(stream_name, event, 1, meta_data)
    events = Stream.read_forward(stream_name, 1, :infinity)

    assert events
           |> Enum.any?(fn x ->
             x.meta_data.correlation_id == "spec_corr"
           end)
  end

  test "append_multi with starting_event_version" do
    events = [
      %TestEvent{name: "test1", someval: "1234"},
      %TestEvent{name: "test2", someval: "1235"},
      %TestEvent{name: "test3", someval: "1236"},
      %TestEvent{name: "test4", someval: "1237"}
    ]

    stream_name = "test_stream_c"

    meta = [
      client_id: "1234",
      aggregate_id: "AAABBBCCC",
      correlation_id: "AAABBBCC",
      causation_id: "1232302302"
    ]

    # The caller provides the starting event_version
    starting_event_version = 1

    # Call append_multi and pattern match on the result
    assert {:ok, event_records} =
             Stream.append_multi(stream_name, events, starting_event_version, meta)

    # Verify that the number of events returned matches the number of events passed
    assert length(event_records) == length(events)

    # Verify that each event has the correct event_version
    expected_versions = [1, 2, 3, 4]

    for {event_record, expected_version} <- Enum.zip(event_records, expected_versions) do
      assert event_record.event_version == expected_version
    end
  end

  test "read_stream forward should read the stream raw" do
    # if no mapper provided it should return as elixir term
    event1 = %TestEvent{name: "test", someval: 1234}
    event2 = %TestEvent{name: "test", someval: 1232}
    event3 = %TestEvent{name: "test", someval: 1232}
    event4 = %TestEvent{name: "test", someval: 1232}

    assert {:ok, %EventRecord{event_version: seq}} =
             Stream.append("test_streamx", event1)

    assert {:ok, %EventRecord{event_version: seq}} =
             Stream.append("test_streamx", event2, seq + 1)

    assert {:ok, %EventRecord{event_version: seq}} =
             Stream.append("test_streamx", event3, seq + 1)

    assert {:ok, %EventRecord{event_version: seq}} =
             Stream.append("test_streamx", event4, seq + 1)

    assert 4 == Stream.read_forward("test_streamx", 1, 10) |> Enum.count()
  end

  # test "read_stream forward should read the stream and gives events transformed by the mapper function" do
  #   # if no mapper provided it should return as elixir term
  #   event1 = %TestEvent{name: "test", some_val: 1234}
  #   event2 = %TestEvent{name: "test", some_val: 1232}
  #   event3 = %TestEvent{name: "test", some_val: 1232}
  #   event4 = %TestEvent{name: "test", some_val: 1232}
  #   stream_name = "test_stream_y"
  #   map_fun = fn x -> x.event_data |> Map.put(:__struct__, x.event_type) end

  #   assert {:ok, %EventRecord{event_version: seq}} =
  #            Stream.append(stream_name, "TestEvent", event1)

  #   assert {:ok, %EventRecord{event_version: seq}} =
  #            Stream.append(stream_name, "TestEvent", event2, seq + 1)

  #   assert {:ok, %EventRecord{event_version: seq}} =
  #            Stream.append(stream_name, "TestEvent", event3, seq + 1)

  #   assert {:ok, %EventRecord{event_version: seq}} =
  #            Stream.append(stream_name, "TestEvent", event4, seq + 1)

  #   assert [event1, event2, event3, event4] ==
  #            Stream.read_forward(stream_name, 1, :infinity, map_fun)
  # end
end
