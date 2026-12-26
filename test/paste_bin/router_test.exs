defmodule PasteBin.RouterTest do
  # Not async: the 503 test changes the application env.
  use ExUnit.Case, async: false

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

  describe "GET /health" do
    test "returns 200 ok when the paste directory is writable" do
      conn = call(:get, "/health")

      assert conn.status == 200
      assert conn.resp_body == "ok"
    end

    @tag :tmp_dir
    test "returns 503 when the paste directory is not writable", %{tmp_dir: tmp_dir} do
      file = Path.join(tmp_dir, "a-file")
      File.write!(file, "")
      store_dir = Application.fetch_env!(:paste_bin, :store_dir)
      on_exit(fn -> Application.put_env(:paste_bin, :store_dir, store_dir) end)
      # A directory cannot be created under a file, even by root.
      Application.put_env(:paste_bin, :store_dir, Path.join(file, "pastes"))

      assert call(:get, "/health").status == 503
    end
  end

  test "returns 404 for an unknown route" do
    assert call(:get, "/nope").status == 404
  end
end
