defmodule Eventos.ProjectionWriter do
  @adapter Application.compile_env(:eventos, :adapter)

  def write(p_name, seq_no, event_type, event_data) do
    # global seq_no ya bakarak yaz.
    # this should be in adapter
    global_seq = :ets.update_counter(:global_seq, :global, {2, 1}, {:global, 0})
    @adapter.insert_to_projection(p_name, event_type, event_data)
    # :ets.insert_new(projection_name, {{global_seq, event_type}, event_data})
  end
end
