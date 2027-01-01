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
      assert FileStore.fetch(dir, "missing") == {:error, :not_found}
    end
  end

  describe "delete/2" do
    test "removes the paste", %{tmp_dir: dir} do
      {:ok, id} = FileStore.put(dir, "hello")

      assert FileStore.delete(dir, id) == :ok
      assert FileStore.fetch(dir, id) == {:error, :not_found}
      assert FileStore.delete(dir, id) == {:error, :not_found}
    end

    test "never removes a file outside the directory", %{tmp_dir: tmp_dir} do
      dir = Path.join(tmp_dir, "store")
      outside = Path.join(tmp_dir, "outside")
      File.mkdir_p!(dir)
      File.write!(outside, "keep")

      for id <- ["../outside", "..", ".", "", "outside\n"] do
        assert FileStore.delete(dir, id) == {:error, :not_found}
      end

      assert File.read!(outside) == "keep"
    end
  end
end
