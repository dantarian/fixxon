defmodule Fixxon.Repo.Migrations.AddSupervisorRole do
  use Ecto.Migration

  def change do
    create_query = "ALTER TYPE user_role ADD VALUE 'supervisor' BEFORE 'admin'"
    drop_query = "ALTER TYPE user_role DROP VALUE 'supervisor'"
    execute(create_query, drop_query)
  end
end
