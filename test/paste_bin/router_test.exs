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

  test "returns 404 for an unknown route" do
    assert call(:get, "/nope").status == 404
  end
end

defmodule PasteBin.RouterStoreTest do
  # Changes the application env, so it can't run beside other tests.
  use ExUnit.Case, async: false

  import Plug.Test

  alias PasteBin.Router

  defmodule StubStore do
    @behaviour PasteBin.Store

    @impl PasteBin.Store
    def put(_content), do: {:ok, "stub-id"}

    @impl PasteBin.Store
    def fetch(id), do: {:ok, "stub content for #{id}"}
  end

  setup do
    store = Application.fetch_env!(:paste_bin, :store)
    Application.put_env(:paste_bin, :store, StubStore)
    on_exit(fn -> Application.put_env(:paste_bin, :store, store) end)
  end

  test "stores and reads pastes through the configured :store" do
    created =
      :post
      |> conn("/pastes", ~s({"content": "hello"}))
      |> Plug.Conn.put_req_header("content-type", "application/json")
      |> Router.call(Router.init([]))

    fetched = Router.call(conn(:get, "/pastes/abc"), Router.init([]))

    assert Jason.decode!(created.resp_body) == %{"id" => "stub-id"}
    assert fetched.resp_body == "stub content for abc"
  end
end
