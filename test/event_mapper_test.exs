defmodule EventMapperTest do
  use ExUnit.Case
  alias Eventos.EventRecord
  alias EventFixtures

  test "mapping" do
    event = %TestEvent{name: "ozgur", someval: 1234}
    assert %EventRecord{event_type: TestEvent} = TestMapper.map(event)
  end
end
