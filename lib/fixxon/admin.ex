defmodule Fixxon.Admin do
  @moduledoc """
  The Admin context.
  """

  import Ecto.Query, warn: false

  alias Fixxon.Admin.Batch

  @doc """
  Returns the list of batches.

  ## Examples

      iex> list_batches()
      {[%Batch{}, ...], %Flop.Meta{}}

  """
  def list_batches(params \\ %{}) do
    opts = [for: Batch, replace_invalid_params: true, default_pagination_type: :first]

    with {:ok, flop} <- Flop.validate(params, opts) do
      Batch
      |> Flop.with_named_bindings(flop, &join_batch_assocs/2, opts)
      |> Flop.run(flop, opts)
    end
  end

  defp join_batch_assocs(query, :user) do
    query
    |> join(:inner, [b], u in assoc(b, :user), as: :user)
    |> preload([user: u], user: u)
  end
end
