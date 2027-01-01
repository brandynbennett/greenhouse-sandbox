defmodule PasteBin.EtsStoreTest do
  use ExUnit.Case, async: true

  alias PasteBin.EtsStore

  setup %{test: table} do
    start_supervised!({EtsStore, table})
    %{table: table}
  end

  describe "put/2" do
    test "returns an id that fetch/2 reads back", %{table: table} do
      {:ok, id} = EtsStore.put(table, "hello")

      assert EtsStore.fetch(table, id) == {:ok, "hello"}
    end
  end

  describe "fetch/2" do
    test "returns :not_found for an unknown id", %{table: table} do
      assert EtsStore.fetch(table, "missing") == {:error, :not_found}
    end
  end
end
