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

  describe "POST /pastes" do
    test "creates a paste that GET /pastes/:id returns" do
      conn = call(:post, "/pastes", ~s({"content": "hello"}))
      %{"id" => id} = Jason.decode!(conn.resp_body)

      assert conn.status == 201
      assert call(:get, "/pastes/#{id}").resp_body == "hello"
    end

    test "returns 422 without content" do
      assert call(:post, "/pastes", ~s({})).status == 422
    end
  end

  describe "GET /pastes/:id" do
    test "returns 404 for an unknown id" do
      assert call(:get, "/pastes/missing").status == 404
    end

    test "returns 404 for an id that reaches a file outside the store" do
      store = Application.fetch_env!(:paste_bin, :store_dir)
      name = "outside-#{System.unique_integer([:positive])}"
      outside = Path.join(Path.dirname(store), name)
      File.mkdir_p!(store)
      File.write!(outside, "secret")
      on_exit(fn -> File.rm!(outside) end)

      conn = call(:get, "/pastes/..%2F#{name}")

      assert conn.status == 404
      assert conn.resp_body == ""
    end
  end

  test "returns 404 for an unknown route" do
    assert call(:get, "/nope").status == 404
  end
end
