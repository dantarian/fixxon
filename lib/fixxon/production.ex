defmodule Fixxon.Production do
  @moduledoc """
  The Production context.
  """

  import Ecto.Query, warn: false
  alias Fixxon.Repo

  alias Fixxon.Production.Batch
  alias Fixxon.Users.User

  @doc """
  Returns the list of batches.

  ## Examples

      iex> list_batches()
      [%Batch{}, ...]

  """
  def list_batches do
    Repo.all(Batch)
  end

  def list_today_batches_for_user(%User{id: user_id}) do
    date = Date.utc_today() |> Date.to_iso8601()
    {:ok, start_of_day, _} = "#{date}T00:00:00Z" |> DateTime.from_iso8601()

    Repo.all(
      from b in Batch,
        where: b.user_id == ^user_id and b.inserted_at > ^start_of_day,
        order_by: [desc: b.inserted_at]
    )
  end

  def list_totals do
    list_totals(Date.utc_today(), Date.utc_today() |> Date.add(1))
  end

  def list_totals(start_date, end_date) do
    {:ok, start_time, _} = "#{Date.to_iso8601(start_date)}T00:00:00Z" |> DateTime.from_iso8601()
    {:ok, end_time, _} = "#{Date.to_iso8601(end_date)}T00:00:00Z" |> DateTime.from_iso8601()

    Repo.all(
      from b in Batch,
        join: u in User,
        on: b.user_id == u.id,
        where: b.inserted_at >= ^start_time and b.inserted_at < ^end_time,
        group_by: [u.id, b.button_type],
        select: %{username: u.username, button_type: b.button_type, count: sum(b.count)}
    )
  end

  @doc """
  Gets a single batch.

  Raises `Ecto.NoResultsError` if the Batch does not exist.

  ## Examples

      iex> get_batch!(123)
      %Batch{}

      iex> get_batch!(456)
      ** (Ecto.NoResultsError)

  """
  def get_batch!(id), do: Repo.get!(Batch, id)

  @doc """
  Creates a batch.

  ## Examples

      iex> create_batch(%{field: value})
      {:ok, %Batch{}}

      iex> create_batch(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_batch(attrs, %User{id: user_id}) do
    %Batch{}
    |> Batch.changeset(attrs)
    |> Batch.user_changeset(%{user_id: user_id})
    |> Repo.insert()
  end

  @doc """
  Updates a batch.

  ## Examples

      iex> update_batch(batch, %{field: new_value})
      {:ok, %Batch{}}

      iex> update_batch(batch, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_batch(%Batch{} = batch, attrs) do
    batch
    |> Batch.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a batch.

  ## Examples

      iex> delete_batch(batch)
      {:ok, %Batch{}}

      iex> delete_batch(batch)
      {:error, %Ecto.Changeset{}}

  """
  def delete_batch(%Batch{} = batch) do
    Repo.delete(batch)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking batch changes.

  ## Examples

      iex> change_batch(batch)
      %Ecto.Changeset{data: %Batch{}}

  """
  def change_batch(%Batch{} = batch, attrs \\ %{}) do
    Batch.changeset(batch, attrs)
  end
end
