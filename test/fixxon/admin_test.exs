defmodule Fixxon.AdminTest do
  use Fixxon.DataCase

  alias Fixxon.Admin
  import Fixxon.ProductionFixtures
  import Fixxon.UsersFixtures

  describe "batches" do
    alias Fixxon.Admin.Batch

    setup [:create_user, :create_second_user, :create_batches]

    test "list_batches/1 with no arguments returns a page of batches in descending order of creation",
         %{
           batches: [
             %Fixxon.Production.Batch{id: batch1_id},
             %Fixxon.Production.Batch{id: batch2_id}
           ]
         } do
      assert {result, _meta} = Admin.list_batches()
      assert [%Batch{id: ^batch2_id}, %Batch{id: ^batch1_id}] = result
    end
  end

  defp create_user(_) do
    user = user_fixture()
    %{user: user}
  end

  defp create_second_user(_) do
    user = user_fixture()
    %{user2: user}
  end

  defp create_batches(%{user: user}) do
    batch1 = batch_fixture(user, %{button_type: :names})
    :timer.sleep(:timer.seconds(1))
    batch2 = batch_fixture(user, %{button_type: :numbers})
    %{batches: [batch1, batch2]}
  end
end
