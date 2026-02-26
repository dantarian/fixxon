defmodule Fixxon.Admin.Batch do
  use Ecto.Schema

  @derive {
    Flop.Schema,
    filterable: [:username, :inserted_at, :order_number, :batch_type, :button_type],
    sortable: [:username, :inserted_at],
    adapter_opts: [
      join_fields: [
        username: [
          binding: :user,
          field: :username,
          ecto_type: :string
        ]
      ]
    ],
    max_limit: 10,
    default_limit: 10,
    default_order: %{
      order_by: [:inserted_at, :username],
      order_directions: [:desc, :asc]
    },
    pagination_types: [:first, :last]
  }

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "batches" do
    field :count, :integer
    field :batch_type, Ecto.Enum, values: [:stock, :order]
    field :button_type, Ecto.Enum, values: [:names, :numbers]
    field :order_number, :string

    belongs_to :user, Fixxon.Users.User

    timestamps(type: :utc_datetime)
  end
end
