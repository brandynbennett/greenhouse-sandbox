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

  describe "fetch/2" do
    test "returns :not_found for an unknown id", %{tmp_dir: dir} do
      assert FileStore.fetch(dir, "AAAAAAAAAAAA") == {:error, :not_found}
    end

    test "returns :not_found for an id that put/2 can't generate", %{tmp_dir: dir} do
      store = Path.join(dir, "pastes")
      File.mkdir_p!(store)

      for id <- ["../secret", "short", "thirteenchars", "abcdefghijk.", "abcdefghijkl\n"] do
        File.write!(Path.join(store, id), "secret")

        assert FileStore.fetch(store, id) == {:error, :not_found}, "accepted #{inspect(id)}"
      end
    end
  end
end
