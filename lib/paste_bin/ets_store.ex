defmodule PasteBin.EtsStore do
  @moduledoc """
  Keeps pastes in memory, in a public ETS table.

  A process started from this module owns the table. It must be running before
  `put/1` or `fetch/1` is called. The pastes are lost when it stops.
  """

  use GenServer

  @behaviour PasteBin.Store

  @table __MODULE__

  @doc """
  Starts the process that owns the table. Only one can run at a time.
  """
  @spec start_link(keyword) :: GenServer.on_start()
  def start_link(_opts), do: GenServer.start_link(__MODULE__, nil, name: __MODULE__)

  @impl PasteBin.Store
  def put(content) do
    id = PasteBin.Store.new_id()
    true = :ets.insert(@table, {id, content})
    {:ok, id}
  end

  @impl PasteBin.Store
  def fetch(id), do: @table |> :ets.lookup(id) |> to_result()

  @impl GenServer
  def init(nil) do
    :ets.new(@table, [:named_table, :public])
    {:ok, nil}
  end

  defp to_result([{_id, content}]), do: {:ok, content}
  defp to_result([]), do: {:error, :not_found}
end
