defmodule PasteBin.Store do
  @moduledoc """
  Where pastes are kept. The app picks an implementation with
  `config :paste_bin, store: {module, argument}`.

  Every callback takes that argument as `store`: whatever the implementation
  needs to find its data, such as a directory for files or a table name for
  ETS. Passing it in keeps implementations from reading application config,
  so a caller can point one at any location.
  """

  @doc """
  Saves `content` as a new paste and returns its id.
  """
  @callback put(store :: term, content :: String.t()) :: {:ok, String.t()} | {:error, term}

  @doc """
  Returns the content of the paste with `id`.
  """
  @callback fetch(store :: term, id :: String.t()) ::
              {:ok, String.t()} | {:error, :not_found | term}

  @id_bytes 9

  @doc """
  Returns a random paste id: 12 URL-safe characters. Ids are part of the HTTP
  API, so every implementation takes them from here.
  """
  @spec new_id() :: String.t()
  def new_id do
    @id_bytes |> :crypto.strong_rand_bytes() |> Base.url_encode64(padding: false)
  end
end
