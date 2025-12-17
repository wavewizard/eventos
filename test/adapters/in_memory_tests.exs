# defmodule InMemoryTest do
#   use ExUnit.Case
#   doctest Eventos.Adapters.InMemory
#   alias Eventos.Adapters.InMemory
#   alias Eventos.EventRecord

#   test "start_link" do
#     assert :ok = InMemory.start_link([])
#   end

#   test "appending to empty stream should create a stream and append the event" do
#     InMemory.start_link([])
#     stream_id = "001|Payment#1234"

#     event = %EventRecord{
#       causation_id: "1",
#       correlation_id: "1",
#       event_type: "PartyCreated",
#       event_data: %{},
#       event_data_format: :erlang,
#       event_version: 0,
#       id: "123456",
#       meta_data: %{},
#       meta_data_format: :erlang,
#       time_stamp: ~N[2023-10-05 12:34:56.789]
#     }

#     assert {:ok, event} == InMemory.append(stream_id, event)
#   end

#   test "hash partitions" do
#     assert 1 == InMemory.create_dynamic_hashes(["001", "SalesReport", "2024", "January" ])

#   end

#   # test "indexes should be created and stream reference added to them" do
#   #       InMemory.start_link([])
#   #   stream_id = "0001|SalesReport|2024|January"

#   #   event = %EventRecord{
#   #     causation_id: "1",
#   #     correlation_id: "1",
#   #     event_type: "PartyCreated",
#   #     event_data: %{},
#   #     event_data_format: :erlang,
#   #     event_version: 0,
#   #     id: "123456",
#   #     meta_data: %{},
#   #     meta_data_format: :erlang,
#   #     time_stamp: ~N[2023-10-05 12:34:56.789]
#   #   }
#   #   # there should be 4 indexes?

#   # end

#   test "append to stream when stream version matches expected" do
#     InMemory.start_link([])
#     stream_id = "0001|SalesReport|2024|January"

#     event = %EventRecord{
#       causation_id: "1",
#       correlation_id: "1",
#       event_type: "PartyCreated",
#       event_data: %{},
#       event_data_format: :erlang,
#       event_version: 0,
#       id: "123456",
#       meta_data: %{},
#       meta_data_format: :erlang,
#       time_stamp: ~N[2023-10-05 12:34:56.789]
#     }

#     InMemory.append(stream_id, event)
#     event2 = %{event | event_version: 1}
#     assert {:ok, event2} == InMemory.append(stream_id, event2)
#   end

#   test "should return error when  stream version does not match" do
#     InMemory.start_link([])
#     stream_id = "0001|SalesReport|2024|January"

#     event = %EventRecord{
#       causation_id: "1",
#       correlation_id: "1",
#       event_type: "PartyCreated",
#       event_data: %{},
#       event_data_format: :erlang,
#       event_version: 0,
#       id: "123456",
#       meta_data: %{},
#       meta_data_format: :erlang,
#       time_stamp: ~N[2023-10-05 12:34:56.789]
#     }

#     InMemory.append(stream_id, event)
#     event2 = %{event | event_version: 0}
#     assert {:error, "expected version is #{1}"} == InMemory.append(stream_id, event2)
#   end
# end
