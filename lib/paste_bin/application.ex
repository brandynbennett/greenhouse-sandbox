defmodule PasteBin.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    serve? = Application.fetch_env!(:paste_bin, :serve)
    port = Application.fetch_env!(:paste_bin, :port)

    Supervisor.start_link(children(serve?, port),
      strategy: :one_for_one,
      name: PasteBin.Supervisor
    )
  end

  defp children(true, port), do: [{Bandit, plug: PasteBin.Router, port: port}]
  defp children(false, _port), do: []
end
