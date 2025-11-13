defmodule SimmiTest do
  use ExUnit.Case
  doctest Simmi

  test "greets the world" do
    assert Simmi.hello() == :world
  end
end
