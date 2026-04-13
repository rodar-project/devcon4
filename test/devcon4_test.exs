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
    end

    test "Dockerfile uses the running Elixir and Erlang versions by default" do
      run_install()
      content = read_generated(".devcontainer/Dockerfile")

      expected_elixir = System.version()
      expected_erlang = :erlang.system_info(:otp_release) |> to_string()
      assert content =~ "hexpm/elixir:#{expected_elixir}-erlang-#{expected_erlang}"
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

    test "init-firewall.sh contains base hex.pm domains" do
      run_install()
      content = read_generated(".devcontainer/init-firewall.sh")

      assert content =~ "repo.hex.pm"
      assert content =~ "builds.hex.pm"
      assert content =~ "hex.pm"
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

  describe "install without --add" do
    test "Dockerfile does not contain Claude Code" do
      run_install()
      content = read_generated(".devcontainer/Dockerfile")

      refute content =~ "claude-code"
      refute content =~ "CLAUDE_CODE_VERSION"
    end

    test "devcontainer.json does not contain Claude config" do
      run_install()
      content = read_generated(".devcontainer/devcontainer.json")

      refute content =~ "CLAUDE_CODE_VERSION"
      refute content =~ "claude-config"
      refute content =~ "CLAUDE_CONFIG_DIR"
    end

    test "init-firewall.sh does not contain Claude domains" do
      run_install()
      content = read_generated(".devcontainer/init-firewall.sh")

      refute content =~ "api.anthropic.com"
      refute content =~ "sentry.io"
      refute content =~ "registry.npmjs.org"
    end
  end

  describe "install --add claude" do
    test "Dockerfile installs Claude Code" do
      run_install(["--add", "claude"])
      content = read_generated(".devcontainer/Dockerfile")

      assert content =~ "ARG CLAUDE_CODE_VERSION=latest"
      assert content =~ "npm install -g @anthropic-ai/claude-code"
      assert content =~ "/home/$USERNAME/.claude"
    end

    test "devcontainer.json includes Claude config" do
      run_install(["--add", "claude"])
      content = read_generated(".devcontainer/devcontainer.json")

      assert content =~ "CLAUDE_CODE_VERSION"
      assert content =~ "claude-config"
      assert content =~ "CLAUDE_CONFIG_DIR"
    end

    test "init-firewall.sh includes Claude domains" do
      run_install(["--add", "claude"])
      content = read_generated(".devcontainer/init-firewall.sh")

      assert content =~ "api.anthropic.com"
      assert content =~ "sentry.io"
      assert content =~ "statsig.anthropic.com"
      assert content =~ "registry.npmjs.org"
    end
  end

  describe "install --add with invalid package" do
    test "raises for unknown package" do
      assert_raise Mix.Error, ~r/Unknown package: nonexistent/, fn ->
        run_install(["--add", "nonexistent"])
      end
    end
  end

  describe "install --no-firewall" do
    test "does not create init-firewall.sh" do
      run_install(["--no-firewall"])

      refute File.exists?(Path.join(@test_dir, ".devcontainer/init-firewall.sh"))
    end

    test "Dockerfile does not contain firewall setup" do
      run_install(["--no-firewall"])
      content = read_generated(".devcontainer/Dockerfile")

      refute content =~ "init-firewall.sh"
    end

    test "devcontainer.json does not contain firewall settings" do
      run_install(["--no-firewall"])
      content = read_generated(".devcontainer/devcontainer.json")

      refute content =~ "NET_ADMIN"
      refute content =~ "NET_RAW"
      refute content =~ "postStartCommand"
      refute content =~ "init-firewall"
    end
  end
end
