defmodule PasteBin.Application do
  @moduledoc false

  use Application

  alias PasteBin.EtsStore

  @impl true
  def start(_type, _args) do
    serve? = Application.fetch_env!(:paste_bin, :serve)
    port = Application.fetch_env!(:paste_bin, :port)
    store = Application.fetch_env!(:paste_bin, :store)

    # The store starts first, so that it is ready before the first request.
    Supervisor.start_link(store_children(store) ++ web_children(serve?, port),
      strategy: :one_for_one,
      name: PasteBin.Supervisor
    )
  end

  defp store_children(EtsStore), do: [EtsStore]
  defp store_children(_store), do: []

  defp web_children(true, port), do: [{Bandit, plug: PasteBin.Router, port: port}]
  defp web_children(false, _port), do: []
end
