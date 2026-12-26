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

defmodule PasteBin.RouterStoreFailureTest do
  # Not async: it changes the application's store_dir.
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog
  import Plug.Test

  alias PasteBin.Router

  @moduletag :tmp_dir

  setup %{tmp_dir: tmp_dir} do
    store_dir = Application.fetch_env!(:paste_bin, :store_dir)
    on_exit(fn -> Application.put_env(:paste_bin, :store_dir, store_dir) end)

    # A regular file where the directory should be makes every write fail.
    file = Path.join(tmp_dir, "not_a_dir")
    File.write!(file, "")
    Application.put_env(:paste_bin, :store_dir, file)
  end

  test "POST /pastes returns 503 and logs the reason when the paste can't be saved" do
    {conn, log} =
      with_log(fn ->
        :post
        |> conn("/pastes", ~s({"content": "hello"}))
        |> Plug.Conn.put_req_header("content-type", "application/json")
        |> Router.call(Router.init([]))
      end)

    assert conn.status == 503
    assert Jason.decode!(conn.resp_body) == %{"error" => "could not save paste"}
    assert log =~ ~r/Could not save paste: .+ \((eexist|enotdir)\)/
  end
end
