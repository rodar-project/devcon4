defmodule RodarDevcontainer.MixProject do
  use Mix.Project

  def project do
    [
      app: :rodar_devcontainer,
      version: "0.1.0",
      elixir: "~> 1.16",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description: "Devcontainer setup for Rodar ecosystem projects",
      package: package(),
      docs: docs(),
      source_url: "https://github.com/rodar-project/rodar_devcontainer",
      homepage_url: "https://github.com/rodar-project/rodar_devcontainer"
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: ["README.md", "CHANGELOG.md"]
    ]
  end

  defp package do
    [
      maintainers: ["Rodrigo Couto <r@rodg.co>"],
      licenses: ["Apache-2.0"],
      links: %{"GitHub" => "https://github.com/rodar-project/rodar_devcontainer"},
      files: ~w(lib priv mix.exs README.md LICENSE CHANGELOG.md)
    ]
  end

  defp deps do
    [
      {:rodar_release, "~> 1.0"},
      {:igniter, "~> 0.6", optional: true},
      {:ex_doc, ">= 0.0.0", only: :dev, runtime: false}
    ]
  end
end
