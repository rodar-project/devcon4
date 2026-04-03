if Code.ensure_loaded?(Igniter) do
  defmodule Mix.Tasks.RodarDevcontainer.Install do
    @shortdoc "Set up devcontainer in your project"

    @moduledoc """
    Sets up devcontainer files in your project.

        mix igniter.install rodar_devcontainer

    ## What it does

      * Creates `.devcontainer/devcontainer.json` with container settings,
        volumes, and firewall initialization
      * Creates `.devcontainer/Dockerfile` with Elixir, Node.js, Claude Code,
        and development tools
      * Creates `.devcontainer/init-firewall.sh` with a restrictive outbound
        firewall (GitHub, Hex.pm, Anthropic API only)

    ## Options

      * `--elixir-version` - Elixir version for the base image (default: `1.18.3`)
      * `--erlang-version` - Erlang/OTP version for the base image (default: `27.3.3`)
      * `--ubuntu-version` - Ubuntu release codename (default: `noble`)
      * `--ubuntu-date-tag` - Ubuntu image date tag (default: `20260217`)
      * `--timezone` - Default timezone fallback (default: `America/Sao_Paulo`)
    """

    use Igniter.Mix.Task

    @impl Igniter.Mix.Task
    def info(_argv, _composing_task) do
      %Igniter.Mix.Task.Info{
        group: :rodar_devcontainer,
        example: "mix igniter.install rodar_devcontainer --elixir-version 1.18.3",
        schema: [
          elixir_version: :string,
          erlang_version: :string,
          ubuntu_version: :string,
          ubuntu_date_tag: :string,
          timezone: :string
        ],
        defaults: [
          elixir_version: "1.18.3",
          erlang_version: "27.3.3",
          ubuntu_version: "noble",
          ubuntu_date_tag: "20260217",
          timezone: "America/Sao_Paulo"
        ]
      }
    end

    @impl Igniter.Mix.Task
    def igniter(igniter) do
      app_name = Igniter.Project.Application.app_name(igniter)
      opts = igniter.args.options

      project_name = app_name |> to_string() |> humanize()
      volume_prefix = app_name |> to_string() |> String.replace("_", "-")

      igniter
      |> create_devcontainer_json(project_name, volume_prefix, opts)
      |> create_dockerfile(opts)
      |> create_init_firewall()
      |> Igniter.add_notice("""
      Devcontainer files installed in .devcontainer/

      To start the container:

          # Via CLI
          devcontainer up --workspace-folder .
          devcontainer exec --workspace-folder . bash

          # Via VS Code
          Ctrl+Shift+P -> "Dev Containers: Reopen in Container"

      To customize, edit the generated files directly:
        - Add firewall domains in .devcontainer/init-firewall.sh
        - Add system packages in .devcontainer/Dockerfile
        - Change container settings in .devcontainer/devcontainer.json
      """)
    end

    defp create_devcontainer_json(igniter, project_name, volume_prefix, opts) do
      Igniter.copy_template(
        igniter,
        RodarDevcontainer.template_path("devcontainer.json.eex"),
        ".devcontainer/devcontainer.json",
        [
          project_name: project_name,
          volume_prefix: volume_prefix,
          timezone: opts[:timezone]
        ],
        on_exists: :warning
      )
    end

    defp create_dockerfile(igniter, opts) do
      Igniter.copy_template(
        igniter,
        RodarDevcontainer.template_path("Dockerfile.eex"),
        ".devcontainer/Dockerfile",
        [
          elixir_version: opts[:elixir_version],
          erlang_version: opts[:erlang_version],
          ubuntu_version: opts[:ubuntu_version],
          ubuntu_date_tag: opts[:ubuntu_date_tag]
        ],
        on_exists: :warning
      )
    end

    defp create_init_firewall(igniter) do
      content = File.read!(RodarDevcontainer.template_path("init-firewall.sh"))

      Igniter.create_new_file(
        igniter,
        ".devcontainer/init-firewall.sh",
        content,
        on_exists: :warning
      )
    end

    defp humanize(name) do
      name
      |> String.replace("_", " ")
      |> String.split()
      |> Enum.map_join(" ", &String.capitalize/1)
    end
  end
end
