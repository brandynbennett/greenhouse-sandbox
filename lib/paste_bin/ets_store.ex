defmodule PasteBin.EtsStore do
  @moduledoc """
  Keeps pastes in memory, in a public ETS table named by the `store` argument.

  The process started by `start_link/1` only owns the table: `put/2` and
  `fetch/2` read and write ETS directly from the caller. Pastes are lost when
  that process stops, and nothing limits or expires them.
  """

  use GenServer

  @behaviour PasteBin.Store

  @doc """
  Starts the process that owns the table named `table`.
  """
  @spec start_link(atom) :: GenServer.on_start()
  def start_link(table), do: GenServer.start_link(__MODULE__, table)

  @impl PasteBin.Store
  @doc """
  Inserts `content` into `table` and returns the new paste's id.
  """
  @spec put(atom, String.t()) :: {:ok, String.t()}
  def put(table, content) do
    id = PasteBin.Store.new_id()
    true = :ets.insert(table, {id, content})
    {:ok, id}
  end

  @impl PasteBin.Store
  @doc """
  Looks up the paste with `id` in `table`.
  """
  @spec fetch(atom, String.t()) :: {:ok, String.t()} | {:error, :not_found}
  def fetch(table, id) do
    case :ets.lookup(table, id) do
      [{^id, content}] -> {:ok, content}
      [] -> {:error, :not_found}
    end
  end

  @impl GenServer
  def init(table) do
    ^table = :ets.new(table, [:named_table, :public])
    {:ok, table}
  end
end
