defmodule PasteBin.Store do
  @moduledoc """
  Behaviour for paste storage. The `:store` key of the `:paste_bin` config names
  the implementation the router uses.

  The callbacks take no location argument, because what a location is differs
  between stores. An implementation reads its own settings from config.
  """

  @doc """
  Stores `content` as a new paste and returns its id.
  """
  @callback put(content :: String.t()) :: {:ok, id :: String.t()} | {:error, term}

  @doc """
  Reads the paste with `id`. Returns `{:error, :not_found}` when there is none.
  """
  @callback fetch(id :: String.t()) :: {:ok, content :: String.t()} | {:error, :not_found | term}
end
