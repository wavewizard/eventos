defmodule Eventos.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application
  require Logger

  @impl true
  def start(_type, _args) do
    adapter = Application.get_env(:eventos, :adapter, Eventos.Adapter.ETS)
    adapter_opts = Application.get_env(:eventos, :adapter_options, [])

    children = [
      {Registry, [keys: :unique, name: Eventos.Projection.Registry]},
      Eventos.Publisher,
      Eventos.EventBus
    ]

    opts = [strategy: :one_for_one, name: Eventos.Supervisor]
    {:ok, pid} = Supervisor.start_link(children, opts)
    adapter.start(adapter_opts)
    {:ok, pid}
  end
end
