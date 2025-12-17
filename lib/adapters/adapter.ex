defmodule Eventos.Adapter do
  alias Eventos.EventRecord
  @callback start(opts :: keyword()) :: {:ok, pid :: pid()} | {:error, reason :: term()}

  @callback stream_insert(stream_name :: binary(), seq_no :: integer(), event_record :: struct()) ::
              {:ok, version :: integer()} | {:error, reason :: term()}

  @callback read_stream_forward(
              stream_name :: binary(),
              start_version :: integer(),
              max_count :: integer() | :atom
            ) :: [event :: EventRecord]

  @callback get_stream_version(stream_name :: binary()) :: integer()

  @callback projection_insert(
              projection_name :: binary(),
              event_record :: struct
            ) :: {:ok, seq :: integer()} | {:error, reason :: term()}
  @callback read_projection_forward(
              projection_name :: binary(),
              seq_start :: integer(),
              max_count :: integer()
            ) :: [EventRecord.t()]
end
