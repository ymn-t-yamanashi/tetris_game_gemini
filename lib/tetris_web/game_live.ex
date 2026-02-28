defmodule TetrisWeb.GameLive do
  use TetrisWeb, :live_view
  alias Tetris.Game

  def mount(_params, _session, socket) do
    if connected?(socket), do: :timer.send_interval(500, :tick)
    {:ok, assign(socket, game: Game.new())}
  end

  def handle_info(:tick, socket) do
    game = if socket.assigns.game.game_over, do: socket.assigns.game, else: Game.move(socket.assigns.game, {0, 1})
    {:noreply, assign(socket, game: game)}
  end

  def handle_event("keydown", %{"key" => key}, socket) do
    game = case key do
      "ArrowLeft"  -> Game.move(socket.assigns.game, {-1, 0})
      "ArrowRight" -> Game.move(socket.assigns.game, {1, 0})
      "ArrowDown"  -> Game.move(socket.assigns.game, {0, 1})
      "ArrowUp"    -> Game.rotate(socket.assigns.game)
      _            -> socket.assigns.game
    end
    {:noreply, assign(socket, game: game)}
  end

  def render(assigns) do
    ~H"""
    <div phx-window-keydown="keydown" class="flex flex-col items-center justify-center min-h-screen bg-gray-100">
      <h1 class="text-5xl font-black mb-4 text-gray-800">PHX TETRIS</h1>

      <div class="relative bg-gray-900 shadow-2xl border-8 border-gray-800 p-1">
        <svg width="300" height="600" viewBox="0 0 10 20">
          <% # 固定されたブロック %>
          <%= for {{x, y}, color} <- @game.junk do %>
            <rect x={x} y={y} width="1" height="1" fill={color} stroke="#111" stroke-width="0.05" />
          <% end %>

          <% # 落下中のブロック %>
          <%= if !@game.game_over do %>
            <%= for {dx, dy} <- @game.active_piece.shape do %>
              <rect x={elem(@game.active_piece.pos, 0) + dx} y={elem(@game.active_piece.pos, 1) + dy}
                    width="1" height="1" fill={@game.active_piece.color} stroke="#111" stroke-width="0.05" />
            <% end %>
          <% end %>
        </svg>

        <%= if @game.game_over do %>
          <div class="absolute inset-0 bg-black/70 flex flex-col items-center justify-center">
            <p class="text-white text-3xl font-bold">GAME OVER</p>
            <button phx-click={JS.push("restart")} class="mt-4 bg-white px-4 py-2 rounded">Restart</button>
          </div>
        <% end %>
      </div>

      <div class="mt-6 text-2xl font-mono">SCORE: <%= @game.score %></div>
    </div>
    """
  end

  def handle_event("restart", _, socket), do: {:noreply, assign(socket, game: Game.new())}
end
