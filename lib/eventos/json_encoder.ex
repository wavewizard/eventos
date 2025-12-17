defmodule Eventos.JsonEncoder do
  def encoder(%DateTime{} = value, encode) do
    str = DateTime.to_iso8601(value)
    :json.encode_binary(str)
  end

  def encoder(other, encode) do
    :json.encode_value(other, fn value, encode -> encoder(value, encode) end)
  end

  def encode(value) do
    :json.encode(value, fn val, encode -> encoder(value, encode) end)
  end
end
