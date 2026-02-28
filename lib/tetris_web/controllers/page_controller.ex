defmodule TetrisWeb.PageController do
  use TetrisWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
