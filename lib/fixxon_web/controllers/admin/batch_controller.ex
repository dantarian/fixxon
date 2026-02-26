defmodule FixxonWeb.Admin.BatchController do
  use FixxonWeb, :controller

  alias Fixxon.Admin

  def index(conn, params) do
    {batches, meta} = Admin.list_batches(params)
    render(conn, :index, batches: batches, meta: meta, page_title: "Production")
  end
end
