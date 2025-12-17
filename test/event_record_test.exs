defmodule EventRecordTest do
  alias Eventos.EventRecord
  use ExUnit.Case

  test "empty event_record meta_data should have causation and correlation_id" do
    assert %EventRecord{meta_data: %{correlation_id: nil, causation_id: nil}} = %EventRecord{}
  end

  test "modify correlation_id should set correlation_id correctly" do
    correlation_id = Uniq.UUID.uuid6()
    record = %EventRecord{}

    assert %EventRecord{meta_data: %{correlation_id: ^correlation_id}} =
             EventRecord.add_meta_data(record, :correlation_id, correlation_id)
  end

  test "modify causation_id should set causation_id correctly" do
    cau_id = Uniq.UUID.uuid6()
    record = %EventRecord{}

    assert %EventRecord{meta_data: %{causation_id: ^cau_id}} =
             EventRecord.add_meta_data(record, :causation_id, cau_id)
  end

  test "should bulk modify meta_data if causation and correlation_id present" do
    record = %EventRecord{}

    assert {:ok, erec} =
             EventRecord.set_meta_data(record, %{causation_id: 1, correlation_id: 2, other: 3})

    assert %{other: 3} = erec.meta_data
  end

  test "should errora if causation and correlation_id not present" do
    record = %EventRecord{}

    assert {:error, _} =
             EventRecord.set_meta_data(record, %{causation_idas: 1, correlation_idas: 2, other: 3})
  end
end
