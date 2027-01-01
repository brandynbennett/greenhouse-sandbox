defmodule PasteBin.EtsStoreTest do
  # The application starts the table owner, because :store is EtsStore in tests.
  use ExUnit.Case, async: true

  alias PasteBin.EtsStore

  describe "put/1" do
    test "returns an id that fetch/1 reads back" do
      {:ok, id} = EtsStore.put("hello")

      assert EtsStore.fetch(id) == {:ok, "hello"}
    end

    test "returns a different, URL-safe id for each paste" do
      {:ok, first} = EtsStore.put("hello")
      {:ok, second} = EtsStore.put("hello")

      assert first != second
      assert first =~ ~r/\A[A-Za-z0-9_-]+\z/
    end
  end

  describe "fetch/1" do
    test "returns :not_found for an unknown id" do
      assert EtsStore.fetch("missing") == {:error, :not_found}
    end
  end
end
