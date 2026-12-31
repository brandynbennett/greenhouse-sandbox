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

  defp nosniff?(conn),
    do: Plug.Conn.get_resp_header(conn, "x-content-type-options") == ["nosniff"]

  describe "POST /pastes" do
    test "creates a paste that GET /pastes/:id returns" do
      conn = call(:post, "/pastes", ~s({"content": "hello"}))
      %{"id" => id} = Jason.decode!(conn.resp_body)

      assert conn.status == 201
      assert nosniff?(conn)

      read = call(:get, "/pastes/#{id}")
      assert read.resp_body == "hello"
      assert nosniff?(read)
    end

    test "returns 422 without content" do
      conn = call(:post, "/pastes", ~s({}))

      assert conn.status == 422
      assert nosniff?(conn)
    end
  end

  describe "GET /pastes/:id" do
    test "returns 404 for an unknown id" do
      conn = call(:get, "/pastes/missing")

      assert conn.status == 404
      assert nosniff?(conn)
    end
  end

  test "returns 404 for an unknown route" do
    conn = call(:get, "/nope")

    assert conn.status == 404
    assert nosniff?(conn)
  end

  test "sends nosniff when a request raises" do
    assert_raise Plug.Parsers.ParseError, fn -> call(:post, "/pastes", "not json") end

    assert_received {_ref, {400, headers, _body}}
    assert {"x-content-type-options", "nosniff"} in headers
  end
end
