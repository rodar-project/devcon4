defmodule Devcon4Test do
  use ExUnit.Case

  @test_dir "tmp/test_project"

  setup do
    File.rm_rf!(@test_dir)
    File.mkdir_p!(@test_dir)
    on_exit(fn -> File.rm_rf!(@test_dir) end)
    :ok
  end

  defp run_install(argv \\ []) do
    Mix.shell(Mix.Shell.Quiet)

    try do
      in_test_dir(fn ->
        Mix.Tasks.Devcon4.Install.run(argv)
      end)
    after
      Mix.shell(Mix.Shell.IO)
    end
  end

  defp in_test_dir(fun) do
    original_dir = File.cwd!()

    try do
      File.cd!(@test_dir)
      fun.()
    after
      File.cd!(original_dir)
    end
  end

  defp read_generated(path) do
    File.read!(Path.join(@test_dir, path))
  end

  describe "install" do
    test "creates all three devcontainer files" do
      run_install()

      assert File.exists?(Path.join(@test_dir, ".devcontainer/devcontainer.json"))
      assert File.exists?(Path.join(@test_dir, ".devcontainer/Dockerfile"))
      assert File.exists?(Path.join(@test_dir, ".devcontainer/init-firewall.sh"))
    end

    test "devcontainer.json contains the project name derived from app name" do
      run_install()
      content = read_generated(".devcontainer/devcontainer.json")

      assert content =~ ~s("name": "Devcon4")
    end

    test "devcontainer.json contains the volume prefix derived from app name" do
      run_install()
      content = read_generated(".devcontainer/devcontainer.json")

      assert content =~ "devcon4-bashhistory-"
      assert content =~ "devcon4-claude-config-"
    end

    test "Dockerfile contains the default Elixir and Erlang versions" do
      run_install()
      content = read_generated(".devcontainer/Dockerfile")

      assert content =~ "hexpm/elixir:1.18.3-erlang-27.3.3-ubuntu-noble-20260217"
    end

    test "Dockerfile respects custom versions" do
      run_install(["--elixir-version", "1.17.0", "--erlang-version", "26.2.1"])
      content = read_generated(".devcontainer/Dockerfile")

      assert content =~ "hexpm/elixir:1.17.0-erlang-26.2.1-ubuntu-noble-20260217"
    end

    test "devcontainer.json respects custom timezone" do
      run_install(["--timezone", "Europe/London"])
      content = read_generated(".devcontainer/devcontainer.json")

      assert content =~ "Europe/London"
    end

    test "init-firewall.sh contains hex.pm domains" do
      run_install()
      content = read_generated(".devcontainer/init-firewall.sh")

      assert content =~ "repo.hex.pm"
      assert content =~ "builds.hex.pm"
      assert content =~ "api.anthropic.com"
    end

    test "init-firewall.sh is executable" do
      run_install()
      %{mode: mode} = File.stat!(Path.join(@test_dir, ".devcontainer/init-firewall.sh"))
      assert Bitwise.band(mode, 0o111) != 0
    end

    test "skips existing files without --force" do
      run_install()
      original = read_generated(".devcontainer/Dockerfile")

      run_install(["--elixir-version", "1.17.0"])
      assert read_generated(".devcontainer/Dockerfile") == original
    end

    test "overwrites existing files with --force" do
      run_install()
      run_install(["--elixir-version", "1.17.0", "--force"])

      content = read_generated(".devcontainer/Dockerfile")
      assert content =~ "hexpm/elixir:1.17.0"
    end
  end
end
