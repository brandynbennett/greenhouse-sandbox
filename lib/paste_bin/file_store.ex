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
    id = @id_bytes |> :crypto.strong_rand_bytes() |> Base.url_encode64(padding: false)

    with :ok <- File.mkdir_p(dir),
         :ok <- File.write(Path.join(dir, id), content) do
      {:ok, id}
    end
  end

  @doc """
  Reads the paste with `id` from `dir`.

  An `id` that isn't shaped like one from `put/2` is `:not_found`, so it can't name a file
  outside `dir`.
  """
  @spec fetch(Path.t(), String.t()) :: {:ok, String.t()} | {:error, :not_found | File.posix()}
  def fetch(dir, id) do
    # @id_bytes random bytes encode to 12 URL-safe Base64 characters.
    if id =~ ~r/\A[A-Za-z0-9_-]{12}\z/ do
      dir |> Path.join(id) |> File.read() |> not_found_on_enoent()
    else
      {:error, :not_found}
    end
  end

  defp not_found_on_enoent({:error, :enoent}), do: {:error, :not_found}
  defp not_found_on_enoent(result), do: result
end
