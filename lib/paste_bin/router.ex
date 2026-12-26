defmodule PasteBin.Router do
  @moduledoc """
  HTTP API: `POST /pastes` creates a paste, `GET /pastes/:id` reads one.
  """

  use Plug.Router

  alias PasteBin.FileStore

  require Logger

  plug Plug.Parsers, parsers: [:json], json_decoder: Jason
  plug :match
  plug :dispatch

  post "/pastes" do
    create(conn, conn.body_params)
  end

  get "/pastes/:id" do
    conn |> put_resp_content_type("text/plain") |> show(FileStore.fetch(store_dir(), id))
  end

  match _ do
    send_resp(conn, 404, "")
  end

  defp create(conn, %{"content" => content}) when is_binary(content) do
    case FileStore.put(store_dir(), content) do
      {:ok, id} ->
        send_json(conn, 201, %{id: id})

      {:error, reason} ->
        Logger.error("Could not save paste: #{:file.format_error(reason)} (#{reason})")
        send_json(conn, 503, %{error: "could not save paste"})
    end
  end

  defp create(conn, _params), do: send_resp(conn, 422, "")

  defp send_json(conn, status, body) do
    conn |> put_resp_content_type("application/json") |> send_resp(status, Jason.encode!(body))
  end

  defp show(conn, {:ok, content}), do: send_resp(conn, 200, content)
  defp show(conn, {:error, :not_found}), do: send_resp(conn, 404, "")

  defp store_dir, do: Application.fetch_env!(:paste_bin, :store_dir)
end
