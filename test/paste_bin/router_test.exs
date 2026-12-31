defmodule PasteBin.RouterTest do
  # Not async: setup changes the application's :store_dir.
  use ExUnit.Case, async: false

  import Plug.Test

  alias PasteBin.Router

  @moduletag :tmp_dir

  # The store is two levels below tmp_dir, so a test can plant a file where
  # ../../ leads.
  setup %{tmp_dir: dir} do
    store = Path.join(dir, "data/pastes")
    File.mkdir_p!(store)

    previous = Application.fetch_env!(:paste_bin, :store_dir)
    Application.put_env(:paste_bin, :store_dir, store)
    on_exit(fn -> Application.put_env(:paste_bin, :store_dir, previous) end)

    %{store: store}
  end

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
      assert call(:get, "/pastes/AAAAAAAAAAAA").status == 404
    end

    test "returns 404 for an id that escapes the paste directory", %{tmp_dir: dir} do
      File.write!(Path.join(dir, "mix.exs"), "planted")

      conn = call(:get, "/pastes/..%2F..%2Fmix.exs")

      assert conn.status == 404
      assert conn.resp_body == ""
    end

    test "returns 404 for a malformed id, even if its file exists", %{store: store} do
      for id <- ["missing", "aaaaaaaaaaaaa", "aaaaaaaaaaa.", "aaaaaaaaaaaa%0A"] do
        File.write!(Path.join(store, URI.decode(id)), "planted")

        assert call(:get, "/pastes/#{id}").status == 404, id
      end
    end
  end

  test "returns 404 for an unknown route" do
    assert call(:get, "/nope").status == 404
  end
end
