defmodule PasteBin.Router do
  @moduledoc """
  HTTP API: `POST /pastes` creates a paste, `GET /pastes/:id` reads one.

  Every response carries `X-Content-Type-Options: nosniff`, so a browser never
  renders a paste that looks like HTML as HTML.
  """

  use Plug.Router
  use Plug.ErrorHandler

  alias PasteBin.FileStore

  plug :nosniff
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

  # The conn given here can predate the :nosniff plug, and the server's own error
  # response would not have the header, so it is set again.
  @impl Plug.ErrorHandler
  def handle_errors(conn, _error), do: conn |> nosniff([]) |> send_resp(conn.status, "")

  defp nosniff(conn, _opts), do: put_resp_header(conn, "x-content-type-options", "nosniff")

  defp create(conn, %{"content" => content}) when is_binary(content) do
    {:ok, id} = FileStore.put(store_dir(), content)
    conn |> put_resp_content_type("application/json") |> send_resp(201, Jason.encode!(%{id: id}))
  end

  defp create(conn, _params), do: send_resp(conn, 422, "")

  defp show(conn, {:ok, content}), do: send_resp(conn, 200, content)
  defp show(conn, {:error, :not_found}), do: send_resp(conn, 404, "")

  defp store_dir, do: Application.fetch_env!(:paste_bin, :store_dir)
end
