defmodule Devcon4.MixProject do
  use Mix.Project

  def project do
    [
      app: :devcon4,
      version: "0.3.0",
      elixir: "~> 1.16",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description: "Devcontainer setup for Elixir projects — operate at DevCon 4",
      package: package(),
      docs: docs(),
      source_url: "https://github.com/rodar-project/devcon4",
      homepage_url: "https://github.com/rodar-project/devcon4"
    ]
  end

  def application do
    [
      extra_applications: [:eex]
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
      links: %{"GitHub" => "https://github.com/rodar-project/devcon4"},
      files: ~w(lib priv mix.exs README.md LICENSE CHANGELOG.md)
    ]
  end

  defp deps do
    [
      {:yaml_elixir, "~> 2.11", runtime: false},
      {:ex_doc, ">= 0.0.0", only: :dev, runtime: false}
    ]
  end
end
