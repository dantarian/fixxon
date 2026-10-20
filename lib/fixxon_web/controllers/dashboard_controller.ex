defmodule FixxonWeb.DashboardController do
  use FixxonWeb, :controller

  def index(conn, %{"start_date" => start_date, "end_date" => end_date}) do
    {start_date, start_date_error} =
      case Date.from_iso8601(start_date) do
        {:ok, parsed_date} -> {parsed_date, nil}
        {:error, error} -> {Date.utc_today(), error}
      end

    {end_date, end_date_error} =
      case Date.from_iso8601(end_date) do
        {:ok, parsed_date} -> {parsed_date, nil}
        {:error, error} -> {Date.utc_today() |> Date.add(1), error}
      end

    totals = Fixxon.Production.list_totals(start_date, end_date)

    render(conn, :index,
      form: Phoenix.Component.to_form(%{"start_date" => start_date, "end_date" => end_date}),
      start_date_error: start_date_error,
      end_date_error: end_date_error,
      totals: totals |> aggregate() |> Map.values() |> JsonSerde.serialize!(),
      page_title: "Dashboard"
    )
  end

  def index(conn, _) do
    index(conn, %{
      "start_date" => Date.utc_today() |> Date.to_iso8601(),
      "end_date" => Date.utc_today() |> Date.add(1) |> Date.to_iso8601()
    })
  end

  defp aggregate(data), do: do_aggregate(data, %{})

  defp do_aggregate([], result), do: result

  defp do_aggregate(
         [%{username: username, button_type: type, count: count} | rest],
         %{} = result
       ),
       do:
         do_aggregate(
           rest,
           result
           |> Map.update(
             username,
             %{"username" => username, Atom.to_string(type) => count, "total" => count},
             fn userdata ->
               userdata
               |> Map.put(Atom.to_string(type), count)
               |> Map.put("total", userdata["total"] + count)
             end
           )
         )
end
