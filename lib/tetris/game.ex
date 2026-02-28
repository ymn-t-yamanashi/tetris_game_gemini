defmodule Tetris.Game do
  @width 10
  @height 20

  # テトリミノの定義 (形状と色)
  @pieces %{
    "I" => %{shape: [{0, 1}, {1, 1}, {2, 1}, {3, 1}], color: "#00f0f0"},
    "O" => %{shape: [{1, 0}, {2, 0}, {1, 1}, {2, 1}], color: "#f0f000"},
    "T" => %{shape: [{1, 0}, {0, 1}, {1, 1}, {2, 1}], color: "#a000f0"},
    "S" => %{shape: [{1, 0}, {2, 0}, {0, 1}, {1, 1}], color: "#00f000"},
    "Z" => %{shape: [{0, 0}, {1, 0}, {1, 1}, {2, 1}], color: "#f00000"},
    "J" => %{shape: [{0, 0}, {0, 1}, {1, 1}, {2, 1}], color: "#0000f0"},
    "L" => %{shape: [{2, 0}, {0, 1}, {1, 1}, {2, 1}], color: "#f0a000"}
  }

  defstruct [:active_piece, :junk, :score, :game_over]

  def new do
    %__MODULE__{
      active_piece: new_piece(),
      junk: %{},
      score: 0,
      game_over: false
    }
  end

  defp new_piece do
    name = Enum.random(Map.keys(@pieces))
    %{pos: {3, -1}, shape: @pieces[name].shape, color: @pieces[name].color}
  end

  # 移動処理
  def move(game, {dx, dy}) do
    new_pos = {elem(game.active_piece.pos, 0) + dx, elem(game.active_piece.pos, 1) + dy}
    new_piece = %{game.active_piece | pos: new_pos}

    if valid_move?(new_piece, game.junk) do
      %{game | active_piece: new_piece}
    else
      if dy > 0, do: lock_piece(game), else: game
    end
  end

  # 回転処理 (90度回転行列)
  def rotate(game) do
    new_shape = Enum.map(game.active_piece.shape, fn {x, y} -> {2 - y, x} end)
    new_piece = %{game.active_piece | shape: new_shape}

    if valid_move?(new_piece, game.junk), do: %{game | active_piece: new_piece}, else: game
  end

  defp valid_move?(piece, junk) do
    Enum.all?(piece.shape, fn {dx, dy} ->
      {x, y} = {elem(piece.pos, 0) + dx, elem(piece.pos, 1) + dy}
      x >= 0 && x < @width && y < @height && !Map.has_key?(junk, {x, y})
    end)
  end

  defp lock_piece(game) do
    new_junk = Enum.reduce(game.active_piece.shape, game.junk, fn {dx, dy}, acc ->
      pos = {elem(game.active_piece.pos, 0) + dx, elem(game.active_piece.pos, 1) + dy}
      Map.put(acc, pos, game.active_piece.color)
    end)

    {final_junk, cleared_lines} = clear_lines(new_junk)
    next_game = %{game | junk: final_junk, score: game.score + (cleared_lines * 100), active_piece: new_piece()}

    # 初期位置で衝突したらゲームオーバー
    if valid_move?(next_game.active_piece, next_game.junk), do: next_game, else: %{next_game | game_over: true}
  end

  defp clear_lines(junk) do
    lines = Enum.group_by(Map.keys(junk), fn {_x, y} -> y end)
    full_lines = Enum.filter(0..(@height-1), fn y -> length(lines[y] || []) == @width end)

    if Enum.empty?(full_lines) do
      {junk, 0}
    else
      new_junk = for {{x, y}, color} <- junk, !Enum.member?(full_lines, y), into: %{} do
        offset = Enum.count(full_lines, &(&1 > y))
        {{x, y + offset}, color}
      end
      {new_junk, length(full_lines)}
    end
  end
end
