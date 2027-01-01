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
  end

  describe "DELETE /pastes/:id" do
    test "removes the paste" do
      %{"id" => id} = Jason.decode!(call(:post, "/pastes", ~s({"content": "hello"})).resp_body)

      conn = call(:delete, "/pastes/#{id}")

      assert conn.status == 204
      assert conn.resp_body == ""
      assert call(:get, "/pastes/#{id}").status == 404
      assert call(:delete, "/pastes/#{id}").status == 404
    end

    test "returns 404 for an encoded path and leaves the file outside the store" do
      store_dir = Application.fetch_env!(:paste_bin, :store_dir)
      name = "outside-#{System.unique_integer([:positive])}"
      outside = Path.join(Path.dirname(store_dir), name)
      File.mkdir_p!(store_dir)
      File.write!(outside, "keep")
      on_exit(fn -> File.rm(outside) end)

      assert call(:delete, "/pastes/..%2F#{name}").status == 404
      assert File.read!(outside) == "keep"
    end
  end

  test "returns 404 for an unknown route" do
    assert call(:get, "/nope").status == 404
  end
end
