defmodule PasteBin.FileStore do
  @moduledoc """
  Stores each paste as one file in a directory, named by the paste's id.
  """

  @id_bytes 9
  # Unpadded Base64 writes 4 characters for every 3 bytes.
  @id_length div(@id_bytes * 4, 3)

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

  @doc """
  Reads the paste with `id` from `dir`.

  An `id` that doesn't have the shape `put/2` generates (12 characters of
  `A-Z a-z 0-9 - _`) is `:not_found`, and no file is read. The check is here,
  not in the router, because this module owns the id shape and does the path
  join, so every caller is covered.
  """
  @spec fetch(Path.t(), String.t()) :: {:ok, String.t()} | {:error, :not_found | File.posix()}
  def fetch(dir, id) do
    if valid_id?(id) do
      dir |> Path.join(id) |> File.read() |> not_found_on_enoent()
    else
      {:error, :not_found}
    end
  end

  # \A and \z, because $ also matches before a trailing newline.
  defp valid_id?(id), do: String.match?(id, ~r/\A[A-Za-z0-9_-]{#{@id_length}}\z/)

  defp not_found_on_enoent({:error, :enoent}), do: {:error, :not_found}
  defp not_found_on_enoent(result), do: result
end
