defmodule Eventos do
  alias Eventos.EventRecord
  @adapter Application.get_env(:eventos, :adapter, Eventos.Adapter.ETS)
  @moduledoc """
  Documentation for `Eventos`.
  """
end
