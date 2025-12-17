# defmodule Eventos.Stream do
#   @delimiter Application.compile_env(:eventos, :delimiter)
#   @type format :: :json | :erlang
#   defstruct [:id, :version, :metadata, :metadata_format]

#   @type t() :: %__MODULE__{
#           id: String.t(),
#           version: :integer,
#           metadata: %{},
#           metadata_format: format()
#         }

#   # def create(id, metadata \\ %{}, metadata_format \\ :erlang) do
#   #   %__MODULE__{
#   #     id: id,
#   #     version: 0,
#   #     metadata: metadata,
#   #     metadata_format: metadata_format
#   #   }
#   # end
#   def create(stream_id, metadata \\ %{}, format \\ %{}) when is_tuple(stream_id) do
#     stream_id_str =
#       stream_id
#       |> Tuple.to_list()
#       |> Enum.join(@delimiter)

#     %__MODULE__{id: stream_id_str, version: 0, metadata: metadata, metadata_format: format}
#   end

#   def append(stream_id, event, mapper) when is_tuple(stream_id) do
#     # Convert tuple to string
#     adapter = Application.get_env(:event_os, :adapter)
#     stream_id = stream_id |> Tuple.to_list()
#     adapter.insert(stream_id, event)
#   end

#   def get_stream(stream_id) do
#     # get from event store
#   end

#   def update_metadata(stream_id, metadata) do
#     # eventstore
#   end
# end
