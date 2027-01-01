defmodule PasteBin.FileStoreTest do
  use ExUnit.Case, async: true

  alias PasteBin.FileStore

  @moduletag :tmp_dir

  describe "put/2" do
    test "returns an id that fetch/2 reads back", %{tmp_dir: dir} do
      {:ok, id} = FileStore.put(dir, "hello")

      assert FileStore.fetch(dir, id) == {:ok, "hello"}
    end

    test "returns an error when the directory can't be created", %{tmp_dir: dir} do
      file = Path.join(dir, "a-file")
      File.write!(file, "")

      assert FileStore.put(Path.join(file, "pastes"), "hello") == {:error, :enotdir}
    end
  end

  describe "put/1" do
    test "writes to the configured :store_dir" do
      {:ok, id} = FileStore.put("hello")
      dir = Application.fetch_env!(:paste_bin, :store_dir)

      assert FileStore.fetch(dir, id) == {:ok, "hello"}
      assert FileStore.fetch(id) == {:ok, "hello"}
    end
  end

  describe "fetch/2" do
    test "returns :not_found for an unknown id", %{tmp_dir: dir} do
      assert FileStore.fetch(dir, "missing") == {:error, :not_found}
    end
  end
end
