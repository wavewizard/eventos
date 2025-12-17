import Config

# Configure your database

config :eventos,
  adapter: Eventos.Adapter.ETS

config :moebius,
  connection: [
    socket_dir: "./postgres",
    username: "managemate",
    password: "postgres",
    database: "managemate"
  ],
  scripts: "test/db"
