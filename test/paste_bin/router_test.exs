defmodule PasteBin.RouterTest do
  use ExUnit.Case, async: true

  import Plug.Test

  alias PasteBin.Router

  defp call(method, path, body \\ nil) do
    method
    |> conn(path, body)
    |> Plug.Conn.put_req_header("content-type", "application/json")
    |> Router.call(Router.init([]))
  end

  defp request(content_type, body) do
    :post |> conn("/pastes", body) |> Plug.Conn.put_req_header("content-type", content_type)
  end

  defp nosniff(conn), do: Plug.Conn.get_resp_header(conn, "x-content-type-options")

  describe "POST /pastes" do
    test "creates a paste that GET /pastes/:id returns" do
      conn = call(:post, "/pastes", ~s({"content": "hello"}))
      %{"id" => id} = Jason.decode!(conn.resp_body)

      assert conn.status == 201
      assert nosniff(conn) == ["nosniff"]

      paste = call(:get, "/pastes/#{id}")
      assert paste.resp_body == "hello"
      assert nosniff(paste) == ["nosniff"]
    end

    test "returns 422 without content" do
      conn = call(:post, "/pastes", ~s({}))

      assert conn.status == 422
      assert nosniff(conn) == ["nosniff"]
    end

    test "sends nosniff with a 400 for malformed JSON" do
      conn = request("application/json", "{")

      assert_raise Plug.Parsers.ParseError, fn -> Router.call(conn, Router.init([])) end

      assert {400, headers, _body} = sent_resp(conn)
      assert {"x-content-type-options", "nosniff"} in headers
    end

    test "sends nosniff with a 415 for an unsupported content type" do
      conn = request("text/html", "<p>hello</p>")

      assert_raise Plug.Parsers.UnsupportedMediaTypeError, fn ->
        Router.call(conn, Router.init([]))
      end

      assert {415, headers, _body} = sent_resp(conn)
      assert {"x-content-type-options", "nosniff"} in headers
    end
  end

  describe "GET /pastes/:id" do
    test "returns 404 for an unknown id" do
      conn = call(:get, "/pastes/missing")

      assert conn.status == 404
      assert nosniff(conn) == ["nosniff"]
    end
  end

  test "returns 404 for an unknown route" do
    assert call(:get, "/nope").status == 404
  end
end
