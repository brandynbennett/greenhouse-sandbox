defmodule PasteBin.Router do
  @moduledoc """
  HTTP API: `POST /pastes` creates a paste, `GET /pastes/:id` reads one.
  """

  use Plug.Router

  plug Plug.Parsers, parsers: [:json], json_decoder: Jason
  plug :match
  plug :dispatch

  post "/pastes" do
    create(conn, conn.body_params)
  end

  get "/pastes/:id" do
    {module, store} = configured_store()
    conn |> put_resp_content_type("text/plain") |> show(module.fetch(store, id))
  end

  match _ do
    send_resp(conn, 404, "")
  end

  defp create(conn, %{"content" => content}) when is_binary(content) do
    {module, store} = configured_store()
    {:ok, id} = module.put(store, content)
    conn |> put_resp_content_type("application/json") |> send_resp(201, Jason.encode!(%{id: id}))
  end

  defp create(conn, _params), do: send_resp(conn, 422, "")

  defp show(conn, {:ok, content}), do: send_resp(conn, 200, content)
  defp show(conn, {:error, :not_found}), do: send_resp(conn, 404, "")

  defp configured_store, do: Application.fetch_env!(:paste_bin, :store)
end
