defmodule RodarDevcontainer do
  @moduledoc """
  Devcontainer setup for Rodar ecosystem projects.

  Provides an [Igniter](https://hexdocs.pm/igniter) installer that generates
  a complete `.devcontainer/` configuration with:

    * **Dockerfile** — Elixir + Node.js image with Claude Code, zsh, and dev tools
    * **devcontainer.json** — container settings, volumes, and firewall initialization
    * **init-firewall.sh** — restrictive outbound firewall (GitHub, Hex.pm, Anthropic API only)

  ## Usage

      mix igniter.install rodar_devcontainer

  See `Mix.Tasks.RodarDevcontainer.Install` for available options.
  """

  @doc false
  def template_path(name) do
    Application.app_dir(
      :rodar_devcontainer,
      Path.join(["priv", "templates", "devcontainer", name])
    )
  end
end
