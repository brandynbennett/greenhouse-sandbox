defmodule PasteBin.Store do
  @moduledoc """
  Behaviour for paste storage. The `:store` key of the `:paste_bin` config names
  the implementation the router uses.

  The callbacks take no location argument, because what a location is differs
  between stores. An implementation reads its own settings from config.
  """

  @id_bytes 9

  @doc """
  Returns a new random paste id, for an implementation to name a paste with.
  The id is URL-safe, so it can go into a URL path.
  """
  @spec new_id() :: String.t()
  def new_id, do: @id_bytes |> :crypto.strong_rand_bytes() |> Base.url_encode64(padding: false)

  @doc """
  Stores `content` as a new paste and returns its id.
  """
  @callback put(content :: String.t()) :: {:ok, id :: String.t()} | {:error, term}

  @doc """
  Reads the paste with `id`. Returns `{:error, :not_found}` when there is none.
  """
  @callback fetch(id :: String.t()) :: {:ok, content :: String.t()} | {:error, :not_found | term}
end
