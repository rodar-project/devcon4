defmodule RodarDevcontainerTest do
  use ExUnit.Case

  import Igniter.Test

  defp run_install(app_name \\ :my_app, argv \\ []) do
    test_project(app_name: app_name)
    |> Igniter.compose_task("rodar_devcontainer.install", argv)
  end

  defp file_content(igniter, path) do
    source = igniter.rewrite.sources[path]
    Rewrite.Source.get(source, :content)
  end

  describe "install" do
    test "creates all three devcontainer files" do
      run_install()
      |> assert_creates(".devcontainer/devcontainer.json")
      |> assert_creates(".devcontainer/Dockerfile")
      |> assert_creates(".devcontainer/init-firewall.sh")
    end

    test "devcontainer.json contains the project name derived from app name" do
      content =
        run_install(:rodar_lua)
        |> file_content(".devcontainer/devcontainer.json")

      assert content =~ ~s("name": "Rodar Lua")
    end

    test "devcontainer.json contains the volume prefix derived from app name" do
      content =
        run_install(:rodar_lua)
        |> file_content(".devcontainer/devcontainer.json")

      assert content =~ "rodar-lua-bashhistory-"
      assert content =~ "rodar-lua-claude-config-"
    end

    test "Dockerfile contains the default Elixir and Erlang versions" do
      content =
        run_install()
        |> file_content(".devcontainer/Dockerfile")

      assert content =~ "hexpm/elixir:1.18.3-erlang-27.3.3-ubuntu-noble-20260217"
    end

    test "Dockerfile respects custom versions" do
      content =
        run_install(:my_app, ["--elixir-version", "1.17.0", "--erlang-version", "26.2.1"])
        |> file_content(".devcontainer/Dockerfile")

      assert content =~ "hexpm/elixir:1.17.0-erlang-26.2.1-ubuntu-noble-20260217"
    end

    test "devcontainer.json respects custom timezone" do
      content =
        run_install(:my_app, ["--timezone", "Europe/London"])
        |> file_content(".devcontainer/devcontainer.json")

      assert content =~ "Europe/London"
    end

    test "init-firewall.sh contains hex.pm domains" do
      content =
        run_install()
        |> file_content(".devcontainer/init-firewall.sh")

      assert content =~ "repo.hex.pm"
      assert content =~ "builds.hex.pm"
      assert content =~ "api.anthropic.com"
    end
  end
end
