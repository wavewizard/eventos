import Config

# Configure your database
#
# The MIX_TEST_PARTITION environment variable can be used
# to provide built-in test partitioning in CI environment.
# Run `mix help test` for more information.

# Eventos Config

config :eventos,
  adapter: Eventos.Adapter.Mnesia

config :mnesia,
  dir: ~c".mnesia/#{Mix.env()}/#{node()}"

