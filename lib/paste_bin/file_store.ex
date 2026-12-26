defmodule PasteBin.FileStore do
  @moduledoc """
  Stores each paste as one file in a directory, named by the paste's id.
  """

  @id_bytes 9

  @doc """
  Writes `content` to a new file in `dir` and returns the new paste's id.
  """
  @spec put(Path.t(), String.t()) :: {:ok, String.t()} | {:error, File.posix()}
  def put(dir, content) do
    id = random_id()

    with :ok <- File.mkdir_p(dir),
         :ok <- File.write(Path.join(dir, id), content) do
      {:ok, id}
    end
  end

  @doc """
  Tells whether a paste can be written to `dir`, creating `dir` if it is missing.

  Writes and removes a probe file, because permission bits alone do not show a
  read-only filesystem or a full disk.
  """
  @spec writable?(Path.t()) :: boolean()
  def writable?(dir) do
    probe = Path.join(dir, ".health-" <> random_id())
    result = with :ok <- File.mkdir_p(dir), do: File.write(probe, "ok")
    # A failed write can still leave the file behind.
    _ = File.rm(probe)
    result == :ok
  end

  @doc """
  Reads the paste with `id` from `dir`.
  """
  @spec fetch(Path.t(), String.t()) :: {:ok, String.t()} | {:error, :not_found | File.posix()}
  def fetch(dir, id) do
    dir |> Path.join(id) |> File.read() |> not_found_on_enoent()
  end

  defp random_id do
    @id_bytes |> :crypto.strong_rand_bytes() |> Base.url_encode64(padding: false)
  end

  defp not_found_on_enoent({:error, :enoent}), do: {:error, :not_found}
  defp not_found_on_enoent(result), do: result
end
