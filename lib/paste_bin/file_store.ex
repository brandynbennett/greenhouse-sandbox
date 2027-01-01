defmodule PasteBin.FileStore do
  @moduledoc """
  Stores each paste as one file in a directory, named by the paste's id.

  The `PasteBin.Store` callbacks use the directory in the `:store_dir` config.
  """

  @behaviour PasteBin.Store

  @id_bytes 9

  @impl PasteBin.Store
  def put(content), do: put(store_dir(), content)

  @doc """
  Writes `content` to a new file in `dir` and returns the new paste's id.
  """
  @spec put(Path.t(), String.t()) :: {:ok, String.t()} | {:error, File.posix()}
  def put(dir, content) do
    id = @id_bytes |> :crypto.strong_rand_bytes() |> Base.url_encode64(padding: false)

    with :ok <- File.mkdir_p(dir),
         :ok <- File.write(Path.join(dir, id), content) do
      {:ok, id}
    end
  end

  @impl PasteBin.Store
  def fetch(id), do: fetch(store_dir(), id)

  @doc """
  Reads the paste with `id` from `dir`.
  """
  @spec fetch(Path.t(), String.t()) :: {:ok, String.t()} | {:error, :not_found | File.posix()}
  def fetch(dir, id) do
    dir |> Path.join(id) |> File.read() |> not_found_on_enoent()
  end

  defp store_dir, do: Application.fetch_env!(:paste_bin, :store_dir)

  defp not_found_on_enoent({:error, :enoent}), do: {:error, :not_found}
  defp not_found_on_enoent(result), do: result
end
